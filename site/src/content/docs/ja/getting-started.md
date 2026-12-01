---
title: クイックスタート
description: Mac アプリまたは Bridge CLI を導入し、2 分でスマホと接続する手順。
---

CC Pocket は、**セルフホスト＆モバイルファーストの ADE（Agentic Development Environment）** です。**ホストマシン（Mac / Linux / Windows）上の Bridge Server** と **クライアントアプリ（iPhone / Android / iPad / Mac）** の 2 つを組み合わせて動作します。

## 必要な環境

- **Node.js 22.19.0 以上**（ホストマシン）
- 以下のエージェント CLI のうち **1 つ以上**:
  - [Codex CLI](https://github.com/openai/codex)
  - [Claude Code](https://docs.anthropic.com/en/docs/claude-code)
  - [Antigravity CLI (`agy`)](https://antigravity.google/product/antigravity-cli)

> 3 つすべてを入れる必要はありません。お使いのエージェントだけで利用でき、使わないエージェントはアプリの設定から非表示にできます。

## 方法 A：Mac アプリで始める（おすすめ）

Apple Silicon Mac（macOS 13 以降）をお使いなら、**macOS 版 CC Pocket** を入れるのが最も簡単です。Bridge Server の起動・ログイン時自動起動・ツール診断・QR 表示までアプリ内で完結します。

1. [Mac 専用ダウンロードページ](/mac/) から macOS 版アプリ（`.dmg`）をダウンロード（または Homebrew で導入）します。

```bash
brew install --cask cc-pocket
```

2. `.dmg` を開き、`CC Pocket` を「アプリケーション」フォルダにドラッグして起動します。
3. 未接続画面で **「この Mac の Bridge」** を開き、**「Bridge を起動」** をクリックします。
   - 初回はログイン項目・フルディスクアクセスの許可案内が表示されます（詳細は [仕組み・セキュリティ・macOS 権限](/ja/docs/security/)）。
   - Node.js が不足している場合は、画面内のボタンから公式インストーラー（`.pkg`）または Homebrew で導入できます。
4. 起動が完了すると **ペアリング用 QR コードが自動で展開** されます。
5. iPhone または Android に CC Pocket をインストールし、QR コードをスキャンします。

### ユニバーサルクリップボードで繋ぐ（iPhone + Mac）

同じ Apple ID の iPhone と Mac をお使いなら、カメラを向けなくても接続できます。

1. Mac 版 CC Pocket のペアリングカードで **「リンクをコピー」** をクリック
2. iPhone で CC Pocket を開き、未接続画面の **「コピーしたリンクから接続」** をタップ

## 方法 B：CLI で始める（Linux / Windows / Intel Mac）

Linux、Windows、Intel Mac、またはターミナルで直接管理したい場合は、`npx` コマンド 1 つで Bridge Server を起動できます。

```bash
npx @ccpocket/bridge@latest
```

起動するとターミナルに **QR コード** と接続 URL が表示されます。モバイル版 CC Pocket でスキャンすれば接続完了です。

毎回手動で起動する手間を省きたい場合は、常時起動サービス（macOS `launchd` / Linux `systemd`）として登録できます。

```bash
npx @ccpocket/bridge@1 setup
```

## 接続したら

- ホーム画面の **「＋」** からプロジェクトフォルダとエージェントを選んで新しいセッションを開始できます。
- すでに CLI や Codex App / Claude Code で作成した履歴がある場合は、「最近のセッション」からそのまま再開できます。
- 自宅の外からも接続したい場合は [外出先からの接続・常時稼働](/ja/docs/remote-access/) をご覧ください。
