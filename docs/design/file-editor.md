# 簡易エディタ

Sozoro の中でテキストファイルを直して保存する。`.claude` の設定や CLAUDE.md を
少し書き換えるために別のエディタを開かなくて済むようにするのが目的で、
IDE の代わりにはしない。

状態: 第1段（プロジェクト内の既存ファイル）と第2段（グローバルの AI 設定）を実装済み。
どちらも既存ファイルの編集だけで、新規作成・改名・削除はない。

## 決定済み（2026-12-04、所有者）

1. **書き込める範囲は読み取りより狭くする。** 読み取りは既定でホーム配下すべてだが、
   書き込みは「登録済みプロジェクトの配下」と「決まった AI 設定の場所」だけにする。
2. **`~/.codex` も対象に含める。** ただしユーザーが手で書く設定（`config.toml`、
   `AGENTS.md`、skills など）に限る。Codex Desktop のプロジェクト状態などの内部ファイルは
   引き続き書かない（[workspace-projects.md](../workspace-projects.md)）。
3. **モバイルにも出す。** デスクトップ専用にしない。

プレビュー（[file-peek.md](file-peek.md)）とファイルブラウザ（[file-browser.md](file-browser.md)）の
読み取りはこれまでどおりで、書き込みは本書のメッセージだけが行う。

## 段階

- **第1段（実装済み）: プロジェクト内の既存ファイル。** ファイルプレビューに「編集」を足す。
  新規作成・改名・削除はない。
- **第2段（実装済み）: グローバルの AI 設定。** 設定 › エージェント › 「AI 設定ファイル」から、
  Bridge が返す一覧を開く。ホームを自由に辿る画面は作らない。

## 書き込める場所

### プロジェクト（第1段）

`projectPath` が次のいずれかと（実パスで）一致し、対象がその配下（symlink 解決後も）にあること。
実装は [file-edit.ts](../../packages/bridge/src/file-edit.ts) の `resolveEditableFile` と、
[handlers/files.ts](../../packages/bridge/src/websocket/handlers/files.ts) の `fileEditScope`。

- ワークスペースに登録されたプロジェクトのルート（`WorkspaceStore`）
- プロジェクト履歴にあるパス（`ProjectHistory`）
- 実行中セッションの `projectPath` / `worktreePath`

加えて次を満たすこと。

- `isPathAllowed` を満たす（`BRIDGE_READONLY_DIRS` だけに入る場所は書けない）。
- プロジェクトのルートがホームそのもの、またはホームの祖先ではない。ホームでセッションを
  動かした履歴があっても、ホーム全体が書き込み対象になることはない。
- 実パスのどこにも `.git` を含まない（プロジェクト自体が `.git` の中にある場合も書けない）。
- 既にある通常ファイルである。
- 書き込み権限がある（読み取り専用のファイルは rename で置き換えられてしまうので明示的に
  断る）。ハードリンクが複数あるファイルは、他の名前と内容が分かれるので断る。どちらも
  `file_edit_read_only` で、開く時点と保存時の両方で確かめる。

読み取りと違い、`projectPath` をホームなどに差し替えて範囲を広げることはできない。

この制限は **誤操作の防止** が目的で、悪意のあるクライアントへの防壁ではない。Bridge に
接続できるクライアントはセッションを開始してエージェントに任意の書き込みをさせられるので、
認証（Bridge の APIキー）より強い保証にはならない。過去にセッションを動かしたフォルダは
履歴に残るので、広いフォルダ（例: `~/Workspace`）で動かしたことがあれば、その配下は書ける。

### AI 設定（第2段）

Bridge が持つ固定の一覧（[ai-settings.ts](../../packages/bridge/src/ai-settings.ts) の
`AI_SETTINGS_ROOTS`）に一致する場所だけ。

| フォルダ | 直下のファイル | 中身を編集できるフォルダ |
| --- | --- | --- |
| `~/.claude` | `CLAUDE.md`, `settings.json`, `settings.local.json`, `keybindings.json` | `skills`, `agents`, `commands`, `hooks`, `rules`, `output-styles` |
| `~/.codex` | `config.toml`, `AGENTS.md` | `skills`, `agents`, `rules`, `hooks`, `prompts` |
| `~/.agents` | （なし） | `skills` |

