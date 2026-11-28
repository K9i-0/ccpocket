"use strict";

const english = Object.fromEntries(
  [...document.querySelectorAll("[data-i18n]")].map((el) => [
    el.dataset.i18n,
    el.textContent,
  ]),
);
Object.assign(english, {
  metaTitle: "CC Pocket for Mac — Download & Setup",
  metaDescription:
    "Download CC Pocket for macOS (Apple Silicon). Launch the built-in Bridge Server and connect your phone in minutes—no terminal commands required.",
  copyBrew: "Copy Homebrew command",
  copyCli: "Copy Bridge CLI command",
  copied: "Copied to clipboard",
  copyFailed: "Select and copy the command above.",
});

const translations = {
  en: english,
  ja: {
    metaTitle: "CC Pocket for Mac — ダウンロード & セットアップ",
    metaDescription:
      "CC Pocket macOS版（Apple Silicon対応）をダウンロード。内蔵Bridge Serverを起動して、スマホからQRスキャンするだけですぐ使えます。",
    skip: "本文へ移動",
    navAllPlatforms: "すべてのプラットフォーム",
    eyebrow: "CC POCKET FOR MAC",
    hero1: "Macの準備を、",
    hero2: "2分で完了。",
    heroLead:
      "署名・公証済みのMacアプリを入れるだけで、内蔵のBridge Serverを起動してスマホと接続できます。ターミナル操作は不要です。",
    downloadCta: "macOS版をダウンロード",
    appleSiliconBadge: "Apple Silicon · macOS 13以上",
    trustNote: "署名・公証済み .dmg · 無料・オープンソース（MIT）",
    brewLabel: "Homebrew でインストールする場合",
    stepsTitle: "スマホとつなぐ3ステップ",
    prereq:
      "MacにNode.js 22.19以上と、Codex・Claude・Antigravity（agy）のいずれかが必要です。",
    step1Title: "DMGを開く",
    step1Desc:
      "ダウンロードした .dmg を開き、CC Pocket を「アプリケーション」フォルダへドラッグして起動します。",
    step2Title: "Bridgeを起動",
    step2Desc:
      "アプリ内で「Bridgeを起動」をクリック。内蔵Bridge Serverが立ち上がり、ペアリング用QRコードが表示されます。",
    step3Title: "スマホでQRをスキャン",
    step3Desc:
      "iPhone・AndroidのCC PocketでQRコードを読み取ります。ユニバーサルクリップボードでリンクをコピーして接続もできます。",
    altTitle: "Intel Mac・CLIのみで使う場合",
    altDesc:
      "MacアプリはApple Silicon（macOS 13以上）専用です。Intel Mac（最終対応アプリ: v1.179.0）やターミナルのみで動かす場合は、Node.jsでBridge CLIを実行してください。",
    allReleases: "すべてのmacOSリリースを見る",
    fullOverview: "すべてのプラットフォームを見る",
    footerNote:
      "個人開発のオープンソースツールです。OpenAI・Anthropic・Googleの公式アプリではありません。",
    privacyLink: "プライバシーポリシー ↗",
    copyBrew: "Homebrewコマンドをコピー",
    copyCli: "Bridge CLIコマンドをコピー",
    copied: "クリップボードにコピーしました",
    copyFailed: "上のコマンドを選択してコピーしてください。",
  },
  zh: {
    metaTitle: "CC Pocket for Mac — 下载与安装",
    metaDescription:
      "下载 CC Pocket macOS 版（Apple Silicon）。启动内置 Bridge Server 并用手机扫码连接，无需终端命令。",
    skip: "跳转到正文",
    navAllPlatforms: "全部平台",
    eyebrow: "CC POCKET FOR MAC",
    hero1: "2 分钟完成",
    hero2: "Mac 配置。",
    heroLead:
      "安装已签名公证的 Mac 应用即可运行内置 Bridge Server 并连接手机，无需输入终端命令。",
    downloadCta: "下载 macOS 版",
    appleSiliconBadge: "Apple Silicon · macOS 13+",
    trustNote: "已签名并公证 .dmg · 免费开源（MIT）",
    brewLabel: "或通过 Homebrew 安装",
    stepsTitle: "三步连接手机",
    prereq:
      "Mac 需安装 Node.js 22.19+，以及 Codex、Claude 或 Antigravity（agy）。",
    step1Title: "打开 DMG",
    step1Desc: "打开下载的 .dmg 文件，将 CC Pocket 拖入「应用程序」文件夹并启动。",
    step2Title: "启动 Bridge",
    step2Desc:
      "在应用内点击启动 Bridge。内置 Bridge Server 会自动启动并显示配对二维码。",
    step3Title: "手机扫码连接",
    step3Desc:
      "打开 iPhone 或 Android 上的 CC Pocket 扫描二维码，或通过通用剪贴板复制链接直接连接。",
    altTitle: "使用 Intel Mac 或仅用 CLI？",
    altDesc:
      "Mac 应用仅支持 Apple Silicon（macOS 13+）。Intel Mac（最后一个支持的应用版本为 v1.179.0）或纯命令行环境可直接运行 Bridge CLI：",
    allReleases: "查看全部 macOS 发布版本",
    fullOverview: "查看全部平台",
    footerNote: "独立开源工具，与 OpenAI、Anthropic 或 Google 无官方关联。",
    privacyLink: "隐私政策 ↗",
    copyBrew: "复制 Homebrew 命令",
    copyCli: "复制 Bridge CLI 命令",
    copied: "已复制到剪贴板",
    copyFailed: "请选择并复制上方命令。",
  },
  ko: {
    metaTitle: "CC Pocket for Mac — 다운로드 및 설정",
    metaDescription:
      "CC Pocket macOS(Apple Silicon) 앱을 다운로드하세요. 내장 Bridge Server를 실행하고 휴대폰으로 QR 코드를 스캔하면 터미널 없이 바로 연결됩니다.",
    skip: "본문으로 이동",
    navAllPlatforms: "모든 플랫폼",
    eyebrow: "CC POCKET FOR MAC",
    hero1: "Mac 설정을",
    hero2: "2분 만에.",
    heroLead:
      "서명·공증된 Mac 앱만 설치하면 내장 Bridge Server를 실행하고 휴대폰과 바로 연결할 수 있습니다. 터미널 명령어가 필요 없습니다.",
    downloadCta: "macOS용 다운로드",
    appleSiliconBadge: "Apple Silicon · macOS 13+",
    trustNote: "서명·공증된 .dmg · 무료 오픈 소스(MIT)",
    brewLabel: "Homebrew로 설치하기",
    stepsTitle: "휴대폰과 연결하는 3단계",
    prereq:
      "Mac에 Node.js 22.19 이상과 Codex, Claude 또는 Antigravity(agy)가 필요합니다.",
    step1Title: "DMG 열기",
    step1Desc:
      "다운로드한 .dmg 파일을 열고 CC Pocket을 응용 프로그램 폴더로 끌어다 놓은 뒤 실행하세요.",
    step2Title: "Bridge 시작",
    step2Desc:
      "앱 안에서 Bridge 시작을 클릭하세요. 내장 Bridge Server가 실행되며 페어링 QR 코드가 표시됩니다.",
    step3Title: "QR 코드 스캔",
    step3Desc:
      "iPhone이나 Android에서 CC Pocket을 열어 QR 코드를 스캔하거나 공통 클립보드로 연결 링크를 복사해 바로 연결하세요.",
    altTitle: "Intel Mac 또는 CLI만 사용하시나요?",
    altDesc:
      "Mac 앱은 Apple Silicon(macOS 13+) 전용입니다. Intel Mac(마지막 지원 앱 버전: v1.179.0)이나 터미널 환경에서는 Node.js로 Bridge CLI를 실행하세요.",
    allReleases: "모든 macOS 릴리스 보기",
    fullOverview: "모든 플랫폼 보기",
    footerNote:
      "독립 오픈 소스 도구입니다. OpenAI, Anthropic 또는 Google의 공식 앱이 아닙니다.",
    privacyLink: "개인정보 처리방침 ↗",
    copyBrew: "Homebrew 명령어 복사",
    copyCli: "Bridge CLI 명령어 복사",
    copied: "클립보드에 복사되었습니다",
    copyFailed: "위 명령어를 선택하여 복사하세요.",
  },
};

