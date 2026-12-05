#!/usr/bin/env node
// GitHub Actions の利用を「非公開リポジトリだった場合の定価」に換算して集計する。
//
//   node scripts/gha-cost.mjs                    差分を取得してから集計
//   node scripts/gha-cost.mjs --no-sync          取得せず手元のキャッシュだけで集計
//   node scripts/gha-cost.mjs --since 2026-11-01 集計の開始日（JST）
//   node scripts/gha-cost.mjs --daily-csv out.csv 日別の金額を CSV に書き出す
//
// 取得済みの実行は ~/.cache/sozoro/gha-cost/ に残し（GHA_COST_CACHE で変更可）、
// 2回目以降は前回以降の実行だけを取得する。再実行は30日以内にしか起きないので、
// 直近35日分の一覧を取り直し、更新時刻か試行回数が変わった実行のジョブだけ取り直す。
// API の残り回数が足りないときは取得できた分まで保存して終わる。再度実行すれば続きから進む。
//
// 換算の前提:
// - ジョブごとに実行時間を分単位へ切り上げ、ランナーの OS 別単価を掛ける。
// - スキップされたジョブとランナーが割り当てられなかったジョブは数えない。
// - 日付は JST。ストレージ料金と月間の無料枠は含めない。
// - 公開リポジトリの標準ランナーは無料なので、実際の請求額ではない。

import { execFile } from "node:child_process";
import { promisify } from "node:util";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const run = promisify(execFile);

// 1分あたりの単価（USD）。改定されたら適用開始日（JST）つきで行を足す。
// https://docs.github.com/en/billing/reference/actions-runner-pricing
const RATES = [{ from: "2000-01-01", linux: 0.006, windows: 0.01, macos: 0.062 }];

const RERUN_WINDOW_DAYS = 35;
const RATE_LIMIT_RESERVE = 200;
const CONCURRENCY = 6;

const args = process.argv.slice(2);
const flag = (name) => args.includes(name);
const option = (name) => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : undefined;
};

async function gh(endpoint) {
  const { stdout } = await run("gh", ["api", endpoint], {
    maxBuffer: 256 * 1024 * 1024,
  });
  return JSON.parse(stdout);
}

function readJsonl(file) {
  if (!fs.existsSync(file)) return [];
  const rows = [];
  for (const line of fs.readFileSync(file, "utf8").split("\n")) {
    if (!line) continue;
    try {
      rows.push(JSON.parse(line));
    } catch {
      // 書き込み途中で止まった行は捨てる。該当の実行は次回取り直される。
    }
  }
  return rows;
}

function writeJsonl(file, rows) {
  const tmp = `${file}.tmp`;
  fs.writeFileSync(tmp, rows.map((r) => JSON.stringify(r)).join("\n") + "\n");
  fs.renameSync(tmp, file);
}

const day = (date) => date.toISOString().slice(0, 10);
const addDays = (date, n) => new Date(date.getTime() + n * 86400000);
const workflowOf = (r) => r.path.split("/").pop();

// 一覧 API は1条件につき1000件までしか返さないので、超える期間は半分に割る。
async function listRuns(repo, from, to) {
  const range = from === to ? from : `${from}..${to}`;
  const base = `repos/${repo}/actions/runs?per_page=100&created=${range}`;
  const first = await gh(`${base}&page=1`);
  if (first.total_count > 1000 && from !== to) {
    const a = new Date(from);
    const mid = addDays(a, Math.floor((new Date(to) - a) / 86400000 / 2));
    return [
      ...(await listRuns(repo, from, day(mid))),
      ...(await listRuns(repo, day(addDays(mid, 1)), to)),
    ];
  }
  if (first.total_count > 1000) {
    console.error(`警告: ${from} は1000件を超えるため一部を取得できません`);
  }
  const runs = [...first.workflow_runs];
  for (let page = 2; runs.length < Math.min(first.total_count, 1000); page++) {
    const next = await gh(`${base}&page=${page}`);
    if (next.workflow_runs.length === 0) break;
    runs.push(...next.workflow_runs);
  }
  return runs;
}

async function fetchJobs(repo, r) {
  const jobs = [];
  for (let page = 1; ; page++) {
    const res = await gh(
      `repos/${repo}/actions/runs/${r.id}/jobs?filter=all&per_page=100&page=${page}`,
    );
    for (const j of res.jobs) {
      jobs.push({
        run_id: r.id,
        wf: r.wf,
        name: j.name,
        labels: j.labels,
        runner: j.runner_name ?? "",
        conclusion: j.conclusion,
        start: j.started_at,
        end: j.completed_at,
        src: "rest",
      });
    }
    if (res.jobs.length < 100) return jobs;
  }
}

