# エージェント向けプロジェクト参照

Claude Code / Codex 対応モバイルクライアント

## プロジェクト構成

```
ccpocket/
├── packages/bridge/    # Bridge Server (TypeScript, WebSocket)
│   └── src/
│       ├── index.ts           # エントリーポイント
│       ├── websocket.ts       # WebSocket接続管理・メッセージの振り分け
│       ├── websocket/         # 振り分け先の処理（handlers/ がメッセージ種別ごとの入口）
│       ├── session.ts         # セッション管理 (SessionManager)
│       ├── claude-process.ts  # Claude CLIプロセス管理 (SDK経由)
│       ├── codex-process.ts   # Codex CLIプロセス管理 (SDK経由)
│       └── parser.ts          # stream-json パース・型定義
├── apps/mobile/        # Flutter Mobile App
│   └── lib/
│       ├── main.dart
│       ├── features/                      # Feature-first ディレクトリ
│       │   ├── chat_session/              # 共通チャットセッション (state/widgets)
│       │   ├── claude_session/            # Claude Code セッション画面
│       │   ├── codex_session/             # Codex セッション画面
│       │   ├── session_list/              # セッション一覧 (ホーム)
│       │   ├── connection/                # 接続・マシン管理
│       │   ├── diff/                      # Diff表示画面
│       │   ├── gallery/                   # ギャラリー画面
│       │   ├── message_images/            # メッセージ画像ビューア
│       │   ├── prompt_history/            # プロンプト履歴
│       │   ├── settings/                  # 設定画面
│       │   ├── setup_guide/               # 初回セットアップガイド
│       │   └── debug/                     # デバッグ画面
│       ├── models/messages.dart           # メッセージ型定義
│       ├── providers/                     # グローバルprovider
│       ├── services/bridge_service.dart   # WebSocketクライアント
│       ├── utils/diff_parser.dart         # Unified diffパーサー
│       └── widgets/                       # 共有Widget
└── package.json        # npm workspaces root
```

## コマンド

### Bridge Server
```bash
npm run bridge          # 開発サーバー起動 (tsx)
npm run bridge:build    # TypeScriptビルド
```

### Flutter App
```bash
cd apps/mobile && flutter run    # アプリ起動
cd apps/mobile && flutter test   # テスト実行
```

### 開発用一括再起動
```bash
npm run dev                      # Bridge再起動 + Flutterアプリ起動
npm run dev -- <device-id>       # デバイス指定付き
```

Bridge Serverの停止→再起動とFlutterアプリの起動を一括で行う。
Flutterアプリ終了時にBridge Serverも自動停止する。
スクリプト本体: `scripts/dev-restart.sh`

### GitHub Actions の費用集計

```bash
node scripts/gha-cost.mjs                     # 前回以降の実行だけ取得して集計
node scripts/gha-cost.mjs --no-sync --since 2026-11-01
```

非公開リポジトリだった場合の定価に換算した金額を、合計・月別・ワークフロー別・日別で出す（公開リポジトリなので実際の請求は $0）。取得済みの実行は `~/.cache/sozoro/gha-cost/` に残る。単価と換算の前提は `scripts/gha-cost.mjs` の冒頭にある。

## 技術スタック

- **Bridge Server**: TypeScript, WebSocket (ws), Node.js
- **Mobile App**: Flutter/Dart, shared_preferences
- **パッケージ管理**: npm workspaces

## Bridge Server アーキテクチャ

```
                                         ┌→ claude-process.ts ←SDK→ Claude Code CLI
Flutter App ←WebSocket→ websocket.ts ←→ session.ts ─┤
                                              ↕      └→ codex-process.ts ←SDK→ Codex CLI
                                          parser.ts
```

- `parser.ts` - Claude CLI stream-json出力のパースと型定義 (stream_event含む)
- `claude-process.ts` - Claude Code CLIプロセス管理 (Claude Agent SDK経由)
- `codex-process.ts` - Codex CLIプロセス管理 (Codex SDK経由)
- `session.ts` - マルチセッション管理 (SessionManager)
- `websocket.ts` - WebSocket接続管理・認証・メッセージルーティング（各メッセージの処理は `websocket/handlers/`）
- `index.ts` - エントリーポイント

## 環境変数

