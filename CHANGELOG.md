# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and this project adheres to [Semantic Versioning](https://semver.org/).

## [1.209.0] - 2026-12-05

### Changed

- Session list: the usage summary no longer shows the "Remaining" / "Used" label, which leaves more room for the windows. A window with 30% or less remaining shows its percentage in orange, and in red at 10% or less.
- Settings: the usage card uses the same colors as the session list summary: green, then orange and red as the remaining amount runs low.

## [1.208.0] - 2026-12-05

### Changed

- Session list: in the history list sorted by date, a card under a date header shows the time of its last update instead of repeating the date. Pinned cards and the view grouped by project still show the date.

## [1.207.0] - 2026-12-05

### Changed

- Claude sessions are named by the title Claude gives them. With Bridge 1.130.0 or later the title appears a few seconds after the first prompt, for every Claude session, and a name you give a session still wins.
- Removed the "Auto Rename (Claude)" setting. It had the Bridge generate a name with an extra Claude request after the first turn, which is no longer needed. On a Bridge older than 1.130.0, Claude sessions are no longer named automatically; update the Bridge to get the titles.

## [1.206.1] - 2026-12-05

### Fixed

- Updated Flutter to 3.50.2, which fixes a crash on Windows while images load during animations, slow rendering and freezes on Linux, and a crash on iOS when the app shuts down.

## [1.206.0] - 2026-12-05

### Added

- Logo: the Sozoro logo (three double rings) replaces the "Sozoro" text in the session list header. Its style is chosen in Settings > Appearance: Standard, Theme color or Mono.
- Session list: the header shows the name of the connected Mac or PC with the connection status below it, such as "Connected over LAN" or "Connected over Tailscale". While reconnecting, the status takes the place of the reconnect banner.
- Connections: each saved Mac or PC has an icon you choose when editing it: laptop, desktop or server.
- App icon: Supporters choose from four new icons of the rings (light or dark, theme color or mono). A previously selected Supporter icon moves to its closest new one.

### Changed

- The app says "Mac or PC" where it used to say "Bridge" or "machine" for the connection target. The connect screen is titled "Connect to your Mac or PC" and shows the logo on a laptop.
- iOS: "Try without connecting" moved to the bottom of the connect screen as small text.

## [1.205.0] - 2026-12-04

### Added

- Chat: the session title shows the project name on a second line. A session without a name says so in the title, like its card in the list.

### Changed

- Chat: the mode bar is one button. It shows the tool's mark, the model and the effort in the tool's color, with permission, sandbox and plan mode as icons, and opens one settings sheet. Permission, sandbox and plan mode are changed in that sheet, below the model settings.

## [1.204.0] - 2026-12-04

### Added

- Desktop: Up / Ctrl+P in an empty composer steps back through the project's prompts, and Down / Ctrl+N steps forward. Cmd+Shift+H (Ctrl+Shift+H) opens the prompt history, which now has a search field and opens as a floating palette over the chat. After you pick a prompt, the composer is focused with the caret at the end.
- Desktop: the permission mode pickers for Claude, Codex and Antigravity open as a keyboard palette. A number key picks an option at once, arrows or Ctrl+P/N move the selection, and Enter picks it.
- Desktop: adding a machine opens a sheet with one field that takes a pairing link, a Bridge URL or a bare address. An API key in the input is hidden, and the API key field appears only when the Bridge requires one. The full form is still available for SSH startup and for editing saved machines.
- Composer: the skill button is shown for Claude and Antigravity too.
- Chat: the tool's mark sits left of the model name in the mode bar, and the session title no longer takes the tool's color.
- Tooltips of controls that have a keyboard shortcut show its keys.

### Changed

- Session list: the recent sessions layout defaults to the list, and the remote git badge is on by default.
- Mac first-run screen: manual machine setup is a button right under the local Bridge card.
- The offline demo is offered on iOS only.

### Fixed

- A new Antigravity session shows the model, level and mode it was started with while the agent starts, instead of Default with no model.
- macOS: Prompt History and Permission Mode in the Session menu did nothing.
- macOS: the first launch showed a black window until the notification prompt was answered.
- The composer's trigger buttons open their completion list when the composer is not focused, and the skill list stays open before skills are reported.
- Holding Enter after picking a permission mode no longer confirms the restart.

## [1.203.0] - 2026-12-04

### Added

- Session messaging: when an agent reads another session's latest messages, the chat shows it as one line that opens that session. When an agent postpones its reply to another session, the chat shows that as one line too.

These need Bridge 1.129.0 or later.

## [1.202.0] - 2026-12-04

### Added

- Settings: "Session list usage items" under usage lets you choose which limits (5h, 1w and per-model) each tool shows in the session list header, with a preview at the width of the list. "Smart display" (on by default) keeps the previous rule of showing only 1w for a tool whose weekly limit is used up.
- Session list: the left edge of a running session card is lit in the color of its status.

### Changed

- Usage: tools in the session list header and the usage settings card now follow the tab order of the new session sheet. With the default order, Codex comes before Claude.
- Usage: once you customize the session list usage items, a tool that appears later is not shown in the header until you select it.

## [1.201.0] - 2026-12-04

### Added

- Git: a history button in the Git screen opens the commits of the project, newest first. Selecting a commit shows its message and diff.
- Files: text files can be edited from the file preview. Save with the button or Cmd/Ctrl+S. If the file was changed after you opened it (for example by an agent), you choose between reloading it and overwriting it.
- Settings: "AI settings files" under Agents lists the global settings of Claude Code and Codex (CLAUDE.md, settings.json, config.toml, AGENTS.md, skills, commands, hooks and more) and opens them in the editor. Credentials and history are never listed.

These features need Bridge 1.128.0 or later.

## [1.200.0] - 2026-12-03

### Added

- Settings: added "Pinned running sessions first" to move pinned sessions and sessions of pinned projects to the top of the running sessions list.

### Changed

- Session list: pinning a session or a project no longer moves running sessions to the top by default. Recent sessions keep their pinned section.
- iOS: the image attachment sheet now matches the look of the native paste control.

### Fixed

- Session cards: Claude model ids of any family are now shortened, so ids such as claude-fable-5-2 no longer appear in full.

## [1.199.3] - 2026-12-03

### Fixed

- macOS: fixed the release build so the Swift Package Manager change from 1.199.2 ships on macOS as well. 1.199.2 was not released for macOS.

## [1.199.2] - 2026-12-03

### Changed

- iOS / macOS: plugins are now integrated through Swift Package Manager instead of CocoaPods. The media player (media_kit) is pinned to an unreleased upstream commit that adds Swift Package Manager support, which also updates the bundled libmpv on Android.
- Local Bridge: the pairing QR code is now drawn by the app itself instead of the unmaintained qr_flutter package.

## [1.199.1] - 2026-12-03

### Fixed

- Session cards: idle status dots now render at full opacity, so sessions that were already stopped when the list opened no longer look dimmer than ones that stopped later.

## [1.199.0] - 2026-12-03

### Added

- Local Bridge: added a direct "Restart to update" action in Settings and the local Bridge screen when an update is available, with a confirmation dialog and a manual restart hint for unsupervised Bridges.
- Usage: added a visibility filter in Settings to choose which tools and quota groups appear in the session list and settings usage card.

### Changed

- Usage summary: unified the session list usage bar into a compact provider-icon layout regardless of how many providers are visible.

### Fixed

- Update check dialog: kept the loading spinner square instead of stretching horizontally.

## [1.198.0] - 2026-12-03

### Added

- Session cards: unnamed running and recent sessions now display a muted "No Name" label on the title row that opens the rename dialog when tapped.

### Changed

- Session cards: unified 1-line message previews across Claude, Codex, and Antigravity (including Antigravity recent sessions with Bridge v1.127.0+), flattened multiline prompts onto a single line, and removed duplicate-preview suppression for a consistent three-row layout.

## [1.197.0] - 2026-12-03

### Added

- Composer: highlight `@session` mentions in the message input alongside file mentions and commands.

### Changed

- Session cards: compact card layout for higher list density, with provider icons, shortened model and effort labels, unified headers, footer count badges, left-aligned status icons, and branch/mode labels removed.

### Fixed

- File downloads: aligned the permission error message with the allowed folders rule (`BRIDGE_ALLOWED_DIRS` and read-only allowed folders) instead of saying only the current project is allowed.

## [1.196.1] - 2026-12-02

### Changed

- New app icon for Sozoro: three glowing rings, like stepping stones, in the same orange and emerald as before. It also appears in notifications on Android.

## [1.196.0] - 2026-12-02

### Changed