const languageSelect = document.getElementById("lang-selector");
let language = "en";
const copyTimers = new Map();

function renderLanguage(requested) {
  language = Object.hasOwn(translations, requested) ? requested : "en";
  const t = translations[language];
  document.documentElement.lang = language === "zh" ? "zh-CN" : language;
  document.title = t.metaTitle;
  for (const name of ["description", "og:description", "twitter:description"]) {
    const meta = document.querySelector(
      `meta[${name.startsWith("og:") ? "property" : "name"}="${name}"]`,
    );
    if (meta) meta.content = t.metaDescription;
  }
  for (const name of ["og:title", "twitter:title"]) {
    const meta = document.querySelector(
      `meta[${name.startsWith("og:") ? "property" : "name"}="${name}"]`,
    );
    if (meta) meta.content = t.metaTitle;
  }
  document.querySelectorAll("[data-i18n]").forEach((el) => {
    el.textContent = t[el.dataset.i18n] ?? english[el.dataset.i18n];
  });
  document.querySelectorAll("[data-i18n-label]").forEach((el) => {
    el.setAttribute(
      "aria-label",
      t[el.dataset.i18nLabel] ?? english[el.dataset.i18nLabel],
    );
  });
  languageSelect.value = language;
  document.querySelectorAll(".copy-status").forEach((el) => {
    el.textContent = "";
  });
  try {
    localStorage.setItem("ccpocket_lang", language);
  } catch {
    /* Storage is optional. */
  }
}

let savedLanguage;
try {
  savedLanguage = localStorage.getItem("ccpocket_lang");
} catch {
  /* Private/restricted browsing. */
}
const queryLanguage = new URLSearchParams(location.search).get("lang");
const browserLanguage = navigator.language.toLowerCase().split("-")[0];
renderLanguage(queryLanguage || savedLanguage || browserLanguage);

languageSelect.addEventListener("change", () => {
  renderLanguage(languageSelect.value);
  const url = new URL(location.href);
  url.searchParams.set("lang", language);
  history.replaceState(null, "", url);
});

document.querySelectorAll("[data-copy-target]").forEach((button) => {
  button.addEventListener("click", async () => {
    const code = document.getElementById(button.dataset.copyTarget);
    const status = document.getElementById(button.dataset.copyStatus);
    if (!code || !status) return;
    clearTimeout(copyTimers.get(status));
    try {
      await navigator.clipboard.writeText(code.textContent);
      status.textContent = translations[language].copied;
      copyTimers.set(
        status,
        setTimeout(() => {
          status.textContent = "";
        }, 2500),
      );
    } catch {
      const selection = window.getSelection();
      const range = document.createRange();
      range.selectNodeContents(code);
      selection.removeAllRanges();
      selection.addRange(range);
      status.textContent = translations[language].copyFailed;
    }
  });
});