| 変数 | デフォルト | 説明 |
|------|-----------|------|
| `BRIDGE_PORT` | `8765` | WebSocketポート |
| `BRIDGE_IDLE_SESSION_TTL_MINUTES` | 無効 | 正の有限数を指定した場合だけ、その分数の無操作で待機セッションを終了。未設定・空・0・負数・不正値は無効。待機30件の保持上限は別途適用 |
| `BRIDGE_HOST` | `0.0.0.0` | バインドアドレス |
| `BRIDGE_API_KEY` | (なし) | APIキー認証 (設定時に有効化) |
| `BRIDGE_ALLOWED_DIRS` | `$HOME` | 許可するプロジェクトディレクトリ (カンマ区切り) |
| `BRIDGE_READONLY_DIRS` | 未設定 | ファイルのプレビュー・ダウンロード・Finder表示だけを許可する追加ディレクトリ (カンマ区切り、例: `/tmp,/private/tmp`)。プロジェクト・アップロード先・Git操作には使えない |
| `BRIDGE_RECORDING` | (なし) | セッション録画を有効化 (設定時に有効化) |
| `DIFF_IMAGE_AUTO_DISPLAY_KB` | `1024` (1MB) | Diff画像の自動表示閾値 (KB単位) |
| `DIFF_IMAGE_MAX_SIZE_MB` | `5` (5MB) | Diff画像の最大サイズ (MB単位、超過はテキストのみ) |
| `HTTPS_PROXY` | (なし) | プロキシ設定 (`http://`, `socks5://` 対応) |
| `SOZORO_ANTIGRAVITY_API_KEY` | (なし) | Antigravity 用の Gemini APIキー。未設定なら `agy` の Google ログインを使う。詳細は [antigravity-acp-integration.md](antigravity-acp-integration.md) |
| `SOZORO_ANTIGRAVITY_REQUIRE_API_KEY` | (なし) | `1` で、APIキー認証を確認できない限り Antigravity にプロンプトを送らない（エージェント検証用。`scripts/e2e-env.sh bridge` が設定する） |

### プッシュ通知 (FCM)

Bridge起動時にFirebase Anonymous Authで自動認証される。環境変数の設定は不要。
Cloud Functions (relay) がFCMトークンの管理とプッシュ送信を担当する。

## WebSocket プロトコル

### Client → Server メッセージ
- `start` - 新規セッション開始 (projectPath, sessionId?, continue?, permissionMode?)
- `input` - ユーザーメッセージ送信 (text, sessionId?)
- `approve` - ツール実行承認 (id, sessionId?)
- `reject` - ツール実行拒否 (id, message?, sessionId?)
- `answer` - AskUserQuestion応答 (toolUseId, result, sessionId?)
- `list_sessions` - セッション一覧取得
- `stop_session` - セッション停止 (sessionId)
- `get_history` - セッション履歴取得 (sessionId)
- `get_diff` - プロジェクトのgit diff取得 (projectPath)
- `list_directory` - 許可ルート配下のディレクトリ一覧取得 (path, requestId?)
- `git_log` - コミット履歴の取得 (projectPath, limit?, skip?, requestId)。設計は [design/git-history.md](design/git-history.md)
- `git_commit_diff` - 1コミットの diff 取得 (projectPath, commit, requestId)
- `read_file_for_edit` - 編集用にファイル全文を取得 (projectPath, filePath, kind?, requestId)。設計は [design/file-editor.md](design/file-editor.md)
- `write_file` - エディタからの保存 (projectPath, filePath, kind?, content, baseSha256, requestId)
- `list_ai_settings` - 編集できるグローバル AI 設定ファイルの一覧 (requestId)
- `github_list` - オープンなPR / Issue一覧取得 (projectPath, kind: "pr" | "issue", requestId)
- `github_item` - PR / Issueの本文と最新コメント取得 (projectPath, kind, number, requestId)

### Server → Client メッセージ
- `system` - システムイベント (init, session_created)
- `assistant` - エージェントの応答メッセージ (Claude Code / Codex)
- `tool_result` - ツール実行結果
- `result` - 最終結果 (コスト・所要時間含む)
- `error` - エラー通知
- `status` - プロセスステータス (idle/running/waiting_approval)
- `history` - メッセージ履歴
- `permission_request` - パーミッション要求
- `stream_delta` - ストリーミングテキスト差分
- `session_list` - セッション一覧（Claude モデル一覧のフィールドは [claude-model-list.md](claude-model-list.md)）
- `diff_result` - git diff結果 (diff, error?)
- `directory_listing` - ディレクトリ一覧結果 (path, directories, requestId?)
- `git_log_result` - コミット履歴 (requestId, projectPath, skip, commits, hasMore, error?, errorCode?)
- `git_commit_diff_result` - 1コミットの diff (requestId, projectPath, commit, diff, error?, errorCode?)
- `file_edit_content` - 編集用の全文 (requestId, projectPath, filePath, content, sha256?, sizeBytes?, error?, errorCode?)
- `ai_settings_list` - AI 設定ファイルの一覧 (requestId, roots, error?)
- `write_file_result` - 保存結果 (requestId, projectPath, filePath, sha256?, sizeBytes?, currentSha256?, error?, errorCode?)
- `github_list_result` - PR / Issue一覧結果 (requestId, projectPath, kind, repository?, items?, error?)
- `github_item_result` - PR / Issue詳細結果 (requestId, projectPath, kind, number, item?, error?)

