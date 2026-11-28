import test from 'node:test';
import assert from 'node:assert/strict';
import dispatchSite from './dispatch-site.cjs';

function fixture(conclusion = 'success', discover = true) {
  let time = 0;
  let input;
  const calls = [];
  const run = {
    id: 77,
    status: 'in_progress',
    html_url: 'https://example.test/site-run',
  };
  return {
    calls,
    options: {
      context: { repo: { owner: 'owner', repo: 'repo' }, runId: 456 },
      core: { info() {} },
      sleep: async (ms) => {
        time += ms;
      },
      now: () => time,
      timeoutMs: 35_000,
      github: {
        rest: {
          actions: {
            createWorkflowDispatch: async (args) => {
              input = args.inputs;
              calls.push(args);
            },
            listWorkflowRuns: async () => ({
              data: {
                workflow_runs: discover
                  ? [
                      {
                        ...run,
                        id: 999,
                        display_title: 'Site Deploy unrelated',
                        status: 'completed',
                        conclusion: 'success',
                      },
                      { ...run, display_title: `Site Deploy ${input.request_id}` },
                    ]
                  : [],
              },
            }),
            getWorkflowRun: async (args) => {
              calls.push(args);
              return { data: { ...run, status: 'completed', conclusion } };
            },
          },
        },
      },
    },
  };
}

test('dispatches site-deploy.yml on main and waits for exact correlation', async () => {
  const { options, calls } = fixture();
  await dispatchSite(options);
  assert.equal(calls[0].ref, 'main');
  assert.equal(calls[0].workflow_id, 'site-deploy.yml');
  assert.match(calls[0].inputs.request_id, /^456-/);
  assert.equal(calls[1].run_id, 77);
});

for (const result of ['failure', 'cancelled', 'skipped']) {
  test(`propagates site deployment ${result}`, async () => {
    const { options } = fixture(result);
    await assert.rejects(dispatchSite(options), new RegExp(result));
  });
}

test('fails if dispatched site deployment never appears', async () => {
  const { options } = fixture('success', false);
  await assert.rejects(dispatchSite(options), /timed out/);
});
