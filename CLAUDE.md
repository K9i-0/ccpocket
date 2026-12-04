# Sozoro（旧 CC Pocket）

Claude Code / Codex / Antigravity 対応モバイルクライアント。Bridge は `packages/bridge/`（TypeScript / WebSocket）、アプリは `apps/mobile/`（Flutter / Dart）。npm workspaces を使う。

## 作業と完了条件

- 依頼された変更に必要な実装・検証・不具合修正まで継続する。指定済みの対象や承認を繰り返し確認しない。
- 計画には、その変更に必要な実装・検証・レビューを含める。調査や文書編集にアプリ起動・E2E・Webビルドを一律に追加しない。
- プロトコルやサービス境界を変更する複雑な実装では、判断と互換性方針を `docs/` に残す。
- 検証は変更範囲とリスクに応じて選ぶ。成功済みの検証は、新たな変更・失敗・未解決の懸念がなければ繰り返さない。
- 関連するローカル検証と、今回の変更に起因する失敗の修正・再検証は続けて行う。既存の無関係な問題は報告し、作業範囲を広げない。
- 機能単位でコミットする。Conventional Commits (`type(scope): description`) を使う。
- 基本は `main` ブランチで直接作業・コミットする。複数タスクをまとめてサブエージェントで並行対応するときのみ worktree + ブランチを作る。
- `main` へのコミットは確認なしで push する。
- worktree は `worktree.baseRef: "head"` でローカルの HEAD から作られる。作業開始時に `bash scripts/worktree-bootstrap.sh` を実行し、依存とビルドキャッシュをメインから複製する（gitignore 対象の設定ファイルは `.worktreeinclude` でコピーされる）。
- 並列実装の worktree では、ネイティブビルド（gradle・xcodebuild・`flutter run`/`flutter build`）とシミュレーターでのE2Eも各 worktree で行ってよい。テスト用Bridgeとシミュレーターは `bash scripts/e2e-env.sh` でworktree ごとに分ける（[e2e.md](.claude/skills/mobile-automation/references/e2e.md)）。作ったシミュレーターは worktree の片付け時に削除する。

## 変更対象ごとの参照

- Bridge のテスト・型チェック: [.claude/skills/test-bridge/SKILL.md](.claude/skills/test-bridge/SKILL.md)
- Flutter のテスト・解析・整形: [.claude/skills/test-flutter/SKILL.md](.claude/skills/test-flutter/SKILL.md)
- Claude 用プロセス（`sdk-process.ts`）の権限承認・状態・入力キュー・権限モードの動作変更: [.claude/skills/formal-check/SKILL.md](.claude/skills/formal-check/SKILL.md)
- Flutter UI の構成・状態管理: [.claude/skills/flutter-ui-design/SKILL.md](.claude/skills/flutter-ui-design/SKILL.md)
- UIの実行時検証・Bridgeとの統合検証が必要な場合: [.claude/skills/mobile-automation/SKILL.md](.claude/skills/mobile-automation/SKILL.md)
- 独立レビューが有効な変更、またはレビュー依頼: [.claude/skills/self-review/SKILL.md](.claude/skills/self-review/SKILL.md)
- ブラウザでのプレビューが必要な場合: [.claude/skills/web-preview/SKILL.md](.claude/skills/web-preview/SKILL.md)
- シミュレーターをリモートで見せる場合: [.claude/skills/sim-preview/SKILL.md](.claude/skills/sim-preview/SKILL.md)
- プロジェクト構成・接続設定・環境変数・プロトコルの概要: [docs/agent-project-reference.md](docs/agent-project-reference.md)。実際の型・設定はコードと照合する。
- 製品名の変更（CC Pocket → Sozoro）で変える名前・残す識別子・互換性方針: [docs/sozoro-rename.md](docs/sozoro-rename.md)。リポジトリ名・`com.k9i.ccpocket`・`~/.ccpocket` などは旧名のまま。
- macOS の開発版アプリ（Sozoro Dev、別ID・別データ）と署名の直し方: [docs/macos-dev-app.md](docs/macos-dev-app.md)
- Antigravity（`agy acp`）連携の開発・改修・検証: [docs/antigravity-acp-integration.md](docs/antigravity-acp-integration.md)。着手前に認証ルールを読む。

Bridge と Flutter の両方を変更する場合は両方の検証を選ぶ。文書のみの変更は参照・形式・内容を検証する。

## 運用上の制約

- 本番Bridgeの既定ポートは `8765`。E2Eでは `bash scripts/e2e-env.sh bridge` で起動するテスト用Bridge（8766 または 8769〜8799 の空きポート）を使い、本番を停止・再起動しない。終了時は自分が起動したプロセスだけ停止する。
- ランタイム操作は dart-mcp / Marionette（debug・profile）、権限ダイアログ等のネイティブUIは `mise exec -- agent-device`、テスト・静的解析・フォーマットはCLIを使う。詳細は `mobile-automation` を参照。
- 新しいクライアントメッセージは古いBridgeの `unsupported_message` に対応する。通常チャットは `_unsupportedActions`、直接応答を待つ専用UIはそのUI内で更新案内を扱う。
- TypeScript は ESM / strict / NodeNext module resolution。
- Antigravity（`agy`）の開発・検証では、エージェントが Google ログイン（サブスク枠）でプロンプトを送ってよい（2026-12-01 の規約改定を受けた所有者の決定。サブエージェント・E2E を含む）。目的は Sozoro の開発・検証に限り、`agy` を生のモデルプロキシ（別のエージェントループがモデル呼び出しの口として使う形）にしない。Google ログインで動かすときは `bash scripts/e2e-env.sh bridge --antigravity-login` か `node scripts/antigravity-acp-probe.mjs --login` を使う。APIキー認証（`bash scripts/e2e-env.sh bridge`、フラグなしの probe）も引き続き使える。既定プロファイルには `authenticate` を送らない。本番 Bridge の Antigravity セッションには入力を送らない。ユーザーに影響する製品側の変更（`agy -p /usage` の復活など）はこの対象外。詳細は [docs/antigravity-acp-integration.md](docs/antigravity-acp-integration.md)。

## リリース・配布

依頼された操作に対応するスキルを読む。リリース作成と既存ビルドの審査提出は別の操作。

- Bridgeリリース: [.claude/skills/release-bridge/SKILL.md](.claude/skills/release-bridge/SKILL.md)
- アプリリリース: [.claude/skills/release-app/SKILL.md](.claude/skills/release-app/SKILL.md)
- 既存ビルドの審査提出: [.claude/skills/submit-store-review/SKILL.md](.claude/skills/submit-store-review/SKILL.md)
- ストア素材・説明文: [.claude/skills/update-store/SKILL.md](.claude/skills/update-store/SKILL.md)
- ブランチのマージ: [.claude/skills/merge/SKILL.md](.claude/skills/merge/SKILL.md)
- PRをマージしたら、作者へのお礼コメントを必ず投稿する。マージ完了と、こちらで追加した修正・検証結果を簡潔に伝える。この投稿は継続的に承認済みで、都度確認は不要。投稿言語・形式は [.claude/skills/triage/references/comments.md](.claude/skills/triage/references/comments.md) に従い、投稿後に内容を確認する。

## ローカル補助

`.claude/agents/` に `code-reviewer` と `e2e-verifier` がある。利用できる環境で、独立したレビュー・検証が有効な場合に使う。
