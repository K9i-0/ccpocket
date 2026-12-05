# Sozoro

**セルフホストで動く、モバイルファースト ADE。**

> Sozoro は以前 **CC Pocket** という名前でした。旧 npm パッケージ `@ccpocket/bridge` と `ccpocket://` リンクは引き続き使えます。

自分の Mac / PC で動く Codex・Claude・Antigravity を、スマホから動かすための **ADE（Agentic Development Environment）**。
デスクトップアプリの補助画面ではなく、指示・承認・Git 差分レビューまでスマホで終えられるように最初から設計しています。
スマホと Mac / PC は直接つながり、セッションの通信が Sozoro のサーバーを通ることはありません。

[Sozoroを見る](https://sozoro.k9i.app/?lang=ja) · [Mac版をダウンロード](https://sozoro.k9i.app/mac?lang=ja) · セルフホスト · 無料・オープンソース

[English README](README.md) | [简体中文版 README](README.zh-CN.md) | [한국어 README](README.ko.md) | [Türkçe README](README.tr.md)

<p align="center">
  <img src="docs/images/screenshots-ja.png" alt="Sozoro screenshots" width="800">
</p>

## インストール

1. セッションを実行する Mac / PC に、少なくとも1つのエージェント CLI を入れます:
   [Codex](https://github.com/openai/codex)、[Claude](https://docs.anthropic.com/en/docs/claude-code)、
   [Antigravity](https://antigravity.google/product/antigravity-cli) のいずれか。
2. 同じ Mac / PC に [Node.js](https://nodejs.org/) 22.19.0 以上を入れます。
3. Sozoro Bridge Server を起動します。
   - **Apple Silicon Mac（おすすめ）:** [Sozoro for Mac](https://sozoro.k9i.app/mac?lang=ja) を入れて「Bridge を起動」をクリックするだけ（ターミナル不要）。
   - **Linux / Windows / CLI:**

```bash
npx sozoro-bridge@latest
```

4. スマホに Sozoro をインストールし、Bridge Server が表示する QR コードをスキャンします。
5. プロジェクトを選び、Codex / Claude / Antigravity を選択して、アプリからセッションを開始します。

| プラットフォーム | インストール |
|------------------|--------------|
| **iOS / iPadOS** | <a href="https://apps.apple.com/app/id6759188790"><img height="40" alt="App Storeからダウンロード" src="docs/images/app-store-badge.svg" /></a> |
| **Android** | <a href="https://play.google.com/store/apps/details?id=com.k9i.ccpocket"><img height="40" alt="Google Play で手に入れよう" src="docs/images/google-play-badge-ja.svg" /></a> |
| **macOS** | [sozoro.k9i.app/mac](https://sozoro.k9i.app/mac?lang=ja) から最新の `.dmg` を直接ダウンロードできます（Homebrew Cask: `brew install --cask cc-pocket` にも対応）。全リリースは [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=macos) にもあります。Apple シリコン専用です（Intel Mac は 1.179.0 が最後の対応バージョンです）。 |
| **Linux（実験的）** | 最新の `.tar.gz` は [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=linux) からダウンロードできます。`linux/v*` タグのリリースを探してください。Arch Linux をお使いの場合は、コミュニティ管理の [AUR パッケージ](https://aur.archlinux.org/packages/sozoro-bin)を `yay -S sozoro-bin` でインストールすることもできます。 |
| **Windows（実験的）** | 最新の `.zip` は [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=windows) からダウンロードできます。`windows/v*` タグのリリースを探してください。 |

## 無料で利用できます

Sozoro は無料で利用できます。もし開発ワークフローに役立ったら、アプリ内の Supporter から応援してもらえると助かります。いただいた支援は、AI ツール利用料や継続開発の維持に使われます。

## できること

- **モバイルファーストのチャット操作。** セッションごとに、指示・返答・承認・質問がひとつの部屋にまとまります。Markdown、音声入力、画像添付にも対応し、スマホから軽快に指示を出せます。
- **端末をまたいで続きから。** CLIやアプリのセッションを、スマホ・タブレット・Macで再開。大きな画面ではチャット、ファイル、Gitの差分を並べた 3 ペイン ADE として使えます。
- **通信が途切れても、入力を保持。** オフライン中のメッセージは再接続後に自動送信。取りこぼした応答も復元します。新しい依頼の実行には接続が必要です。
- **つくる、見る、再生する。** CodexのImagegenで画像を生成し、チャットで確認。動画や音声ファイルもアプリ内で再生できます。
- **確認から反映まで。** ファイル閲覧、コード・画像の差分、stage、commit、push、revertに対応。並列の作業はgit worktreeで分けられます。
- **自分の Mac / PC でセルフホスト。** Mac・Linux・Windows上のBridge Serverでエージェントをローカル実行。中継サーバーは使いません。QRコード、保存済みホスト、Tailscaleで接続し、SSHからBridgeを管理できます。

## Why fork Sozoro?

Sozoro は MIT ライセンスです。完成済みアプリとして使うだけでなく、自分専用の
セルフホスト ADE を作るための土台として fork できます。

- Codex / Claude / Antigravity と、チームの Jira、Linear、GitHub、社内 REST API を組み合わせた内部向けクライアントを作れます。
- 使わない画面や機能を削ぎ落とし、日々のワークフローに特化したアプリにできます。
- Bridge 同期、承認フロー、プロンプト履歴、git 操作、ファイル閲覧、画像 / diff ビューアを再利用できます。
- ローカルのエージェントツールや既存のセッション履歴との互換性を保ちながら、プロンプトや MCP より GUI が向いている業務機能を追加できます。
- デスクトップ対応を拡張できます。macOS / Linux / Windows ビルドは現在利用できますが、Linux / Windows は継続検証環境が限定的なため experimental 扱いです。

実装の詳細は [technical stack page](https://sozoro.k9i.app/architecture/) または
[agent-readable Markdown](https://sozoro.k9i.app/architecture/stack.md) を参照してください。

## 仕組み

Sozoro は2つの部分で動きます。

```text
Sozoro app  <->  自分の Mac / PC 上の Bridge Server  <->  Codex / Claude / Antigravity
```

アプリは操作画面です。Bridge Server は、プロジェクト、シェル、git リポジトリ、
エージェント CLI にアクセスできる自分の Mac / PC 上で動きます。コードや認証情報はホスト型
クラウド IDE へ移さず、自分の Mac / PC でセルフホストしたまま使えます。

アプリと Bridge Server は直接つながり、セッションの通信は Sozoro のサーバーを通りません。
例外はプッシュ通知で、オンにした場合に限り短い通知文が Firebase を通ります。送られる内容と
プライバシーモードは[セキュリティの説明](https://sozoro.k9i.app/ja/docs/security/)にまとめています。

## リモートアクセス

同じネットワーク内では、QR コードまたは手入力の
`ws://` / `wss://` URL で接続できます。

自宅やオフィスの外から使う場合は、Tailscale がおすすめです。

1. Mac / PC とスマホに [Tailscale](https://tailscale.com/) を入れる
2. 同じ tailnet に参加する
3. Sozoro から `ws://<host-tailscale-ip>:8765` に接続する

常時起動するホストでは、Bridge Server をバックグラウンドサービスとして登録できます。

```bash
npx sozoro-bridge@1 setup
```

サービス化は macOS launchd と Linux systemd に対応しています。
macOS では Mac がスリープしている間 Bridge はオフラインになります。アイドルスリープを防ぐには、
システム設定 > バッテリー > オプション の「電源アダプタ接続時にディスプレイがオフのときに自動でスリープさせない」を
有効にしてください（または `caffeinate -s` を実行）。MacBook は蓋を閉じるとスリープするため、
電源・外部ディスプレイ・キーボードとマウスを接続したクラムシェルモードで使ってください。
現在のスリープ設定は `doctor` で確認できます。
`BRIDGE_ALLOWED_DIRS` などの Bridge 設定・service setup で保存される項目は
[Bridge package README](packages/bridge/README.md#configuration) を参照してください。

## 補足

- Claude セッションはデフォルトで `ANTHROPIC_API_KEY` を使います。公式文書の適用範囲が
  明確でないため、サブスクリプション認証には `BRIDGE_ALLOW_CLAUDE_OAUTH=1` による
  Bridge 側の明示的な有効化が必要です。
  詳細は [Claude 認証トラブルシューティング](docs/auth-troubleshooting.ja.md) を参照してください。
- Antigravity セッションは既定で `agy` CLI の Google ログインを使います。Bridge を動かす
  Mac / PC で `agy` を一度実行してサインインしてください。Sozoro は改変していない CLI を
  起動し、プロンプトはすべてあなた自身が書きます。Gemini の APIキーも使えます。
  巻き戻し、フォーク、メッセージ編集、費用の表示は `agy` 側に手段がないため未対応です。
  詳細は [Bridge の注意事項](https://github.com/K9i-0/sozoro/blob/main/packages/bridge/README.md#antigravity) を参照してください。
- Sozoro はセルフホストと最小限のデータ収集を前提にしています。Supporter 購入は
  同じ Apple ID / Google アカウント内で復元できますが、ストア間では共有されません。
  詳細は [Supporter / Purchases](docs/supporter_ja.md) を参照してください。
- macOS のスクリーンショット取得には、Bridge Server を実行するターミナルアプリへの
  画面収録権限が必要です。
- Sozoro は Anthropic / OpenAI / Google と提携、後援、または公式連携しているものではありません。

## 開発

```bash
git clone https://github.com/K9i-0/sozoro.git
cd ccpocket
npm install
cd apps/mobile && flutter pub get && cd ../..
```

よく使うコマンド:

| コマンド | 説明 |
|----------|------|
| `npm run bridge` | Bridge Server を開発モードで起動 |
| `npm run bridge:build` | Bridge Server をビルド |
| `npm run dev` | Bridge を再起動して Flutter アプリを起動 |
| `npm run test:bridge` | Bridge Server のテストを実行 |
| `cd apps/mobile && flutter test` | Flutter テストを実行 |
| `cd apps/mobile && dart analyze` | Dart 静的解析を実行 |

貢献方法は [CONTRIBUTING.md](CONTRIBUTING.md) を参照してください。

## ライセンス

[MIT](LICENSE)
