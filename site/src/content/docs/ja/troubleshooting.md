---
title: トラブルシューティング
description: 接続できないとき、Claude 認証エラー、Node.js バージョン不足、Bridge 更新などの解決策。
---

導入や運用でつまずきやすいポイントと解決方法をまとめています。

## スマホから Bridge に接続できない

1. **同じ Wi-Fi に接続しているか確認**: 自宅 LAN 接続では、スマホとホスト PC が同じネットワークにいる必要があります（ゲスト Wi-Fi は端末間通信が遮断されることがあります）。
2. **macOS のファイアウォール / ローカルネットワーク権限を確認**: システム設定 > プライバシーとセキュリティ > ローカルネットワークで CC Pocket が許可されているか確認してください。
3. **ポート 8765 の競合**: すでに別の Bridge や他プロセスが `8765` を使っている場合、起動に失敗します。Mac アプリの「この Mac の Bridge」画面のメニューからポート番号を変更するか、既存の CLI プロセスを停止してください。
4. **自宅の外から接続している場合**: ローカル IP（`192.168.x.x`）には到達できません。[Tailscale の設定](/ja/docs/remote-access/) を行い、Tailscale IP（`100.x.x.x`）で接続してください。

## Node.js が見つからない・バージョンが古い

Bridge Server の実行には **Node.js 22.19.0 以上** が必要です。

- **GUI で簡単に入れたい場合（Homebrew 不要）**: [nodejs.org](https://nodejs.org/) から macOS 用インストーラー（`.pkg`）をダウンロードして実行してください。Mac アプリの「この Mac の Bridge」画面にも直接開くボタンがあります。
- **Homebrew を使う場合**:

```bash
brew install node
```

インストール後、Mac アプリは自動で再試行して Bridge を起動します（または「再試行」を押してください）。

## Claude の認証エラーが出る（サブスクリプション利用時）

`BRIDGE_ALLOW_CLAUDE_OAUTH=1` で Claude サブスクリプション認証を利用中にエラーが出る場合、ログイン期限切れやトークン失効が原因のことがほとんどです。

### ホストマシンが手元にある場合
ターミナルで次を実行して再ログインし、Bridge を再起動してください。

```bash
claude auth login
```

（または `claude` を起動して `/login` を実行）

### 外出先など手元にマシンがない場合
スマホの SSH クライアント（Termius / Blink / Moshi など）からホストマシンへ SSH 接続し、`claude` → `/login` を実行して表示された URL をスマホのブラウザで開いてサインインすれば、その場から復旧できます。

## Bridge Server を最新バージョンに更新したい

- **Mac アプリ内蔵の Bridge（「この Mac の Bridge」）**: アプリ内の「この Mac の Bridge」画面を開き、**「再起動」** を押すだけで最新の `@ccpocket/bridge@1` が自動で取得・起動されます。
- **CLI で起動している場合**: 実行中のプロセスを停止（`Ctrl+C`）して `npx @ccpocket/bridge@latest` を再実行します。

## ログを確認したい

- **Mac アプリ**: **設定 > 接続 > この Mac の Bridge > ログを表示** から最新ログを確認できます。
- **ファイル直接確認**: `~/.ccpocket/logs/bridge.log` に出力されています。
- **環境診断**: ターミナルで `npx @ccpocket/bridge@latest doctor` を実行すると、Node.js・エージェント CLI・スリープ設定・ポート状態を一括診断できます。