- CC Pocket is now Sozoro. The app name, website ([sozoro.k9i.app](https://sozoro.k9i.app)), Bridge package (`sozoro-bridge`) and GitHub repository (K9i-0/sozoro) use the new name. Your settings, saved machines, sessions and supporter status stay as they are, and existing Bridge setups keep working without changes.
- macOS: the app is now `Sozoro.app`. If you update from inside the app, it keeps its current file name in Applications until you reinstall from the DMG.
- Bridge commands shown in the app use `sozoro-bridge` (for example `npx sozoro-bridge@1 setup`). The update hint covers Bridges installed under the old name too.

### Added

- Connection links starting with `sozoro://` open the app, in addition to `ccpocket://`.

## [1.195.1] - 2026-12-02

### Changed

- Usage card: Antigravity now has a heading above its quota groups like the other providers, its second group reads "Claude·GPT", and the plan, sign-in and CLI version lines are gone.
- Prompt history: removed the card that offered to overwrite the Bridge's history with the app's old local history.

### Fixed

- Chat scrolling: text you are reading away from the latest message now stays where it is while an answer streams, including while a finger is on the screen or a fling is running, when the answer is committed or a tool call starts, and when the composer changes height. Following the output at the bottom is unchanged.
- Usage card: the "Claude·GPT" label no longer overflows.

## [1.195.0] - 2026-12-02

### Added

- Desktop: "Save to file" button in the image viewers (generated images, chat attachments, gallery and diff images) opens a save dialog, so images can be downloaded on macOS, Windows and Linux.
- macOS: "Show in Finder" button in the generated image preview for images that have a file path on this Mac (images embedded by the agent, Codex and Antigravity image generation). Files outside the folders the Bridge allows, such as Codex's own image folder, need that folder added to "Folders allowed for viewing only"; the app now says so instead of showing a generic error.

### Fixed

- Generated images: when one result holds several images, each preview now shows its own saved path instead of the first image's.

## [1.194.0] - 2026-12-01

### Changed

- Bridge on this Mac: merged into the "Connection & Bridge" settings view on macOS when connected to this Mac (staying a separate page when connected to another machine's Bridge).
- Live Bridge settings: saving Bridge settings now applies supported options without restarting the Bridge (requires Bridge 1.125.0 or later) and shows whether changes took effect immediately or still need a restart.

### Fixed

- Push notification navigation: tapping a notification for a session not yet open on the device now retries immediately after a reconnect instead of failing when the socket drops during lookup, and falls back to the provider session ID when the Bridge's runtime ID is no longer available (e.g., after a Bridge restart; permission and goal notifications require Bridge 1.125.0 or later).

## [1.193.0] - 2026-12-01

### Added

- Experimental: session messaging (needs Bridge 1.124.0 or later with the feature turned on; it is off by default). The agents of sessions running in the same project can send each other messages, across Claude, Codex and Antigravity.
  - A message from another session appears as a card with its sender (message, notice, reply or "no reply"), on the agents' side of the chat. Tap the header to open the sending session.
  - A message your agent sent appears as a "Sent to …" card instead of a raw tool call, and stays visible with the recommended display mode (it is part of the "subagents" category).
  - Type `@` in the composer to name another session of the project; your agent addresses it.
  - Messages waiting for a busy session are listed above the composer and counted on the session card, and can be discarded.
  - On macOS, turn the feature on under Bridge on this Mac → Settings → Agents → "Session messaging (experimental)".
- Antigravity: the five-hour and weekly plan usage is shown again in Settings and the session list (needs Bridge 1.124.0 or later).

## [1.192.1] - 2026-12-01

### Changed

- Updated dependencies: `flutter_secure_storage` 11.2.0, `share_plus` 13.3.1, `package_info_plus` 10.2.2, `pdfrx` 3.2.0, `dartssh2` 4.2.0, `flutter_scene` 0.24.6, `flutter_bloc` 9.1.2, and `flutter_svg` 2.5.1.

## [1.192.0] - 2026-11-29

### Added

- Onboarding & pairing: added a "Connect from copied link" action on mobile and in the setup guide so users who copy a pairing link on Mac can connect in one tap via Universal Clipboard.
- Official docs links: added locale-aware links to the new official documentation and troubleshooting guides on `ccpocket.k9i.app` in the setup guide, Settings, and the unreachable-server dialog.

### Changed

- First-run onboarding: redesigned the initial connect screens on mobile and macOS to guide first-time users directly to setting up a host or starting the built-in Mac Bridge, and localized the "Add Machine" label across all supported languages.
- Setup guide: streamlined the mobile setup guide from 4 steps to 3, made "Send to Mac (AirDrop, etc.)" the primary action on the Mac setup card, moved Homebrew and manual/SSH details into expandable sections, and placed QR scan and clipboard connect actions directly on the final step.
- Bridge on this Mac: first-time runs now expand the pairing QR code automatically once started, highlight "Connect on this Mac", offer the official Node.js installer link alongside Homebrew, and keep optional macOS permissions tucked behind an expandable section.
- Server unreachable dialog: updated troubleshooting steps to cover both macOS app users ("Bridge on this Mac") and CLI users, with quick links to the setup guide and official troubleshooting docs.
- App links & macOS updates: updated install/download links and the macOS Sparkle update feed to `ccpocket.k9i.app`.

## [1.191.1] - 2026-11-28

### Fixed

- Bridge on this Mac: restarting the Bridge within a few minutes of a new Bridge release no longer leaves it failing to start and then running in safe mode with the saved settings ignored (which, for example, turned Claude subscription login off until the next restart). The app now refreshes npm's package data and retries, and when the Bridge cannot be downloaded it says so instead of treating it as a crash.

## [1.191.0] - 2026-11-28

### Changed

- Notices: short messages such as "Copied" and error notices now appear as a small frosted pill under the app bar instead of a snackbar at the bottom, so they no longer cover the chat input, the approval bar or bottom sheets. They stay visible above sheets and dialogs, and a tap or an upward swipe dismisses them.

### Fixed

- Chat: tapping a file link in an answer that is still streaming now opens the file preview. It used to report that the file could not be previewed until the answer finished.
- Bridge updates: after a Bridge is updated by restarting it, "Update available" now clears as soon as the app reconnects instead of staying until the next status check.
- Bridge updates: in the desktop app that hosts the Bridge, an older Bridge that does not report how it was started is now pointed to "Bridge on this Mac" instead of the SSH setup message.

## [1.190.1] - 2026-11-27

### Changed

- Markdown rendering: the `markdown_kit` renderer is now a published package ([pub.dev](https://pub.dev/packages/markdown_kit), [K9i-0/markdown_kit](https://github.com/K9i-0/markdown_kit)) and the app uses version 1.0.0 from there instead of a copy inside this repository.

### Fixed

- Desktop text selection: pressing the mouse beside the text of a message (past the end of a short line, or in the indent of a list) and dragging now starts a selection at the nearest character, instead of clearing the selection and ignoring the drag.

## [1.190.0] - 2026-11-27

### Added

- Bridge updates: a Bridge that the CC Pocket desktop app runs on a Mac is now pointed to that app. Settings shows that restarting it from "Bridge on this Mac" installs the latest version, with the steps one tap away, instead of offering the SSH update or the `setup` command, which would start a second Bridge on the same port. On the Mac that hosts the Bridge, the row opens "Bridge on this Mac" directly. Detection needs Bridge 1.123.0 or later.

### Changed

- Bridge updates: for a Bridge on a Mac that does not report how it was started, the update setup instructions now begin with a note that they do not apply when the desktop app runs the Bridge.

### Fixed

- SSH start, stop and update no longer act on the `setup` service when the desktop app runs the Bridge on that Mac: they report where to manage it instead of failing with a setup message or claiming a stop that did not happen. "Stop Server" is hidden for such a Bridge.

## [1.189.1] - 2026-11-27

### Fixed

- Antigravity: stopped requesting CLI plan quota refreshes (`agy -p /usage`) and updated the Usage settings note to direct users to check remaining plan limits in Antigravity, while keeping per-session context usage and account details.

## [1.189.0] - 2026-11-27

### Added

- Math rendering (preview): LaTeX written as `\(...\)` and `\[...\]` in chat messages is now typeset as mathematical notation, including fractions, integrals, sums, roots, and matrices. A formula that cannot be typeset, or a display formula that is still streaming, keeps the previous plain-text rendering. `$...$` is not treated as math, so prices are left alone. This relies on a third-party library that is no longer actively maintained, so it is offered as a preview and may be removed without notice if it stops working with a future update (#238).

## [1.188.0] - 2026-11-27

### Added

- Stopping a session from the session list now asks for confirmation when the session is still working, waiting for your input, or has background tasks running. Idle sessions stop immediately as before.

### Changed

- Gallery moved into Settings as its own category; the gallery button is gone from the session list header and the bridge menu.
- Running sessions: the stop button in the session card header is now always tinted red so it is easier to find.
- Session cards, the answered-question bubble in chat, and the tool suggestion card now share the same colors and layout as the chat approval UI.

### Fixed

- Thinking bubbles no longer show empty space at the bottom when the thinking text ends with blank lines.

## [1.187.1] - 2026-11-27

### Fixed

- Android: the app crashed immediately on launch in 1.186.1 and 1.187.0 because of a leftover declaration for a clipboard component that had been removed. The declaration is gone and the app starts normally again.

## [1.187.0] - 2026-11-26

### Changed

- Markdown rendering: the `markdown_kit` renderer now has a deliberate public API and a proper code-highlighting extension point, which chat code blocks use; tables always sit in a horizontal scroller that stays inert when the table fits.
- Housekeeping: removed the Reflex prototype, Voice Lab, the old macOS menubar app, and other unused code and scripts.

### Fixed

- Text selection: long-pressing in the space between lines of a paragraph now starts a selection instead of doing nothing.
- Text selection: content switched to non-selectable is no longer included in "Select all".
- Collapsible `<details>` sections keep their open state per screen instead of sharing it across the whole app.
- Usage page: the full-size usage bars (including the two-pane desktop layout) now show the expected-usage marker.

## [1.186.1] - 2026-11-26

### Changed

- Typography: the interface now uses each platform's system font instead of bundled web fonts; code keeps its monospace font.
- Image viewing: chat images, generated images, the gallery, and file previews share one zoom viewer (pinch, double-tap to 2.5x, pan) backed by a new on-disk image cache.
- Image paste and drag & drop: rebuilt on each platform's native clipboard and drop APIs. Dropping image files and pasting copied images are supported; images dragged straight out of a browser on Windows and Linux, and promise-only drags on macOS (for example from Photos), are not accepted yet.
- Syntax highlighting: chat code blocks and file previews now use a single highlighter.
- Lighter app: replaced a number of third-party packages (logging, skeleton loading, page indicators, scroll-to-message, UUIDs) with small built-in implementations; the debug log viewer was rebuilt with search, level filters, copy, and share.

### Fixed

- Chat code blocks: restored syntax highlighting, which had been rendering in a single color since 1.186.0.

## [1.186.0] - 2026-11-26

### Added

- Recent session filter persistence: period presets and custom date ranges, date field (modified/created), pinned-only, and content search settings now persist locally across app restarts and reconnects, with project selections stored per Bridge target so switching machines keeps each machine's selection separate while search keywords reset on restart.
- New `markdown_kit` renderer & selection engine: migrated chat markdown views and user bubbles to a dedicated package with model-anchored cross-block text selection, "Copy as Markdown" preserving nested list/table structure, screen-reader links, RTL/mixed-text selection, and streaming-safe rendering.

### Changed

- Swarm coordinator icon: replaced the generic hub icon for the Swarm coordinator with a dedicated octopus SVG icon.
- Recent session filter bar: content search without a keyword and the created-date field without a period no longer show as active "Advanced" or "Clear" chips until paired with a keyword or period.
- Rendering performance: stabilized `AppColors` equality, isolated activity bar updates, and guarded unnecessary focus changes.

## [1.185.0] - 2026-11-26

### Added

- macOS permissions for the Bridge on this Mac: the Bridge screen now lists running in the background, Full Disk Access, Screen Recording, and Local Network with what each is for, its current state, and a button that opens the matching System Settings page. The list is shown once right after the Bridge is first started while Full Disk Access is missing, and stays at the top of the screen while a permission that matters is off.
- Common view-only folders: the folder editor suggests the temporary folder and the Antigravity artifacts folder, each with the reason agents use it, as one-tap additions.

### Changed

- Bridge settings descriptions: every setting of the Bridge on this Mac now shows a short explanation under its title and in its editor.
- Folder editor: adding a folder is now a labelled "Choose folder…" button plus a path field with an "Add" button, and the view-only folder list can be emptied.

## [1.184.1] - 2026-11-25

### Changed

- Theme, provider colors & code blocks: refined light and dark surface hierarchy, updated the Codex accent to an emerald palette harmonized with Claude and Antigravity, and streamlined markdown code block headers and inline code styling.
- Chat & transcript cards: simplified thinking, tool result, inline diff, task checklist, system, result, and context compaction cards to reduce visual noise and improve readability.
- Approval controls: redesigned the chat approval bar, permission request bubbles, question prompt options, and session-list approval cards with calmer neutral surfaces and clearer action hierarchy.
- Composer, session list & settings: refined the message input bar, running/recent session cards, section headers, new-session sheet CTA, and settings status cards and tiles.

## [1.184.0] - 2026-11-25

### Changed

- Swarm worker icons: replaced the generic robot icon for numbered Antigravity Swarm workers with 8 fixed monochrome creature silhouettes (shark, turtle, flamingo, bat, cat, dino, fox, hedgehog) paired 1:1 with the worker color palette across board posts, detail sheets, and the background tasks bar/sheet.
- Swarm mentions & light theme palette: added member icons inline beside `@agent` target mentions without outline boxes, and brightened the light-mode worker text and icon colors for clearer contrast and livelier readability.

## [1.183.0] - 2026-11-25

### Added

- Display mode presets & per-category customization: Settings now includes a dedicated Display mode screen with three presets (**All**, **Recommended**, **Custom**) and individual toggles for Tasks / TODO, Thinking, Subagents & Swarm, Code edits & diffs, Other tool calls, and Tool outputs & screenshots. Toggling any item switches to Custom automatically, and presets animate all toggles together.
- Bridge `performance_mode_v2` sync: per-category filter preferences reduce network traffic directly on Bridge 1.122.0+, including keeping Tasks/TODO (`TodoWrite` / Antigravity `update_steps`, Codex `UpdatePlan`, Claude `TaskCreate`/`TaskUpdate`) and subagent summaries in the Recommended preset, and suppressing `thinking_delta` streams when Thinking is turned off.

### Fixed

- Desktop Settings: fixed a `PageStorage` scroll crash in the host tools checklist, improved the "Check for Updates…" dialog, and fixed the two-pane Usage view layout.

## [1.182.0] - 2026-11-25

### Added

- macOS: native menu bar integration. `Settings…` (`⌘,`), `Bridge on this Mac…` (`⇧⌘,`), `Check for Updates…`, and full `File`, `View`, `Session`, and `Help` menus now work alongside the native `Edit` and `Window` menus, with localized labels and dynamic state.
- Desktop: global keyboard shortcuts work regardless of which pane has focus — including `⌘,` (Settings), `⇧⌘,` (Local Bridge), `⌘N` (New Session), `⌘K` (Quick Search), `⌘W` (smart close), `⌘\` (Toggle Sidebar), `⇧⌘G`/`⇧⌘E`/`⇧⌘I` (Git/Explorer/Gallery panes), `⌘R` (Refresh), `⌘+`/`⌘-`/`⌘0` (Zoom), `⌘1`–`⌘9` (switch sessions), `⌘.` (Stop), `⇧⌘P` (Permission Mode), and `⌘/` (Keyboard Shortcuts cheatsheet).
- Desktop: unified two-pane Settings with "Bridge on this Mac" inline on macOS, an editable "Connected Bridge" section (diagnostics, transport, `allowedDirs`, host tools checklist, reconnect/copy URL/switch actions, and loopback badge), a Keyboard Shortcuts section, and a manual "Check for Updates…" action in About.
- macOS & Desktop: window size/position persistence, minimum window size, Dock icon reopen when the window is closed, window title and Dock badge sync, collapsible and drag-resizable persisted sidebar, macOS-friendly hover scrollbars, right-click context menus for saved machines and project headers, and desktop shortcut tooltips.

### Fixed

- Desktop composer: partial text selection over `/skill`, `$skill`, and `@file` tokens is now clearly visible, Japanese IME composing underlines and `Ctrl+K`/`Ctrl+D` conversions are preserved, completion overlays no longer block drag-selection or `Shift+Up`/`Down`, multiline markdown list paste is no longer mutated, `⌘V` preserves `⌘Z` Undo and image+text clipboards, and scrolling chat history no longer unfocuses the input bar.
- Markdown, code blocks, diffs, and logs: drag-selection and `⌘A` now cross seamlessly between prose and fenced code blocks without copying language labels; unified text selection across Plan, Result, Swarm, Streaming, File Peek, GitHub, Changelog, and error/tool cards; separated line numbers in File Peek so partial copy never includes line numbers; enabled multi-line selection in local Bridge logs and desktop diff views; and prevented bubble right-click menus from overriding selected text.

## [1.181.0] - 2026-11-24

### Added

- Antigravity sessions: the step checklist (agy 1.5.16) is shown as a task list, with their own icons for skipped and failed steps. Requires Bridge 1.121.0.
- Antigravity sessions: the plan the Orchestrator hands to its executor is shown as a plan card. Requires Bridge 1.121.0.

## [1.180.1] - 2026-11-24

### Changed

- Updated dependencies: the PDF viewer (pdfrx 3.1), Firebase (firebase_core 5.2, firebase_messaging 17.1), RevenueCat (purchases_flutter 11.0.4), duo_kit 0.2.0, flutter_svg 2.5 and others.

## [1.180.0] - 2026-11-23

### Changed

- The setup guide is redesigned and shorter, with a flow for each platform. On a phone it has four steps: it recommends CC Pocket for macOS as the easiest way to set up a Mac (download page or Homebrew, with "Send to Mac" to pass the link along), keeps the terminal steps for Linux, Windows and the CLI on a second tab, and the last page opens the QR scanner directly. On macOS it has three steps around "Bridge on this Mac". On Linux and Windows it has three steps around starting the Bridge in a terminal.
- The setup guide now covers Antigravity alongside Codex and Claude, states the Node.js 22.19+ requirement, and folds the Tailscale and auto-start instructions into the setup pages instead of separate ones.
- The setup guide is easier to read in dark mode.

## [1.179.1] - 2026-11-23

### Changed

- macOS: the app is now built for Apple silicon only. Intel Macs are no longer supported; 1.179.0 is the last version that runs on them, and the updater does not offer newer versions there. The download is about half the size.
- macOS: "Bridge on this Mac" opens beside the session list when it is opened from the disconnected screen, instead of covering the window.

### Fixed

- Settings showed the API key as part of the connection address ("ws://…?token=…") after connecting through a pairing link or "Connect from this app". The address is now shown without it.
- macOS: "Connect from this app" added a second machine ("127.0.0.1") when the same Bridge was already saved as "localhost".

## [1.179.0] - 2026-11-23

### Added

- macOS: "Bridge on this Mac". The app can start the Bridge on the Mac it runs on, and manage it: status and restart, the pairing QR code for your phone, the tools CC Pocket relies on (Node.js, Git, Claude Code, Codex, Antigravity, GitHub CLI, Tailscale) with install commands and a re-check, every Bridge setting that used to need environment variables, and recent logs. A Bridge started from the app keeps running after the app is closed and starts at login; it runs on your own Node.js. Open it from the disconnected screen, from Settings, or from the setup guide. Managing a Bridge needs Bridge 1.120.0; starting it from the app needs macOS 13.
- macOS: "Connect from this app" on that screen pairs the app with the local Bridge without a terminal command, and the "Bridge requires authentication" card links to it for a Bridge on the same Mac.
- macOS: the setup guide starts the Bridge from the app instead of showing the terminal and auto-start pages. On other platforms the guide mentions that the Mac app can do this.

## [1.178.0] - 2026-11-22

### Added

- Antigravity swarms: each worker now has its own colour, in the order the workers joined. It is used on the worker's posts, on the member a post is addressed to, in the Swarm bar and in the worker list. There are eight colours; from the ninth worker on they repeat. Needs Bridge 1.119.0; with an older Bridge workers keep the single colour.
- Performance mode keeps a swarm's conversation: board posts and the brief each worker is given stay in the chat. Needs Bridge 1.119.0.

### Changed

- Handing a session over to another agent keeps the permission mode where the other agent has the same one: auto stays auto (Claude auto, Codex Auto Review, Antigravity auto), and default, full access and accept edits carry over the same way. Where there is no such mode, the new session starts in the mode you last started that agent with. The model and effort also come from your last start settings for that agent. Needs Bridge 1.119.0.

### Fixed

- A Claude session in auto mode handed over to Antigravity started in default mode.

## [1.177.0] - 2026-11-22

### Added

- Hand a session over to another agent: the chat menu offers "Hand off to …" for each of the other agents (Claude Code, Codex, Antigravity). After a confirmation with an optional instruction, the current agent writes a handoff note, the other agent continues the task in the same directory, and the chat switches to the new session. Needs Bridge 1.118.0.

### Changed

- Opening a notification or a session link no longer leaves the screen you are on while the session is looked up: the progress is shown over the current screen.

### Fixed

- Opening a notification for a session that is no longer available showed a full-screen error that had to be closed. You now stay on the screen you were on and a message at the bottom tells you the session is unavailable.

## [1.176.0] - 2026-11-22

### Added

- Pinned sessions and pinned projects are now shared between your devices through the Bridge: pin on the phone and it is pinned on the Mac at once. The first device that connects with pins of its own brings them to the Bridge; pins that only existed on other devices are replaced by the Bridge's. Needs Bridge 1.117.0.
- These are now shared between your devices through the Bridge as well, instead of being kept per device. Needs Bridge 1.117.0.
  - The Claude settings of each session, used when you resume it on another device.
  - Read marks: a session you opened on one device is no longer shown as unread on another.
  - The Codex profile chosen for each project.
  - Recently used additional writable directories, and the parent directory for new projects.
  - The options the new-session sheet starts with, and the auto-rename switches. These no longer differ per device.
- What a device had stored is brought to the Bridge the first time it connects; where the Bridge already has a value, the Bridge's is used. With an older Bridge everything stays on the device as before.

## [1.175.0] - 2026-11-22

### Added

- Antigravity swarms: board posts are now compact cards showing the poster, who the post is addressed to, its number and time, and a two-line preview. Tap a card to expand it in place; an expanded card can be copied or opened as a full-text sheet where text can be selected and file links opened.
- Antigravity swarms: when only swarm workers are running, the bar above the input reads `Swarm (N)` with the worker's name and what it is doing, and opens a list of all workers that tells busy workers from waiting ones.
- Antigravity swarms: the agent count on session cards stays in step with the swarm while it is active. Needs Bridge 1.116.0.

### Fixed

- Antigravity: a prompt you just sent no longer appears above agent output that arrived before the Bridge acknowledged it (flushed output, a turn the agent started on its own, swarm board posts). It now settles below them.

## [1.174.1] - 2026-11-22

### Fixed

- Codex session menu: Rename, Screenshot and Gallery are now shown in the app's language instead of always in English.

### Changed

- Internal restructuring with no intended change in behaviour: the session card, the new session sheet and the code shared by the Claude and Codex session screens are split into smaller files.

## [1.174.0] - 2026-11-21

### Added

- Antigravity swarms (`/swarm`): posts on the swarm's board appear in the chat as cards with the poster's name, approval requests say which swarm worker is asking, and busy workers show in the background task bar. Needs Bridge 1.115.0, which also keeps swarms from stalling on approvals that never arrived.

## [1.173.2] - 2026-11-21

### Fixed

- List editing in the message input: numbering now continues after a code block indented under a list item (`2.`, `3.` instead of restarting at `1.`), also when leaving an empty nested item.
- Diff viewer: file paths that contain spaces no longer end with a stray tab.
- Diff viewer: paths are read correctly when only one side of a `diff --git` line is quoted, and backslashes in unquoted paths (`C:\work\new.txt`) are kept.
- Diff viewer: a removed line starting with `-- ` followed by an added line starting with `++ ` (for example SQL comments) no longer splits one file into two.

## [1.173.1] - 2026-11-21

### Fixed

- Settings now recognizes the connected machine when the Bridge is reached through the built-in SSH tunnel, so Notifications (push notifications) and the other per-machine entries appear again. (#359, thanks @hustneverland)
- Bridge connections through the SSH tunnel now recover by themselves after a network change (Wi-Fi to cellular, sleep): the tunnel reconnects the jump host and keeps its local port, so the automatic reconnect succeeds without a manual disconnect. (#361, thanks @hustneverland)
- A connect that overlapped a health check on an SSH-tunnelled machine without a stored SSH password now still asks for the password instead of failing with "Password required".

## [1.173.0] - 2026-11-21

### Added

- "Visible models" setting: choose which models appear in the model pickers for each agent. Selecting all shows every available model.
- "Model picker style" setting: open the model list as a "Sheet" or as a "Menu" that opens in place without another bottom sheet.
- Antigravity thinking level is now a slider, in the same quick (slider) and advanced (rows) layout as the Claude and Codex settings.

### Changed

- Performance mode now keeps thinking blocks and assistant images (generated images and images embedded in assistant messages) while still hiding other tool details. Needs Bridge 1.114.0 or newer for the full effect; an older Bridge still strips them before they reach the app.
- The app now expects Bridge 1.114.0 and offers the update when connected to an older Bridge.

## [1.172.0] - 2026-11-20

### Changed

- Antigravity is no longer a preview. The preview badge and note are gone from the new session sheet, and the "Enabled agents" setting no longer calls it a preview. It still needs the Antigravity CLI (`agy`) on the Bridge machine and Bridge 1.113.1 or newer.
- Store listing, screenshots, README and the install page now present Antigravity next to Codex and Claude.

## [1.171.1] - 2026-11-20

### Changed

- The app now expects Bridge 1.113.1 (which adds prefix-based session command grants and resume grant persistence for Antigravity, plus pre-input output flushing).

### Fixed

- Cleared lingering streaming state when sending a new message from idle or receiving an idle/starting history snapshot so prior agent output never appears below newly sent prompts.
- Preserved unsequenced initial history entries ahead of newly sequenced user inputs when merging history deltas in `SessionRuntimeStore`.

## [1.171.0] - 2026-11-20

### Added

- Claude and Codex live activity bar parity (with Bridge 1.113.0 or newer): surfaces tool JSON preparation hints before tool calls commit, elapsed seconds during long tool runs, classifier `task_summary` phrases, foreground/background subagent progress summaries, redacted thinking token progress, and Codex MCP tool progress.
- Claude Session Recap card (`recap:`) displaying `away_summary` recaps from session history and live `/recap` command output.
- Richer activity bar labels for Codex commands, MCP tools (`mcp:server/tool`), `Grep`, `Glob`, `WebSearch`, `TodoWrite`, `ImageGeneration`, and subagents.

### Changed

- The app now expects Bridge 1.113.0 and offers the update when connected to an older Bridge.
- Background task bars and sheets display live progress summaries and active tool names when reported by Bridge.

### Fixed

- Cleared streaming thinking buffers when an assistant tool-use turn commits without text deltas, as well as on turn results and idle transitions, preventing duplicate `ThinkingBubble` widgets and suppressed activity bars.
- Ignored notification-only `UpdatePlan` entries, terminal-status history tool entries, and superseded turns when determining the active tool for the activity bar.

## [1.170.0] - 2026-11-20

### Added

- Live agent activity bar at the bottom of the chat (`Thinking...`, `Running: ...`, `Editing <file>...`, `Reading <file>...`) and live `ThinkingBubble` streaming with a 2-line preview while the agent thinks.
- Antigravity (preview), with Bridge 1.112.0 or newer:
  - Image generation through the `image-generator` subagent (Nano Banana) appears as an `ImageGeneration` card, shows as a background agent while running, and saves to the gallery.
  - Context compaction (`/compact` and automatic compaction) shows a boundary card with "View earlier messages", and full transcripts can be read past the 100-message window or before compaction.
  - Recent sessions can be pinned, filtered by project/period/named/pinned, and opened from session links.
  - Thinking token counts appear in the usage bar and turn result chips, and file edits show inline colored unified diffs.

### Changed

- The app now expects Bridge 1.112.0 and offers the update when connected to an older Bridge.
- Antigravity (preview): resuming a session keeps its approval mode (including Bypass), worktree, extra folders and project assignment, shows context usage right away on load, and labels session-scoped approval as "Allow for session".
- The usage bar above the chat scrolls horizontally on narrow screens instead of clipping long token and context counts, and redundant `Read Done` result rows are hidden.

### Fixed

- Antigravity (preview): switching to a model without thinking levels clears the previous thinking level, rejecting a plan keeps Plan mode active, and replayed or transcript `FileChange` diffs no longer render twice.

## [1.169.0] - 2026-11-20

### Added

- Settings: Antigravity (preview) is picked like the other agents. "Enabled agents" is now one selector where Codex, Claude and Antigravity are each switched on or off, so Antigravity can be used alone or next to a single agent. The separate "Show Antigravity for new sessions" switch is gone, and the tab sheet only orders the enabled agents. If you had a single agent enabled, Antigravity stays off until you turn it on.
- Agent marks for Claude, Codex and Antigravity in the new session sheet, the usage summary and settings.
- With Bridge 1.111.0, timers and commands an Antigravity session leaves running appear as background tasks.

### Changed

- The app now expects Bridge 1.111.0 and offers the update when connected to an older Bridge.

### Fixed

- Recent sessions no longer show as empty right after connecting. A list request queued while connecting was sent after a newer one and its answer was ignored, which left the list empty until a manual refresh.

## [1.168.0] - 2026-11-19

### Added

- Antigravity (preview) sessions, with Bridge 1.110.0 or newer, now work much like Claude and Codex sessions:
  - The new session sheet offers the model, its thinking level, the approval modes your account has (Auto and Bypass included) and extra folders. It starts on Auto and the account's default model, like the `agy` CLI, and remembers your choices.
  - Questions from the agent appear as a form, and a plan written in plan mode can be approved or sent back with changes.
  - "Always allow" for a command or for file edits, and the choice between steering and queueing a message sent during a turn.
  - Usage: the bar above the chat shows time, tokens and the context window; session cards show the model with its level and the context share; the settings usage card shows the 5-hour and weekly plan limits per model group, and the session list header shows the Gemini group.
  - The model chip shows the model with its thinking level and switches both.
  - Recent Antigravity conversations can be renamed.
  - Settings: show or hide the Antigravity tab and order it with the other tabs; the plan, sign-in method and CLI version are shown with the usage.
  - Help for the sign-in and missing-CLI errors.

### Changed

- The app now expects Bridge 1.110.0 and offers the update when connected to an older Bridge.
- With three agents, the usage summary in the session list header shows agent icons instead of names so it stays on one line.

## [1.167.0] - 2026-11-19

### Added

- Preview: Google Antigravity sessions. When the Antigravity CLI (`agy`) is installed on the Bridge machine (Bridge 1.109.0 or newer), the new session sheet shows an Antigravity tab. Start and resume conversations, approve file edits and commands, switch the model and mode from the chat screen, attach images, and filter recent sessions by Antigravity. Rewind, fork, message editing, pinning and usage display are not available for these sessions yet. See "Preview: Antigravity" in the README for setup and the notes on Google's terms.

### Changed

- The app now expects Bridge 1.109.0 and offers the update when connected to an older Bridge.

### Fixed

- A pending approval could disappear from the chat screen when a session update arrived just before the session switched to waiting for approval. The approval bar now comes back as soon as the session reports that it is waiting.
- App icon colors are kept under the `material_ui` compatibility bridge.

## [1.166.0] - 2026-11-17

### Removed

- mDNS auto-discovery of Bridge Servers on the local network, along with its entry in the setup guide. Discovered servers were never actually listed, so nothing that worked is lost. Connect with the QR code, a saved machine, a manual URL, or Tailscale.

### Changed

- Updated dependencies: `flutter_local_notifications` 22.3.3 (includes a fix for notification errors on iOS 27 when permission is not granted) and `cupertino_icons` 2.0.0.
- The app now expects Bridge 1.108.0 and offers the update when connected to an older Bridge.

## [1.165.1] - 2026-11-17

### Fixed

- Android: returning to the app from the background could show the loading skeleton for 10 seconds or more before the session list appeared. The app now reconnects to the Bridge immediately on resume instead of waiting for a connection attempt that started in the background to time out.

## [1.165.0] - 2026-11-16

### Added

- The chat menu (⋯) in Claude and Codex sessions now has an Issues / PRs entry, so you can open the screen for the current session at any time, not only from an empty chat.

## [1.164.1] - 2026-11-16

### Changed

- The Issues / PRs entry in an empty chat is now a quieter "Start from an Issue / PR" text button, since starting from an Issue or PR is optional.

## [1.164.0] - 2026-11-16

### Added

- Issues / PRs screen: browse a project's open GitHub Issues and pull requests without leaving the app. Pull requests show a Draft badge, a dependabot marker, and their CI state. You can filter by label, hide drafts, or show only dependabot PRs, and tap an item to read its body and recent comments.
- Select Issues and PRs with the circle on each row. They appear above the chat input, and sending a message adds their GitHub URLs after your text, so you can pair them with any instruction or skill, for example `/triage`. "Select all" skips drafts.
- An empty chat shows an "Open Issues / PRs" button. You can also open the screen from a recent session's long-press menu or a project group header. That starts a new empty session and opens the screen in it; nothing is sent until you send a message.
- Requires Bridge 1.107.0 or later and the GitHub CLI (`gh`) signed in on the Bridge host. An older Bridge shows update guidance inside the screen.

## [1.163.3] - 2026-11-15

### Changed

- Updated the RevenueCat SDK (`purchases_flutter` 11), which moves Android purchases to Google Play Billing Library 9.
- The Bridge update banner now expects Bridge 1.106.3, which includes security fixes in its HTTP client.

## [1.163.2] - 2026-11-14

### Changed

- Built with Flutter 3.50. On iOS, touch input reaches the app about one frame sooner.
- Over-the-air patches are no longer used, so every update now arrives through the store or a new download. The update track option is gone from the debug screen, and the version row in Settings no longer shows a patch number.

## [1.163.1] - 2026-11-12

### Fixed

- Tapping a recent session that the Bridge refuses to resume no longer looks like a dead tap. The session list shows why, including which folder to add to `BRIDGE_ALLOWED_DIRS` when the project is outside the allowed folders. ([#324](https://github.com/K9i-0/ccpocket/issues/324))
- Windows: added an opt-in switch for a Flutter engine crash (`flutter_windows.dll` access violation in the accessibility bridge, [flutter/flutter#175041](https://github.com/flutter/flutter/issues/175041)) that can close the app shortly after launch when input methods, screenshot tools, or remote-desktop agents query the window. Set the environment variable `CCPOCKET_DISABLE_ACCESSIBILITY=1` before starting CC Pocket to keep the accessibility bridge off. Screen readers cannot read the app while it is set; the default behavior is unchanged. Thanks to @hustneverland. ([#325](https://github.com/K9i-0/ccpocket/issues/325))

## [1.163.0] - 2026-11-11

### Added

- Tapping the "Running in background" bar lists the running background tasks and subagents with their names and kinds. The list follows the session while it is open.
- Tapping the model name in the model and effort sheet opens the model picker without switching to the advanced view.

### Changed

- New Claude sessions start in the Auto permission mode by default. A project's previously saved choice is kept.
- The "Input" settings category is now called "Chat".

## [1.162.0] - 2026-11-11

### Added

- Local images that the assistant shows with Markdown image syntax in its reply appear as a thumbnail gallery below the message, labeled so candidates can be told apart. In the text, such images are shown as a label that opens the file preview. Requires Bridge 1.106.0 or later.
- The folder browser has a name filter, and the Codex "additional folders" sheet has a browse button.

### Changed

- The folder browser is more compact: one tappable breadcrumb from the allowed folder, name-only rows, and allowed-folder shortcuts only when there is more than one. Known Bridge errors are shown in the app's own words.
- The multi-project editor shows each folder's name with a one-line location, and additional folder chips show folder names (the full path only when names collide).
- The UI says "folder" instead of "directory" throughout.
- The app expects Bridge 1.106.0.

## [1.161.0] - 2026-11-11

### Added

- The usage card in Settings shows model-scoped weekly limits, such as Fable on Max plans, as an extra row when the account has one. Requires Bridge 1.105.0 or later.

### Changed

- The app expects Bridge 1.105.0.

### Fixed

- Usage bars in Settings stay aligned across Claude and Codex when a model-scoped row is shown.
- A turn that starts without user input (for example from a background task) no longer shows the previous answer again as an extra bubble.
- The older-history card no longer repeats the same wording twice.

## [1.160.2] - 2026-11-10

### Changed

- The usage summary in the Running header shows the weekly (1w) window only once it is used up, since sessions then stop even with 5h remaining. Otherwise it shows the 5h window, even when the weekly quota is running low.

## [1.160.1] - 2026-11-08

### Fixed

- In performance mode, the activity status above the composer has a translucent pill behind its text, so it stays readable while messages scroll behind it.

## [1.160.0] - 2026-11-07

### Added

- When a Bridge rejects the app's API key, the app stops retrying and shows a "Bridge authentication required" card. It shows the command that prints the Bridge's pairing QR code (`npx --yes @ccpocket/bridge@1 qr`) and offers Scan QR Code (mobile) and Enter API key. This prepares for a future Bridge release that requires an API key by default.
- The machine list marks Bridges that require an API key the app does not have.

### Changed

- Gallery upload and delete send the API key in an `Authorization` header.
- The app expects Bridge 1.103.0, which adds `ccpocket-bridge qr` and reports whether an API key is required.

## [1.159.0] - 2026-11-07

### Added

- After the context is compacted, the chat shows only the latest compaction and the messages after it, in both normal and performance mode. The compaction card shows the trigger, token counts and, for Claude, the summary, and opens a read-only transcript of the earlier messages. While compaction runs, a "Compacting context…" row appears at the end of the chat.
- When earlier messages fall outside the loaded history, an earlier-messages card opens the same transcript.
- Settings has a Split view width slider (640–1200pt, default 862). It shows the current window width and whether it splits, and one tap sets the width so the current window splits. This lets narrower windows such as iPad mini in landscape Split View show the session list and conversation side by side. Below the three-pane width, an open tool pane covers the list instead of squeezing it.

### Changed

- The app expects Bridge 1.102.0, which reports context compaction and serves session transcripts. With an older Bridge, the transcript screen asks you to update Bridge.

## [1.158.1] - 2026-11-07

### Fixed

- On iPad, while the chat composer floats above a floating keyboard, the newest message can now scroll up to just above the composer, and older messages scroll below it. Previously it stayed behind the composer or the keyboard.

## [1.158.0] - 2026-11-06

### Added

- On iPad, the chat composer floats just above a floating (undocked or split) keyboard instead of staying hidden behind it. While it floats, scrolling the chat keeps the keyboard open; tapping the chat or swiping the composer down closes it. This needs the store build; a patched older build keeps the docked layout.

### Changed

- The chat composer is drawn as frosted glass in every mode, and the chat scrolls behind it while the newest message stays reachable.
- A Claude session whose main turn has ended shows Ready even while background tasks remain, with agent and shell counts shown next to the status in the running color. Previously it stayed Working until every task ended, so a leftover dev server kept it busy forever.
- The completion notification is held only while background agents run. Background shells and monitors no longer suppress it.
- The app expects Bridge 1.101.0, which applies the same notification rule to completion pushes.

## [1.157.3] - 2026-11-06

### Fixed

- On iPad and other wide layouts, scrolling the session list no longer closes the keyboard of a text field in the chat or settings pane; it only closes a keyboard used by the list itself or left behind by another screen.

## [1.157.2] - 2026-11-06

### Fixed

- A keyboard left open by another screen no longer stays stuck on the session list: scrolling the list closes it, and returning to the list from a chat closes it too.

## [1.157.1] - 2026-11-06

### Changed

- The app expects Bridge 1.100.0, which reads Claude usage through a running session and keeps the last good usage when a refresh fails.

### Fixed

- The usage summary in the session list switches to the weekly window once it is running low and tighter than the 5-hour window, so an exhausted weekly quota no longer reads as "5h 100%".

## [1.157.0] - 2026-11-05

### Added

- Double tap to zoom in File Peek, the full-screen image viewer and single message images, matching generated images: double tap zooms to the tapped point and back, and a drag at fit size springs back.

### Changed

- When a macOS app update is pending, the settings badge opens About directly and highlights the update card, which now has its own card.
- The app expects Bridge 1.99.1.

### Fixed

- The Claude default model is labeled "Default" instead of "Default (recommended)", so the effort value is no longer pushed out of the compact settings chip.
- Claude's short notes between tool calls show up in performance mode and in restored history, as in the Claude Code terminal, and are no longer repeated as a thinking bubble. Requires Bridge 1.99.1.

## [1.156.0] - 2026-11-05

### Added

- Turn Claude Code ultracode on or off for Claude sessions, next to the effort slider. It works at any effort level, shows on the model chip and session cards, and comes back when the session is resumed. Requires Bridge 1.99.0.

### Changed

- The app expects Bridge 1.99.0.

### Fixed

- Zoomed images in File Peek and the image viewers now use the whole preview area instead of being clipped to the image's initial size.

## [1.155.2] - 2026-11-05

### Changed

- Build with Flutter 3.47.9.
- Update the SSH library to dartssh2 4, which no longer offers legacy SHA-1 key exchange, `ssh-rsa` host key signatures or CBC ciphers by default.
- Bridge setup now requires Node.js 22.19.0 or newer, and the app expects Bridge 1.98.0.

### Fixed

- Keep the loading skeleton shimmer in line with the app's light/dark theme instead of the system setting.

## [1.155.1] - 2026-11-03

### Fixed

- Build the iOS app with the iOS 27 SDK so iPhone Duo uses its control strip instead of compatibility mode.

### Changed

- Refresh the App Store, Google Play and iPhone Duo screenshots.

## [1.155.0] - 2026-11-03

### Added

- Search recent sessions from the header with quick filters, advanced project/date/content search and a dedicated pinned section (requires Bridge 1.97.0).
- Queue Claude and Codex input until usage limits reset (requires Bridge 1.97.0).
- Find settings through search and grouped categories, with a compact status card showing connection and plan usage.

### Changed

- Show one usage window per provider in a compact session-list summary.
- Refine settings cards, highlights and prompt history styling.

### Fixed

- Preserve recent session filters across reconnects and day changes.
- Open the search keyboard on tap and dismiss it when scrolling.

## [1.154.0] - 2026-11-02

### Added

- Support the iPhone Duo control strip. Content no longer runs under the strip on the side of the screen, and each screen puts its controls there: the tools you reach for at the top (search, new session, Explorer, Git, history, menu) and one main action under your thumb at the bottom (New, send or stop, back from Git, Explorer and Gallery). App bars become a slim title line, which leaves more room on the short outer display.
- On the iPhone Duo, the send button rides above the keyboard, with voice input just above it. Gallery, settings and disconnect move to a menu on the bridge name next to the title. When unfolded, the strip follows the pane you touched last.

### Fixed

- Stop empty workspace panes on iOS from dimming the session list and the center pane.

## [1.153.0] - 2026-11-02

### Added

- Adjust video volume with a slider next to the mute button on macOS, Windows and Linux. Unmuting restores the previous level.

### Fixed

- Rebuild the video player controls so the play button no longer overlaps the seek bar on short screens. Controls adapt to the available height, moving play/pause into the bottom row or a single row when space is tight.

## [1.152.0] - 2026-11-02

### Changed

- Show the running subagent count on session cards as a compact icon badge next to the background task count, instead of the "N agents" text.
- Make the pin and stop buttons on running session cards easier to tap: their tap areas now reach the card header's edges while the buttons look the same.

## [1.151.0] - 2026-11-02

### Added

- Edit a sent message like the Codex App: tap the pencil under your message, edit it in place and send. Later turns are removed and the edited message is resent in the same session (Claude and Codex, between turns; requires Bridge 1.96.0).
- Copy a sent message from the copy button under it; the button briefly turns into a check mark.
- Tapping stop with an empty composer before the agent answers removes the prompt from the conversation and puts it back into the composer for editing, like Claude Code's Esc.
- Restore files to a message's checkpoint from the "…" menu under a Claude message.

### Fixed

- Show a stopped Codex turn as "Stopped" instead of "Error: unknown".

## [1.150.2] - 2026-11-01

### Changed

- Render streaming replies faster by re-rendering only the markdown block that is still growing.
- Open chats with long replies faster on iOS and Android by selecting assistant text through a single selection area, as on macOS.
- Stop the session list from rebuilding while a chat covers it on phones, so chats no longer stutter when other sessions update.

### Fixed

- Ask for microphone permission only when voice input is first used, instead of when a chat opens, and keep the voice button available after a denial.
- Connect from `ccpocket://connect` links again; they were ignored by the app.
- Deliver Android deep links to the running app instead of opening a second, disconnected app instance (#188).

## [1.150.1] - 2026-11-01

### Fixed

- Keep pinned sessions visible across session list filters and pages (requires Bridge 1.95.0), and keep the expanded project groups when unpinning.
- Keep saved new-session defaults when switching between Claude and Codex and when the model catalog refreshes.
- Clear a stale machine connection error once the Bridge connects or reconnects (#190).
- Keep sessions you have already seen from showing as unseen after disconnecting and reconnecting.
- Show the full change when opening an Edit or Write tool diff in the Git view, and open diffs that mention `diff --git` in their content.
- Delete the whole next character, including emoji, with Ctrl+D.
- Show the background task badge next to the session status.

## [1.150.0] - 2026-11-01

### Added

- Draft comments on multiple Git diff lines or hunks and send them together to the AI from the chat input. Comments retain code anchors and are re-anchored after edits.

### Changed

- Color the chat title by AI provider.
- Use a neutral user message bubble to make text selection easier to see.

### Fixed

- Preserve message text selection while scrolling the chat.

## [1.149.0] - 2026-11-01

### Added

- Use either `/` or `$` to invoke skills with Claude and Codex. The composer completes skills for both triggers (configurable: both, always `/`, always `$`) and converts known skills to the session's native trigger on send, retry and queued-message edits (requires Bridge 1.94.0 for a new session's first prompt).
- Keep Claude sessions shown as Working while background tasks run, name running subagents in the status row, and defer the completion notification until background work settles. The background bar can stop tasks between turns and now also appears in Codex sessions (requires Bridge 1.94.0).

### Changed

- Hide the Done chip for Claude results that are followed by another turn or while background tasks are still running.
- Show background shells, monitors and Codex terminals as a compact icon count instead of a wide badge.

### Fixed

- Keep question answers, selections and the answered state in sync between the running session card and the chat screen on tablet and desktop layouts.
- Scroll reliably to the support section in settings.

## [1.148.0] - 2026-10-31

### Added

- Show Claude background tasks that keep running after a turn ends: a "Running in background" bar in the session, a background badge on running session cards, and a background label in performance mode (requires Bridge 1.93.0).
- Choose catalog-driven Codex service tiers, including extended speeds.

### Fixed

- Keep Codex service tiers in profile-based requests and let the Bridge validate profile speeds.
- Sync Firebase pods so iOS and macOS builds resolve after the firebase_core update.

### Changed

- Update firebase_core, smooth_page_indicator and other minor and patch dependencies.

## [1.147.0] - 2026-10-31

### Added

- Choose whether a message sent while Claude is working steers the current turn or waits in the queue. Tap send for the default from settings, long-press for the other; queued messages can be steered, edited or cancelled (requires Bridge 1.92.0).
- Change the Claude model, effort and fast mode during a session from the mode bar, and pick them in the new session sheet.
- Show Claude effort and fast mode on running session cards.
- Fork a Claude conversation from an assistant message.

### Fixed

- Add a Next button to multi-select pages of multi-question prompts.
- Let the Claude permission and sandbox menus scroll on short screens such as landscape phones.
- Leave the pending session page when the Bridge rejects a start (for example an unallowed path) instead of staying on "Creating session...".

## [1.146.0] - 2026-10-31

### Added

- Show Claude and Codex plan usage cards in settings, sharing the remaining/used toggle, reset times and pace indicators.
- Show Claude usage alongside Codex usage in the session list summary.
- Show Claude model names and descriptions like the Claude Code CLI when starting a session.

### Fixed

- Keep Claude subagent activity out of the main chat: subagent prompts and interrupt markers no longer appear as user messages, and sending a message while background agents run no longer leaves the session stuck (requires Bridge 1.91.0).
- Stop showing empty timestamps above hidden chat entries.
- Hide Codex setting changes in restored chat history.

## [1.145.6] - 2026-10-26

### Fixed

- Release the Flutter 3.47.8 (Dart 3.13.7) TLS certificate security fix for iOS and Android with updated Shorebird tooling.

## [1.145.5] - 2026-10-24

### Fixed

- Upgrade Flutter to 3.47.8 (Dart 3.13.7) to address the eMudhra TLS certificate security vulnerability (GHSA-frr6-h895-5pxp).
- Publish and verify macOS Sparkle appcasts through the main Pages workflow.

## [1.145.4] - 2026-10-21

### Changed

- Upgrade Flutter to 3.47.7 and Shorebird tooling to 1.6.130.

### Fixed

- Keep video layout stable as feedback comments grow.

## [1.145.3] - 2026-10-21

### Changed

- Update CI and release tooling, including TestFlight upload and build artifact actions.

## [1.145.2] - 2026-10-20

### Fixed

- Give project creation fields clear spacing and present multi-project management and editing consistently as sheets with fixed action buttons.
- Dismiss the keyboard by scrolling or tapping outside project fields, including short forms and transitions to folder selection.
- Initialize new-project folder browsing from the selected source, destination, or allowed directory, and shorten the selection button label with safe bottom spacing.

## [1.145.1] - 2026-10-20

### Fixed

- Sort new-session project choices by each individual project's or multi-project group's own session activity, without promoting related groups or sibling folders.

## [1.145.0] - 2026-10-20

### Added

- Create projects from the new session sheet with optional Git initialization and AI settings inheritance from an existing project.
- Trust Codex projects and initialize Git directly from the app without restarting the session.

### Changed

- Open the session sheet directly from New, with Create and Multi actions, a selected project card, and a dedicated location picker.
- Clarify multi-project terminology and recommend Bridge 1.90.0 for project setup.

### Fixed

- Keep secondary folders in multi-project groups available as individual session choices.

## [1.144.0] - 2026-10-19

### Added

- Preview PDF documents inside the file browser with scrolling and zooming, with retry controls when loading fails.

### Changed

- Recommend Bridge 1.89.0 for PDF previews and show an update hint when connected to an older Bridge.

## [1.143.0] - 2026-10-17

### Added

- Continue video audio and music playback in the background on iOS and Android, with notification and lock-screen playback controls. Closing the preview ends playback.
- Pause media for audio interruptions, disconnected headphones, and voice input, and release audio focus when playback stops.

### Changed

- Recommend Bridge 1.88.5, which enables Codex user questions in default mode.

### Fixed

- Keep video and music playing when the desktop app loses focus or moves to the background.

## [1.142.1] - 2026-10-16

### Fixed

- Reduce video seek delays on desktop localhost connections by playing a temporary local copy when the video can be downloaded within size and time limits. Fall back to HTTP streaming for larger files or slow downloads.
- Apply playback speed selections even when video controls automatically hide while the speed menu is open.

## [1.142.0] - 2026-10-16

### Added

- Write image-specific instructions directly in previews, including generated images, and add timestamped comments while reviewing videos. Keep instructions as session drafts and append them when sending a chat message.
- Review, edit, and remove media instructions from the chat composer. Preserve drafts when sending fails or while further edits are made.

### Changed

- Improve video control visibility on bright and dark footage with shadowed text and icons, translucent backgrounds, and clearer seek bars.
- Recommend Bridge 1.88.4, which makes idle session timeouts opt-in.

## [1.141.0] - 2026-10-12

### Added

- Show answered AskUserQuestion transcripts with their questions, choices, and submitted answers in Claude and Codex chat. Restore them when reconnecting to a running Bridge, while hiding secret answers.

### Fixed

- Match submitted option values to their displayed labels in answered question transcripts.
- Keep queued Codex prompts in the chat when a rejected turn UUID is reused, placing the accepted prompt before its reply.
- Reconcile Claude prompts acknowledged before their provider UUID arrives without duplicating the message.

### Changed

- Recommend Bridge 1.88.3 for answered-question replay and consistent input and permission state.

## [1.140.3] - 2026-10-10

### Fixed

- Preserve question context when submitting structured AskUserQuestion answers from session-list cards.
- Queue pending questions and approvals in arrival order, advancing to the next after each response; keep non-blocking questions visible while idle.
- Prevent expired approvals from reappearing after answering a restored optional question.

### Changed

- Recommend Bridge 1.88.2 for consistent pending-request ordering and safe idle-session reclamation.

## [1.140.2] - 2026-10-10

### Fixed

- Restore pending Claude AskUserQuestion requests as multiple-choice prompts in chat after session state refresh or restoration.
- Keep the selected chat visible while the Bridge reconnects after a connection drop.
- Persist chat input before clearing the composer and retry unacknowledged input after reconnects and app restarts.
- Keep retries bound to their originating Bridge, preserve compatibility with older Bridges, and handle identity and outbox restoration races.
- Close the previous chat before switching to a different Bridge to prevent requests from reaching the wrong server.

### Changed
- Recommend Bridge 1.88.1 for stable instance identification during input delivery.

## [1.140.1] - 2026-10-03

### Changed
- Compact the Performance mode activity indicator into a single line, with the full text available on long press.
- Display observed and last-received durations with at most two units, including days for long-running goal sessions.

## [1.140.0] - 2026-10-01

### Added
- Add an offline demo from the connection screen so anyone can try a sample prompt, tool approval, and code diff without setting up a Bridge or an AI account.
- Localize the demo walkthrough in English, Japanese, Korean, and Simplified Chinese, with clear sample-only labeling and restart controls.

## [1.139.0] - 2026-10-01

### Added
- Add Performance mode with a default setting and per-session overrides for Claude and Codex chats. Hide tool history and work-in-progress screenshots while retaining generated images, attachments, Explorer images, approvals, and questions.
- Show session status, observed elapsed time, and recent agent activity without rebuilding the transcript every second.

### Changed
- Recommend Bridge 1.88.0 to reduce tool and image payloads before transmission. Older Bridges retain local display filtering and show an update notice.
- Restore complete history when returning to standard mode, including safe handling of reconnects and rapid mode changes.

### Fixed
- Keep the Performance mode activity indicator within the safe area while approval controls are visible.

## [1.138.0] - 2026-09-30

### Added
- Add Automatic recovery to the Codex session menu. It is off by default, applies to the current Bridge session, and permits at most five automatic submissions after usage-limit failures. Waiting state and cancellation remain available after reconnecting.
- Explain potential additional usage and repeated work before enabling recovery; manual input, stopping, pending human decisions, and goal budgets prevent automatic submission.

### Changed
- Recommend Bridge 1.87.0 for automatic recovery, responsive recent-session discovery, and improved large-session metadata and transfer.

## [1.137.1] - 2026-09-29

### Fixed
- Mark automatic Codex goal refreshes as background requests so Bridge 1.86.1 can keep lookup failures out of chat. Manual `/goal` failures remain visible.

### Changed
- Recommend Bridge 1.86.1 for background goal refresh handling.

## [1.137.0] - 2026-09-29

### Added
- Underline chat markdown links on hover so they are easier to discover on desktop.

### Changed
- Recommend Bridge 1.86.0 for repository-based worktree session grouping and improved goal notifications.

### Fixed
- Autolink HTTP(S) URLs with single-label hosts such as `http://localhost:3000` in chat markdown.
- Keep link hover underlines correct at text boundaries, after scrolling, and after resizing.
- Paste clipboard images with Cmd+V on macOS in the default image paste shortcut mode while preserving normal text paste.
- Distinguish goal progress from goal completion in chat notifications.

## [1.136.1] - 2026-09-23

### Fixed
- Expand the native iOS image paste button across the attachment row so taps near either edge are accepted.

## [1.136.0] - 2026-09-23

### Changed
- Use a Cupertino action sheet for iOS attachments with direct native paste support.
- Recommend Bridge 1.85.1 for sandbox-compatible Finder integration.

### Fixed
- Fix Finder reveal incorrectly rejecting a Bridge on the same Mac when macOS protects the app container.

## [1.135.0] - 2026-09-23

### Added
- Show original project files in Finder from macOS file previews when connected to a Bridge running on the same Mac.

### Changed
- Recommend Bridge 1.85.0 for Finder integration and more efficient large-media transfers and text previews.

## [1.134.2] - 2026-09-22

### Changed
- Consolidate file browser actions at the top and move the close button to the top left.

### Fixed
- Paste clipboard images on iOS using native paste controls and the native context menu while preserving the attachment menu appearance.

## [1.134.1] - 2026-09-22

### Fixed
- Synchronize macOS RevenueCat dependencies with the Flutter plugin to restore release builds.

## [1.134.0] - 2026-09-22

### Added
- Save images and videos to the iOS Photos library from media previews.
- Browse files through a shared Explorer and fullscreen file browser with navigation history.

### Changed
- Preserve workspace navigation, chat state, and scroll positions across adaptive layout changes.
- Require Bridge 1.84.0 for directory listings that include files.

### Fixed
- Show the fast mode indicator in session lists.
- Update RevenueCat dependencies for Xcode 27 compatibility.

## [1.133.2] - 2026-09-21

### Changed
- Upgrade Shorebird to 1.6.122 and Flutter to 3.47.4 with Dart 3.13.3.

## [1.133.1] - 2026-09-17

### Fixed
- Match session list header buttons to the chat AppBar in macOS multi-pane workspaces for consistent icon sizing and spacing.

## [1.133.0] - 2026-09-17

### Added
- Cache downloaded GLB preview data in memory for five minutes, with a 100 MiB least-recently-used budget, to avoid downloading unchanged models on each preview.

### Changed
- Increase the GLB preview limit from 20 MiB to 50 MiB.
- Require Bridge 1.83.0 for the larger limit and reusable model URLs; changed files receive fresh preview data.

## [1.132.0] - 2026-09-17

### Added
- Preview self-contained GLB 3D models from chat file links and Explorer, with drag rotation, pinch or wheel zoom, automatic framing, and view reset.
- Show loading failures, unsupported material warnings, a 20 MB preview limit, and update guidance for older Bridge versions.

### Changed
- Require Bridge 1.82.0 for GLB model previews.

## [1.131.0] - 2026-09-14

### Added
- Support three-pane workspaces from 862 logical pixels, keeping the session list visible alongside chat and Git, Explorer, or Gallery tools.

### Changed
- Preserve the existing session cards in a narrower 260-pixel list pane, with responsive headers and loading messages.
- Keep the session list visible in multi-pane layouts and return to two panes when the tool pane is closed.
- Start macOS windows at 862 × 600 logical pixels.

### Fixed
- Keep Git branch controls and action buttons usable in narrow tool panes.

## [1.130.0] - 2026-09-12

### Added
- Draw on attached images from the zoomable preview, using the original image as a fixed background for pen, text, and shape annotations.
- Preserve original images and annotations separately in editable drafts, and apply edits to the same attachment slot.

### Changed
- Label the sketch editor action as “Apply” when editing an attachment, while keeping “Attach” for new sketches.

## [1.129.0] - 2026-09-12

### Added
- Add “Draw a sketch” to image attachments with pen, eraser, text, shapes, colors, and undo/redo.
- Attach sketches as PNG images and reopen their thumbnails for editing, with editable drafts restored across app restarts.

### Changed
- Open attachment options by long-pressing the image button when direct gallery access is enabled.

## [1.128.0] - 2026-09-12

### Added
- Add per-Bridge settings for opening local HTTP/HTTPS links from agent messages: open unchanged, replace the host, or choose before opening. Support reachable Wi-Fi and Tailscale hosts while preserving URL ports and paths.

### Changed
- Update the expected Bridge version to 1.81.5.

### Fixed
- Keep optional Codex questions answerable after a turn completes and restore them when resuming a session.

## [1.127.2] - 2026-09-05

### Changed
- Require Bridge 1.81.2 for GPT-6 Astra reasoning-effort compatibility.

### Fixed
- Hide unsupported `None` and `Minimal` effort options for GPT-6 Astra and migrate saved selections to `Light`.

## [1.127.1] - 2026-09-01

### Changed
- Require Bridge 1.81.1 to preserve named Project and workspace identity across session metadata.

### Fixed
- Preserve Project and workspace identity when resuming sessions, opening session links, and reusing prompt history.
- Show each Project's primary folder in the new-session picker.

## [1.127.0] - 2026-09-01

### Added
- Add named Projects with ordered multi-root workspaces, Project management, and Project selection when starting Claude or Codex sessions.
- Add Project-aware Recent Sessions grouping and filtering while preserving ordinary folder-based sessions.

### Changed
- Restore each session's assigned Project roots when resuming and require Bridge 1.81.0 for Project workspace support.

## [1.126.3] - 2026-09-01

### Changed
- Require Bridge 1.80.2 for reliable recovery from Codex writer conflicts.
- Run release validation once in the Test workflow and gate every platform release on the same successful result.

### Fixed
- Show localized recovery guidance only for the matching Codex session when another Codex client owns its writer.

## [1.126.2] - 2026-08-31

### Changed
- Require Bridge 1.80.1 for reliable Codex Fast mode synchronization.

### Fixed
- Keep the Codex Fast mode selection and indicator synchronized between session cards and session screens after responses, resume, and context refreshes.

## [1.126.1] - 2026-08-31

### Changed
- Upgrade the app toolchain to Flutter 3.47.2, Dart 3.13.2, and Shorebird 1.6.120.

### Fixed
- Prevent duplicate floating action button Hero tags when navigating between workspace screens.

## [1.126.0] - 2026-08-31

### Added
- Detect incompatible App–Bridge protocol ranges before starting a session and show localized guidance for updating the App, Bridge, or both.

### Changed
- Hold normal WebSocket requests until protocol compatibility is accepted, including prompt-history synchronization, and fail closed on malformed negotiation responses.
- Pin persistent Bridge setup commands to the stable `@ccpocket/bridge@1` major and guide legacy `@latest` service installations toward the stable channel.
- Require Bridge 1.80.0 for explicit protocol negotiation and compatibility management.

## [1.125.1] - 2026-08-29

### Fixed
- Resolve notification settings for saved machines connected over WSS on the default HTTPS port.

## [1.125.0] - 2026-08-29

### Added
- Preview common audio and video formats including MP3, M4A, AAC, FLAC, Ogg, Opus, AIFF, MOV, WebM, MKV, M4V, AVI, and MPEG files.

### Changed
- Require Bridge 1.79.0 for expanded media preview support and notification-opened session recovery.

### Fixed
- Restore persisted messages and runtime state when a session is opened from a notification.

## [1.124.0] - 2026-08-29

### Added
- Show distinct, color-coded icons for folders, media, source code, data, archives, documents, and other file types throughout Explorer and file previews.

### Changed
- Size video previews from their reported aspect ratio and keep playback controls clear of content and device safe areas.

## [1.123.0] - 2026-08-29

### Added
- Browse Git-ignored files in Explorer with muted labels, and prioritize recently modified matches when opening ambiguous file references.
- Automatically renumber nested ordered Markdown lists while editing chat input.

### Changed
- Reset the Explorer list position when navigating directories and provide a dedicated file-peek path copy control.
- Require Bridge 1.78.0 for ignored-file metadata, modification timestamps, and correlated project operations.

### Fixed
- Route concurrent project-scoped Bridge responses back to their originating session, Git, Explorer, screenshot, and worktree requests.
- Recover the chat input layout when Android reports a stale keyboard inset.

## [1.122.0] - 2026-08-28

### Added
- Upload files from the native file picker into the current Explorer folder with progress, cancellation, retry, and configurable conflict handling.

### Changed
- Require Bridge 1.76.0 for secure, integrity-verified project file uploads.

## [1.121.0] - 2026-08-28

### Added
- Download regular project files from Explorer with transfer progress, cancellation, and platform sharing or saving on iOS, Android, macOS, and Windows.

### Changed
- Require Bridge 1.75.0 for authenticated, project-scoped file downloads.

## [1.120.1] - 2026-08-28

### Changed
- Require Bridge 1.73.1 to preserve tool-result ordering while generated media is registered.

### Fixed
- Keep tool activity before the final response and Done marker when refreshed history omits live tool entries.
- Keep session Explore and changes actions visible after history refreshes and when reopening a completed session.

## [1.120.0] - 2026-08-27

### Added
- Play generated WAV and MP4 files directly in file preview with seek, playback speed, volume, fullscreen video, gestures, and localized accessible controls.

### Changed
- Require Bridge 1.73.0 for secure media delivery and HTTP range requests.

## [1.119.1] - 2026-08-26

### Fixed
- Keep the running-session header and Codex usage visible when no session is active, while restoring the compact header height and preserving its touch target.

## [1.119.0] - 2026-08-26

### Added
- Show compact Codex five-hour and weekly usage in the running-session header, linked directly to usage settings and synchronized with the remaining/used display preference.
- Add localized Codex pace guidance, expected consumption, and projected limit timing based on each quota window.

### Changed
- Format quota reset countdowns with days for durations longer than 24 hours.

## [1.118.1] - 2026-08-25

### Fixed
- Preserve manual chat position during streaming and keep question and plan cards bounded without stale answers or overflow.
- Add reliable code-block copy controls and allow Android users to pan gallery images while zoomed.
- Recover push registration after transient FCM initialization or token failures without duplicating refresh listeners.
- Correlate recent-session and scoped gallery requests across retries, legacy Bridges, disconnects, socket replacement, and offline queue flushing.
- Recover timed-out archive requests and clear acknowledged pending session starts without resurrecting stale work after restart.
- Hide empty recent-session groups and internal provider diagnostics from user-visible chat history.

## [1.118.0] - 2026-08-25

### Added
- Paste supported clipboard images from the native iOS text-field context menu, with the action shown only when an image is available.
- Add an opt-in setting to open the gallery directly from the chat image button while preserving the attachment menu by default.

### Changed
- Support GIF and WebP alongside PNG and JPEG across clipboard paste and drag-and-drop image attachment flows.

## [1.117.1] - 2026-08-25

### Changed
- Centralize new-session defaults and project-specific Codex profile persistence so session creation and resume use the same settings contract.

### Fixed
- Preserve provider-specific new-session defaults during legacy migration without changing the user's most recently selected provider.
- Ignore malformed saved Codex project profiles instead of coercing unsupported values into profile names.

## [1.117.0] - 2026-08-24

### Added
- Select and copy part of a user message with the native text-selection gesture, while keeping whole-message copy and rewind actions in a compact menu.

### Changed
- Reduce repeated Markdown parsing work while assistant responses stream.

## [1.116.1] - 2026-08-23

### Fixed
- Keep active Codex approval settings synchronized with current Custom or profile permissions when resuming sessions.

## [1.116.0] - 2026-08-23

### Added
- Add an opt-in setting for browsing hidden directories when selecting a new session project.

### Changed
- Reduce rendering work for long tool outputs and large inline diffs.
- Present approval decisions as a compact transcript while preserving active permission controls.

### Fixed
- Restore completed response summaries when assistant history is incomplete without duplicating existing text.
- Keep active streaming content anchored and stabilize repeated Android keyboard and app lifecycle transitions.
- Open notification-linked sessions reliably through stale or reconnecting Bridge sockets without interrupting in-flight tool actions.
- Prevent duplicate or missing background notifications across FCM registration changes, local fallback, multiple devices, and session navigation.

## [1.115.2] - 2026-08-22

### Fixed
- Prevent a one-frame scroll flicker when new streaming output arrives while reading older messages, including during keyboard resizing and after switching sessions.

## [1.115.1] - 2026-08-22

### Fixed
- Keep the visible message stable while streaming output, refreshing history, resizing overlays, and switching between long chat sessions without unexpected jumps toward the top.

## [1.115.0] - 2026-08-22

### Added
- Add localized guidance and a dedicated error card for explicitly enabling Claude subscription authentication on Bridge 1.71.0 or later.

### Changed
- Keep Claude API-key authentication as the recommended default while documenting the policy uncertainty and host-side opt-in used for subscription login.

## [1.114.2] - 2026-08-19

### Changed
- Build releases with Flutter 3.47.0, Dart 3.13.0, and Shorebird 1.6.118.
- Update Flutter dependencies and generated code for Dart 3.13 compatibility.
- Raise the macOS deployment target to 12.0 and use Android NDK 29 for current native plugin requirements.

## [1.114.1] - 2026-08-17

### Fixed
- Preserve the visible chat reading position when the software keyboard opens, animates, or closes.

## [1.114.0] - 2026-08-15

### Changed
- Pause live-output auto-scrolling as soon as the user starts reading older messages, and resume it near the latest message or through the scroll-to-bottom button.
- Update the Marionette integration to 0.6.0 for UI automation compatibility.
- Default Android store submissions to a full rollout instead of a staged rollout.

### Fixed
- Preserve the visible reading position while streaming text, tool output, and finalized message heights grow or shrink.
- Restore each session's explicit live-output following state together with its saved scroll position.

## [1.113.0] - 2026-08-14

### Added
- Automatically detect whether each Bridge endpoint supports WSS or WS, preferring secure connections without sending credentials during discovery.

### Changed
- Replace the secure-connection toggle with Automatic, Secure only, and Standard connection modes, with clearer first-connection guidance.
- Use WS inside encrypted SSH jump-host tunnels and explain the effective transport in machine settings.

### Fixed
- Prevent established WSS endpoints from silently downgrading to WS, and require confirmation before sending an API key over automatically selected plaintext WS.
- Preserve the latest machine settings while health checks and connection attempts are in flight, including startup auto-connect and transport upgrades.
- Show actionable localized errors when Bridge discovery or secure connection setup fails instead of exposing low-level handshake errors.

## [1.112.0] - 2026-08-10

### Added
- Browse existing directories within Bridge-allowed roots when choosing a project path for a new session.

### Changed
- Require Bridge 1.70.0 for directory browsing, with a localized update prompt when an older Bridge does not support the request.
- Build releases with Flutter 3.44.9, Dart 3.12.2, and Shorebird 1.6.116.

### Fixed
- Keep directory selection reliable for symlinked allowed roots, Windows drive and UNC paths, and POSIX paths containing backslashes.

## [1.111.4] - 2026-08-07

### Fixed
- Keep settings, gallery, new-session, and Bridge disconnect controls available while recent sessions load, with a clear skeleton loading state.
- Cancel in-flight Bridge and SSH auto-connections when disconnecting so the app reliably returns to the machine list.

## [1.111.3] - 2026-08-07

### Fixed
- Keep Android deep links in the existing CC Pocket task instead of creating a second Flutter activity and Bridge connection, including launches from alternate app icons.
- Deliver cold-start deep links once after router initialization to prevent initial-route errors and duplicate navigation.

## [1.111.2] - 2026-08-07

### Fixed
- Improve scrolling and soft-keyboard responsiveness in long chat sessions by avoiding unnecessary message-list rebuilds and caching history-derived data.

## [1.111.1] - 2026-07-30

### Changed
- Reduce the time and mobile data needed to reopen image-heavy Codex sessions by using Bridge 1.69.5 restore optimizations and compact generated-image thumbnails in chat.
- Keep original generated images available in the full-screen preview while caching thumbnail and original variants separately.
- Require Bridge 1.69.5 for optimized image-heavy session restore and thumbnail delivery.

### Fixed
- Preserve generated image display with older Bridge versions and signed external image URLs by using thumbnails only when the Bridge explicitly advertises them.

## [1.111.0] - 2026-07-30

### Added
- Share the currently displayed generated image directly from the full-screen preview.

## [1.110.1] - 2026-07-29

### Fixed
- Keep HTML File Peek content scrollable when displayed inside the draggable preview sheet.

## [1.110.0] - 2026-07-29

### Added
- Render HTML files directly in File Peek with a source toggle and isolated, read-only content restrictions.

## [1.109.3] - 2026-07-28

### Fixed
- Reuse existing Claude and Codex session screens opened from notifications or deep links instead of stacking duplicates, including after session ID changes.
- Retry unavailable session links without leaving stale resolver screens in the navigation history.

## [1.109.2] - 2026-07-24

### Changed
- Require Bridge 1.69.4 for external session-link resolution and recent-session resume.

### Fixed
- Open session deep links and notification taps by attaching matching live Claude or Codex sessions, or by resuming the exact recent session.
- Show a friendly unavailable state for unknown session links without repeated history errors or duplicate navigation.

## [1.109.1] - 2026-07-24

### Changed
- Cache generated images on disk for up to seven days using stable image references.
- Require Bridge 1.69.3 for resilient session restore progress, retry handling, and optimized image delivery.

### Fixed
- Keep image-heavy session restores in a clear restoring state instead of surfacing transient Bridge connection errors.
- Preserve and retry pending session actions safely across reconnects, and report restore failures with actionable status.

## [1.109.0] - 2026-07-24

### Added
- Group generated images in chat and open them in a full-screen gallery with navigation and prompt, status, and saved-file details.

### Changed
- Require Bridge 1.69.1 for managed Codex auto-review policy enforcement and the latest app-server reliability fixes.

### Fixed
- Disable Codex Auto Review in the new-session flow when an organization's Browser Use policy prohibits it.

## [1.108.1] - 2026-07-23

### Changed
- Upgrade the Flutter toolchain to Flutter 3.44.7 with Dart 3.12.2 and Shorebird 1.6.114.

## [1.108.0] - 2026-07-21

### Added
- Show medium- and high-risk Codex Guardian auto-approvals as quiet, expandable activity notices with localized risk and authorization details.

### Changed
- Require Bridge 1.69.0 for structured Guardian approval notices and legacy-client compatibility.

### Fixed
- Strip text-position suffixes from file URI links before opening files in File Peek.

## [1.107.2] - 2026-07-21

### Changed
- Require Bridge 1.68.1 for faster Codex skill completion loading and provider-specific completion caching.

### Fixed
- Refresh active slash, skill, app, plugin, and file completions as soon as new candidates arrive without requiring another keystroke.
- Clear removed completion candidates when empty snapshots are received or restored from session history.

## [1.107.1] - 2026-07-19

### Changed
- Require Bridge 1.67.4 for the latest Codex response history reconciliation behavior.

### Fixed
- Prevent Codex responses from disappearing or duplicating when a turn completes or session history refreshes.

## [1.107.0] - 2026-07-18

### Added
- Add an opt-in setting to extend Codex Effort sliders with Max and Ultra while keeping Extra High as the default maximum.

### Fixed
- Normalize file URI paths across platforms before opening Markdown links in File Peek.

## [1.106.2] - 2026-07-18

### Changed
- Require Bridge 1.67.3 for the latest Codex goal history replay behavior.

### Fixed
- Open Markdown file links in File Peek, and show a copyable error when a link cannot be opened or is unsupported.

## [1.106.1] - 2026-07-16

### Changed
- Refresh app store screenshots.
- Require Bridge 1.67.1 to suppress all approved Codex auto-review notifications consistently.

### Fixed
- Keep running-session pin actions aligned to the right edge when status details are shown.

## [1.106.0] - 2026-07-16

### Added
- Add persistent pinning for sessions and projects, with pinned items prioritized in session lists.

### Changed
- Preserve the current reading position while new message content streams into an active session.
- Reduce unnecessary background refresh work and handle hidden app lifecycle transitions consistently.
- Require Bridge 1.67.0 for the latest session resource lifecycle and Codex history fixes.

### Fixed
- Restore the compact pin control layout on session cards and project headers.

## [1.105.2] - 2026-07-16

### Fixed
- Prevent repeated Codex settings metadata chips from appearing when reopening a session.

## [1.105.1] - 2026-07-16

### Changed
- Require Bridge 1.66.2 for the latest Codex app-server dialog, warning, review, and typed form handling.

### Fixed
- Handle Codex tool suggestion dialogs consistently in active chats and session cards, including installation and authentication flows.
- Preserve typed Codex and MCP question responses, optional fields, multi-select values, and label/value mappings across chat and session-card answers.
- Classify Codex usage windows by duration so weekly-only limits are displayed correctly.

## [1.105.0] - 2026-07-16

### Added
- Add Codex Effort and Speed controls to active sessions and the new-session flow, including slider-based Effort selection and a Fast mode toggle.
- Add compact and advanced Codex settings layouts with animated transitions and current Model, Effort, and Speed context.

### Changed
- Keep frequent Effort and Speed controls prominent while moving model selection into the advanced Codex settings flow.
- Require Bridge 1.66.0 for live Codex Speed changes and settings synchronization.

### Fixed
- Correct Fast mode availability and refine the compact settings layout, advanced selector, and Effort presentation.
- Remove Android-specific wording from iOS store descriptions.

## [1.104.1] - 2026-07-14

### Fixed
- Increase the machine menu touch target to the platform minimum interactive size.
- Refine supporter plan ordering, labels, and responsive text layout.

## [1.104.0] - 2026-07-14

### Added
- Add persisted Codex Goals with `/goal` completion and compact controls to edit, pause, resume, and clear the active goal.

### Changed
- Require Bridge 1.65.0 for Codex Goal state synchronization.

## [1.103.0] - 2026-07-12

### Added
- Add GPT-5.6 Max and Ultra reasoning options with localized descriptions.

### Changed
- Require Bridge 1.64.0 for the latest Codex app-server reasoning metadata.
- Preserve model-advertised reasoning effort values so future levels remain selectable.

## [1.102.0] - 2026-07-12

### Added
- Add lower-priced $2.99 monthly and one-time Snack Support options.

## [1.101.4] - 2026-07-11

### Changed
- Require Bridge 1.63.6 for the latest streaming, connection metadata, permission, and input reliability improvements.

### Fixed
- Show a localized, accessible fallback when part of the interface fails to render in a release build without exposing error details.
- Handle IPv6 Bridge endpoints consistently across connection and display flows.
- Handle malformed AskUserQuestion payloads without breaking the active session UI.
- Prevent answered approvals from reappearing after session state is restored.
- Show Codex permission settings derived from the active runtime configuration.

## [1.101.3] - 2026-06-11

### Changed
- Refresh store release notes.

### Fixed
- Apply the Chinese system font fallback only when the app or device locale is Chinese.
- Use the bundled Fastlane executable for store metadata upload in release automation.

## [1.101.2] - 2026-06-06

### Changed
- Require Bridge 1.63.4 for the latest persistent service compatibility fixes.
- Add an Agents setting to show Codex only, Claude only, or both providers in new sessions and session filters.
- Add a list display mode for Recent Sessions alongside project grouping.

### Fixed
- Keep Settings working on Flutter Web by avoiding direct `dart:io` platform access.
- Avoid showing the Claude login card for non-Claude authentication errors.
- Preserve factual Codex recent-session settings instead of overlaying saved defaults.

## [1.101.1] - 2026-05-29

### Fixed
- Show the effective Codex reasoning effort in the session mode bar when using the default effort.

## [1.101.0] - 2026-05-29

### Added
- Support switching Codex models from an existing session.

### Changed
- Require Bridge 1.63.0 for Codex runtime model switching.
- Compact the Codex session mode bar and use neutral model chip styling.
- Refresh store release notes.

### Fixed
- Show a Bridge update hint when older Bridge versions do not support session model switching.

## [1.100.1] - 2026-05-27

### Changed
- Require Bridge 1.62.1 for Codex permission mode preservation when toggling Plan mode.

### Fixed
- Preserve Codex Auto Review when switching a running session into Plan mode.

## [1.100.0] - 2026-05-27

### Added
- Group recent sessions by project with per-project collapse state and incremental history loading.

### Changed
- Require Bridge 1.62.0 for project-scoped recent session pagination.

## [1.99.4] - 2026-05-26

### Fixed
- Preserve standard desktop `Ctrl+V` text paste while still probing the clipboard for pasted images.
- Handle Windows-style project paths when displaying project names.

## [1.99.3] - 2026-05-26

### Changed
- Upgrade the app toolchain to Flutter 3.44.0 and Dart 3.12.0.
- Pin Shorebird 1.6.105 through mise for release and patch builds.

### Fixed
- Keep iOS and macOS plugin integration on CocoaPods so Darwin builds work with current plugin manifests.

## [1.99.2] - 2026-05-22

### Fixed
- Support macOS dictation tools that paste through native AppKit shortcuts, including Wispr Flow.
- Allow image paste shortcuts to work when Caps Lock is remapped to Control on macOS.

## [1.99.1] - 2026-05-20

### Changed
- Require Bridge 1.61.1 for Codex model reasoning capability metadata.

### Fixed
- Allow Codex sessions to select `none` reasoning effort while hiding unsupported `minimal` effort.
- Preserve the visible default Codex model when starting a session without manually reselecting it.

## [1.99.0] - 2026-05-18

### Added
- Load Claude effort capabilities from the installed SDK through Bridge so session options match the available CLI capabilities.

### Changed
- Require Bridge 1.61.0 for SDK-driven Claude effort capability metadata.
- Refresh store release notes and screenshots.

### Fixed
- Wait for machine manager initialization before auto-connecting to the default machine.

## [1.98.2] - 2026-05-17

### Changed
- Require Bridge 1.59.3 for clearer Codex CLI setup errors.

### Fixed
- Show a clearer setup error when the Codex CLI is unavailable.
- Improve markdown emphasis styling in chat messages.

## [1.98.1] - 2026-05-16

### Changed
- Require Bridge 1.59.2 for multi-client user message synchronization.

### Fixed
- Display user messages received from another connected client or promoted from a Codex queued steer.

## [1.98.0] - 2026-05-15

### Added
- Add official Codex permissions modes, including Auto-review, Full access, and config-driven Custom.

### Changed
- Require Bridge 1.59.0 for Codex permissions mode synchronization.

## [1.97.0] - 2026-05-13

### Added
- Add experimental Linux desktop release support.
- Add an in-app action to copy the Codex CLI command for joining the current session.

### Changed
- Require Bridge 1.58.0 for experimental Codex shared app-server co-presence.
- Refresh store release notes.

### Fixed
- Keep copied Codex join commands scoped to the current session.
- Hide the Codex join command until the session can be resumed from Codex CLI.
- Keep Linux release cargokit precompiled binary overrides scoped to release builds.

## [1.96.1] - 2026-05-12

### Fixed
- Preserve saved SSH private keys when editing machines.
- Preserve jump host password and private key credentials when editing machines.
- Show saved private key status in the machine editor and localize related copy.
- Avoid keyboard overlap in bottom sheets with text fields.

## [1.96.0] - 2026-05-09

### Added
- Support mentioning directories from file mention completions.

### Changed
- Improve file mention filtering so path-based fuzzy queries can match full paths.
- Require Bridge 1.57.0 for directory mention candidates.

## [1.95.0] - 2026-05-09

### Added
- Add command completion scoring in the composer.
- Add configurable code font settings.

### Changed
- Refresh store release notes.

### Fixed
- Reduce jank when rendering long markdown history.

## [1.94.0] - 2026-05-08

### Added
- Add a focus mode for reviewing Git diffs.

### Changed
- Require Bridge 1.56.2 for the latest Bridge documentation and compatibility metadata.

### Fixed
- Tunnel Bridge WebSocket connections through SSH jump hosts.
- Avoid false project path error inference in session output.

## [1.93.0] - 2026-05-07

### Added
- Show the connected Bridge name in the session list.

### Changed
- Require Bridge 1.56.1 for the latest Git diff compatibility fixes.

### Fixed
- Clear stale Bridge connection state when switching machines.
- Support Bridge actions that use SSH private keys.
- Pass jump host passwords in the SSH smoke test.
- Handle non-ASCII untracked file paths in diff views.

## [1.92.0] - 2026-05-06

### Added
- Add SSH jump host credential support for remote machine connections.

### Fixed
- Keep Codex approval defaults separate from Claude approval defaults.

## [1.91.2] - 2026-05-05

### Fixed
- Use Sparkle's probe API for macOS update checks.
- Localize remaining mobile UI strings.

## [1.91.1] - 2026-05-05

### Changed
- Require Bridge 1.55.1 for Explorer file listings in non-Git projects.
- Localize Git unavailable tip copy across supported languages.

### Fixed
- Update Explorer empty state copy now that non-Git file listings are supported.

## [1.91.0] - 2026-05-05

### Added
- Add SSH jump host support for remote machine connections.
- Add a Google search action to the text selection menu.
- Render Codex plan updates as structured todo lists.

### Changed
- Require Bridge 1.55.0 for Codex plan update rendering.

### Fixed
- Clear stale pending session cards after session state changes.

## [1.90.0] - 2026-05-04

### Added
- Show queued user input on session cards.

### Changed
- Require Bridge 1.53.2 for restored image history and Codex resume compatibility.
- Refresh store release notes.

### Fixed
- Restore user images when loading session history.

## [1.89.2] - 2026-05-03

### Changed
- Require Bridge 1.53.1 for the latest Bridge compatibility fixes.

### Fixed
- Preserve existing prompt text when using voice input.

## [1.89.1] - 2026-05-03

### Fixed
- Prevent duplicate review prompts from appearing.

## [1.89.0] - 2026-05-03

### Added
- Surface Message History directly in the workspace session toolbar.

## [1.88.0] - 2026-05-02

### Added
- Add Codex conversation rewind and fork session recovery.

### Changed
- Require Bridge 1.53.0 for Codex rewind and fork session recovery.
- Show Codex rewind as a confirmation dialog and limit fork actions to the final Codex response.

### Fixed
- Localize Rewind and Fork UI copy across supported languages.

## [1.87.0] - 2026-05-02

### Added
- Add Codex conversation rewind support.
- Add image file previews from file peek actions.

### Changed
- Require Bridge 1.52.0 for conversation rewind and image file preview support.

### Fixed
- Restore session project actions from history.

## [1.86.1] - 2026-05-02

### Changed
- Refresh store release notes and screenshots for the latest mobile release.

### Fixed
- Localize queued message and reconnect copy across supported languages.
- Merge prompt history entries that share the same display text.
- Expand the workspace resize handle hit target.

## [1.86.0] - 2026-05-02

### Added
- Add session badges for Git dirty status and unsynced branches.
- Add a file peek action to the diff menu.
- Add separate Auto Rename settings for Claude and Codex sessions.

### Changed
- Require Bridge 1.51.0 for Git session badge metadata.
- Enable Auto Rename by default for new settings.

### Fixed
- Refresh the latest Bridge version after user actions.
- Improve the disconnect flow when a Bridge update is available.
- Prevent session name labels from overflowing.

## [1.85.0] - 2026-05-02

### Added
- Add an Auto Rename setting that names new sessions after the first agent response.

### Changed
- Require Bridge 1.50.0 for automatic session renaming.

### Fixed
- Keep add-directory suggestions above the keyboard.

## [1.84.0] - 2026-05-01

### Added
- Add Bridge-managed Prompt History with multi-Bridge sync, favorites, deletion, usage counts, and persistent filters.
- Add Prompt History migration controls for replacing Bridge history from old-format local history.
- Add sync status details that group registered machine names and endpoints by Bridge identity.

### Changed
- Require Bridge 1.49.0 for Prompt History sync.
- Remove Prompt History search and project chips in favor of persistent filter controls.
- Remove the old app-database backup and restore controls now that Bridge owns Prompt History.

### Fixed
- Record project paths for newly created prompt history entries.
- Hide project labels in prompt history rows.

## [1.83.2] - 2026-05-01

### Changed
- Keep the saved machine primary action focused on connecting, with Bridge updates available from the machine menu.
- Let Bridge update checks use the latest published npm Bridge version in addition to the app's minimum recommended version.
- Show current and latest Bridge versions in connection settings, including retry states when the latest version check fails.

### Fixed
- Refresh machine health and version status after failed Bridge update attempts so stale connection state is not left on screen.

## [1.83.1] - 2026-04-30

### Changed
- Put the App Icon entry first in General settings and keep language-related controls grouped together.
- Point Korean public links and store metadata at the localized documentation pages.

### Fixed
- Clarify the App Icon settings subtitle with the current device type instead of showing the Supporter perk message in the settings list.

## [1.83.0] - 2026-04-30

### Added
- Add Korean app localization, authentication help, store metadata, and store screenshots.

### Changed
- Require Bridge 1.48.0 for Korean push notification localization.

## [1.82.0] - 2026-04-30

### Added
- Add a compact text density setting that can reduce in-app text scale while preserving the system text scale.
- Add Simplified Chinese App Store metadata and screenshots.

### Fixed
- Make single Ask User Question prompts scrollable when their content is long.

## [1.81.1] - 2026-04-30

### Fixed
- Show the Bridge version normally when update setup is unavailable but the connected Bridge is already current.
- Report missing remote `npx` during Bridge start instead of waiting for the start health check to time out.

## [1.81.0] - 2026-04-30

### Added
- Let the Bridge update banner open connection settings directly.
- Show setup guidance for Bridge updates when SSH or auto-start setup is missing.

### Changed
- Require Bridge 1.47.2 and label it as the recommended Bridge version.
- Improve machine card Bridge version wrapping in workspace layouts.

### Fixed
- Shorten Bridge start health checks while keeping update waits tolerant of npm startup time.

## [1.80.0] - 2026-04-30

### Added
- Add setup-based Bridge update actions from the machine card and connection settings
- Show Bridge version status in connection settings, including update availability and setup requirements

### Changed
- Require Bridge 1.47.1 so setup service restarts use non-interactive `npx --yes`
- Hide Bridge update actions unless the connected machine is online, SSH-configured, and running an older Bridge version

### Fixed
- Hide the server stop action when the Bridge server is not running
- Verify health and refreshed version after remote Bridge start or update before reporting success

## [1.79.2] - 2026-04-29

### Fixed
- Restore the first sent Codex message when reopening a session after cached history sequence gaps.

## [1.79.1] - 2026-04-29

### Fixed
- Use production APNs entitlements for iOS release builds and verify the signed IPA before TestFlight upload.

## [1.79.0] - 2026-04-28

### Added
- Add runtime session state caching so active sessions can reopen without refetching full history
- Add delta-based session history refresh for lower-bandwidth session screen entry
- Add offline pending actions for starting and resuming sessions
- Add offline Codex chat input queuing with base sequence conflict protection
- Add a scroll-first Git diff view mode

### Changed
- Require Bridge 1.47.0 for history delta sync and strict input acknowledgement support
- Improve offline pending session and queued input UX across Running and session screens

### Fixed
- Keep pending delivery input visible across session screen recreation and Running list refreshes
- Separate pending delivery input handling from the Bridge-managed Codex conversation queue
- Restore delivered pending input bubbles after reconnect acknowledgements or assistant responses
- Dedupe restored chat history entries

## [1.78.0] - 2026-04-27

### Added
- Add keyboard shortcuts for completion navigation in the chat composer
- Add keyboard shortcuts for prompt editing in the chat composer

### Fixed
- Pad macOS workspace pane actions so controls do not overlap window chrome
- Remove the empty native toolbar from the macOS app window

## [1.77.0] - 2026-04-27

### Added
- Add desktop context menus for session cards, user messages, and Git diff actions

### Fixed
- Clear the workspace session pane after stopping a session

## [1.76.0] - 2026-04-27

### Added
- Add Codex plugin completions to the `@` mention overlay and send selected plugins as `plugin://...` mentions
- Add Codex plugin metadata parsing and composer highlighting for plugin mentions

### Changed
- Require Bridge 1.46.0 for Codex plugin completion support
- Keep Codex apps under `$` and plugins under `@`, with updated input helper tooltips
- Relax review appeal eligibility and improve appeal action ordering

### Fixed
- Handle Codex plugin metadata whose starter prompts arrive as arrays without showing parse errors
- Restore Codex image generation history rendering

## [1.75.0] - 2026-04-25

### Added
- Recommend the macOS native app when the iOS app is running on Mac
- Add a settings link to the macOS GitHub Releases download page for iOS-on-Mac users

### Changed
- Promote the macOS desktop app out of beta in README documentation

## [1.74.0] - 2026-04-25

### Added
- Add a usage display mode toggle for switching how usage limits are shown

### Changed
- Improve completion keyboard navigation in the chat composer

### Fixed
- Enable Android voice input by declaring the required speech recognition permissions and service query
- Avoid macOS app bar overlap with window controls

## [1.73.0] - 2026-04-25

### Added
- Add a dedicated Codex image generation UI that keeps generated images visible by default

### Changed
- Require Bridge 1.45.0 for Codex app-server image generation result support

## [1.72.1] - 2026-04-25

### Fixed
- Prevent older apps from showing unknown-message errors when connected to a Bridge with Codex queue support

### Changed
- Require Bridge 1.44.1 for Codex conversation queue compatibility handling

## [1.72.0] - 2026-04-25

### Added
- Add Codex conversation queue support while a Codex turn is running
- Add queued Codex message steering, editing back into the composer, and cancellation controls

### Changed
- Require Bridge 1.44.0 for synchronized Codex conversation queue support
- Remove Codex failed-message tap retry behavior in favor of the Bridge-managed queue flow

## [1.71.1] - 2026-04-25

### Fixed
- Keep the workspace right pane synced with the selected center session and restore each session's last tool pane when returning to it

## [1.71.0] - 2026-04-25

### Added
- Add Codex additional writable directories to new sessions so another project can be available alongside the selected project
- Remember manually added directories and show them as suggestions next time

### Changed
- Compact the Codex additional directory controls and move explanatory text into the info tooltip
- Require Bridge 1.43.1 for Codex additional writable directory support and latest Codex approval mode handling

### Fixed
- Keep Codex approval mode consistent when resuming recent sessions by using the latest new-session defaults
- Hide Codex approval mode on Recent Sessions cards while keeping it visible for running sessions

## [1.70.3] - 2026-04-24

### Fixed
- Enable Sparkle's sandboxed installer launcher so macOS self-updates can complete installation and relaunch
- Preserve the full Sparkle appcast URL in macOS release builds

### Changed
- Add more detailed macOS Sparkle update diagnostics and local validation scripts

## [1.70.2] - 2026-04-24

### Fixed
- Constrain modal bottom sheet height on macOS so sheets no longer extend past the workspace toolbar

## [1.70.1] - 2026-04-24

### Fixed
- Use Sparkle's native update flow for macOS update actions when the signed appcast is configured

### Changed
- Add Sparkle update diagnostics to help identify why native update probes fall back to GitHub Releases

## [1.70.0] - 2026-04-24

### Added
- Add Codex Auto Review as an approval option in the new session flow

### Changed
- Update Codex approval display to show Auto Review consistently in session status
- Require Bridge 1.42.0 for the latest Codex Auto Review session handling

## [1.69.0] - 2026-04-24

### Added
- Add Sparkle-based in-app updates for macOS releases
- Publish signed Sparkle appcasts to GitHub Pages from the macOS release workflow

## [1.68.2] - 2026-04-21

### Changed
- Refine the iPad App Store screenshot messaging to better emphasize the tablet-optimized, IDE-like workspace experience

### Fixed
- Localize the new workspace empty states and left-pane actions in Japanese and Simplified Chinese

## [1.68.1] - 2026-04-21

### Changed
- Refresh the iPad App Store screenshots to match the latest workspace flows and orientations

### Fixed
- Avoid highlighting the running session in the narrow mobile layout when opening a session
- Show the Hide sessions button in the mock iPad workspace preview scenarios
- Increase the top clearance for macOS single-pane layouts so the window controls no longer crowd the session chrome

## [1.68.0] - 2026-04-20

### Added
- Add center-pane overlay navigation and right-pane session gallery support for the adaptive workspace on iPad and macOS
- Add native-feeling macOS workspace chrome that integrates the transparent titlebar with pane headers and session toolbars

### Changed
- Move narrow macOS layouts to render app chrome below the window controls while keeping adaptive workspace controls aligned in the titlebar zone

### Fixed
- Keep macOS window dragging limited to explicit top chrome drag areas so text selection and copy interactions work normally
- Refine macOS pane spacing, button grouping, and toolbar alignment to avoid overlap with the traffic lights in both wide and narrow layouts

## [1.67.0] - 2026-04-20

### Added
- Add an adaptive workspace layout that expands into 2-pane and 3-pane views on iPad and macOS
- Add dedicated iPad App Store screenshot scenarios for the workspace, approval context, and dark workspace flows

### Changed
- Split narrow mobile navigation from the multi-pane workspace shell so phone and tablet layouts behave independently
- Refresh the iPad screenshot capture workflow to target landscape layouts and keep the generated store assets aligned with the new workspace scenarios

### Fixed
- Improve pane headers, session highlighting, and tool-pane resizing so the multi-pane workspace is stable in daily use
- Prevent Tab indentation from firing during Japanese IME composition in the message composer

## [1.66.2] - 2026-04-20

### Fixed
- Preserve provisioning-derived entitlements when re-signing the macOS release app so GitHub Release builds can still save API keys in secure storage

## [1.66.1] - 2026-04-19

### Changed
- Update the macOS release workflow to provision Developer ID signing assets through App Store Connect before packaging the app

### Fixed
- Restore GitHub Release macOS builds by embedding the required provisioning profile in the signed app bundle
- Re-sign the released macOS app with hardened runtime and a secure timestamp so notarization succeeds

## [1.66.0] - 2026-04-17

### Added
- Add Claude Auto mode to the app's permission mode selection UI

### Changed
- Reorder Claude permission modes to Default, Accept Edits, Plan, Auto, and Bypass All

### Fixed
- Fall back to Default mode and resync the UI when Claude Auto mode is unavailable in the current environment

## [1.65.0] - 2026-04-17

### Added
- Add Codex profile selection to the New Session sheet

### Changed
- Refine the Codex profile precedence note copy and spacing so it reads as help text for the Profile field

### Fixed
- Keep Explorer history available until the session is explicitly stopped
- Preserve Explorer history when reopening an existing session

## [1.64.1] - 2026-04-17

### Fixed
- Prevent File Peek from crashing on TypeScript files when syntax highlighting hits missing upstream documentation comment grammars
- Show a clearer error when File Peek opens a symbolic link that points to a directory

## [1.64.0] - 2026-04-17

### Added
- Add Claude Opus 4.7 to the available model list when starting a new session

### Changed
- Improve Explorer navigation by keeping file history focused on recent open files
- Open file peek automatically after jumping to a file selected from Explorer history

## [1.63.0] - 2026-04-16

### Added
- Add a diff file list sheet and direct navigation between changed files
- Keep diff file actions available while git content is still loading

### Changed
- Remove in-app plan approval editing from the plan review flow

### Fixed
- Show structured MCP approval details and route question-style MCP approvals through the approval UI

## [1.62.0] - 2026-04-16

### Added
- Add a home support banner that can promote the Support entry point for eligible users

### Changed
- Route the home support banner through Settings, auto-scroll to the Support section, and highlight the in-app entry point
- Add a debug toggle to force-show the home support banner for UI verification

### Fixed
- Lazy-initialize FCM handlers to avoid startup issues in the mobile app

## [1.61.4] - 2026-04-15

### Changed
- Update public-facing Claude branding across docs, store metadata, and generated marketing assets while keeping Claude Code references where CLI compatibility matters

### Fixed
- Remove the remaining Claude usage OAuth path from the Bridge-backed mobile flow and keep Claude billing and usage links pointed at official pages
- Add Privacy Policy and Apple Standard EULA links to the Support purchase flow and metadata
- Restore the Support section position so it appears just above Spread in Settings
- Keep Support and App Icon settings visible without an active Bridge connection

## [1.61.3] - 2026-04-15

### Fixed
- Add Privacy Policy and Apple Standard EULA links to the Support purchase flow and metadata

## [1.61.2] - 2026-04-15

### Fixed
- Restore the Support section position so it appears just above Spread in Settings

## [1.61.1] - 2026-04-15

### Fixed
- Keep Support and App Icon settings visible without an active Bridge connection

## [1.61.0] - 2026-04-14

### Added
- Add Supporter purchases with one-time and monthly support flows via RevenueCat
- Add a dedicated Support screen with purchase actions, restore, and support history summaries
- Add alternate app icon selection as a Monthly Supporter perk on iOS and Android
- Add localized supporter documentation and Apple review checklist for purchase submission

### Changed
- Refine supporter copy, labels, and package presentation across settings and purchase flows
- Update support wording from Coffee to Drink to match the current product presentation

## [1.60.0] - 2026-04-11

### Added
- Support always-allow approvals for MCP tool requests in Codex sessions

### Fixed
- Avoid async `BuildContext` access warnings in Claude and Codex session screens

## [1.59.0] - 2026-04-11

### Added
- Link Claude usage settings to the official billing and subscription pages from Settings

### Changed
- Upgrade Marionette Flutter integration to 0.5.0

### Fixed
- Deduplicate Codex approval "why" copy in the mobile UI

## [1.58.0] - 2026-04-08

### Added
- Align Codex approval UI with CLI (plan/apply mode labels and actions)

### Fixed
- Soften Codex plan continue label

## [1.57.1] - 2026-04-08

### Fixed
- Fix file peek detection not working on session screens (context.read → context.watch for FileListCubit)
- Add bare file path detection without backticks (BareFilePathSyntax)
- Refresh file list on tool results and pending session resolution

## [1.57.0] - 2026-04-08

### Added
- Enhance approval UI with permission details and push notifications

### Fixed
- Route McpElicitation through permission path for proper approval UI in Codex sessions
- Simplify approval bar UI
- Remove deprecated gpt-5.2-codex model from Codex model list

## [1.56.1] - 2026-04-08

### Fixed
- Preserve composer token highlight during IME composing

## [1.56.0] - 2026-04-07

### Added
- Token highlighting and Codex skill completion in composer
- Split slash and dollar completions for Codex

### Changed
- Tune token highlight colors in composer

### Fixed
- Preserve MCP elicitation approval type in Codex sessions

## [1.55.0] - 2026-04-04

### Changed
- Improve file peek detection using project file list

## [1.54.0] - 2026-04-02

### Added
- Explore file browser for navigating project files

## [1.53.0] - 2026-04-02

### Added
- Codex approval policy display in session cards and environment summary

### Fixed
- Preserve initial approval policy in Codex session UI
- Show "Changes" instead of project name in git diff mock AppBar

## [1.52.0] - 2026-04-01

### Changed
- Polish git diff screen: redesigned project header, swipe action backgrounds, and view mode segment control
- Refactored git screen layout for improved readability and usability

## [1.51.1] - 2026-03-31

### Fixed
- Enable Apple Keychain storage for API keys on iOS and macOS
- Support secure Bridge connections via `wss://` and `https://`

## [1.51.0] - 2026-03-30

### Added
- Git Operations UI: stage/unstage, commit, branch checkout, fetch/pull/push from the app
- Swipe-to-stage/unstage and swipe-to-revert (discard) on file headers
- Long-press context menu on file headers with Request Change flow
- Branch indicator chip with branch selector in Git Screen
- Remote status display with fetch/pull/push in bottom bar
- Revert (discard changes) support via swipe and bridge handler

### Changed
- Rename DiffScreen → GitScreen to reflect expanded scope
- Wrapped diff is now the default view
- Auto-refresh UI after push/commit operations

### Fixed
- Dismissible assertion error on Staged tab
- Mock loading, bottom bar layout, single line numbers, swipe control
- Clarify request change diff preview
- Unify hunk long-press actions

## [1.50.0] - 2026-03-29

### Added
- File Peek: tap file paths in assistant messages to preview file contents in a bottom sheet
- Partial path resolution: automatically resolve shortened paths (e.g. `lib/main.dart`) against the project file list, with a picker for ambiguous matches
- Syntax highlighting in File Peek matching the chat code block style
- Markdown raw/preview toggle (Tt button) in File Peek
- Copy @path button for pasting file references into chat input

### Changed
- Remove unused list_dir/DirListing infrastructure (directory browsing handled client-side)

## [1.49.0] - 2026-03-27

### Added
- Native localization for iOS and Android (en, ja, zh-Hans) — localized permission dialogs and OS-level UI
- Improve @mention file list with untracked files and relevance scoring
- Improve resume command copy for worktree and permission modes

### Changed
- Refactor new session sheet with dynamic tabs and provider-colored project tiles

## [1.48.1] - 2026-03-27

### Changed
- Upgrade Flutter SDK from 3.41.4 to 3.41.5 (Dart 3.11.3)
- Upgrade Shorebird from 1.6.88 to 1.6.91
- Update marionette_flutter to ^0.4.0 and remove git dependency override

## [1.48.0] - 2026-03-24

### Added
- Hide bridge-dependent settings sections when disconnected
- Hide AppBar on scroll with floating SliverAppBar in session list

### Changed
- Swap default Claude model order: opus 4.6 before opus 4.6[1m]
- Update expected Bridge Server version to 1.28.0

## [1.47.3] - 2026-03-22

### Changed
- Replace AnimatedList with reverse ListView.builder for chat message rendering

### Fixed
- Server entries in chat history now inherit timestamp from user messages
- Flaky unseen sessions test using future date far enough from buffer

## [1.47.2] - 2026-03-21

### Fixed
- Approval buttons styling and localization refinements
- Plan mode glow effect unified for Codex to match Claude
- iPad screenshots retaken with correct themes

## [1.47.1] - 2026-03-21

### Fixed
- Approval button overflow and split Claude/Codex labels

## [1.47.0] - 2026-03-21

### Added
- BottomSheet pattern for all mode selectors (Approval, Sandbox, Model, Effort/Reasoning) with localized descriptions
- Category subtitles in BottomSheets explaining each setting's purpose
- Provider-specific Sandbox descriptions (Codex defaults on, Claude defaults off)
- Localized effort/reasoning level descriptions (en, ja, zh)

### Changed
- Removed "Default" option from Model, Effort, and Reasoning selectors for clarity
- Model pre-selects first available model; Effort defaults to Medium; Reasoning defaults to High
- Claude Effort selector only appears when an Opus model is selected
- Unified branding to CC Pocket in store metadata

## [1.46.0] - 2026-03-21

### Added
- Mode descriptions displayed in new session sheet for better discoverability
- Simplified Codex session metadata and new session mode selection
- Plan mode toggle without restart when Codex session is idle

### Changed
- Localized mode descriptions and restored Claude mode grouping

### Fixed
- Cleared plan mode immediately after approval to prevent stale state
- Ignored placeholder model name on Codex session resume
- Fixed 14 failing tests from mode bar and session sheet changes

## [1.45.0] - 2026-03-20

### Added
- Redesigned session modes around Codex-style Execution and Plan controls
- Clarified approval dialog labels with explicit "Allow Once" and session-scoped approval wording

### Fixed
- Rolled back session mode changes locally when a Bridge mode update fails

## [1.44.1] - 2026-03-20

### Added
- Unified segmented button selection color styling in settings

### Fixed
- Safely displayed resolved Codex environment details on init
- Corrected macOS app update download URL resolution from GitHub Releases assets

## [1.44.0] - 2026-03-19

### Added
- Simplified Chinese (简体中文) language support
- Copy resume command from recent sessions for quick continuation
- Surface primary session settings (model, permission mode) in session view
- Codex approval amendment details display
- Codex sub-agent session metadata display
- Dedicated API key required error card with clear guidance
- Codex as the default entry point
- "More" button positioned inline at bottom-right with gradient fade

### Changed
- Reverted Flutter to 3.41.4 (Shorebird compatibility)
- Softened scroll-to-bottom button appearance
- Improved worktree section layout in new session sheet
- Removed prefixIcon from model dropdowns in new session sheet
- Removed copy button from API key required card
- Hidden terminal integration behind feature flag

### Fixed
- Chat scroll adjustment when keyboard appears
- Unseen session buffering stabilization
- Restart drafts preserved across session switch
- MCP images restored in Codex session history
- Codex app-server approval protocol alignment

## [1.43.0] - 2026-03-19

### Added
- Expandable summary text for long approval commands — tap "more"/"less" to toggle full command display
- gpt-5.4-mini model option for Codex sessions

### Fixed
- Unified tool approval button order and color semantics across Claude/Codex
- Reduced unnecessary rebuilds triggered by Android notification shade
- Prevented false auth error on long assistant messages
- Renamed "Experimental" label to "Preview" for App Store review safety

## [1.42.0] - 2026-03-18

### Added
- Graceful degradation for unsupported Bridge messages (older Bridge versions show update hint instead of errors)

### Changed
- Simplified auth error troubleshooting — clearer guidance with `claude` / `/login` instead of raw CLI commands
- Reframed remote login troubleshooting documentation
- Updated store screenshots to light theme with iOS app icon
- Updated feature graphic to light theme

### Fixed
- Store screenshots regenerated with correct bold font weight
- Suppressed "Invalid message format" error from older Bridge versions

## [1.41.2] - 2026-03-17

### Fixed
- "Invalid message format" error when opening a session screen (missing `refresh_branch` parser case)

### Changed
- License changed from MIT to FSL-1.1-MIT

## [1.41.1] - 2026-03-17

### Fixed
- Japanese IME composing Enter no longer sends message (was triggering send during kanji conversion)
- macOS app name changed from "ccpocket" to "CC Pocket" (Dock, menu bar, title bar)
- macOS app icon replaced from Flutter default to CC Pocket icon
- Keep planning input field on session card now correctly allows newlines on desktop
- Git branch display not refreshing when opening session or tapping branch chip

## [1.41.0] - 2026-03-17

### Added
- Keyboard shortcuts for macOS desktop (Cmd+N: new session, Cmd+K: search, Tab: toggle provider, Cmd+Enter: start/approve, Cmd+Shift+P: permission mode, Tab/Shift+Tab: indent/dedent)
- Auto-update check via GitHub Releases on macOS

## [1.40.0] - 2026-03-16

### Added
- macOS desktop support
- Desktop keyboard shortcuts (Enter to send, Shift+Enter for newline)
- Drag & drop image attachment on desktop
- Cmd/Ctrl+V clipboard image paste (with text paste fallback)
- macOS release workflow (Developer ID signing + notarization + DMG)

### Changed
- Disabled mobile-only features on desktop (QR scan, voice input, Shorebird OTA, store review)

## [1.39.0] - 2026-03-15

### Added
- Auth help screen with troubleshooting guide for authentication errors
- Graceful handling of non-git projects

### Fixed
- Dismiss keyboard on approval UI header tap and scroll
- Approval overlay scroll support (SingleChildScrollView)
- Content padding overflow prevention
- Chat content clipping above approval overlay
- Approval overlay keyboard layout refinement
- Bottom overlay height sync improvement

### Changed
- Refactored to unified BottomOverlayLayout for approval/question overlays

## [1.38.0] - 2026-03-13

### Added
- Bridge update banner when server version is outdated

### Changed
- Removed stop button from running session card

## [1.37.1] - 2026-03-13

### Changed
- Unified swipe actions to Slidable circular button style

## [1.37.0] - 2026-03-13

### Added
- iOS-style swipe actions with Slidable (replacing Dismissible)
- Dynamic line-number column width in diff view
- Line-number width test mock scenario

## [1.36.0] - 2026-03-13

### Added
- Codex Skills (Prompts) support with rich metadata and SkillUserInput
- Multi-image selection with 5-image limit for attachments
- Diff toggle compare mode with reversed slider direction
- 3-state expandable UI for tool use commands
- Tap-to-zoom for attached image thumbnails

### Changed
- Removed Claude auth login feature

### Fixed
- Sandbox state decoupled between Claude and Codex in new session sheet
- Provider-aware sandbox defaults and UI presentation
- Diff slider hint and overlay controls repositioned above mode selector

## [1.35.0] - 2026-03-11

### Added
- Unseen indicator for idle sessions with new activity (bold text + glow dot)
- Expandable project history in new session sheet (show more/less toggle)

### Fixed
- White screen crash caused by BlocProvider context mismatch in unseen sessions
- False-positive unseen indicators when sending messages or creating new sessions

## [1.34.0] - 2026-03-08

### Added
- Codex approval mock scenarios with improved section organization in mock preview

### Changed
- Codex MCP tool approval now displays as ApprovalBar instead of AskUserQuestion dialog

### Fixed
- Model label clipping in new session advanced section
- FAB hidden when keyboard is visible on session list
- Duplicate screen on session restart and rewind (sourceSessionId-based matching)
- Usage API auto-refresh cooldown to prevent excessive requests
- Codex permissionMode tracked as mutable state, updating correctly on restart
- Codex permissionMode forwarded on session resume for proper mode persistence
- Claude auth status flow improvements

## [1.33.0] - 2026-03-08

### Added
- Claude authentication flow in settings for API key management
- Extended FAB with "New" label and raised position for better accessibility

### Changed
- Improved error messages with errorCode and structured UI display

### Fixed
- Upgraded Flutter 3.41.2 → 3.41.4 to fix iOS launch crash
- Reset plan mode state after exit approval

## [1.32.0] - 2026-03-07

### Added
- In-app review eligibility tracking based on session completion

### Fixed
- Android autofill popup fully disabled with null autofillHints (empty list was insufficient)

## [1.31.0] - 2026-03-07

### Added
- In-app review prompts for user feedback
- Swipe gesture to switch between Claude and Codex in new session sheet
- Swipe-to-archive with confirmation dialog for recent sessions
- Dynamic model list delivery from Bridge Server

### Changed
- Model lists updated to latest available versions

### Fixed
- Image MIME type detection using magic bytes instead of file extension
- Android autofill on prompt input field
- App Store compliance: removed Apple trademark and OpenAI references from metadata

## [1.30.0] - 2026-03-03

### Added
- Project path validation with `BRIDGE_ALLOWED_DIRS` whitelist support
- Allowed directories display in New Session sheet for path input assistance
- API key SecureStorage migration (from SharedPreferences plaintext to FlutterSecureStorage)
- Dismissible swipe-to-delete for recent projects with confirmation dialog

### Changed
- Reactive project list: projects appear immediately on connect (fixed broadcast stream race condition)
- Project removal UI changed from long-press to swipe gesture

### Fixed
- Recent projects not appearing in New Session sheet on first connect (broadcast stream timing)

## [1.29.0] - 2026-03-02

### Added
- Claude model name display on session cards

### Changed
- Improved session card layout with better date/time alignment
- Improved bottom sheet visibility in dark mode
- Consolidated store screenshots from 8 to 7 scenarios

### Fixed
- Date/time alignment in session card meta row
- Bottom sheet background contrast in dark mode

## [1.28.0] - 2026-03-01

### Added
- Plan mode rotating light animation on session mode bar border
- Orbiting green light on session card status dot during Plan mode
- Slash command button in chat input (replaces dedent when input is empty)
- @ mention button in chat input bar
- New mock scenarios for store screenshots (Coding Session, Task Planning)

### Changed
- Redesigned session card UI with unified status colors and compact header
- Plan mode visuals: removed Plan text badge, orbit indicator limited to active states (Working/Needs You)
- Updated all store screenshots with latest UI

### Fixed
- Codex sandbox mode switching now works correctly
- Store screenshot extension error codes (valid range 0-16)
- Session card status dot clipping and Plan border padding

## [1.27.0] - 2026-02-28

### Added
- Full-screen image comparison viewer for diff screen
- Lazy loading, combined requests, and image caching for diff view

### Fixed
- Prevent app freeze when opening diffs with many images
- Handle session creation failure gracefully instead of hanging on loading screen

## [1.26.0] - 2026-02-28

### Added
- Floating SessionModeBar with transparency over chat list
- Glowing StatusLine indicator replacing dot-based StatusIndicator
- Indent settings for markdown bullet lists in chat input
- Image change support for git diff screen (auto-display up to 1MB, max 5MB)
- Display main repo branch name in worktree list
- Ask user free-text submit flow improvements
- Granular upload controls (screenshots/metadata/images) in metadata workflow

### Changed
- Reorganized session UI buttons and consolidated into overflow menu
- Compact header layout with updated icons for Message History and attach image
- Permission mode colors/order aligned with Claude Code CLI
- Compose script always syncs ja screenshots from en-US source
- Store screenshots updated with new session UI layout

### Fixed
- SessionModeBar horizontal centering and content width fitting
- BranchChip tap restored with Rename added to overflow menu
- Diff background color fill to full viewport width for short lines
- Recent sessions loading and archive UX improvements

## [1.25.0] - 2026-02-26

### Added
- 8 new store screenshot mock scenarios (approval list, multi-question, markdown input, named sessions, image attach, git diff, new session)
- Framed screenshots for iPhone/iPad in EN/JA with updated compose script

### Changed
- Store descriptions and README features rewritten to highlight mobile-first capabilities
- Store subtitle updated to "Coding AI in Your Pocket"

### Fixed
- File path display in diff screen
- StoreDiffWrapper resource leak (converted to StatefulWidget for proper disposal)

## [1.24.0] - 2026-02-25

### Added
- Show compacting status during auto compact
- Tooltips on filter bar and chat input buttons
- Screenshot banner for README

### Changed
- Rename session filter label from "All Providers" to "All AI Tools"

### Fixed
- Preserve user message images and timestamps across history refresh
- Serve user images via HTTP for session re-entry (images no longer disappear when returning to a running session)
- Persist Claude session settings across resumes
- Resume existing session on "Edit settings then start"
- Preserve queued input ordering

## [1.23.0] - 2026-02-25

### Changed
- Session list filters unified into a single SessionFilterBar with active filter highlighting
- Filtering and search now handled server-side for better performance and consistent pagination
- Added 300ms debounce for search input and skeleton loading on filter switch

## [1.22.0] - 2026-02-24

### Added
- Session list filters: filter by provider (Claude/Codex) and named/unnamed sessions, with name search
- Shorebird update track switching: change between stable and staging tracks via hidden debug screen

### Changed
- Shorebird auto_update disabled; app now manually controls update checks with track selection

### Fixed
- Update app name and subtitle metadata for App Store resubmission

## [1.21.2] - 2026-02-24

### Changed
- Recommend `npx @ccpocket/bridge@latest` in setup guide and tutorials to ensure users always run the latest Bridge Server

## [1.21.1] - 2026-02-24

### Fixed
- Android 16KB page size compliance: use 16KB-aligned irondash fork for Google Play
- Remove brand names from subtitle for App Store guideline 4.1

## [1.21.0] - 2026-02-24

### Added
- Session archive: hide historical sessions from the session list via long-press menu
- Push notification privacy mode: hides project names, session names, and message content
- Session name displayed in push notification titles

### Fixed
- Duplicate submit button on single multi-select AskUserQuestion

## [1.20.0] - 2026-02-23

### Added
- GitHub repository link and changelog page in About section
- Setup guide updated to recommend `npx @ccpocket/bridge`

### Fixed
- Rename result message no longer triggers false error display
- Session name chip color adjusted for dark theme
- Elapsed time right-aligned in session cards
- Plan approval header layout and tap target improved

### Changed
- Redesigned session cards with compact inline session name and project badge
- Refined session name and project badge to use cohesive rounded chip styles

## [1.19.0] - 2026-02-23

### Added
- Session rename support for Claude Code and Codex (rename from chat AppBar or session list)
- Codex plan approval UI optimization with dedicated mock scenarios

### Changed
- Redesigned session cards: compact layout with inline session name and project badge
- Refined session name chip and elapsed time alignment in session cards
- Improved plan approval header layout and tap targets

### Fixed
- Rename result no longer shows false error bubble in chat (handle rename_result message)
- Codex session chat input now restores text draft correctly
- Plan approval button text no longer clipped
- Claude OAuth token refresh for usage API
- Session name chip color adjusted for dark theme

## [1.18.0] - 2026-02-22

### Added
- Codex app-server native collaboration_mode API integration (Plan mode)
- Codex plan approval flow: streaming plan text, approve/reject with feedback
- Codex AskUserQuestion routing for multi-question and single-question flows
- Talker logging for Bridge service errors and session state transitions
- Collaboration mode logging in Codex startup and turn/start

### Changed
- Bridge Server 1.0.0: Codex process rewritten for app-server protocol
- Unified permission/sandbox mode system across Claude and Codex sessions
- Replaced custom plan gate with native collaboration_mode in turn/start

### Fixed
- Permission mode preserved when re-entering Codex sessions from session list
- AskUserQuestion correctly routed in Codex history replay (no longer shows as generic approval)
- Plan Accept now transitions server out of Plan mode (collaborationMode always sent)
- Zombie approval dialogs no longer resurrect on history replay (synthetic tool_result)
- Plan approval race condition: queued input when inputResolve not ready

## [1.16.1] - 2026-02-22

### Added
- Push notification i18n: per-device locale support (English/Japanese) with Bridge-side translation
- ExitPlanMode push notification shows "Plan ready" / "プラン完成" instead of raw tool name
- "Update notification language" button in settings
- Plan approval enhancements: inline plan editing, feedback text field, approve-with-clear-context
- Multiple image attachments per message with draft persistence
- Multi-question AskUserQuestion: summary page, step indicators, improved PageView UX
- Prompt history backup & restore via Bridge Server
- Usage section: in-memory cache and animated gauge
- Markdown code block highlight and copy UX improvements
- `BRIDGE_HIDE_IP` option to mask IP addresses in Bridge Server

### Changed
- Redesigned Session List UI cards and filter chips
- Redesigned running session cards and New Session sheet (Graphite & Ember aesthetic)
- Refined theme: crisp monochrome base with vibrant provider accents
- Connection screen: unified new connections via MachineEditSheet (removed text fields)
- Debug bundle button moved to status indicator long press
- Removed swipe queue prototype

### Fixed
- Clear-context session switch and routing stability
- Hardcoded Japanese strings replaced with AppLocalizations
- Splash screen background set to black for neon icon visibility
- Segmented toggle and ChoiceChip contrast with onPrimaryContainer

## [1.14.0] - 2025-06-19

### Added
- iOS PrivacyInfo.xcprivacy for App Store compliance
- Android adaptive icon and dedicated notification icon
- Push notification enhancements: per-server settings, enriched content, auto-clear on launch

### Changed
- Migrated FCM auth from shared secret to Firebase Anonymous Auth
- Hardened Firebase security rules for store release

### Fixed
- Android heads-up notifications via FCM priority and channel settings

## [1.13.0]

### Added
- Inline diff display in ToolUseTile for Edit/Write/MultiEdit tools
- Base64 image extraction from tool_result content blocks
- Image attachment indicator on restored session messages

### Fixed
- History snapshot no longer overwrites live messages on idle/resume
- Session status and lastMessage propagate to session list in real-time

## [1.12.0]

### Added
- Message image viewer screen with session ID resolution
- Message history with jump support for Codex sessions
- Permission mode switching UI with color badges
- Quick approve/reject from session list cards
- Pending permission display in session_list with split approval UI by tool name

### Fixed
- Restored permissionMode/sandboxMode when re-entering running sessions
- Diff screen file name display improvements

## [1.9.0]

### Added
- i18n support with language selection in settings
- Slash command XML tags formatted as CLI-style display
- Skeleton loading for recent sessions

### Fixed
- History JSONL lookup for worktree sessions
- firstPrompt/lastPrompt extraction from JSONL for all recordings

## [1.8.0]

### Added
- Session recording and replay mode
- ReplayBridgeService for offline playback
- ChatTestScenario DSL for testing
- Debug screen with talker logging
- Message history redesigned as scrollable sheet with scroll-to support
- Recording metadata with session summary

### Fixed
- Replay stuck on starting state
- User message UUID backfill for rewind support

## [1.6.0]

### Added
- Setup guide for first-time users
- Image cache with extended_image
- Prompt history improvements
- Swipe queue approval screen prototype

### Fixed
- multiSelect single question submit button
- Duplicate messages when history received multiple times

## [1.4.0]

### Added
- Usage monitoring for Claude Code and Codex
- Prompt history with sqflite persistence
- Horizontal scroll sync across diff hunk lines
- Plan approval layout improvements
- Skill name display instead of full prompt in chat
- Session deep link (`ccpocket://session/<sessionId>`)

### Fixed
- Preserved original timestamps in restored session history
- Content parsing hardened against string format
- String content handling in JSONL user messages after interrupt

## [1.0.0]

### Added
- Initial release
- Real-time chat with Claude Code via WebSocket bridge
- Multi-session management (create, switch, resume, history)
- Tool approval/rejection from mobile
- Multiple connection methods: saved machines, QR code, mDNS auto-discovery, manual input, deep link
- Diff viewer with syntax highlighting
- Gallery for session images and screenshots
- Voice input
- Machine management with SSH remote start/stop/update
- Permission modes: Accept Edits, Plan Only, Bypass All, Don't Ask, Delegate
- AskUserQuestion with multi-question batch support
- Session-scoped tool approval rules
- Bridge Server with multi-session support and stdio ↔ WebSocket translation