async function pool(items, worker) {
  let next = 0;
  await Promise.all(
    Array.from({ length: CONCURRENCY }, async () => {
      while (next < items.length) await worker(items[next++]);
    }),
  );
}

async function sync(repo, createdAt, runsFile, jobsFile) {
  const runs = new Map(readJsonl(runsFile).map((r) => [r.id, r]));
  const jobsByRun = new Map();
  for (const j of readJsonl(jobsFile)) {
    if (!jobsByRun.has(j.run_id)) jobsByRun.set(j.run_id, []);
    jobsByRun.get(j.run_id).push(j);
  }

  const today = day(new Date());
  let from = createdAt.slice(0, 10);
  if (runs.size > 0) {
    let latest = from;
    for (const r of runs.values()) {
      if (r.created_at.slice(0, 10) > latest) latest = r.created_at.slice(0, 10);
    }
    const windowStart = day(addDays(new Date(latest), -RERUN_WINDOW_DAYS));
    if (windowStart > from) from = windowStart;
  }

  const listed = await listRuns(repo, from, today);
  const pending = [];
  for (const w of listed) {
    if (w.status !== "completed") continue; // 実行中のものは次回に回す
    const cached = runs.get(w.id);
    if (
      cached?.jobs_done &&
      cached.updated_at === w.updated_at &&
      cached.run_attempt === w.run_attempt
    ) {
      continue;
    }
    pending.push({
      id: w.id,
      wf: workflowOf(w),
      event: w.event,
      conclusion: w.conclusion,
      created_at: w.created_at,
      updated_at: w.updated_at,
      run_attempt: w.run_attempt,
    });
  }

  const { resources } = await gh("rate_limit");
  const budget = Math.max(0, resources.core.remaining - RATE_LIMIT_RESERVE);
  const batch = pending.slice(0, budget);
  let failed = 0;
  try {
    await pool(batch, async (r) => {
      try {
        jobsByRun.set(r.id, await fetchJobs(repo, r));
        runs.set(r.id, { ...r, jobs_done: true });
      } catch (e) {
        failed++;
        console.error(`取得失敗: run ${r.id}: ${String(e.message).split("\n")[0]}`);
      }
    });
  } finally {
    writeJsonl(runsFile, [...runs.values()]);
    writeJsonl(jobsFile, [...jobsByRun.values()].flat());
  }

  const left = pending.length - batch.length + failed;
  console.error(
    `同期: ${from} 以降の ${listed.length} 件を確認し、${batch.length - failed} 件のジョブを取得`,
  );
  if (left > 0) {
    const reset = new Date(resources.core.reset * 1000).toLocaleTimeString("ja-JP");
    console.error(
      `未取得が ${left} 件あります。API の残り回数は ${reset} に戻るので、その後にもう一度実行してください。`,
    );
  }
  return left;
}

function osOf(labels) {
  const s = labels.join(" ").toLowerCase();
  if (s.includes("self-hosted")) return "self-hosted";
  if (s.includes("macos") || s.includes("xcode")) return "macos";
  if (s.includes("windows")) return "windows";
  return "linux";
}

function jstParts(iso) {
  return new Date(new Date(iso).getTime() + 9 * 3600000).toISOString().slice(0, 10);
}

const usd = (n) => `$${n.toFixed(2)}`;