GitHub系はBridgeホストの `gh` CLI を読み取り専用で使う（`github-cli.ts`）。型とエラーコードは [github-triage.md](github-triage.md)。

### Bridge 非対応メッセージの Graceful Degradation

アプリが新しいメッセージタイプを送り、古い Bridge が認識できない場合の処理基盤。

- **Bridge 側**: `errorCode: "unsupported_message"` + 元のタイプ名を返す (`websocket.ts`)
- **App 側**: `chat_message_handler.dart` の `_unsupportedActions` マップでタイプ別に振る舞いを制御
- **型とキーのずれ**: `parser.ts` と `messages.dart` の食い違いは型チェックで検出する。`messages.dart` を変えたら `apps/mobile` で `dart run tool/protocol_surface.dart` を実行する（[protocol-contract-check.md](protocol-contract-check.md)）
  - `suppress` (デフォルト) — ログのみ、UIに表示しない (バックグラウンド機能向け)
  - `showUpdateHint` — amber warning バブルで Bridge 更新を案内 (ユーザー操作向け)
- 通常のチャット操作は、新機能追加時に `_unsupportedActions` へ1行追加する
- 専用UIが直接レスポンスを待つ操作（例: `list_directory`）は、そのUI内で
  `unsupported_message` と元のタイプ名を照合し、Bridge更新案内を表示する

## リモートアクセス設定

### Tailscale経由
1. Mac・iPhoneの両方にTailscaleをインストール
2. Bridge Serverを起動 (`BRIDGE_HOST=0.0.0.0`)
3. Flutter AppのServer URLに `ws://<Mac_Tailscale_IP>:8765` を入力

### launchd永続化

plistテンプレートは `zsh -li -c "exec node ..."` でBridge Serverを起動する。
ログイン+インタラクティブシェル経由で起動することで、Terminal.appと同じ環境
（nvm, pyenv, Homebrew等の初期化を含む）が反映される。
`exec` によりzshプロセスはnodeに置き換わるため、余分なプロセスは残らない。

```bash
# 1. テンプレートを編集
cp packages/bridge/com.ccpocket.bridge.plist ~/Library/LaunchAgents/
# パスとAPIキーを実際の値に更新

# 2. ビルド
npm run bridge:build

# 3. サービス登録
launchctl load ~/Library/LaunchAgents/com.ccpocket.bridge.plist

# 4. 確認
launchctl list | grep ccpocket

# アンロード
launchctl unload ~/Library/LaunchAgents/com.ccpocket.bridge.plist
```

## MCP ツール使い分け

### 原則: DTD/VM Service接続が必要 = MCP、それ以外 = CLI

| 操作 | 推奨 | ツール |
|------|------|--------|
| アプリ起動 | **MCP** | dart-mcp `launch_app` |
| アプリ停止 | **MCP** | dart-mcp `stop_app` |
| ホットリロード | **MCP** | dart-mcp `hot_reload` |
| ランタイムエラー | **MCP** | dart-mcp `get_runtime_errors` |
| ウィジェットツリー | **MCP** | dart-mcp `get_widget_tree` |
| UI要素一覧 | **MCP** | marionette `get_interactive_elements` |
| UI操作 | **MCP** | marionette `tap` / `enter_text` / `scroll_to` / `double_tap` / `long_press` / `swipe` / `pinch_zoom` / `press_back_button` |
| ネイティブダイアログ・回転 | CLI | `mise exec -- agent-device alert accept` / `orientation landscape-left` |
| デバイス一覧 | CLI | `flutter devices` |
| 静的解析 | CLI | `dart analyze apps/mobile` |
| フォーマット | CLI | `dart format apps/mobile` |
| テスト | CLI | `cd apps/mobile && flutter test` |
| 依存関係 | CLI | `cd apps/mobile && flutter pub get` |

Marionette は release 以外（debug / profile）で有効。詳細は `/mobile-automation` スキルを参照。


環境設定・プロトコル・ランタイム操作が必要な場合に参照する。コマンドはリポジトリルート基準。
