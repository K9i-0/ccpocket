# 簡易エディタ

Sozoro の中でテキストファイルを直して保存する。`.claude` の設定や CLAUDE.md を
少し書き換えるために別のエディタを開かなくて済むようにするのが目的で、
IDE の代わりにはしない。

状態: 設計のみ（未実装）。コミット履歴（[git-history.md](git-history.md)）の次に着手する。

## 決定済み（2026-12-04、所有者）

1. **書き込める範囲は読み取りより狭くする。** 読み取りは既定でホーム配下すべてだが、
   書き込みは「登録済みプロジェクトの配下」と「決まった AI 設定の場所」だけにする。
2. **`~/.codex` も対象に含める。** ただしユーザーが手で書く設定（`config.toml`、
   `AGENTS.md`、skills など）に限る。Codex Desktop のプロジェクト状態などの内部ファイルは
   引き続き書かない（[workspace-projects.md](../workspace-projects.md)）。
3. **モバイルにも出す。** デスクトップ専用にしない。

これにより、[file-peek.md](file-peek.md) と [file-browser.md](file-browser.md) の
「読み取り専用・書き込みAPIなし」は、実装時に「閲覧は読み取り専用、編集は本書の範囲」に改める。

## 段階

- **第1段: プロジェクト内のファイル。** ファイルプレビューに「編集」を足す。
- **第2段: グローバルの AI 設定。** ファイルブラウザに「AI 設定」の入口を足し、
  既知の場所を一覧する。ホームを自由に辿る画面は作らない。

## 書き込める場所

### プロジェクト（第1段）

`projectPath` が次のいずれかと一致し、対象がその配下（symlink 解決後も）にあること。

- ワークスペースに登録されたプロジェクトのルート（`WorkspaceStore`）
- プロジェクト履歴にあるパス（`ProjectHistory`）
- 実行中セッションの `projectPath` / `worktreePath`

加えて `isPathAllowed` を満たすこと。`BRIDGE_READONLY_DIRS` は対象外。
`.git/` の中は書かない。

読み取りと違い、`projectPath` をホームなどに差し替えて範囲を広げることはできない。

### AI 設定（第2段）

Bridge が持つ固定の一覧に一致する場所だけ。候補:

- `~/.claude/`: `CLAUDE.md`, `settings.json`, `settings.local.json`, `keybindings.json`,
  `skills/`, `agents/`, `commands/`, `hooks/`, `rules/`, `output-styles/`
- `~/.codex/`: `config.toml`, `AGENTS.md`, `skills/`, `agents/`, `rules/`, `hooks/`, `prompts/`
- `~/.agents/skills/`

認証情報（`.credentials.json`、`auth.json` など）、履歴、セッション記録、キャッシュは
一覧に入れない。新規作成は一覧にあるファイル名とフォルダの中に限る。

## プロトコル（案）

| メッセージ | 内容 |
| --- | --- |
| `read_file_for_edit` | `projectPath`, `filePath`, `requestId` |
| `file_edit_content` | `requestId`, `projectPath`, `filePath`, `content`, `sha256`, `sizeBytes`, `error?`, `errorCode?` |
| `write_file` | `projectPath`, `filePath`, `content`, `baseSha256`, `requestId` |
| `write_file_result` | `requestId`, `projectPath`, `filePath`, `sha256?`, `sizeBytes?`, `currentSha256?`, `error?`, `errorCode?` |

- 編集用の読み取りは全文を返す。`read_file` の 5000 行切り詰めは使わない
  （切り詰めた内容を保存するとファイルが壊れる）。
- 対象は UTF-8 のテキストで、上限は 1MB。超える・バイナリ・UTF-8 でないものは
  `errorCode` を返し、編集を始めさせない。
- 保存は `baseSha256` が現在のファイルと一致するときだけ行う。違えば
  `file_write_conflict` と `currentSha256` を返し、上書きしない。エージェントが同じ
  ファイルを書き換えた場合に、どちらかを黙って失うのを防ぐ。
- 書き込みは同じフォルダの一時ファイルに書いてから rename する。パーミッションは引き継ぐ。
- 書き込み可否は、読み取り時にも同じ検査で判定して返す（編集ボタンを出すかどうかに使う）。

## アプリ

- エディタ部品は `re_editor` を第一候補にする（`re_highlight` と同じ発行元。行番号・検索・
  ハイライト）。採用前に macOS / Windows / Linux / iOS / Android での入力と IME を確かめる。
  問題があれば等幅 `TextField` に落とす。
- 保存は Cmd/Ctrl+S とボタン。未保存の変更があるまま閉じるときは確認する。
- 競合時は「読み込み直す」「上書きする」を選ばせる。
- 改行コードは読み込み時のもの（LF / CRLF）を保存時に維持する。
- 編集されるのは Bridge が動いているマシンのファイル。リモート接続時はその旨が分かる表示にする。

## 互換性

古い Bridge は `unsupported_message` を返す。編集画面の中で「Bridge の更新が必要」を示し、
閲覧はこれまでどおり使える。
