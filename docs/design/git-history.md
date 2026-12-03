# コミット履歴

Git 画面から直近のコミットと、各コミットの変更を読む。読み取り専用で、
別の Git クライアントを開かずに「最近何が入ったか」を確かめるためのもの。

## 範囲

- HEAD から辿れるコミットを新しい順に一覧する（件名、作者、日時、短いハッシュ、
  ブランチ・タグの印、マージの印）。50 件ずつ読み、末尾までスクロールすると続きを読む。
- コミットを選ぶと、本文と、そのコミットの diff を既存の diff 表示で開く。
- 入れないもの: グラフ描画、他ブランチの履歴、ブランチ・コミット間の比較、
  checkout・revert・cherry-pick などの操作、コミット内の画像の比較表示。

## プロトコル

| メッセージ | 内容 |
| --- | --- |
| `git_log` | `projectPath`, `requestId`, `limit?`（1〜200、既定 50）, `skip?` |
| `git_log_result` | `requestId`, `projectPath`, `skip`, `commits`, `hasMore`, `error?`, `errorCode?` |
| `git_commit_diff` | `projectPath`, `requestId`, `commit`（7〜64 桁の 16 進） |
| `git_commit_diff_result` | `requestId`, `projectPath`, `commit`, `diff`, `error?`, `errorCode?` |

- `requestId` は必須。結果は同じ型で返し、失敗時は `error` を付ける
  （[request-correlation.md](../request-correlation.md)）。
- `errorCode`: `path_not_allowed` / `git_not_available` / `commit_not_found` /
  `diff_too_large`（diff が 10MB を超えた）。
- `commits[].refs` は git の表記のまま（`HEAD -> main`, `origin/main`, `tag: v1`）。
  `authoredAt` は作者のタイムゾーン付き ISO 8601。
- diff は第1親との差分。マージコミットは「そのマージで入った変更」になり、
  最初のコミットは空のツリーとの差分になる。
- `commit` はハッシュだけを受け付ける。ブランチ名や `HEAD~1` のような式、
  `-` で始まる値は parser とハンドラの両方で弾く。

## 判断

- `get_diff` にコミット指定を足さず、別メッセージにした。古い Bridge は知らない
  キーを無視して作業ツリーの diff を返すため、コミットの diff と取り違える。
- ページ送りは `skip`。読み込み中に新しいコミットが入ると位置がずれるので、
  アプリは既に持っているハッシュを捨てて重複を避ける。更新ボタンで先頭から読み直す。
- 再接続時に読み直しはしない。待っていたリクエストは失敗にし、再試行は利用者が行う。

## 互換性

古い Bridge は `unsupported_message` を返す。履歴画面がそれを受けて
「Bridge の更新が必要」を表示し、チャットには通知を出さない。
新しい Bridge に古いアプリが繋いでも、送られないメッセージが増えるだけで影響はない。

## アプリの構成

- `features/git/state/git_history_cubit.dart`: `GitHistoryCubit`（一覧とページ送り）、
  `GitCommitDiffCubit`（1コミットの diff）。
- `features/git/git_history_screen.dart`: `GitHistoryScreen` と `GitCommitScreen`。
  Git ヘッダーの履歴ボタンから、いまのナビゲーターに積む。ワークスペースの
  右ペインではペイン内で遷移する。
- コミットの diff は `GitScreen(initialDiff:, header:)` を使う。ステージや破棄などの
  操作は出ない。