function report(jobs, since, dailyCsv) {
  const total = { cost: 0, minutes: 0 };
  const byOs = new Map();
  const byMonth = new Map();
  const byDay = new Map();
  const byWf = new Map();
  const unknownLabels = new Set();
  const bump = (map, key, init) => {
    if (!map.has(key)) map.set(key, init());
    return map.get(key);
  };

  for (const j of jobs) {
    if (j.conclusion === "skipped" || !j.start || !j.end || !j.runner) continue;
    const seconds = (new Date(j.end) - new Date(j.start)) / 1000;
    if (seconds <= 0) continue;
    const date = jstParts(j.start);
    if (since && date < since) continue;
    const kind = osOf(j.labels);
    if (kind === "self-hosted") continue;
    if (!/^(ubuntu|windows|macos)-[a-z0-9.]+$|^xcode-\d+$/i.test(j.labels.join(" "))) {
      unknownLabels.add(j.labels.join(","));
    }
    const rate = RATES.filter((r) => r.from <= date).at(-1);
    const minutes = Math.ceil(seconds / 60);
    const cost = minutes * rate[kind];

    total.cost += cost;
    total.minutes += minutes;
    const o = bump(byOs, kind, () => ({ jobs: 0, minutes: 0, cost: 0 }));
    o.jobs++;
    o.minutes += minutes;
    o.cost += cost;
    const m = bump(byMonth, date.slice(0, 7), () => ({
      linux: 0,
      windows: 0,
      macos: 0,
      minutes: 0,
    }));
    m[kind] += cost;
    m.minutes += minutes;
    byDay.set(date, (byDay.get(date) ?? 0) + cost);
    const w = bump(byWf, j.wf, () => ({ runs: new Set(), minutes: 0, cost: 0 }));
    w.runs.add(j.run_id);
    w.minutes += minutes;
    w.cost += cost;
  }

  const days = [...byDay.entries()].sort();
  if (days.length === 0) {
    console.log("対象期間に課金対象のジョブがありません。");
    return;
  }
  const out = [];
  out.push(`# GitHub Actions 定価換算（${days[0][0]} 〜 ${days.at(-1)[0]}、JST）`);
  out.push("");
  out.push(`合計 ${usd(total.cost)}（課金分数 ${total.minutes.toLocaleString()} 分）`);
  out.push("");
  out.push("| OS | ジョブ数 | 分 | 金額 |", "|---|---|---|---|");
  for (const [k, v] of [...byOs].sort((a, b) => b[1].cost - a[1].cost)) {
    out.push(`| ${k} | ${v.jobs} | ${v.minutes} | ${usd(v.cost)} |`);
  }
  out.push("", "## 月ごと", "");
  out.push("| 月 | 合計 | Linux | Windows | macOS | 分 |", "|---|---|---|---|---|---|");
  for (const [k, v] of [...byMonth].sort()) {
    out.push(
      `| ${k} | ${usd(v.linux + v.windows + v.macos)} | ${v.linux.toFixed(2)} | ${v.windows.toFixed(2)} | ${v.macos.toFixed(2)} | ${v.minutes} |`,
    );
  }
  out.push("", "## ワークフローごと", "");
  out.push("| ワークフロー | 実行数 | 分 | 金額 | 1回あたり |", "|---|---|---|---|---|");
  for (const [k, v] of [...byWf].sort((a, b) => b[1].cost - a[1].cost)) {
    out.push(
      `| ${k} | ${v.runs.size} | ${v.minutes} | ${usd(v.cost)} | $${(v.cost / v.runs.size).toFixed(3)} |`,
    );
  }
  const sorted = days.map(([, c]) => c).sort((a, b) => a - b);
  const last30From = day(addDays(new Date(), -30));
  const last30 = days.filter(([d]) => d >= last30From).reduce((s, [, c]) => s + c, 0);
  out.push("", "## 日ごと", "");
  out.push(`- 実行があった日: ${days.length} 日`);
  out.push(`- 中央値: ${usd(sorted[Math.floor(sorted.length / 2)])}/日`);
  out.push(`- 直近30日の合計: ${usd(last30)}`);
  out.push(
    `- 高かった日: ${[...days]
      .sort((a, b) => b[1] - a[1])
      .slice(0, 5)
      .map(([d, c]) => `${d} ${usd(c)}`)
      .join("、")}`,
  );
  if (unknownLabels.size > 0) {
    out.push(
      "",
      `注意: 標準ランナー以外のラベルを OS の標準単価で換算しています: ${[...unknownLabels].join(" / ")}`,
    );
  }
  console.log(out.join("\n"));

  if (dailyCsv) {
    fs.writeFileSync(
      dailyCsv,
      "date_jst,usd\n" + days.map(([d, c]) => `${d},${c.toFixed(3)}`).join("\n") + "\n",
    );
    console.error(`日別 CSV: ${path.resolve(dailyCsv)}`);
  }
}

const { stdout } = await run("gh", ["repo", "view", "--json", "nameWithOwner,createdAt"]);
const { nameWithOwner: repo, createdAt } = JSON.parse(stdout);
const cacheDir =
  process.env.GHA_COST_CACHE ??
  path.join(os.homedir(), ".cache", "sozoro", "gha-cost", repo.replace("/", "__"));
fs.mkdirSync(cacheDir, { recursive: true });
const runsFile = path.join(cacheDir, "runs.jsonl");
const jobsFile = path.join(cacheDir, "jobs.jsonl");

if (!flag("--no-sync")) await sync(repo, createdAt, runsFile, jobsFile);
report(readJsonl(jobsFile), option("--since"), option("--daily-csv"));
