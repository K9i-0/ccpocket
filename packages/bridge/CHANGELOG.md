# Changelog

All notable changes to `sozoro-bridge` (formerly `@ccpocket/bridge`) will be documented in this file.

## [1.130.0] - 2026-12-05

### Changed

- Claude: a session the user has not named is shown under the title Claude Code gives it. The title appears a few seconds after the first prompt, in the session list and on the running session, for every Claude session. A name the user gives still wins, and clearing it goes back to Claude's title.
- Claude: the Bridge no longer runs `claude -p` after the first turn to generate a session name. `autoRename` in `start` is accepted and ignored for Claude sessions. Codex auto rename is unchanged.

## [1.129.0] - 2026-12-04

### Added

- Session messaging: `read_session` lets an agent read the latest messages of another session in the project without sending it anything or starting a turn there.
- Session messaging: `reply_later` lets the session that received a message postpone its reply. Nothing goes back when its turn ends, and its next `send_message` to the sender is delivered as the reply. `list_sessions` shows a postponed reply on both sides.

### Changed

- Session messaging: a notice (`expect_reply: false`) sent to a session that is working now joins its running turn instead of waiting for the turn to end. Messages that expect a reply are still delivered between turns. Steered notices count towards the limit of turns other sessions may start, are not steered while the session waits for its user, and are not steered past earlier messages of the same sender.
- Session messaging: the session tools grew from two to four. Codex threads created before this release keep the two tools they were created with.

### Fixed

- Codex: input steered into a turn while a tool call was running appeared twice after the history was reloaded.
- Session messaging: no message is delivered to a Claude session while a steered input is still about to start its next turn, so a reply is not taken from the wrong turn.

## [1.128.0] - 2026-12-04

### Added

- Commit history: `git_log` returns the commits reachable from HEAD page by page, and `git_commit_diff` returns one commit's diff against its first parent.
- In-app editor: `read_file_for_edit` returns the whole text of a file and `write_file` saves it. A save goes through only while the file still has the bytes the editor loaded, so a change made by an agent in the meantime is reported as a conflict instead of being overwritten. Files are UTF-8 text up to 1 MB; saving keeps the file's permissions and writes through symlinks.
- Project files can be edited only inside a project this Bridge knows (workspaces, project history, running sessions), never the home directory as a whole, `.git`, read-only files or hard-linked files.
- Global AI settings: `list_ai_settings` lists the hand-written settings under `~/.claude`, `~/.codex` and `~/.agents` (`CLAUDE.md`, `settings.json`, `config.toml`, `AGENTS.md`, skills, agents, commands, hooks, rules, prompts), honoring `CLAUDE_CONFIG_DIR` and `CODEX_HOME`. These files can be edited regardless of `BRIDGE_ALLOWED_DIRS`. Credentials, history, session records and files named like tokens, secrets or keys are never listed or editable.

## [1.127.0] - 2026-12-03

### Added

- Antigravity recent sessions now extract `firstPrompt`, `lastPrompt`, `summary` (last assistant response when unrenamed), and `created` from local transcript logs (`transcript.jsonl` / `transcript_full.jsonl`) with head/tail chunk reads and an `mtimeMs`+`size` cache, matching Claude and Codex recent session previews and metadata search.

## [1.126.1] - 2026-12-03

### Fixed

- File downloads now allow files in any directory listed in `BRIDGE_ALLOWED_DIRS` (as well as read-only allowed directories), matching file previews, instead of restricting downloads to the current project directory.

## [1.126.0] - 2026-12-02

### Changed

- CC Pocket is now Sozoro. The Bridge is published as `sozoro-bridge` and the CLI command is `sozoro-bridge`. Every release is still published as `@ccpocket/bridge` too, and the `ccpocket-bridge` command keeps working, so existing setups need no change. `setup` now writes `npx --yes sozoro-bridge@1`.
- Help, the startup banner, `doctor` and error messages say Sozoro.

### Added

- Environment variables can use the `SOZORO_` prefix (for example `SOZORO_ANTIGRAVITY_API_KEY`). The `CCPOCKET_` names keep working.

## [1.125.0] - 2026-12-01

### Added

- Local Bridge management: saving configuration through `/admin/config` now applies settings live to the running Bridge when they are not tied to the listening socket, authentication, or the shared Codex app-server. `restartRequired` covers only settings that still need a restart, and each setting reports `live`.

### Fixed

- Push notifications: permission and goal notifications now include `providerSessionId` (matching completion notifications) so clients can resolve and resume the session even after the session ends or the Bridge restarts, and session link resolutions are logged with their outcome.

## [1.124.0] - 2026-12-01

### Added

- Experimental: session messaging. With `BRIDGE_SESSION_MESSAGING=1` (or `"sessionMessaging": true` in `bridge-config.json`), the agents of sessions running in the same project can message each other. Each session gets two tools, `list_sessions` and `send_message`. A message starts a turn in the other session when it is free, and that turn's final text comes back to the sender as the reply. Works across Claude, Codex and Antigravity. Off by default, because one session can then start a turn in another without the user.
  - Codex sessions can send only if they were created with the feature on (Codex fixes its tools when a thread is created); every session can receive.
  - Limits: one unanswered message per pair of sessions, at most 8 turns started by other sessions until the user writes in that session, and 20 waiting messages per session.
  - `session_list` reports the messages waiting for each session (`sessionInbox`), and clients can drop them with `discard_session_messages`.
  - `BRIDGE_SESSION_MESSAGING_EXCLUDE_ANTIGRAVITY=1` keeps Antigravity sessions from getting the tools.
  - Bridges with the feature on announce `session_messaging_v1`.
- Antigravity: the five-hour and weekly plan quota is back in `usage_result`, read with `agy -p /usage --output-format json`. Antigravity's terms and FAQ changed on 2026-12-01 to permit running the unmodified CLI in headless mode from another harness. Bridges that read it announce `antigravity_usage_v1`.

### Changed

- Codex: a dynamic tool call (`item/tool/call`) is now always answered. A thread keeps its dynamic tools after a resume, so a call that nobody answered would have stalled the turn.

## [1.123.2] - 2026-12-01

### Changed

- Updated dependencies: `@anthropic-ai/claude-agent-sdk` 0.3.332 (parity with Claude Code v2.1.332), `undici` 8.14.0, and `ws` 8.23.1.

## [1.123.1] - 2026-11-28

### Fixed

- Antigravity: an image generation is now marked as finished when its subagent reports back. Previously it was closed only when the agent named the image in its reply, so an agent that read the report and carried on left every image generation listed as running for the rest of the turn.

## [1.123.0] - 2026-11-27

### Added

- `/version` reports `managedBy`: `desktop-app` when the CC Pocket desktop app's launcher started the Bridge, otherwise `other`. Clients use it to explain how that Bridge is updated (restart it from the desktop app) instead of offering the SSH update, which only drives the `setup` service.

## [1.122.1] - 2026-11-27

### Fixed

- Antigravity: removed background `agy -p /usage` plan quota fetching to stay strictly within `agy acp`, since invoking `agy -p` from third-party apps is not supported on consumer plans. Existing `get_usage` requests with `refreshAntigravity` remain accepted and ignored for backwards compatibility.

## [1.122.0] - 2026-11-25

### Added

- Per-category delivery filtering (`performance_mode_v2`): `client_capabilities` now accepts `performanceFilter` and `sessionPerformanceFilters` to independently toggle tasks/TODO checklists (`TodoWrite`/`update_steps`, `UpdatePlan`, `TaskCreate`/`TaskUpdate`), thinking blocks and `thinking_delta` streams, subagent calls/summaries and Swarm conversation, code edit diffs, other tool calls, and non-essential tool outputs/screenshots. Legacy `performanceMode` clients remain fully compatible.

## [1.121.0] - 2026-11-24

### Added

- Antigravity sessions: the step checklist (`update_steps`, agy 1.5.16) is sent as a todo list, with skipped and failed steps marked.
- Antigravity sessions: the plan the Orchestrator hands to its executor (`exit_plan_mode`) is sent as a plan card.
- Antigravity sessions: timers and background commands are listed as background work while their turn stays open (agy 1.5.15 and later), and the text written before and after the wait are separate messages.
- Antigravity swarms: an approval that agy forwards to the coordinator's session (agy 1.5.16) names the worker and is kept when the coordinator's turn ends.

### Changed

- Antigravity sessions: a command agy marks as a daemon (a dev server) no longer holds the completion notification back, and stays in the background list when a later turn is cancelled.

### Fixed

- Antigravity sessions: an image generation card stayed on "generating" with agy 1.5.15 and later, because the turn now stays open until the image is done.
- Antigravity sessions: the history of a session that is not loaded showed the user's prompt with agy's wrapper tags and tools without their input; tools now have the same names and inputs as in a live session.

## [1.120.1] - 2026-11-24

### Changed

- Updated `@anthropic-ai/claude-agent-sdk` to 0.3.330, plus `socks`, `undici` and the test tooling.

### Fixed

- Claude sessions: a status update from Claude no longer takes a session out of "waiting for approval" while a request is still pending.
- Claude sessions: an approval request that Claude withdraws, an interrupt, and a stream that ends by itself now settle the pending requests, so the status moves on and clients are told the request is resolved.
- Claude sessions: input sent to a session whose query has ended after an error is rejected (`input_rejected`) instead of being acknowledged and never delivered.

## [1.120.0] - 2026-11-23

### Added