- 一覧にないもの（`.credentials.json`、`auth.json`、`history.jsonl`、`projects/`、
  `.codex-global-state.json` などの認証情報・履歴・セッション記録・内部状態）は編集できない。
- 一覧にあるフォルダの中でも、秘密を持ちそうな名前は編集できない（`isSensitiveSettingsName`）:
  `auth` / `oauth` / `token` / `secret` / `credential(s)` / `creds` / `password` を区切り
  （`.` `_` `-`）で含む名前（`token.json`、`client_secret.json` など）、`.env*`、`id_*`、
  `.netrc` / `.npmrc` / `.pypirc`、拡張子 `.pem` `.key` `.p12` `.pfx` `.keystore`、`.git` の中。
  判定はパスの各階層に効くので、`auth` という名前のフォルダの中身も編集できない（安全側に倒す）。
  `.md` / `.mdx` は説明文書として例外にする（`auth.md` は編集できる）。
- `CLAUDE_CONFIG_DIR` / `CODEX_HOME` でフォルダを移している場合は、その場所を対象にする。
- フォルダはパスの文字列ではなく実体（`dev:ino`）で見分ける。同じフォルダに別の綴り
  （macOS の `/System/Volumes/Data/...` など、`realpath` が戻さないもの）で届いても同じ規則が
  効く。ホームかどうかの判定も同じ。
- **実パス1つにつき規則は1つ。** これら3フォルダの配下は、要求の種別が何であってもこの一覧が
  決める。`~/.claude` がプロジェクト履歴に入っていても、プロジェクト内の symlink が
  `~/.codex/auth.json` を指していても、一覧にないものは編集できない。
- symlink は実体で判定する。`~/.claude/skills/x` が `~/.agents/skills/x` を指す場合は編集でき、
  3フォルダの外（別のリポジトリなど）を指す場合は AI 設定としては編集できない
  （そのリポジトリのプロジェクトから編集する）。
- **`BRIDGE_ALLOWED_DIRS` には左右されない。** この一覧そのものが許可になる。プロジェクトを
  `~/Workspace` だけに絞った Bridge でも、上の表のファイルは一覧・編集できる。エージェントは
  もともとこれらを読んで動いており、対象が固定の一覧に限られるため。ただし `settings.json` の
  `env` や hooks、`config.toml` の MCP 設定は秘密を含みうるうえ、エージェントが実行するコマンドを
  決める。Bridge に接続できるクライアントはこれらを読み書きできることになる。無効化の設定は
  今のところない（2026-12-04 時点で所有者の確認待ち。リリース前に決める）。
- 一覧は1つのスキル（または `skills` 以外の1フォルダ）につき 200 件、1フォルダ全体で 3000 件、
  深さ 6 までで打ち切り、`truncated` を返す。各フォルダは直下のファイルを先に載せる（参照
  ファイルが多いスキルでも `SKILL.md` が落ちない）。1MB 超・読み取り専用・ハードリンクなど、
  開いても断られるファイルは載せない。一覧に出ないファイルも、一覧の規則に合えば
  編集自体はできる（今のところアプリから開く入口はない）。

## プロトコル

| メッセージ | 内容 |
| --- | --- |
| `read_file_for_edit` | `projectPath`, `filePath`, `kind?`, `requestId` |
| `file_edit_content` | `requestId`, `projectPath`, `filePath`, `content`, `sha256?`, `sizeBytes?`, `error?`, `errorCode?` |
| `write_file` | `projectPath`, `filePath`, `kind?`, `content`, `baseSha256`, `requestId` |
| `list_ai_settings` | `requestId` |
| `ai_settings_list` | `requestId`, `roots[]`（`id`, `path`, `files[]`, `truncated?`）, `error?` |
| `write_file_result` | `requestId`, `projectPath`, `filePath`, `sha256?`, `sizeBytes?`, `currentSha256?`, `error?`, `errorCode?` |

`kind` は `project`（既定）か `ai_settings`。`ai_settings` のとき `projectPath` には
`ai_settings_list` の `roots[].path` を入れる。種別はクライアントが明示し、パスから推測しない。

