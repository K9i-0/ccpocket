## アプリ起動ワークフロー

### シミュレーターの画面表示

Xcode 27.2 以降、Simulator.app は廃止され Apple の `DeviceHub.app`（bundle id `com.apple.dt.Devices`）に置き換わった。`open -a Simulator` は失敗する。画面を表示するときは次を使う。

```bash
open "$(xcode-select -p)/../Applications/DeviceHub.app"
```

`xcrun simctl` と `flutter run -d <udid>` は GUI がなくても動く。sim-preview の「Expo Device Hub」は別製品。

### Step 1: デバイス確認

```bash
flutter devices
```

出力からシミュレーターのデバイスIDを確認する（例: `1A2B3C4D-5E6F-...`）。

### Step 2: アプリ起動

```
mcp__dart-mcp__launch_app
  root: <アプリルートの絶対パス>
  target: lib/main.dart
  device: <シミュレーターのデバイスID>
```

返り値の **pid** を控える（以降の全ステップで必要）。

### Step 3: 待機

起動ログでビルドとデプロイの完了を確認する。進行中なら短い間隔で再確認し、エラーがあれば先に調べる。

### Step 4: VM Service URI 取得

```
mcp__dart-mcp__get_app_logs
  pid: <Step 2のpid>
```

ログ出力から `app.debugPort` イベントを探し、**wsUri** を抽出する:
```json
"params": { "wsUri": "ws://127.0.0.1:XXXXX/YYYY=/ws" }
```

wsUri が見つからない場合はビルドがまだ完了していない。5秒待って再度 `get_app_logs` を呼ぶ。

### Step 5: Marionette 接続

```
mcp__marionette__connect
  uri: <wsUri>
```

Marionette MCP は自動接続しないため、この手動 `connect` が必須。省略するとその後のUI操作が全て失敗する。

### Step 6: 接続確認

```
mcp__marionette__get_interactive_elements
```

UI要素の一覧が返れば接続成功。

## profile ビルドで検証する

Marionette は release 以外（debug / profile）で有効。性能計測（`ccpocket.performance.*`）や release に近い挙動の確認は profile で行う。

- iOS シミュレーターは profile を実行できない。Android エミュレーター、実機、macOS を使う。
- profile は hot reload 不可。コード変更後は再ビルドする。
- dart-mcp `launch_app` は使わず CLI で起動し、出力の VM Service URI（`http://127.0.0.1:<port>/<token>=/`）を `ws://127.0.0.1:<port>/<token>=/ws` にして Marionette `connect` に渡す。

```bash
cd apps/mobile
flutter build apk --profile
flutter run -d emulator-5554 --profile --use-application-binary build/app/outputs/flutter-apk/app-profile.apk
```

`flutter run --profile` を直接使うと Android で `package identifier or launch activity not found` になる場合がある。先に APK をビルドして `--use-application-binary` で渡す。

## CLI vs MCP の使い分け

**原則: DTD/VM Service接続が必要な操作はMCP、それ以外はCLI**

MCP が必要な操作はアプリのランタイムに接続して情報を取得・操作するもの（起動、停止、ホットリロード、UI操作、ログ取得など）。一方、ビルドツールや静的解析のようにアプリのランタイムに依存しない操作はCLIの方が速くて確実。

### MCP 操作一覧

| 操作 | ツール | MCP名 |
|------|--------|-------|
| アプリ起動 | Dart MCP | `launch_app` |
| アプリ停止 | Dart MCP | `stop_app` |
| アプリログ取得 | Dart MCP | `get_app_logs` |
| DTD接続 | Dart MCP | `connect_dart_tooling_daemon` |
| ホットリロード | Dart MCP | `hot_reload` |
| ホットリスタート | Dart MCP | `hot_restart` |
| ウィジェットツリー | Dart MCP | `get_widget_tree` |
| ランタイムエラー | Dart MCP | `get_runtime_errors` |
| VM Service接続 | Marionette | `connect` |
| UI要素一覧 | Marionette | `get_interactive_elements` |
| タップ | Marionette | `tap` |
| ダブルタップ | Marionette | `double_tap` |
| 長押し | Marionette | `long_press` |
| テキスト入力 | Marionette | `enter_text` |
| スワイプ/ドラッグ | Marionette | `swipe` |
| ピンチズーム | Marionette | `pinch_zoom` |
| 戻る操作 | Marionette | `press_back_button` |
| スクロール | Marionette | `scroll_to` |
| アプリログ | Marionette | `get_logs` |
| スクリーンショット | Marionette | `take_screenshots` |
| カスタム拡張一覧 | Marionette | `list_custom_extensions` |
| カスタム拡張呼び出し | Marionette | `call_custom_extension` |

権限ダイアログ・システムアラート・端末の回転など Flutter 外のネイティブUIは Marionette から操作できない。agent-device CLI を使う: [agent-device.md](agent-device.md)

### CLI 操作一覧

| 操作 | コマンド |
|------|---------|
| デバイス一覧 | `flutter devices` |
| テスト実行 | `cd apps/mobile && flutter test` |
| 静的解析 | `dart analyze apps/mobile` |
| フォーマット | `dart format apps/mobile` |
| 依存関係 | `cd apps/mobile && flutter pub get` |
| ネイティブダイアログ・回転 | `mise exec -- agent-device ...`（[agent-device.md](agent-device.md)） |

## macOS で動かす

macOS の debug / profile ビルドは、リリース版とは別のアプリ「Sozoro Dev」（`com.k9i.ccpocket.dev`、DEV 帯つきアイコン）として起動する。データはリリース版と分かれているので、インストール済みの Sozoro を動かしたまま使える。初回は保存済みの接続先がない。

署名で失敗したら `bash scripts/macos-dev-signing.sh` を実行する。詳細は [docs/macos-dev-app.md](../../../../docs/macos-dev-app.md)。
