# Session titles

How a session gets the name shown in the session list, per agent.

| Agent | Source of the title | Who writes it |
| --- | --- | --- |
| Claude | `ai-title` lines in the session transcript | Claude Code itself |
| Antigravity | the conversation title `agy` reports | Antigravity itself |
| Codex | a name the Bridge asks Codex for after the first turn (`auto-rename.ts`), if the app's "Auto Rename (Codex)" switch is on | the Bridge |

A name the user gives a session always wins over these.

## Claude

Claude Code titles every session on its own, a few seconds after the first
prompt, and writes the title into the transcript
(`~/.claude/projects/<slug>/<sessionId>.jsonl`) as

```json
{"type":"ai-title","aiTitle":"…","sessionId":"…"}
```

It repeats the line through the transcript, so one sits near the end of the
file. The Agent SDK documents the behaviour on `Options.title` ("instead of
auto-generating one from the first user message") and returns the title from
`getSessionInfo()`. The stream does not announce it.

The Bridge reads these lines:

- **Session lists** (`sessions-index.ts`). `name` is the user's name
  (`custom-title`), or else Claude's title. Claude's title is looked for in
  the head and tail already read, then in a tail read that grows to 128KB.
- **Running sessions** (`session.ts`). While a session has no name, the Bridge
  looks the title up after assistant messages and at the end of a turn, and
  sets it as the session's name. `nameIsClaudeTitle` marks such a name.
- **Resumed sessions** (`loadAndSetSessionName`). The user's name, or else
  Claude's title.

Rules that follow from "Claude's title is not a name the user gave":

- It is never written back as a `custom-title`. `session_end` skips a name
  marked `nameIsClaudeTitle`.
- The "named only" filter of past-session lists counts only `custom-title`.
  A running session carries the title in `name`, as Antigravity sessions do.
- Clearing a name (`custom-title` `""`) shows Claude's title again.

`getSessionInfo()` is not used for this because its `customTitle` does not
tell a user's name from Claude's title, and the list code already reads the
transcript in bulk. The cost is a dependency on the `ai-title` line format. If
Claude Code changes it, sessions fall back to showing the first prompt.

A session has no title when Claude Code writes none: sessions started with a
slash command, sessions with `persistSession: false`, and some very short
prompts. These show the first prompt.

### What this replaced

Until Bridge 1.129.0 the Bridge named Claude sessions itself when the app's
"Auto Rename (Claude)" switch (default off) was on: after the first turn it
ran `claude -p` with a naming prompt and saved the answer as a `custom-title`.
That was removed because

- the name appeared only when the first turn ended, often minutes later;
- one attempt was made, and a failure (missing working directory, time-out,
  Bridge restart before the turn ended) left the session unnamed;
- every name cost an extra request on the session's own model, in a helper
  session that then had to be hidden from the lists;
- Claude Code already writes a title for every session.

### Compatibility

- **Old app, new Bridge.** `start` may still carry `autoRename: true` for a
  Claude session. The Bridge accepts and ignores it. The app's Claude switch
  has no effect.
- **New app, old Bridge.** The app sends `autoRename: false` for Claude, so an
  old Bridge names no Claude session. Claude's title appears after the Bridge
  is updated.
- **Old transcripts.** Names the old feature saved are `custom-title` lines
  and stay as they are. Its helper sessions are still hidden
  (`isAutoRenamePromptText`).
- The shared-state key `auto_rename.claude` is no longer read.
