# Sozoro

**自托管的移动优先 ADE。**

> Sozoro 原名 **CC Pocket**。旧的 npm 包 `@ccpocket/bridge` 和 `ccpocket://` 链接仍可继续使用。

用手机操控运行在你自己 Mac / PC 上的 Codex、Claude 和 Antigravity 的 **ADE（Agentic Development Environment）**。
它不是桌面应用的附属界面，而是从一开始就为手机设计：下达指令、一键审批、审查 Git 差异都能在手机上完成。
手机与 Mac / PC 直接连接，会话通信不经过 Sozoro 的服务器。

[了解 Sozoro](https://sozoro.k9i.app/?lang=zh) · [下载 Mac 版](https://sozoro.k9i.app/mac?lang=zh) · 自托管 · 免费开源

[English README](README.md) | [日本語 README](README.ja.md) | [한국어 README](README.ko.md) | [Türkçe README](README.tr.md)

<p align="center">
  <img src="docs/images/screenshots-zh-CN.png" alt="Sozoro 截图" width="800">
</p>

## 安装

1. 在运行会话的主机上安装至少一个代理 CLI：
   [Codex](https://github.com/openai/codex)、[Claude](https://docs.anthropic.com/en/docs/claude-code) 或
   [Antigravity](https://antigravity.google/product/antigravity-cli)。
2. 在同一台主机上安装 [Node.js](https://nodejs.org/) 22.19.0 或更高版本。
3. 启动 Sozoro Bridge Server：
   - **Apple 芯片 Mac（推荐）：** 下载 [Sozoro for Mac](https://sozoro.k9i.app/mac?lang=zh) 并点击启动 Bridge（无需终端命令）。
   - **Linux / Windows / CLI：**

```bash
npx sozoro-bridge@latest
```

4. 在手机上安装 Sozoro，并扫描 Bridge Server 显示的二维码。
5. 选择项目，再选择 Codex、Claude 或 Antigravity，然后从 App 启动会话。

| 平台 | 安装 |
|------|------|
| **iOS / iPadOS** | <a href="https://apps.apple.com/app/id6759188790"><img height="40" alt="Download on the App Store" src="docs/images/app-store-badge.svg" /></a> |
| **Android** | <a href="https://play.google.com/store/apps/details?id=com.k9i.ccpocket"><img height="40" alt="Get it on Google Play" src="docs/images/google-play-badge-en.svg" /></a> |
| **macOS** | 直接从 [sozoro.k9i.app/mac](https://sozoro.k9i.app/mac?lang=zh) 下载最新 `.dmg`（也支持 Homebrew Cask：`brew install --cask cc-pocket`）。历史版本也可在 [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=macos) 查看。仅支持 Apple 芯片（Intel Mac 最后支持的版本为 1.179.0）。 |
| **Linux（实验性）** | 从 [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=linux) 下载最新 `.tar.gz`。请查找带有 `linux/v*` 标签的发行版。如果你使用 Arch Linux，也可以使用 `yay -S sozoro-bin` 安装由社区维护的 [AUR 软件包](https://aur.archlinux.org/packages/sozoro-bin)。 |
| **Windows（实验性）** | 从 [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=windows) 下载最新 `.zip`。请查找带有 `windows/v*` 标签的发行版。 |

## 免费使用

Sozoro 可以免费使用。如果它对你的开发流程有帮助，欢迎在应用内成为 Supporter。Supporter 购买会用于覆盖 AI 工具费用，并帮助持续开发。

## 可以做什么

- **移动优先的聊天式操作。** 每个会话就是一个房间，集中显示指令、回复、审批和问题。支持 Markdown、语音输入和图片附件，在手机上也能高效指挥代理。
- **换个设备，继续工作。** 在手机、平板或 Mac 上恢复 CLI 或应用中的会话。大屏幕可扩展为三栏 ADE，并排显示聊天、文件和 Git 差异。
- **断网也不丢输入。** 离线消息会暂存，重连后自动发送，并恢复遗漏的回复。执行新请求仍需要网络连接。
- **生成、查看、播放。** 用 Codex Imagegen 生成图片，在聊天中查看结果。视频和音频文件也能直接在应用内播放。
- **从审查到提交。** 浏览文件，查看代码和图片差异，执行 stage、commit、push 或 revert。通过 git worktree 分离并行任务。
- **在自己的主机上自托管。** 代理通过 Mac、Linux 或 Windows 上的 Bridge Server 本地运行。用二维码、已保存主机或 Tailscale 连接，也可通过 SSH 管理 Bridge。

## 工作方式

Sozoro 由两部分组成：

```text
Sozoro app  <->  你自己 Mac / PC 上的 Bridge Server  <->  Codex / Claude / Antigravity
```

App 是操作界面。Bridge Server 在能够访问你的项目、shell、git 仓库和代理 CLI
的主机上运行。你的代码与凭证留在自己的 Mac / PC 上自托管运行，无需迁移到托管云端 IDE。

App 与 Bridge Server 直接连接，会话通信不经过 Sozoro 的服务器。唯一的例外是推送通知：
仅在你开启后，简短的通知文本会经过 Firebase。发送的内容以及隐私模式见
[安全说明](https://sozoro.k9i.app/docs/security/)。

## 远程访问

在同一网络内，你可以使用二维码或手动输入
`ws://` / `wss://` URL 连接。

如果要从家或办公室之外访问，推荐使用 Tailscale：

1. 在主机和手机上安装 [Tailscale](https://tailscale.com/)
2. 加入同一个 tailnet
3. 从 Sozoro 连接 `ws://<host-tailscale-ip>:8765`

对于长期在线的主机，也可以把 Bridge Server 注册为后台服务：

```bash
npx sozoro-bridge@1 setup
```

服务化设置支持 macOS launchd 和 Linux systemd。
在 macOS 上，Mac 睡眠期间 Bridge 会离线。要防止闲置睡眠，请在
系统设置 > 电池 > 选项 中启用“使用电源适配器且显示器关闭时，防止自动进入睡眠”
（或运行 `caffeinate -s`）。MacBook 合上盖子后仍会睡眠，除非在接通电源、
外接显示器、键盘和鼠标的合盖模式下使用。可用 `doctor` 查看当前的睡眠设置。
关于 `BRIDGE_ALLOWED_DIRS` 等 Bridge 设置，以及 service setup 会保存哪些设置，请见
[Bridge package README](packages/bridge/README.md#configuration)。

## 说明

- Claude 会话默认使用 `ANTHROPIC_API_KEY`。由于官方文档对此架构的适用范围尚不明确，
  订阅认证需要在 Bridge 上通过 `BRIDGE_ALLOW_CLAUDE_OAUTH=1` 明确启用。
  详情请见 [Claude 认证排查](docs/auth-troubleshooting.zh-CN.md)。
- Antigravity 会话默认使用 `agy` CLI 保存的 Google 登录。请在运行 Bridge 的机器上运行一次
  `agy` 完成登录。Sozoro 运行的是未经修改的 CLI，每条提示都由你本人输入；也可以改用
  Gemini API 密钥。由于 `agy` 没有提供相应能力，暂不支持回退、分叉、编辑消息和费用显示。
  详情请见 [Bridge 说明](https://github.com/K9i-0/sozoro/blob/main/packages/bridge/README.md#antigravity)。
- Sozoro 围绕自托管和最少数据收集设计。Supporter 购买可以在同一个
  Apple ID / Google 账号内恢复，但不会在不同商店之间同步。
  详情请见 [Supporter / Purchases](docs/supporter_zh.md)。
- macOS 截图功能需要为运行 Bridge Server 的终端应用授予屏幕录制权限。
- Sozoro 与 Anthropic、OpenAI 或 Google 没有任何关联，也未获得其认可、赞助或官方合作。

## 开发

```bash
git clone https://github.com/K9i-0/sozoro.git
cd ccpocket
npm install
cd apps/mobile && flutter pub get && cd ../..
```

常用命令：

| 命令 | 说明 |
|------|------|
| `npm run bridge` | 以开发模式启动 Bridge Server |
| `npm run bridge:build` | 构建 Bridge Server |
| `npm run dev` | 重启 Bridge 并启动 Flutter App |
| `npm run test:bridge` | 运行 Bridge Server 测试 |
| `cd apps/mobile && flutter test` | 运行 Flutter 测试 |
| `cd apps/mobile && dart analyze` | 运行 Dart 静态分析 |

贡献指南请见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 许可证

[MIT](LICENSE)