`errorCode`: `file_edit_not_allowed` / `file_edit_read_only` / `file_edit_not_found` / `file_edit_not_file` /
`file_edit_not_text` / `file_edit_too_large` / `file_write_conflict` / `file_write_failed`。

- 編集用の読み取りは全文を返す。`read_file` の 5000 行切り詰めは使わない
  （切り詰めた内容を保存するとファイルが壊れる）。
- 対象は UTF-8 のテキストで、上限は 1MB。超える・NUL を含む・UTF-8 として不正なものは
  `errorCode` を返し、編集を始めさせない。BOM は内容の一部として往復させる。
- `sha256` はディスク上のバイト列のハッシュ。保存は `baseSha256` が現在のファイルと一致する
  ときだけ行う。違えば `file_write_conflict` と `currentSha256` を返し、上書きしない。
  エージェントが同じファイルを書き換えた場合に、どちらかを黙って失うのを防ぐ。
- ディスク上の内容が送られた `content` と既に同じなら、`baseSha256` が違っても成功を返す。
  応答を受け取れなかった保存をやり直しても競合にならない。
- 書き込みは同じフォルダの一時ファイルに書いてから rename する。パーミッションは引き継ぐ。
  symlink は実体のファイルに書き、リンク自体は置き換えない。
- 同じファイルへの保存は Bridge 内で1件ずつ順に処理し、rename の直前にもう一度ハッシュを
  確かめる。2台から同時に保存しても、通るのは片方だけで、もう片方は競合になる。
  エージェントなど別プロセスの書き込みとの間には、再確認から rename までの短い隙間が残る。
- 開いた後に 1MB を超えたファイルは、読み込まずに競合として返す（`currentSha256` なし）。
- 所有者・拡張属性・ACL は引き継がない。Bridge が強制終了すると `.sozoro-edit-*.tmp` が
  残ることがある。
- 検査した後で途中のフォルダが symlink に差し替えられた場合に備え、読み取りの直後と、
  書き込みの前・rename の直前に、パスが今も symlink を含まないことを確かめる。違えば
  `file_edit_not_allowed` で止める（隙間を狭めるもので、完全には塞げない）。
- 読み取りも書き込みと同じ検査を通す。編集できないファイルは読み取りの時点で断る。
- Bridge の受信ログに出るのはメッセージ種別だけで、`content` は記録しない。

## アプリ

- 入口はファイルプレビューの鉛筆ボタン（`file_peek_edit_button`）。画像・動画・音声・PDF・
  3D モデルには出さない。編集できるかどうかは開いてから Bridge が判定する。
- 幅 720 以上ではダイアログ、それ未満では全画面で開く。保存を一度でも送っていれば、閉じたときに
  プレビューを読み直す（応答を受け取れなかった保存も書き込まれている可能性があるため）。
- 入力欄は等幅の `TextField` と `re_highlight` による色付け（6000 文字まで。超えると色なし）。
  IME の変換中は色付けを止め、変換下線を標準の描画に任せる。`re_editor` は IME を各 OS で
  確かめられていないので採用していない。行番号・検索はない。
- 保存は Cmd/Ctrl+S とボタン。未保存の変更があるまま閉じるときは確認する。
- 競合時は「読み込み直す」「上書きする」を選ばせる。上書きは `currentSha256` を新しい
  `baseSha256` にして送り直すので、その間にさらに変わっていれば再び競合になる。
- 全行が CRLF のファイルは LF で編集し、保存時に CRLF へ戻す。改行が混在するファイルは
  変換せずそのまま扱う。
- どちらの要求もオフライン時のキューと端末への保存の対象外。接続が切れたら待機中の要求は
  失敗にし、後から自動で再送しない（古い内容で上書きしないため）。
- AI 設定の一覧は、ルート直下のファイル、スキルごと・フォルダごとの折りたたみ、絞り込み欄で
  表示する。タップするとプレビューを挟まずエディタを開く。
- requestId の系統は `edit-read` / `edit-write` / `ai-settings`。`file-list` や `git-commit` など既存の系統と
  前方一致させない（[request-correlation.md](../request-correlation.md)）。

## 互換性

古い Bridge は `unsupported_message` を返す。編集画面・AI 設定の一覧それぞれの中で
「Bridge の更新が必要」を示し、閲覧はこれまでどおり使える。
