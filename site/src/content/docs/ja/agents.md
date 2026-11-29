---
title: エージェント別設定
description: Codex・Claude（API キー / Bedrock / Vertex / 明示的 OAuth）・Antigravity（agy）の設定方法。
---

CC Pocket は **Codex**・**Claude**・**Antigravity (`agy`)** の 3 つのコーディングエージェントに対応しています。利用するエージェントだけを設定してください。

## Codex

OpenAI の Codex CLI / Codex App とセッション履歴を共有できます。

### 認証方法
次のいずれかをホストマシンで設定します。

- ホストマシンで `codex` を実行してログイン（`~/.codex/auth.json` を自動利用）
- または環境変数 `OPENAI_API_KEY` を設定

### 主な対応機能
- Codex CLI / Codex App セッションの再開
- モデル選択・思考レベル（Reasoning Effort）・Plan モード切替
- 承認ポリシー / Sandbox モード設定
- Codex Imagegen によるチャット内画像生成
- 5 時間・週間のプラン使用量表示

---

## Claude

CC Pocket はホストマシン上で公式の Claude Agent SDK を実行し、既存の `.claude` 設定や `CLAUDE.md`、セッション履歴を共有します。

### 認証方法の選択

| 方式 | 設定方法 | 特徴 |
|---|---|---|
| **Anthropic API キー（既定・推奨）** | `ANTHROPIC_API_KEY` を設定 | 挙動が最も予測可能で安定 |
| **Amazon Bedrock** | `CLAUDE_CODE_USE_BEDROCK=1`, `AWS_REGION`（必要に応じ `AWS_PROFILE`） | Anthropic キー不要 |
| **Google Cloud Vertex AI** | `CLAUDE_CODE_USE_VERTEX=1` | Anthropic キー不要 |
| **Claude サブスクリプション認証（明示的オプトイン）** | `BRIDGE_ALLOW_CLAUDE_OAUTH=1` を設定して Bridge を再起動 | ホストの Claude Code ログインを利用 |

### サブスクリプション認証（`BRIDGE_ALLOW_CLAUDE_OAUTH=1`）について

CC Pocket はデフォルトで `ANTHROPIC_API_KEY` を使用します。Anthropic の公式ドキュメントには第三者ツールでの OAuth 利用に関する注意書きがあり、将来的に制限される可能性があるため、サブスクリプション認証は **管理者が明示的に有効化した場合のみ** 動作します。

- **Mac アプリで管理している場合**: 「この Mac の Bridge」の設定画面から Claude サブスクリプション認証を有効にし、Bridge を再起動します。
- **CLI で起動する場合**:

```bash
BRIDGE_ALLOW_CLAUDE_OAUTH=1 npx @ccpocket/bridge@latest
```

認証切れ時の再ログイン手順は [トラブルシューティング](/ja/docs/troubleshooting/) を参照してください。

---

## Antigravity (`agy`)

Google の Antigravity CLI（`agy`）と連携します。

### 認証方法
- **既定**: ホストマシンで一度 `agy` を実行し、Google アカウントでログインします。
- **Gemini API キー**: 環境変数 `CCPOCKET_ANTIGRAVITY_API_KEY`（または Mac アプリの Bridge 設定画面）にキーを設定すると API キー認証で利用できます。

### 補足
- モデル・思考レベル選択、プラン確認、チャット内画像生成、セッションごとのコンテキスト残量・アカウント表示に対応しています。
- 巻き戻し・フォーク・メッセージ編集・プラン残量クォータの直接取得は `agy` CLI 側に手段がないため未対応です。

---

## 使わないエージェントを非表示にする

アプリの **設定 > エージェント** から、各エージェントの表示をいつでもオン・オフできます。たとえば Codex のみをお使いの場合、Claude と Antigravity をオフにするとセッション作成画面やフィルターがシンプルになります。