- Config file: settings can be saved in `~/.ccpocket/bridge-config.json` (`BRIDGE_CONFIG_FILE` overrides the path). The precedence is CLI flag > environment variable > config file > default, so existing environment-based setups are unchanged.
- Local management API (`/admin/*`) for the CC Pocket desktop app on the same machine: status, settings, restart, API key replacement and recent logs. It requires a loopback connection and the per-start pairing secret, and does not accept the API key, so a paired phone cannot change what the Bridge may access.
- `GET /tools` (API key required): Node.js, Git, Claude Code, Codex, Antigravity, GitHub CLI and Tailscale with their install state and install commands. The report is cached for 30 seconds; `?refresh=1` runs the checks again.
- Safe mode: with `CCPOCKET_BRIDGE_SAFE_MODE=1` (set by the macOS app's launcher after repeated failed starts) the saved settings are ignored so they can be fixed through the management API.

## [1.119.0] - 2026-11-22

### Added

- Session handoff: `handoff_session` takes `start`, the start options the app remembers for the target agent. The target follows the source's permission mode where it has a counterpart (Claude auto, Codex auto review and Antigravity auto; default; full access; accept edits between Claude and Antigravity). Without a counterpart (plan mode, custom Codex permissions, accept edits to Codex, auto review switched off, an Antigravity mode the account does not offer) it starts in the remembered mode. Model, effort and the other options also come from `start`.
- Antigravity swarms: workers are numbered in the order they joined, read from the briefs on the board, and the number is sent on board posts (`agentIndex`, `targetIndex`) and background tasks (`swarmIndex`) so clients can give each worker its own colour.

### Fixed

- Session handoff: an auto-mode session handed over to another agent started in default mode.
- Performance mode: an Antigravity swarm's board posts and the brief a worker is given were removed from the chat. They are kept now; other swarm tool calls are still removed.

## [1.118.0] - 2026-11-22

### Added

- Session handoff: `handoff_session` stops a session and continues its task in a new session of another agent (Claude Code, Codex and Antigravity, in every direction), announced as `session_handoff_v1`. The source agent writes a handoff note in one last turn; the Bridge adds the recent conversation and the path of a transcript saved under `~/.ccpocket/handoffs/`, starts the target in the same directory, worktree and workspace with that as its first prompt, and stops the source. A running turn is interrupted first. When the source cannot write the note (usage limit, error, three-minute timeout) the target starts from the Bridge-built context alone. The session name is carried over. `session_created` for the new session carries `handoff` and `sourceSessionId`. See `docs/session-handoff.md`.

## [1.117.0] - 2026-11-22

### Added

- Pinned sessions and pinned projects are now kept on the Bridge (`~/.ccpocket/pins.json`) and shared by every app connected to it. A change on one device reaches the others at once. The first app that connects with pins of its own defines the Bridge's pins. New messages: `get_pins`, `set_session_pin`, `set_project_pin` and the opt-in `pins`.
- Shared state: a store on the Bridge (`~/.ccpocket/shared-state.json`) for settings and data that belong to the Bridge's machine rather than to a device, announced as `shared_state_v1`. The app uses it for per-session Claude settings, read marks, the Codex profile per project, recently used additional writable directories, the parent directory for new projects, new-session defaults and the auto-rename switches. New messages: `get_shared_state`, `set_shared_state`, `seed_shared_state` and the opt-in `shared_state`, `shared_state_changed`, `shared_state_seeded`.
- `CCPOCKET_PINS_FILE` and `CCPOCKET_SHARED_STATE_FILE` override where the two files are stored.

## [1.116.0] - 2026-11-22

### Added

- Antigravity swarms: while a swarm is active (the coordinator is in a turn or at least one worker is busy), workers that are alive but waiting are also reported as background tasks, with `Waiting` as their summary and busy workers listed first. The agent count no longer drops to 0 between turns. Once the coordinator and all workers are idle the list is empty again, so the completion push is not held back.
- The session list is re-sent when a session's background task or agent count changes, so session cards follow the count without waiting for another update.

### Fixed

- Antigravity swarms: a worker that sends live updates (thinking, text, tool calls, approval requests) is marked busy right away and stays busy for 10 seconds after its last update, instead of waiting for the swarm roster file to catch up.

## [1.115.1] - 2026-11-22

### Changed

- Internal restructuring with no intended change in behaviour: `websocket.ts` (12,700 lines) is split into one handler per client message under `src/websocket/handlers/` and helper modules under `src/websocket/`.
- Ten server messages that were sent as untyped records (`session_list`, `recent_sessions`, `input_ack` and others) are now declared in the protocol types, and a type-level check fails the build when the app and the Bridge disagree about message types or keys. Nothing on the wire changes.

## [1.115.0] - 2026-11-21

### Added

- Antigravity swarms (`/swarm`) now run to the end. A swarm worker is a conversation of its own whose approval requests never reached the Bridge, so it timed out after 60 seconds and the swarm stalled. The Bridge now opens each worker's conversation, relays its approval requests (the tool input carries `swarmWorker`), keeps workers in the coordinator's permission mode, and applies bypass and session grants to them.
- Antigravity swarms: board posts are sent as `SwarmPost` tool calls, and busy workers are reported as background tasks (`Swarm: <name>`), which also holds the completion push while they work.

### Fixed

- Slash command and skill completion no longer goes missing in a chat reopened after a long conversation: the command list is now re-sent with `get_history_delta` and Codex history snapshots, as it already was with `get_history`.
- Antigravity: updates from a swarm worker's conversation no longer change the coordinator's mode, commands or title, and the terminal-only `Run /swarm board` hint is removed from replies.

## [1.114.1] - 2026-11-21

### Fixed

- Assistant markdown images: an inline code span between an image's alt text and its destination (``![a]`code`(x.png)``) is no longer read as an image. Code is now replaced by whitespace instead of being removed, so the text on both sides is not joined.
- Antigravity: Recent Sessions now report the worktree branch of a worktree session even when `agy` recorded the main checkout as the session directory.

## [1.114.0] - 2026-11-21

### Changed

- Performance mode now keeps thinking for clients that enable it: `thinking` blocks stay in assistant messages and history, and `thinking_delta` streams are delivered through the normal batched delta queue instead of being dropped.
- Performance mode now keeps assistant images: `ImageGeneration` tool calls are preserved alongside their results, and assistant messages that carry only markdown-embedded `images` are delivered with empty content instead of being removed. Other tool inputs, tool output bodies, incidental tool images and tool summaries are still stripped.

## [1.113.2] - 2026-11-21

### Fixed

- Antigravity: normalize Windows file-URI pathname `cwd` values (e.g. `/D:/%E9%A1%B9%E7%9B%AE/demo` and `file://` URIs) returned by `agy acp` `session/list` into native Windows paths so Recent Sessions display, project-scoped filtering, and `resume_session` work properly on Windows (#358).

## [1.113.1] - 2026-11-20

### Fixed

- Antigravity (preview): "Allow for session" now generalizes safe single shell commands by binary and subcommand prefix (matching `agy` CLI behavior while keeping compound shell syntax, wrappers, and destructive commands exact-match) and persists session grants across `session/load` resumes.
- Antigravity (preview): flush buffered assistant thinking/text and wait for replay/async message drains before recording a new `user_input`, preventing prior agent output from appearing below newly sent messages.

## [1.113.0] - 2026-11-20

### Added

- Opt-in `agent_activity` server message (and snapshot delivery on open/resync) carrying ephemeral mid-turn progress across Claude and Codex sessions: streaming tool JSON preparation hints (`content_block_start` / `input_json_delta`), tool execution elapsed seconds (`tool_progress`), classifier `task_summary` phrases, foreground/background subagent progress summaries (`agentProgressSummaries: true` / `system/task_progress`), redacted thinking token estimates (`system/thinking_tokens`), and Codex `item/mcpToolCall/progress` updates.
- Opt-in `session_recap` server message and `past_history` `recap` entries surfacing Claude Code's Session Recap (`away_summary` in `.jsonl` transcripts and live frames, plus `/recap` command output).

### Changed

- Claude sessions request summarized thinking display (`--thinking-display=summarized`, and `{ type: "adaptive", display: "summarized" }` on Opus 4.7+) so adaptive thinking streams live `thinking_delta` progress instead of silent omitted blocks.
- Codex sessions emit `assistant(tool_use)` immediately on `item/started` for `mcpToolCall` and `webSearch` items instead of waiting until `item/completed`.

### Fixed

- Claude parallel tool calls now emit all `tool_result` blocks from a multi-result `user` message instead of dropping results after the first.
- Codex reasoning items no longer duplicate already-streamed `thinking_delta` text on `item/completed`, properly separate multi-part summaries (`summaryPartAdded`), and support string arrays in `item.summary`.

## [1.112.0] - 2026-11-20

### Added

- Antigravity (preview): image generation through the `image-generator` subagent (Nano Banana) is surfaced as an `ImageGeneration` tool call, tracked as a background agent while running, and linked to the generated image card and gallery once the file is written.
- Antigravity (preview): context compaction (`/compact` and automatic compaction detected from context usage drops) emits `context_compaction` boundaries and replays them when a conversation is resumed.
- Antigravity (preview): full conversation transcripts (`get_session_transcript` / "View earlier messages") from the untrimmed session transcript or the stored Antigravity brain log on disk.
- Antigravity (preview): recent session pinning, session link resolution (`resolve_session_link`), project/filter matching, and base64 image blocks in tool results.

### Changed

- Antigravity (preview): conversations remember their approval mode (including Bypass and the mode before Plan) across restarts, report context usage as soon as an idle session loads, and group worktree conversations under their main repository (falling back to the main repository path if the worktree was deleted).

### Fixed

- Antigravity (preview): large file edits compute minimal unified diffs in linear time instead of replacing the whole file past 2,000 lines, and plan reviews include the `ExitPlanMode` tool block so the plan card renders even without assistant prose.
- Antigravity (preview): `session/load` populates history quietly before `session_created` instead of broadcasting every replayed message live, and trailing notifications before the first prompt no longer put a resumed session into a stuck running state.

## [1.111.0] - 2026-11-20

### Added

- Antigravity (preview): timers and commands a turn leaves running are reported as background tasks, like those of Claude and Codex sessions.
- Antigravity (preview): MCP tools are shown under their server and tool name instead of as a shell command, and "Always allow" covers the tool for the session whatever its arguments.

### Changed

- Antigravity (preview): the completion notification waits while the agent is expected to carry on by itself, and is sent once for the work instead of once per pause. That is while a timer is set, or for five minutes after a turn that left a command running.

### Fixed

- Antigravity (preview): a session no longer looks finished while the agent works. When a timer or a finished background command wakes the agent after its turn ended, the session runs again, returns to running after an approval, and reports the end of that turn.
- Antigravity (preview): a timer that fires after its turn ended is no longer shown as a second tool call.

## [1.110.0] - 2026-11-19

### Added

- Antigravity (preview) sessions now cover most of what Claude and Codex sessions do:
  - Question forms: `ask_question` reaches the app as a form to answer.
  - Plan review: a plan written in plan mode is offered for approval; approving returns to the earlier mode and proceeds.
  - Model family and thinking level, chosen before the session starts or while it runs. The app can read the models, levels, modes and plan of the account without starting a conversation.
  - New sessions start in Auto where the account has it, as the `agy` CLI does.
  - "Always allow" for the same command or for file edits, kept by the Bridge for the session, and a Bypass mode in which the Bridge allows every request.
  - Messages sent during a turn can be queued until it ends, or steered into it.
  - Plan usage (5-hour and weekly) from `agy -p /usage`, read only when a client asks for usage and never with an API key.
  - Context window usage, thinking tokens, duration and tool counts per turn.
  - Extra directories, descriptions for slash commands, and familiar names for read, search and fetch tools.
  - Conversations can be renamed, and resume on the model they last used.

### Changed

- Antigravity conversations join searched and project-path listings of recent sessions.

### Fixed

- A missing project folder is reported as such instead of as a missing Antigravity CLI.
- The question notification no longer says "Claude" for other agents.

## [1.109.0] - 2026-11-19

### Added

- Preview: Google Antigravity sessions through the Antigravity CLI (`agy acp`). When `agy` is installed on the Bridge machine, the app offers an Antigravity tab: start and resume conversations, approve file edits and commands, switch model and mode, attach images, and find Antigravity conversations in the recent list. Sessions use the Google login stored by `agy`, or a Gemini API key when `CCPOCKET_ANTIGRAVITY_API_KEY` is set; the Bridge never sends prompts of its own to Antigravity. Rewind, fork, message editing and usage display are not available for these sessions yet. See "Preview: Antigravity" in the README for setup, authentication and limits.
- `doctor` lists the Antigravity CLI when it is installed.
- `setup` keeps `CCPOCKET_ANTIGRAVITY_API_KEY` in the launchd / systemd service when it is set.

## [1.108.1] - 2026-11-18

### Fixed

- Claude sessions now start with the Claude Code system prompt (the SDK's `claude_code` preset), so they follow the same instructions as the `claude` CLI. Until now they ran with an empty system prompt. Sessions use a few thousand more input tokens as a result, and a session started on an older Bridge may keep its previous prompt until it is compacted. ([#355](https://github.com/K9i-0/ccpocket/issues/355), reported by @hustneverland)

## [1.108.0] - 2026-11-17

### Removed

- mDNS advertisement (`_ccpocket._tcp`). The app no longer discovers Bridges over mDNS, and advertising was already off on macOS. Connect with the QR code, a saved machine, a manual URL, or Tailscale. `--no-mdns` is still accepted and ignored, so existing commands and service definitions keep working; `BRIDGE_DISABLE_MDNS` no longer has any effect. The `bonjour-service` dependency is gone.

### Changed

- Updated `@anthropic-ai/claude-agent-sdk` to 0.3.325.
- Updated `ws` to 8.23.0, which fixes a memory exhaustion issue where a peer flooding Ping frames could make the Bridge run out of memory.

## [1.107.5] - 2026-11-17

### Fixed

- Session history is no longer empty when `sessions-index.json` still points at a transcript path that no longer exists (for example after the project moved). The Bridge now falls back to finding the transcript where it lives now. ([#345](https://github.com/K9i-0/ccpocket/pull/345) by @KuljeetSinghXDA)
- Image paths in tool output are extracted as printed: a relative path such as `src/assets/logo.png` is no longer turned into `/assets/logo.png`, a Windows drive prefix (`C:/...`) stays attached, and directory names with non-ASCII letters no longer split the path. ([#346](https://github.com/K9i-0/ccpocket/pull/346) by @KuljeetSinghXDA)
- Two quick project switches can no longer leave an older recent-projects list on disk; saves of `project-history.json` now run one at a time. ([#347](https://github.com/K9i-0/ccpocket/pull/347) by @KuljeetSinghXDA)

## [1.107.4] - 2026-11-17

### Fixed

- The worktree list no longer includes worktrees from a sibling directory that only shares the `<project>-worktrees` prefix (for example `<project>-worktrees-legacy/`). ([#342](https://github.com/K9i-0/ccpocket/pull/342) by @KuljeetSinghXDA)
- A 1.0 prompt history import that contains no usable prompt (an empty list or blank text only) now leaves the Bridge history and its revision unchanged instead of erasing it. ([#343](https://github.com/K9i-0/ccpocket/pull/343) by @KuljeetSinghXDA)
- A prompt that was deleted and then restored or used again on another device is no longer kept deleted when that device's newer copy is merged through `sync_prompt_history`. Older copies and copies without a timestamp still keep the delete. ([#344](https://github.com/K9i-0/ccpocket/pull/344) by @KuljeetSinghXDA)

## [1.107.3] - 2026-11-16

### Fixed

- Claude sessions now start on hosts that use Google Cloud Vertex AI (`CLAUDE_CODE_USE_VERTEX=1` in the environment or in the Claude Code user settings) without an Anthropic API key, the same way Amazon Bedrock hosts do. `ccpocket-bridge doctor` reports Vertex AI mode instead of checking the Anthropic login. ([#340](https://github.com/K9i-0/ccpocket/pull/340) by @KuljeetSinghXDA)
- Markdown images whose alt text contains brackets (`![a [b] c](...)`) or whose path contains balanced or escaped parentheses (`Screenshot(1).png`) are now attached instead of being dropped. Windows paths keep their backslashes. ([#339](https://github.com/K9i-0/ccpocket/pull/339) by @KuljeetSinghXDA)
- A Git remote that spells out the scheme's default port (for example `ssh://git@github.com:22/owner/repo.git`) now matches the same repository written without the port, so the session is attached to its project. Non-default ports still count as a different host. ([#341](https://github.com/K9i-0/ccpocket/pull/341) by @KuljeetSinghXDA)

## [1.107.2] - 2026-11-16

### Fixed

- Auto-rename now uses the session name when the model wraps its answer in a Markdown code fence on separate lines (` ``` `, ` ```text `, or `~~~`), instead of keeping the old title. A name wrapped in a one-line fence keeps its first word. ([#336](https://github.com/K9i-0/ccpocket/pull/336) by @KuljeetSinghXDA)
- On Windows, the allowed root directory itself is accepted when its letter casing differs from the configured path (for example `c:\users\...` vs `C:\Users\...`, or UNC share names). POSIX paths remain case-sensitive. ([#337](https://github.com/K9i-0/ccpocket/pull/337) by @KuljeetSinghXDA)
- The branch list no longer includes a `(HEAD detached at ...)` entry when HEAD is detached, so it can no longer be selected as a branch to check out. ([#338](https://github.com/K9i-0/ccpocket/pull/338) by @KuljeetSinghXDA)

## [1.107.1] - 2026-11-16

### Fixed

- Clearing a Claude session name no longer brings back an older name. A cleared title in the transcript is no longer replaced by an earlier title near the end of a large transcript or by a stale `sessions-index.json` name. ([#335](https://github.com/K9i-0/ccpocket/pull/335) by @KuljeetSinghXDA)
- Windows drive paths (`C:\...`) and UNC paths (`\\server\share\...`) are now kept in the project history instead of being silently dropped. Removing a worktree path also removes its parent project entry, matching how it was added. ([#333](https://github.com/K9i-0/ccpocket/pull/333) by @KuljeetSinghXDA)
- A value-taking CLI option followed directly by a known flag (for example `ccpocket-bridge --port --help`) no longer treats that flag as its value. Values that start with a hyphen, such as API keys, are still accepted. Text previews with a negative line limit now return empty content instead of the full text. ([#334](https://github.com/K9i-0/ccpocket/pull/334) by @KuljeetSinghXDA)

## [1.107.0] - 2026-11-16

### Added

- `github_list` and `github_item` requests list a project's open Issues and pull requests and fetch one item's body and latest comments, for the app's new Issues / PRs screen. The Bridge runs the GitHub CLI (`gh`) on its host, read-only, for the project's `github.com` `origin` remote. Errors are reported as `gh_missing`, `gh_unauthenticated`, `not_github`, or `failed`.
- `ccpocket-bridge doctor` checks whether the GitHub CLI is installed and signed in. This check is optional and only needed for the Issues / PRs screen.

## [1.106.4] - 2026-11-15

### Fixed

- On Windows, automatic session naming for Codex failed with `spawn codex ENOENT` when Codex was installed globally with npm (only the `codex.cmd` shim is on PATH), leaving sessions unnamed. Auto-rename now uses a native `codex.exe` found on PATH, or runs the npm package's `bin/codex.js` with the current Node runtime. Arguments are passed without a shell. ([#332](https://github.com/K9i-0/ccpocket/pull/332) by @hustneverland)

## [1.106.3] - 2026-11-15

### Changed

- Updated `undici` to 8.12.4, which fixes six security issues in its redirect, cache, and `fetch()` integrity handling (one rated high: CVE-2026-116592).
- Updated `@anthropic-ai/claude-agent-sdk` to 0.3.319 (parity with Claude Code v2.1.319).

## [1.106.2] - 2026-11-13

### Fixed

- On Windows, the project path of Claude sessions in `recent_sessions` kept its JSON escapes (`C:\\Users\\dev\\demo` instead of `C:\Users\dev\demo`). Resuming such a session left a "Restoring" card that never cleared and replayed the resume after every reconnect, creating duplicate sessions. The path is now decoded, which also makes `.claude\worktrees\<name>` sessions group under their repository on Windows. ([#326](https://github.com/K9i-0/ccpocket/issues/326), [#327](https://github.com/K9i-0/ccpocket/pull/327) by @hustneverland)

## [1.106.1] - 2026-11-12

### Fixed

- When `resume_session` is rejected because the project (or an extra directory) is outside `BRIDGE_ALLOWED_DIRS`, or because the same session is already being restored with different settings, the `error` message now carries `sessionId` and `requestId` like the other resume failures, so the app can show it for the tap that caused it. ([#324](https://github.com/K9i-0/ccpocket/issues/324))
- A `BRIDGE_ALLOWED_DIRS` or `BRIDGE_READONLY_DIRS` entry that contains `;` logs a warning at startup. Paths are separated by commas; a semicolon-separated list was silently treated as one path that matched nothing.

## [1.106.0] - 2026-11-11

### Added

- Local images that the assistant shows with Markdown image syntax (`![label](path)`) in its reply are attached to the `assistant` message as an optional `images` list, both live and when history is restored, for Claude and Codex. Only files inside `BRIDGE_ALLOWED_DIRS` or `BRIDGE_READONLY_DIRS` are attached (up to 12 per message). Older apps ignore the field.
- `BRIDGE_READONLY_DIRS`: a comma-separated list of extra directories whose files can be previewed, downloaded, and revealed in Finder from the app (for example `/tmp,/private/tmp` for agent screenshots). They cannot be used as projects, upload destinations, or Git targets. `setup` persists the setting.

## [1.105.0] - 2026-11-11

### Added

- `/usage` includes model-scoped weekly limits (for example Fable on Max plans) as an optional `modelWindows` list on the Claude entry. Labels come from the server, and the field is omitted when the account has no such limit, so older apps ignore it.

## [1.104.0] - 2026-11-09

### Changed

- **The Bridge now requires an API key by default.** If `BRIDGE_API_KEY` / `--api-key` is not set, the first start generates a key and stores it in `~/.ccpocket/bridge-api-key` (mode `0600`); later starts reuse it. Devices that connected without a key must pair again: scan the QR code shown when the Bridge starts in a terminal, or run `npx @ccpocket/bridge@1 qr` for a background service. CC Pocket 1.160.0 or later shows how to re-pair when the key is rejected. Pass `--insecure-no-auth` (or set `BRIDGE_INSECURE_NO_AUTH=1`) to keep running without authentication; `setup` persists it.
- `/usage`, `/doctor`, gallery upload and gallery delete require `Authorization: Bearer <key>`. `/health` and `/version` stay public.
- The connection block at startup and from `ccpocket-bridge qr` shows a QR code for each route (LAN, Tailscale, public URL) with a colored label and hint, side by side when the terminal is wide enough. Link-local `169.254.x.x` addresses are no longer listed.
- Background services no longer write the token-bearing QR code to their log; they print how to run `ccpocket-bridge qr` instead. `setup` prints the same hint.
- `ccpocket-bridge qr` also prints the API key, for the desktop apps that cannot scan QR codes.

## [1.103.0] - 2026-11-07

### Added

- `ccpocket-bridge qr [--port <port>]` prints the pairing QR code of the Bridge running on this machine, so devices can be re-paired with a background (launchd/systemd) service. It reads a new local-only `/pairing` endpoint that requires a per-start secret in `~/.ccpocket/pairing-secret-<port>` (mode `0600`) and rejects non-loopback and browser requests.
- `/health` reports `auth: "required"` or `"none"`, so clients can tell before connecting whether an API key is needed.
- Starting without an API key prints a warning. A future 1.x release will require an API key by default; see `docs/bridge-auth-required.md`.

### Changed

- API key comparison is constant-time.
- CORS allows the `Authorization` header, used by upcoming authenticated HTTP endpoints.

## [1.102.0] - 2026-11-07

### Added

- Context compaction is reported as a `context_compaction` message for Claude (`compact_boundary`, with trigger, token counts and the compaction summary) and Codex (`contextCompaction` item), both live and in restored history. Clients opt in through `supportedServerMessages`; others receive neither the message nor the `compaction` history entries. Advertised as the `context_compaction_v1` protocol capability.
- Codex sessions report a `compacting` status while the context is being compacted.
- `get_session_transcript` returns the full provider transcript (Claude JSONL, Codex thread) in pages, so clients can show messages hidden by compaction or dropped from the live history window. `history` and `history_snapshot` carry `olderHistoryAvailable` when earlier messages exist outside the window.

### Fixed

- The compaction summary no longer includes Claude's resume instructions, and a finished Claude compaction no longer re-broadcasts a stale `compacting` status.

## [1.101.0] - 2026-11-06

### Changed

- The completion push for a Claude session is held only while background agents (subagents, remote agents, workflows) are running, since their reports start a follow-up turn. Background shells and monitors, such as a dev server, no longer suppress the push.

## [1.100.0] - 2026-11-06

### Changed

- Claude plan usage is read through a running Claude session when one exists (it works mid-turn), instead of starting a separate Claude Code process for every refresh. Without a session, or if the session does not answer within 5 seconds, Bridge falls back to the standalone query.
- If a Claude usage refresh fails, Bridge keeps reporting the last successful windows with the error attached, for up to an hour and only while each window has not reset. Previously the usage card showed only the error.

## [1.99.1] - 2026-11-05

### Fixed

- Claude's short notes between tool calls (narration) are delivered as assistant text, as in the Claude Code terminal. They were sent as thinking, so performance mode dropped them and restored history skipped them.

## [1.99.0] - 2026-11-05

### Added

- Support Claude Code ultracode as a Claude session setting: turn it on at start, toggle it during a session with `set_claude_settings`, and restore it on resume. It stays on across effort and model changes, and Bridge reports it in `claude_settings`. Claude Code rejects it for models or accounts that cannot run dynamic workflows.

## [1.98.0] - 2026-11-05

### Changed

- **Requires Node.js 22.19.0 or newer** (Node.js 20 is end-of-life). `npx @ccpocket/bridge@1` on an older Node.js keeps resolving to 1.97.0, the last release that supports it; upgrade Node.js to receive new releases. `ccpocket-bridge doctor` reports the new minimum.
- Update undici to v8 and ws to 8.22.1.

## [1.97.0] - 2026-11-03

### Added

- Filter recent sessions by project, date and pinned status, and search project names, branches and transcript content.
- Defer queued Claude and Codex input until usage limits reset, preserving limit metadata when sessions reopen.

### Changed

- Speed up recent session filtering and content search with indexed lookups, cached Codex rollouts, a background thread snapshot and byte-based transcript scanning.

### Fixed

- List Codex threads split across rollout segments only once and exclude non-interactive Codex exec rollouts.
- Search both indexed Claude transcript locations and allow content search to continue beyond the per-request file limit.
- Keep the first recent session request responsive while the Codex thread snapshot loads.

## [1.96.0] - 2026-11-02

### Added

- Edit a sent message and resend it with `edit_message` (Codex App style): the conversation is rewound in place before that message and the edited text is sent in the same session. Bridges advertise `message_edit_v1`.
- Retract an unanswered prompt with `interrupt { retract: true }` (Claude Code's Esc-to-edit): when the agent has shown no output yet, the prompt is removed and returned as `input_retracted` so the app can put it back in the composer.
- Notify clients with `conversation_rewound` when a conversation is rewound in place.

### Changed

- Rewind conversations in place, keeping the session and its id: Codex uses `thread/revert` (falling back to `thread/rollback`) and Claude restarts the same process with `resumeSessionAt`.

### Fixed

- Fork Codex conversations in a throwaway app-server so the fork no longer fails with "thread already has an active writer".
- Interrupt a Codex turn that was stopped before its turn id arrived instead of letting it run.
- Show only the current branch of rewound conversations: Codex rollout segments created by `thread/revert` are followed through `history_base`, and Claude history and UUID backfill skip turns abandoned by a rewind or edit.
- Wait for a replaced Codex app-server to exit before resuming a rewound thread.

## [1.95.0] - 2026-11-01

### Added

- Return pinned sessions with the first page of `list_recent_sessions` when the client sends `pinnedSessions`, so pinned sessions stay visible regardless of pagination.

### Fixed

- Report failures while handling a client message as an `error` instead of crashing the Bridge, including Git diffs for a deleted working directory and Codex resumes whose profile lookup fails.
- Keep the Claude model, effort, fast mode and sandbox setting when approving with Clear & Accept, toggling sandbox mode, or rewinding a conversation.
- List Git submodules (and nested repositories) as folders in file lists, so they can be opened from the file browser (#192).
- Show Claude sessions renamed from ccpocket in the named-only session list.
- Stop a missing Codex CLI from leaving app-server startup and pending requests waiting forever.
- Decline a rejected Codex MCP form request instead of submitting it, and stop a finished Codex turn from being treated as still running.
- Generate session names without blocking the Bridge, with a timeout.
- Write the gallery index atomically so concurrent saves can no longer corrupt it.
- Keep idle sessions with running background tasks from being evicted, and deny pending tool permission requests when a turn is interrupted or stopped.
- Keep trailing whitespace when staging, unstaging or reverting individual hunks.
- Create a real branch when a worktree name matches a tag or other non-branch ref.
- Allow folders whose names start with `..` inside allowed directories, and include the `requestId` when a Project start is rejected for a disallowed root.

## [1.94.0] - 2026-11-01

### Added

- Convert skill triggers in a new session's first prompt: `/name` for Codex and `$name` for Claude are rewritten to the provider's syntax, and Codex also receives the skills as structured inputs.
- Warn in `doctor` when a Mac host will go to sleep while idle (and, on laptops, when the lid is closed), since the Bridge goes offline while the Mac sleeps.

### Changed

- Keep Claude sessions busy until background tasks settle, and send the completion push with the latest result once the session stays idle. Stopping a session between turns also stops its background tasks. Codex terminals and child agent threads that outlive their turn are tracked as background tasks.

## [1.93.0] - 2026-10-31

### Added

- Report Claude background tasks (background shells, monitors and subagents) that keep running after a turn ends, as an opt-in `background_tasks` message and a `backgroundTaskCount` session summary field.
- Support catalog-driven Codex service tiers with labels, descriptions and explicit extended-speed selection.

### Changed

- Update TypeScript to 7.0.2, Vitest to 5.0.5 and other minor and patch dependencies.

## [1.92.0] - 2026-10-31

### Added

- Queue or steer Claude input sent mid-turn like Codex. Queued messages can be steered, edited or cancelled and are delivered once the turn becomes idle.
- Change the Claude model, effort and fast mode during a session; the change applies from the next message and survives resume.
- Fork a Claude session from an assistant message.

### Fixed

- Keep a Claude session idle after local command echoes, and drain queued input only after the idle state is published.
- Keep fork and Claude settings state consistent.
- Drop Claude content blocks clients cannot render, such as advisor and other server-side tool blocks.

## [1.91.3] - 2026-10-31

### Fixed

- Republish the 1.91.2 fixes; the 1.91.2 release was not published because a test depended on a local environment variable.

## [1.91.2] - 2026-10-31

### Fixed

- Report Claude result cost per turn. The SDK's `total_cost_usd` is a running total, so each turn re-counted earlier spend and the session total was inflated.
- Keep a running Claude turn running when the CLI's per-turn `init` arrives, instead of briefly dropping to idle (input sent in that window could skip the queue).

## [1.91.1] - 2026-10-31

### Fixed

- Stop showing Claude task notifications and `[Request interrupted by user]` markers as user messages in live and restored chat history.

## [1.91.0] - 2026-10-31

### Added

- Fetch Claude plan usage through the Agent SDK usage API.
- Send Claude model display options (name and description) matching the Claude Code CLI, with alias-based fallbacks.

### Changed

- Update `@anthropic-ai/claude-agent-sdk` to 0.3.316.

### Fixed

- Keep Claude subagent frames out of the main conversation. Background agents no longer mark an idle session as running, so new messages are delivered instead of interrupting the agents and getting stuck, and subagent prompts, narration and interrupt markers no longer appear as main messages.

## [1.90.0] - 2026-10-20

### Added

- Bootstrap new project directories with optional Git initialization and staged AI settings inheritance.
- Trust Codex projects and reload eligible idle sessions, and initialize Git in existing project directories.
- Accept an initial setup prompt when starting a session.

### Fixed

- Support Git operations in newly initialized repositories before the first commit.

## [1.89.0] - 2026-10-19

### Added
- Serve PDF previews through existing authorized, expiring media URLs with HTTP range support.

## [1.88.5] - 2026-10-16

### Fixed
- Enable Codex user questions in Default mode for new and resumed sessions, using the existing non-blocking question UI and answer flow.

## [1.88.4] - 2026-10-13

### Fixed
- Disable time-based idle session reclamation by default. Set `BRIDGE_IDLE_SESSION_TTL_MINUTES` to a finite positive number to enable it; unset, empty, zero, negative, and invalid values leave it disabled. The existing 30-idle-session retention cap still applies.

## [1.88.3] - 2026-10-12

### Fixed
- Register Claude permission requests before publishing them and emit resolution events after user decisions so session summaries stay current.
- Preserve structured AskUserQuestion answers in resolved results and Performance-mode history so mobile clients can restore answered-question transcripts.
- Preserve client message IDs when queued Codex input is delivered to the session.
- Keep answer results and resolution notifications after request delivery, including synchronous answers.

## [1.88.2] - 2026-10-10

### Fixed
- Retain the oldest unresolved user request in session summaries and refresh the summary when the queue advances.
- Preserve arrival order when resolving multiple pending questions and approvals.
- Reclaim stale idle sessions periodically while retaining pending user requests, queued Codex input, and automatic recovery waits. The idle timeout defaults to 15 minutes and is configurable with `BRIDGE_IDLE_SESSION_TTL_MINUTES`.

## [1.88.1] - 2026-10-10

### Fixed
- Include the persisted Bridge instance ID in session lists so clients can bind durable input retries to the originating Bridge across reconnects and alternate network addresses.

## [1.88.0] - 2026-10-01

### Added
- Add opt-in Performance mode with per-client defaults and per-session overrides. Remove tool payloads, incidental screenshots, and thinking before WebSocket serialization while retaining generated images, attachments, approvals, plans, and lightweight activity updates.

### Changed
- Apply delivery filtering to live events, batched deltas, and restored histories without changing canonical agent history or other clients' delivery.
- Acknowledge delivery preference changes and mark intentional history sequence gaps so clients can safely switch modes, reconnect, and restore full history in standard mode.

## [1.87.0] - 2026-09-30

### Added
- Add opt-in, per-session Codex usage-limit recovery with reset-aware waiting, at most five automatic submissions per manual-input cycle, and cancellation and goal-budget guards.

### Changed
- Compress WebSocket traffic for supporting clients and use bounded tail reads for recent Codex session metadata while preserving paginated full history.

### Fixed
- Isolate recent Codex session discovery from active sessions so listing does not block behind an ongoing turn.
- Restore local session names and the latest continuation metadata, including legacy image lookup compatibility.

## [1.86.2] - 2026-09-30

### Fixed
- Preserve the Full Access permission profile when Codex sessions created or resumed in ccpocket are reopened in Desktop on Codex 0.157.0 or newer, while retaining legacy requests for older servers.

## [1.86.1] - 2026-09-29

### Fixed
- Keep failed background Codex goal lookups out of chat while preserving the last known goal and reporting manual lookup errors.
- Share concurrent Codex goal lookups and allow retry after failures.

## [1.86.0] - 2026-09-29

### Changed
- Group Recent Sessions started in worktrees under their repository instead of showing each worktree as a separate project. Covers Claude Code worktrees (`<repo>/.claude/worktrees/<name>`), sibling git worktrees (resolved with git), and Codex sessions whose worktree was deleted (matched by the recorded repository URL). Resume still targets the worktree directory.

### Fixed
- Distinguish goal progress from goal completion in session and push notifications, avoiding premature completion alerts.
- Keep repository-filtered recent sessions independent of listing order, preserve monorepo subdirectory groups, and refresh cached repository information.

## [1.85.2] - 2026-09-28

### Fixed
- Prevent Bridge crashes when reopening large Codex sessions by loading history in small item pages and isolating oversized app-server responses to the affected connection.
- Bound large tool outputs, diffs, and inline images in the displayed history while preserving the original Codex history and conversation text. Retain compatibility with older history APIs.

## [1.85.1] - 2026-09-23

### Fixed
- Verify Finder locality through a short-lived loopback connection so sandboxed macOS apps can reveal files without external access to their protected container. Retain compatibility with legacy clients.

## [1.85.0] - 2026-09-23

### Added
- Reveal allowed project files in Finder using a short-lived, single-use local proof to prevent accidentally opening Finder on a remote Mac.

### Changed
- Improve large-media HTTP transfer throughput with bounded 256 KiB read buffers.
- Reduce large-text preview processing allocations while preserving exact line counts and truncation behavior.

## [1.84.0] - 2026-09-22

### Added
- Support optional file entries in directory listings while preserving directory-only responses for existing clients and enforcing allowed-directory and symlink restrictions.

## [1.83.1] - 2026-09-21

### Fixed
- Update sharp to 0.35.4 for security fixes.

## [1.83.0] - 2026-09-17

### Added
- Reuse temporary preview URLs for unchanged GLB files so clients can cache model downloads. Issue new URLs when file identity, size, or timestamps change.

### Changed
- Increase the GLB preview limit from 20 MiB to 50 MiB.
- Reject outdated model URLs after file changes while preserving path authorization checks.

## [1.82.0] - 2026-09-17

### Added
- Serve GLB model previews through a dedicated `read_model_file` request with project-scoped responses and temporary media URLs.
- Enforce a 20 MB model preview limit and reuse existing file path authorization and symlink protections.

## [1.81.5] - 2026-09-10

### Changed
- Replace deprecated Codex rollback calls with forks at the selected turn. Conversation rewind preserves the original thread and starts a fresh thread when rewinding before the first message.

### Fixed
- Fetch Codex history through paginated turn reads and avoid deprecated full-history hydration when resuming or forking threads. Preserve compatibility with older Codex servers and handle new threads with no persisted messages.
- Keep non-blocking Codex questions from pausing execution or reviving a completed turn, and prioritize blocking questions when approval is required.
- Prefer the current Codex service tier catalog, using legacy speed tiers only when the current field is absent.

## [1.81.4] - 2026-09-08

### Added
- Add opt-in file sharing outside the selected project with `BRIDGE_FILE_DOWNLOAD_ALLOW_ALL_PATHS=1`, persisted by launchd and systemd setup.

### Fixed
- Accept absolute file paths for downloads within the selected project while preserving default project and allowed-directory restrictions.

## [1.81.3] - 2026-09-06

### Fixed
- Fetch Codex usage limits from the App Server API so refresh retrieves current quota without running a conversation. Report fetch failures instead of displaying stale session-log values.

## [1.81.2] - 2026-09-05

### Fixed
- Normalize unsupported GPT-6 Astra `none` and `minimal` reasoning efforts to `low` when starting, resuming, or changing Codex models.

## [1.81.1] - 2026-09-01

### Fixed
- Preserve named Project and workspace identity across resumed sessions, prompt history, recordings, and workspace updates.

## [1.81.0] - 2026-09-01

### Added
- Add Bridge-managed named Projects with ordered multi-root workspaces, persistent CRUD, and session assignments for Claude and Codex.

### Changed
- Restore Project workspace roots when sessions resume and classify Recent Sessions by their explicit Project assignment.

## [1.80.2] - 2026-09-01

### Fixed
- Fail Codex resume attempts cleanly when another client owns the thread writer, without exposing or retaining a provisional session.

## [1.80.1] - 2026-08-31

### Fixed
- Keep Codex Fast mode synchronized across session indexing, resume, and runtime updates by normalizing current and legacy service-tier metadata.

## [1.80.0] - 2026-08-31

### Added
- Negotiate an explicit App–Bridge protocol range and reject incompatible clients before processing normal WebSocket messages.
- Publish the supported protocol range through session metadata and the version endpoint.

### Changed
- Pin persistent Bridge service setup to the stable `@ccpocket/bridge@1` major and have doctor detect and migrate legacy unbounded `@latest` configurations.

## [1.79.0] - 2026-08-29

### Added
- Stream common audio and video formats for File Peek, including MP3, M4A, AAC, FLAC, Ogg, Opus, AIFF, MOV, WebM, MKV, M4V, AVI, and MPEG files.

### Fixed
- Restore persisted messages and runtime state when a session is opened from a notification.

## [1.78.0] - 2026-08-29

### Added
- Include Git-ignored project files in Explorer listings with ignored-state metadata, while preserving tracked and untracked source files ahead of large ignored trees.
- Report modification times for duplicate file names so clients can prioritize the most recently changed match in file peek.

### Changed
- Exclude additional generated dependency and build directories from ignored-file discovery.

## [1.77.0] - 2026-08-29

### Added
- Add capability-negotiated request correlation metadata for project-scoped Git, file, worktree, screenshot, and session operations.

### Changed
- Return operation-specific, project-scoped failure responses so clients can route errors to the originating request.

### Fixed
- Prevent concurrent sessions and projects from receiving each other's asynchronous project responses.

## [1.76.0] - 2026-08-28

### Added
- Add secure, project-scoped file uploads with expiring capabilities, streamed HTTP transfers, SHA-256 integrity verification, conflict handling, cancellation, and configurable size and concurrency limits.

## [1.75.0] - 2026-08-28

### Added
- Add authenticated, project-scoped file downloads with expiring capability URLs, streaming and range support, cancellation, path and file-identity validation, and a configurable 512 MiB default size limit.

## [1.74.0] - 2026-08-28

### Added
- Support Claude Code sessions on Amazon Bedrock. When `CLAUDE_CODE_USE_BEDROCK` is enabled in the Bridge environment or in the Claude Code user settings `env` block, non-OAuth Bedrock sessions can start and list models without an Anthropic API credential or the subscription opt-in. If Claude Code nevertheless initializes with OAuth, `BRIDGE_ALLOW_CLAUDE_OAUTH=1` is still required. AWS credentials stay on the Bridge host and are resolved through the normal AWS credential provider chain.

### Changed
- Report Amazon Bedrock in `doctor` as `Amazon Bedrock configured; AWS credentials not verified` instead of warning that Anthropic authentication is missing, warn when the required `AWS_REGION` is absent, and print each provider's authentication detail instead of a generic authenticated label.

## [1.73.1] - 2026-08-28

### Fixed
- Preserve process event order while generated media is registered so tool results remain before turn completion.

## [1.73.0] - 2026-08-27

### Added
- Add secure WAV and MP4 file delivery with scoped capability URLs and HTTP range request support for in-app media playback.

## [1.72.3] - 2026-08-25

### Fixed
- Keep Claude queued input FIFO and recover interrupted turns without duplicate delivery, while surfacing compaction and typed response failures cleanly.
- Classify Claude API-key and subscription authentication across delayed initialization without leaking estimated subscription cost or accepting subscription login without explicit opt-in.
- Correlate recent-session and scoped gallery requests across concurrent clients, retries, disconnects, and legacy responses.
- Bound archive requests with recoverable timeouts and ignore late RPC replies after retry.
- Keep internal Claude diagnostics, injected task notifications, and retryable Codex runtime warnings out of user transcripts.
- Derive automatic session titles from the user's actual text.

## [1.72.2] - 2026-08-25

### Changed
- Share one validation contract between new and resumed sessions to keep supported options consistent.

### Fixed
- Reject malformed optional session and permission values before they reach provider-specific process handling.

## [1.72.1] - 2026-08-23

### Fixed
- Refresh Codex approval, reviewer, and sandbox permissions from current Custom or profile configuration when resuming a thread, including granular policies and project-trust defaults.

## [1.72.0] - 2026-08-23

### Added
- Allow clients to opt in to listing hidden directories while preserving allowed-root and symlink protections.

### Changed
- Correlate push registration requests and tool-action failures so clients can safely resolve asynchronous outcomes.
- Restrict push delivery to the Bridge's active token allowlist, including multi-device registration transitions.

### Fixed
- Prevent stale push registration completions from restoring disabled or superseded tokens.
- Release notification-link reconnect guards after clear-context session replacement, stopped sessions, and rejected tool actions.
- Keep approval transcript outcomes consistent across Claude and Codex tool results.

## [1.71.0] - 2026-08-22

### Added
- Add explicit `BRIDGE_ALLOW_CLAUDE_OAUTH=1` opt-in for using the Bridge machine's Claude subscription login, with authentication-source checks for sessions and model discovery.

### Changed
- Keep API-key authentication as the default and report a dedicated actionable error when subscription authentication has not been explicitly enabled.
- Persist the subscription opt-in in launchd and systemd service setup, and align doctor diagnostics and authentication guidance with the selected mode.

## [1.70.2] - 2026-08-19

### Fixed
- Skip stopped Codex processes for auxiliary RPCs so history, model, and recent-session requests can recover through a healthy or temporary app-server.

## [1.70.1] - 2026-08-19

### Fixed
- Ignore model-specific Codex rate limits when selecting account-wide usage, preventing the remaining quota from incorrectly appearing as 100%.

## [1.70.0] - 2026-08-10

### Added
- Add correlated `list_directory` and `directory_listing` WebSocket messages for browsing visible subdirectories within configured allowed roots.

### Fixed
- Authorize directory listings against canonical paths while preserving configured logical and symlink path namespaces in responses.

## [1.69.6] - 2026-07-31

### Changed
- Use GPT-5.6 Luna with no reasoning effort for Codex auto-rename and commit-message assistance, reducing credit usage while preserving output quality.
- Generate more natural and concise session names by preserving the user's language and favoring specific noun phrases.

## [1.69.5] - 2026-07-30

### Changed
- Reduce image-heavy Codex session restore time by framing large app-server JSONL responses without repeatedly copying the accumulated payload.
- Advertise and lazily generate cached WebP thumbnails for generated images to reduce mobile transfer sizes while preserving original images for full-screen previews.
- Align the minimum supported Node.js version with runtime dependencies at 20.18.1.

## [1.69.4] - 2026-07-24

### Fixed
- Resolve external session links against live Bridge and provider IDs or the exact recent-session index entry, with correlated resume completion and scoped unavailable-history errors.

## [1.69.3] - 2026-07-24

### Fixed
- Verify session restore lifecycle events consistently across Windows and POSIX Bridge environments.

## [1.69.2] - 2026-07-24

### Fixed
- Keep image-heavy session restores alive with explicit progress and failure events, idempotent reconnect handling, and bounded restore timeouts.
- Reduce repeated history and image processing during session restore with reusable Codex history, content-addressed image references, and seven-day HTTP caching.

## [1.69.1] - 2026-07-24

### Fixed
- Honor managed Codex auto-review restrictions when starting and resuming sessions, and expose the policy state to connected clients.
- Improve Codex app-server resilience around RPC errors, active-writer conflicts, archived threads, and streamed response recovery.

## [1.69.0] - 2026-07-21

### Added
- Emit structured Codex Guardian approval notices for medium- and high-risk auto-approved actions, with client capability negotiation and legacy history filtering.

## [1.68.2] - 2026-07-21

### Fixed
- Preserve live Codex subagent tool logs before the final assistant response when canonical thread snapshots omit subagent activity, including compacted and multi-client history synchronization.

## [1.68.1] - 2026-07-21

### Changed
- Reduce Codex skill-completion latency by reusing provider- and working-directory-scoped completion metadata and fetching skills, apps, and plugins in parallel with skills prioritized.
- Log the elapsed time from session start until completion metadata becomes available.

### Fixed
- Propagate empty completion snapshots so removed skills, apps, and plugins do not remain cached.

## [1.68.0] - 2026-07-20

### Added
- Support configuring the Codex model and reasoning effort used for session auto-rename and commit-message assistance, including persisted launchd and systemd service settings.

## [1.67.4] - 2026-07-19

### Fixed
- Preserve streamed Codex assistant responses when completion notifications are missing or delayed.
- Deduplicate canonical and live Codex history for the same user turn without collapsing distinct responses.

## [1.67.3] - 2026-07-18

### Fixed
- Replay cached Codex goal state with history responses so active goals remain visible after turn completion and app relaunch.

## [1.67.2] - 2026-07-17

### Fixed
- Run Codex commit-message and session-name assistance with no reasoning effort instead of inheriting a higher global setting.

## [1.67.1] - 2026-07-16

### Fixed
- Suppress all approved Codex auto-review notifications regardless of reported risk while continuing to surface actionable warnings.

## [1.67.0] - 2026-07-16

### Changed
- Limit retained idle sessions to the 30 most recently active sessions so stale processes release background resources.

### Fixed
- Read Codex history through the process that owns the session instead of an unrelated active process.
- Suppress informational Codex auto-review approval notifications while continuing to surface actionable warnings.

## [1.66.2] - 2026-07-16

### Fixed
- Handle Codex tool suggestion dialogs and preserve their pending state until installation or authentication completes.
- Cover additional Codex app-server requests, warnings, review results, and typed MCP elicitation responses, including required and optional form fields.

## [1.66.1] - 2026-07-16

### Fixed
- Classify Codex usage limits by window duration so a weekly-only limit is not mislabeled as the five-hour limit.

## [1.66.0] - 2026-07-16

### Added
- Support selecting and changing Codex Standard and Fast service tiers for new and active sessions.
- Expose Codex service-tier availability and current Model, Effort, and Speed settings to connected clients.

### Changed
- Persist Codex Speed across session resumes and restore Standard when the runtime no longer reports Fast mode.

## [1.65.1] - 2026-07-15

### Fixed
- Disable mDNS advertising on macOS to prevent repeated Bonjour local hostname renaming after Bridge restarts.

## [1.65.0] - 2026-07-14

### Added
- Add persisted Codex Goal support through the app-server, including get, set, pause, resume, clear, and live goal state notifications.

## [1.64.0] - 2026-07-12

### Added
- Support GPT-5.6 `max` and `ultra` reasoning efforts, including model-specific availability for Sol, Terra, and Luna.

### Changed
- Read ordered reasoning effort metadata from the latest Codex app-server protocol while remaining compatible with legacy string responses.
- Preserve future model-advertised reasoning effort values across session start, resume, and runtime model switching.

## [1.63.6] - 2026-07-11

### Changed
- Batch session delta broadcasts per client and session to reduce streaming frame overhead without delaying recording or debug output.
- Limit client file-list payloads, cache Claude message images per session, and cool down repeated connection metadata refreshes.

### Fixed
- Validate the configured server port before startup and report invalid, missing, or unavailable ports clearly.
- Derive Codex permission displays from runtime settings and retain permission mode changes made while a session is idle.
- Map AskUserQuestion answers to their original questions and require explicit opt-in for unrestricted project paths.
- Preserve queued user input when interrupting or resuming Claude sessions.

## [1.63.5] - 2026-06-12

### Fixed
- Surface rollout-derived first prompt, last prompt, and summary text for Codex recent sessions loaded through the native thread list.

## [1.63.4] - 2026-06-06

### Fixed
- Support standalone Codex installs in persistent macOS launchd and Linux systemd Bridge services.

## [1.63.3] - 2026-06-06

### Fixed
- Include Codex app-server threads in all-provider recent sessions while preserving scan-only Codex sessions.

## [1.63.2] - 2026-05-30

### Fixed
- Restore Codex session history from canonical app-server threads for complete resume and history delta synchronization.

## [1.63.0] - 2026-05-29

### Added
- Support switching Codex models for existing sessions through the shared session runtime.

## [1.62.1] - 2026-05-27

### Fixed
- Preserve Codex Auto Review when switching a running session into Plan mode.

## [1.62.0] - 2026-05-27

### Added
- Support project-scoped recent session loading with pagination metadata for grouped session lists.

## [1.61.4] - 2026-05-25

### Changed
- Update the Claude Agent SDK to 0.3.148.
- Switch the Bridge package license metadata to MIT.

## [1.61.3] - 2026-05-23

### Fixed
- Support the `bonjour-service` 1.4 CommonJS export shape so mDNS advertising continues to work after fresh installs.

## [1.61.2] - 2026-05-21

### Fixed
- Persist Claude session renames through the Claude Agent SDK transcript metadata instead of creating incomplete `sessions-index.json` entries.

## [1.61.1] - 2026-05-20

### Fixed
- Load Codex model reasoning capabilities from the app-server and allow clients to use `none` reasoning effort.

## [1.61.0] - 2026-05-18

### Added
- Load Claude effort capabilities from the SDK so clients can match the installed CLI capabilities.

## [1.60.0] - 2026-05-17

### Added
- Add standard help and version commands to the Bridge CLI.

## [1.59.3] - 2026-05-17

### Fixed
- Show a clear setup error when the Codex CLI is unavailable.

## [1.59.2] - 2026-05-16

### Fixed
- Sync accepted user messages to other connected clients so multi-client Bridge sessions stay in sync.

## [1.59.1] - 2026-05-15

### Fixed
- Speed up Codex recent session loading by limiting JSONL metadata reads to the visible app-server thread page.

## [1.59.0] - 2026-05-15

### Added
- Support official Codex permissions modes, including config-driven custom mode.

## [1.58.1] - 2026-05-15

### Fixed
- Speed up Codex session resume history loading by caching user image extraction per JSONL file.

## [1.58.0] - 2026-05-13

### Added
- Add experimental Codex shared app-server co-presence support.
- Expose session-specific Codex CLI resume commands for clients.

### Changed
- Document the Codex remote resume command in Bridge setup output.

### Fixed
- Gate shared Codex app-server configuration behind the experimental mode.

## [1.57.1] - 2026-05-12

### Fixed
- Recover push relay registration when a persisted Firebase anonymous account has been deleted.

## [1.57.0] - 2026-05-09

### Added
- Include directories in file mention candidates so clients can mention project folders.

## [1.56.2] - 2026-05-08

### Changed
- Document Bridge environment variables for deployment and operations.

## [1.56.1] - 2026-05-07

### Fixed
- Handle non-ASCII untracked file paths in Git diff responses.

## [1.56.0] - 2026-05-06

### Added
- Load available Codex models from the app-server `model/list` RPC, with the bundled model list kept as a fallback.

## [1.55.1] - 2026-05-05

### Fixed
- Support Explorer file listings for non-Git projects with a filesystem fallback.

## [1.55.0] - 2026-05-05

### Added
- Forward Codex plan update events so clients can render them as structured todo lists.

## [1.54.1] - 2026-05-05

### Fixed
- Improve Git branch loading performance for repositories with many branches and worktrees.

## [1.54.0] - 2026-05-04

### Added
- Add Claude Opus 4.5 to the available Claude model list.

## [1.53.2] - 2026-05-04

### Fixed
- Restore image attachments when resuming Codex sessions.
- Restore user images when loading session history.

## [1.53.1] - 2026-05-03

### Fixed
- Hide automatic session rename helper runs from recent session history.

## [1.53.0] - 2026-05-02

### Added
- Add Codex conversation rewind and fork recovery using official app-server thread RPCs.
- Restore Codex thread history from `thread/read` responses with JSONL history as a fallback.

## [1.52.2] - 2026-05-02

### Fixed
- Stabilize asynchronous file peek tests in release CI.

## [1.52.1] - 2026-05-02

### Fixed
- Make the Codex rewind Windows smoke test path expectation platform-aware.

## [1.52.0] - 2026-05-02

### Added
- Add Codex conversation rewind support.
- Add image file previews to file peek responses.

## [1.51.0] - 2026-05-02

### Added
- Add Git dirty status and unsynced branch metadata for session badges.
- Enable automatic session renaming by default when supported by the client.

## [1.50.0] - 2026-05-02

### Added
- Add automatic session renaming after the first agent response when enabled by the client.
- Generate concise session names with the same Codex assist model used for commit messages.
- Persist generated names through the existing Claude and Codex rename paths.

## [1.49.0] - 2026-05-01

### Added
- Add Bridge-managed Prompt History 2.0 storage, sync, mutation, and legacy import protocol support.
- Add prompt history parser and WebSocket tests for the new 2.0 message types.

## [1.48.1] - 2026-04-30

### Fixed
- Keep compacted session history snapshots in chronological order instead of preserving user messages without assistant replies.

## [1.48.0] - 2026-04-30

### Added
- Add Korean push notification translations and normalize Korean locale tags.

## [1.47.2] - 2026-04-30

### Changed
- Publish a patch release to verify remote Bridge update flow from CC Pocket.

## [1.47.1] - 2026-04-30

### Fixed
- Make launchd and systemd setup services use non-interactive `npx --yes @ccpocket/bridge@latest`
- Migrate older setup service definitions to the non-interactive `npx --yes` command during remote restarts

## [1.47.0] - 2026-04-28

### Added
- Add session history delta sync for lower-bandwidth reconnects and session refreshes
- Add strict input acknowledgements with client message IDs and accepted history sequence metadata

### Fixed
- Include resumed session history in delta sync responses

## [1.46.2] - 2026-04-27

### Fixed
- Broadcast session list updates to all connected clients after stopping a session

## [1.46.1] - 2026-04-27

### Fixed
- Restore Codex MCP tool result screenshots from session JSONL in the original conversation order

## [1.46.0] - 2026-04-27

### Added
- Add Codex plugin completion metadata from `plugin/list` and emit plugin mention paths as `plugin://...`
- Include Codex plugin completion metadata in command cache and resumed session command replay

### Fixed
- Normalize Codex plugin interface fields so array-valued starter prompts do not break mobile parsing

## [1.45.4] - 2026-04-27

### Fixed
- Handle Codex MCP message-only elicitation approvals, including computer-use prompts, as approval actions instead of free-form questions
- Return the correct cancel/session decisions for Codex MCP elicitation approval responses

## [1.45.3] - 2026-04-26

### Fixed
- Preserve non-ASCII, space-containing, and newline-containing file paths in file listings for Explorer and @-mention autocomplete

## [1.45.2] - 2026-04-26

### Fixed
- Restore Codex image generation results with image UI after stopping and reopening a session

## [1.45.1] - 2026-04-25

### Fixed
- Prevent Codex app-server completion metadata update notifications from causing an `app/list` refetch loop

## [1.45.0] - 2026-04-25

### Added
- Add Codex app-server image generation result support, including saved file and base64 image extraction paths

## [1.44.1] - 2026-04-25

### Fixed
- Suppress Codex `conversation_queue` server messages for clients that have not opted in

## [1.44.0] - 2026-04-25

### Added
- Add a Bridge-managed Codex conversation queue with synchronized queue state across clients
- Add queued Codex input steering through app-server `turn/steer`

### Changed
- Drain queued Codex input automatically when the active turn becomes ready

## [1.43.1] - 2026-04-25

### Fixed
- Keep Codex approval reviewer changes reflected in active session list metadata

## [1.43.0] - 2026-04-25

### Added
- Add Codex additional writable roots support for start and resume flows

### Fixed
- Fall back safely when resuming Codex sessions whose profile is no longer available

## [1.42.1] - 2026-04-24

### Changed
- Bump `@anthropic-ai/claude-agent-sdk` from 0.2.112 to 0.2.119

## [1.42.0] - 2026-04-24

### Added
- Add Codex Auto Review as a first-class approval reviewer mode for mobile sessions

### Fixed
- Hide Codex internal Auto Review subagent sessions from recent session lists

## [1.41.0] - 2026-04-24

### Added
- Add Codex auto review approval reviewer support across Bridge app-server start, resume, and runtime approval mode flows

## [1.40.0] - 2026-04-24

### Added
- Add `gpt-5.5` to Codex model selection and default fallback handling

## [1.39.1] - 2026-04-20

### Changed
- Preserve Codex thread-start reasoning effort by sending `model_reasoning_effort` through app-server config overrides

### Fixed
- Keep non-ASCII and space-containing Git diff paths readable across Bridge diff/staging flows
- Preserve Codex reasoning effort consistently across Bridge start, turn-start, and session restoration flows

## [1.39.0] - 2026-04-17

### Added
- Support Claude `auto` permission mode in Bridge session metadata, parser output, and mobile-facing session state

### Changed
- Fall back Claude sessions to `default` permission mode when `auto` is unavailable in the current environment
- Return structured `auto_mode_unavailable` errors so mobile clients can roll back the UI cleanly and show a warning

## [1.38.1] - 2026-04-17

### Changed
- Update the Claude Agent SDK to support `claude-opus-4-7`

### Fixed
- Force adaptive thinking for Opus 4.7 sessions to avoid `thinking.type.enabled` API errors

## [1.38.0] - 2026-04-17

### Added
- Support listing Codex config profiles via app-server `config/read` and expose them to mobile clients
- Preserve selected Codex profiles in recent-session metadata and pass profiles through start/resume flows

### Changed
- Treat selected Codex profiles as the source of truth for overlapping session options when starting or resuming from the mobile app

## [1.37.1] - 2026-04-17

### Fixed
- Prevent TypeScript File Peek rendering from crashing when syntax highlighting hits missing `tsdoc` grammar includes
- Return a user-friendly error when File Peek opens a symbolic link that points to a directory

## [1.37.0] - 2026-04-17

### Added
- Add `claude-opus-4-7` and `claude-opus-4-7[1m]` (1M context) to the available Claude model list

### Changed
- Remove plan approval editing flow from Bridge protocol and Codex process handling

## [1.36.1] - 2026-04-15

### Changed
- Remove the remaining Claude usage OAuth path from the Bridge codebase and keep the Bridge usage API limited to Codex
- Update Bridge package metadata and README wording to match the Claude Agent SDK naming

## [1.36.0] - 2026-04-11

### Added
- Support always-allow approvals for MCP tool requests in Codex sessions

## [1.35.0] - 2026-04-11

### Changed
- Stop querying Claude usage via the undocumented internal endpoint from the Bridge usage API
- Return Codex-only usage data so mobile clients can direct Claude users to the official billing and usage pages

## [1.34.1] - 2026-04-08

### Fixed
- Remove deprecated gpt-5.2-codex model from Codex model list
- Route McpElicitation through permission path for proper approval UI in Codex sessions

## [1.34.0] - 2026-04-07

### Added
- Token highlighting and Codex skill completion in composer
- Split slash and dollar completions for Codex

### Fixed
- Preserve MCP elicitation approval type in Codex sessions

## [1.33.3] - 2026-04-05

### Fixed
- Handle `Revert All` and hunk/file revert actions correctly when the git diff includes untracked files
- Allow hunk stage/revert operations to build patches for untracked files shown in the diff view

## [1.33.2] - 2026-04-05

### Changed
- Clarify Bridge redistribution terms for unofficial Windows, WSL, proxy, and other hard-to-validate environment-specific distributions
- Align package license metadata and README guidance with the Bridge redistribution exception

## [1.33.1] - 2026-04-04

### Changed
- Add Bridge test/typecheck/build to the regular Ubuntu CI workflow
- Require Windows smoke verification for Bridge releases and support manual Windows smoke runs

### Fixed
- Handle Windows allowed-directory and `resume_session` path normalization correctly, including `\\?\` extended paths
- Launch Codex app-server on Windows via a compatible `cmd.exe` spawn path

## [1.33.0] - 2026-04-02

### Added
- `BRIDGE_DISABLE_MDNS` environment variable and `--no-mdns` CLI flag to disable mDNS auto-discovery advertisement (#34)

## [1.32.0] - 2026-04-02

### Added
- Codex `approvalPolicy` values (`untrusted`, `on-request`, `on-failure`, `never`) in the Bridge client protocol

### Changed
- Preserve Codex approval policy directly across start, resume, and mode-change flows instead of mapping everything through legacy execution presets

## [1.31.1] - 2026-04-01

### Fixed
- Support public startup deep links and QR codes for reverse proxy / ngrok setups via `BRIDGE_PUBLIC_WS_URL` or `--public-ws-url`

## [1.31.0] - 2026-03-30

### Added
- Auto-generate staged commit messages via the active Claude/Codex session provider

### Changed
- `git_commit` now requires `sessionId` when `autoGenerate=true`

### Fixed
- Use Codex Mini for commit message auto-generation
- Support current Codex exec CLI interface

### Removed
- Unused post-1.30.0 git API surface: `git_status`, `git_status_result`, `git_branches.query`, `git_push.forceLease`, `git_push_result.remote`, `git_push_result.branch`

## [1.30.0] - 2026-03-29

### Added
- File Peek: `read_file` handler for viewing file contents from the mobile app

### Removed
- Unused `list_dir` handler (directory browsing handled client-side via file list)

## [1.29.1] - 2026-03-27

### Fixed
- Include agent message in Codex completion notification

## [1.29.0] - 2026-03-27

### Added
- Improve @mention file list with untracked files and relevance scoring
- Improve resume command copy for worktree and permission modes

## [1.28.0] - 2026-03-24

### Added
- Emit acceptEdits mode when file-edit tool is always-approved
- Propagate SDK permission mode changes to connected clients

### Changed
- Swap default Claude model order: opus 4.6 before opus 4.6[1m]

### Fixed
- Return updatedPermissions in approveAlways for mode transition
- Add runtime guard to reject OAuth auth source

## [1.27.0] - 2026-03-21

### Added
- Codex plan mode toggle without restart when idle
- Redesigned modes for Codex execution and plan

### Fixed
- Ignore placeholder model name on Codex session resume
- Show resolved environment on Codex init
- Rollback mode changes on bridge error

## [1.26.0] - 2026-03-19

### Added
- Codex approval protocol support (catch up app-server approval flow)
- Codex sub-agent session metadata display
- Codex dynamic tool call normalization
- Codex thread list for recent sessions (stored threads without active sessions)
- Simplified Chinese (zh-CN) localization support

### Changed
- Deprecated all npm package versions older than `1.25.0` for new installs due to potential Anthropic policy concerns around OAuth-based usage

### Fixed
- Restore MCP images in Codex session history
- Preserve Codex sandbox mode on session resume
- Restore Codex recent session settings correctly

## [1.25.0] - 2026-03-19

### Changed
- Subscription-based (OAuth) authentication is temporarily disabled pending Anthropic policy clarification. API key (`ANTHROPIC_API_KEY`) is now required

### Fixed
- Prevent false auth error detection on long assistant messages containing auth-related keywords

## [1.24.0] - 2026-03-19

### Changed
- Claude usage tracking is now opt-in (set `BRIDGE_ENABLE_USAGE=1` to enable). No direct Anthropic API calls by default

## [1.23.0] - 2026-03-18

### Added
- Add `gpt-5.4-mini` to available Codex model list
- Graceful degradation for unsupported Bridge message types with per-action client fallback handling

### Changed
- Doctor check no longer requires unused `codex-sdk`, and skips `systemd` checks on macOS

## [1.22.1] - 2026-03-17

### Fixed
- "Invalid message format" error when app sends `refresh_branch` message (missing parser case)

## [1.22.0] - 2026-03-17

### Added
- HTTP/SOCKS5 proxy support for outgoing fetch requests via `HTTPS_PROXY` env var (#16)

### Fixed
- Refresh git branch display when opening session or tapping branch chip

## [1.21.2] - 2026-03-15

### Changed
- Session recording is now opt-in via `BRIDGE_RECORDING` env var (disabled by default)

## [1.21.1] - 2026-03-15

### Fixed
- Read customTitle from JSONL for pipe-created sessions (`claude -p -n`)

## [1.21.0] - 2026-03-15

### Added
- Auth help screen and improved auth error UX

### Fixed
- Restore claude sessions with original cwd

## [1.20.2] - 2026-03-15

### Fixed
- `ANTHROPIC_AUTH_TOKEN` 環境変数による認証をサポート (#12)

## [1.20.1] - 2026-03-15

### Fixed
- `ccpocket-bridge setup` が生成する launchd plist で `RunAtLoad` / `KeepAlive` が `false` になっていた問題を修正 (#13)

## [1.20.0] - 2026-03-14

### Added
- Gentle tip message when project has no git repository (persisted in session history)
- Categorized `errorCode` for git-related diff errors (`git_not_available`)

### Changed
- Non-git projects return empty file list instead of error on `list_files`
- Diff errors for non-git projects use user-friendly message instead of raw git error

## [1.19.0] - 2026-03-14

### Added
- Add `claude-opus-4-6[1m]` (1M context) to available Claude model list

## [1.18.0] - 2026-03-13

### Added
- Include `bridgeVersion` in `session_list` messages for client-side version checks

### Fixed
- Send skill descriptions from Claude Code `supportedCommands()` — previously only skill names were forwarded, causing the mobile app to display directory names instead of descriptions

### Changed
- Update `@anthropic-ai/claude-agent-sdk` to 0.2.74

## [1.17.1] - 2026-03-12

### Changed
- Sandbox configuration now delegated to Claude Code native `.claude/settings.json` — Bridge passes only `enabled: true/false`
- Worktree configuration uses `.gtrconfig` only (removed `.ccpocket.toml` priority logic)

### Removed
- `.ccpocket.toml` support and `smol-toml` dependency — sandbox settings should be configured via `.claude/settings.json`

## [1.17.0] - 2026-03-12

### Added
- Auto-enable `loginctl enable-linger` on systemd setup to keep the Bridge Server running after logout (SSH disconnect etc.)
  - Idempotent: skips if linger is already enabled
  - Graceful fallback: prints manual command if `loginctl` fails

### Removed
- Unused `@openai/codex-sdk` dependency

## [1.16.0] - 2026-03-12

### Added
- Linux (systemd) support for `setup` / `setup --uninstall` commands — auto-detects OS and registers appropriate service (launchd on macOS, systemd on Linux)
- `checkSystemdService` in `doctor` command for Linux service health check
- Resolves full `npx` path at setup time so nvm/mise/volta-managed Node.js works under systemd

### Changed
- `setup` command now uses dynamic imports with `platform()` branching instead of static launchd import
- Unsupported platforms (e.g. Windows) get a clear error message

### Removed
- `claude auth login` feature removed (refactor: remove claude auth login feature)

## [1.15.0] - 2026-03-12

### Added
- Claude Code sandbox support — pass sandbox enabled/disabled state from mobile client to Claude SDK via `query()` options
- Claude sandbox mode toggle — changing sandbox restarts the session with the new setting (sandbox is a query-level config)
- `.ccpocket.toml` configuration file support with `[worktree]` section, prioritized over legacy `.gtrconfig`
- `smol-toml` dependency for TOML parsing

### Changed
- Simplified permission/sandbox mode forwarding — both Claude and Codex sessions now use unified message handling

## [1.14.0] - 2026-03-11

### Added
- Codex Skills (Prompts) support — fetch full skill metadata (description, defaultPrompt, brandColor) via `skills/list` RPC and forward to Flutter client as `skillMetadata`
- Send `SkillUserInput` (`{ type: "skill", name, path }`) when a Codex skill is selected, enabling proper skill loading and execution
- Handle `skills/changed` notification for automatic skill re-fetching
- Cache skill metadata alongside slash commands for session restore

## [1.13.2] - 2026-03-11

### Fixed
- Remove misleading WARNING log when BRIDGE_API_KEY is not set — API key authentication is optional (Tailscale handles security)

## [1.13.1] - 2026-03-08

### Fixed
- Rewind session_created messages now include `sourceSessionId`, preventing duplicate session screens on restart and rewind
- Codex permission mode changes trigger a session restart (matching sandbox mode behavior) with confirmation dialog
- Codex session_created response now includes `permissionMode`, ensuring restored sessions retain their permission setting

## [1.13.0] - 2026-03-08

### Added
- Claude OAuth authentication status endpoint — settings screen can display login state and trigger re-authentication without leaving the app (experimental)

### Fixed
- Usage API returning persistent 429 errors — refresh OAuth token on rate-limit responses (not just on 401), resolving stale-token rate limits
- Auth status check no longer probes the upstream API, eliminating redundant requests that could trigger rate limits when opening the settings screen

## [1.12.0] - 2026-03-08

### Added
- `errorCode` field on error messages for structured client-side display (`auth_login_required`, `auth_token_expired`, `auth_api_error`, `path_not_allowed`)

### Changed
- Auth and path-not-allowed error messages now include clear problem descriptions and remedy instructions (e.g. `claude auth login`) so users can self-resolve without checking server logs
- Dev script unsets `CLAUDECODE` env var to allow E2E testing inside a Claude Code session

## [1.11.1] - 2026-03-07

### Fixed
- Fall back to macOS Keychain for Claude OAuth credentials when `~/.claude/.credentials.json` does not exist (e.g. login performed on older Claude Code version that stored creds in Keychain)

## [1.11.0] - 2026-03-06

### Added
- Deliver available model lists (Claude / Codex) in `session_list` message so clients can display dynamic dropdowns instead of hardcoded values

### Changed
- Update model lists to latest versions: Claude 4.6 series (opus, sonnet, haiku), Codex gpt-5.4 default

## [1.10.1] - 2026-03-04

### Fixed
- Restore slash commands on `get_history` after history eviction — long sessions (100+ messages) lost `init`/`supported_commands` from in-memory history, causing slash completion to fall back to 4 built-in commands when re-entering the session
- Protect `system` messages from history eviction alongside `user_input`

## [1.10.0] - 2026-03-03

### Added
- `BRIDGE_ALLOWED_DIRS` environment variable for project path whitelist (defaults to `$HOME`)
- Path validation on `start`, `resume_session`, `get_diff`, `get_diff_image`, `list_files`, `list_worktrees`, `remove_worktree` — rejects paths outside allowed directories
- Include `allowedDirs` in `session_list` message for client-side path input assistance
- Send `project_history` on WebSocket connect so clients receive history immediately

## [1.9.7] - 2026-03-02

### Fixed
- Auto-refresh expired OAuth access token before starting SDK session (prevents auth errors when token expires between CLI sessions)

## [1.9.6] - 2026-03-02

### Fixed
- Skip system-injected messages (`<local-command-caveat>`, `<local-command-stderr>`, etc.) when extracting firstPrompt/lastPrompt from JSONL scan
- Add streaming fallback for sessions with large user messages (embedded images) that exceed the 16KB head-read buffer
- Supplement missing lastPrompt for Claude sessions via tail-read with growing window (8KB→128KB), enabling distinct Last display mode in session list (+3-5ms overhead)

## [1.9.5] - 2026-03-02

### Fixed
- Replace `claude auth status` process spawn with lightweight file read for auth pre-check (reduces memory pressure)
- Preserve extra credential fields (scopes, subscriptionType, rateLimitTier) when refreshing OAuth tokens

## [1.9.4] - 2026-03-02

### Fixed
- Read Claude OAuth credentials from disk (`~/.claude/.credentials.json`) instead of macOS Keychain, eliminating iCloudHelper keychain dialog
- Replace keychain-based doctor check with file-based credential check

## [1.9.3] - 2026-03-02

### Fixed
- Pre-check Claude auth before starting SDK session to prevent macOS keychain access dialog
- Remove password read (-w flag) from doctor's keychain check to avoid triggering keychain dialog
- Preserve original user text when merging SDK echo (avoid overwriting with translated text)

## [1.9.2] - 2026-03-01

### Added
- Include Claude Code model name in session list response (stored from system/init message)

## [1.9.1] - 2026-03-01

### Fixed
- Make Codex sandbox mode switching actually work (destroy + resume with new sandbox parameter)
- Fix 0-message session sandbox switch causing "no rollout found" error
- Always use last turn_context for codex session settings after sandbox mode changes
- Send sandbox mode in external format ("on"/"off") to clients instead of internal format
- Pass sandboxMode to navigation when resuming Codex sessions from session list

## [1.9.0] - 2026-02-28

### Added
- Add macOS Screen Recording permission check to doctor command
- Add macOS Keychain access check to doctor command
- Add Health Check section to README

## [1.8.0] - 2026-02-28

### Added
- Lazy loading, combined requests, and image caching for diff view

### Fixed
- Prevent server crash when starting a session with an invalid or inaccessible project path
- Prevent zombie session entries when session creation fails

## [1.7.0] - 2026-02-28

### Added
- Add doctor command for environment health checks
- Add image change support for git diff screen
- Display main repo branch name in worktree list

### Changed
- Relax diff image thresholds to 1MB auto-display / 5MB max and add env var config (`DIFF_IMAGE_AUTO_DISPLAY_KB`, `DIFF_IMAGE_MAX_SIZE_MB`)

## [1.6.1] - 2026-02-25

### Fixed
- Add timestamp to `user_input` history entries so client displays original send time
- Register uploaded images in imageStore and include image URLs in `user_input` history for session re-entry
- Remove flaky persist-and-reload test

## [1.6.0] - 2026-02-25

### Added
- Forward SDK `compact_boundary` events as `compacting` process status for auto compact visibility

## [1.5.3] - 2026-02-25

### Changed
- Optimize JSONL session parsing with head+tail partial file reads (16KB+8KB) and regex-based field extraction (6.6x speedup: 2507ms → 382ms)
- Optimize namedOnly session path to skip unnamed sessions early
- Parallelize Claude + Codex session loading with Promise.all
- Remove messageCount from session index entries to eliminate full-file scanning

## [1.5.2] - 2026-02-25

### Fixed
- Stabilize busy-path queue handling by deriving `input_ack.queued` and interrupt behavior from actual enqueue results
- Ensure busy-path logs are emitted consistently when input is queued and interrupted
- Resolve tool-result image paths relative to project root when CLI outputs project-relative absolute-like paths (e.g. `/images/...`)
- Fix gallery/image persistence failures caused by unresolved screenshot paths

## [1.5.1] - 2026-02-25

### Fixed
- Replace single-slot `pendingInput` with FIFO array queue to prevent message loss when multiple inputs arrive while the agent is busy
- Auto-interrupt the current agent turn when a new message is queued, so queued messages are picked up promptly instead of waiting for the turn to finish
- Add `queued` flag to `input_ack` response so the client can show a "queued" indicator
- Preserve queued messages across `interrupt()` calls instead of clearing them

## [1.5.0] - 2026-02-25

### Added
- Server-side filtering for `list_recent_sessions`: `provider`, `namedOnly`, and `searchQuery` parameters
- Search matches against session name, first/last prompt, and summary

## [1.4.1] - 2026-02-24

### Changed
- Recommend `npx @ccpocket/bridge@latest` to ensure users always run the latest version
- Updated launchd plist template, README, and in-app setup guide

## [1.4.0] - 2026-02-24

### Changed
- Replace `BRIDGE_HIDE_IP` with `BRIDGE_DEMO_MODE`: hides Tailscale IPs and omits API key from QR code deep links for safe video recording

## [1.3.0] - 2026-02-24

### Added
- Session archive functionality: hide historical sessions from the session list
- Archive store persists archived session IDs in `~/.ccpocket/archived-sessions.json`
- Codex `thread/archive` RPC called best-effort when archiving Codex sessions
- New WebSocket message: `archive_session` (client→server) / `archive_result` (server→client)

## [1.2.0] - 2026-02-24

### Added
- Privacy mode for push notifications: hides project names, session names, tool names, and message content
- Session name (rename) displayed in notification titles, with project name fallback
- Notification title format: `セッション名 (プロジェクト名)` when both are available

## [1.1.1] - 2026-02-23

### Fixed
- Persist renamed session name after CLI overwrites sessions-index.json on session end

## [1.1.0] - 2026-02-23

### Added
- Session rename support for Claude Code and Codex
- Fetch and display skills for Codex sessions
- Collaboration mode logging for Codex startup
- Tag-driven npm publish workflow via GitHub Actions (Trusted Publishing)

### Changed
- Unified mode system — removed ApprovalPolicy, simplified SandboxMode
- Codex: use native ApprovalPolicy and collaboration_mode API
- Extracted permission/sandbox mode mapping helpers

### Fixed
- Refresh Claude OAuth token for usage API
- Correctly map bypassPermissions in Codex session list
- Expose Codex collaborationMode as permissionMode in session list
- Emit synthetic tool_result after Codex approve/reject/answer
- Plan approval race condition

## [0.2.0] - 2026-02-22

### Added
- Prompt history backup & restore via Bridge Server
- `BRIDGE_HIDE_IP` option to mask IP addresses in QR code and logs
- Multiple image attachments per message support
- i18n push notifications with per-device locale (English/Japanese)
- ExitPlanMode special handling for push notifications
- Session-targeted push notification improvements with markdown code blocks

### Fixed
- Clear-context session switch and routing stability

### Changed
- Updated `@anthropic-ai/claude-agent-sdk` 0.2.29 → 0.2.50
- Updated `@openai/codex-sdk` 0.101.0 → 0.104.0

## [0.1.1] - 2025-06-17

### Changed
- Prepared metadata for public release and npm publish

## [0.1.0] - 2025-06-17

### Added
- Initial release
- WebSocket bridge between Claude Code CLI / Codex CLI and mobile devices
- Multi-session management
- Tool approval/rejection routing
- QR code connection with mDNS auto-discovery
- Push notifications via Firebase Cloud Messaging
- API key authentication support
