# Sozoro

**셀프 호스팅, 모바일 퍼스트 ADE.**

> Sozoro의 이전 이름은 **CC Pocket**입니다. 기존 npm 패키지 `@ccpocket/bridge`와 `ccpocket://` 링크는 계속 사용할 수 있습니다.

내 Mac / PC에서 실행되는 Codex, Claude, Antigravity를 휴대폰으로 다루는 **ADE(Agentic Development Environment)**.
데스크톱 앱의 보조 화면이 아니라, 작업 지시·승인·Git diff 검토까지 휴대폰에서 끝낼 수 있도록 처음부터 설계했습니다.
휴대폰과 Mac / PC는 직접 연결되며, 세션 통신은 Sozoro 서버를 거치지 않습니다.

[Sozoro 둘러보기](https://sozoro.k9i.app/?lang=ko) · [Mac용 다운로드](https://sozoro.k9i.app/mac?lang=ko) · 셀프 호스팅 · 무료 오픈 소스

[English README](README.md) | [日本語 README](README.ja.md) | [简体中文 README](README.zh-CN.md) | [Türkçe README](README.tr.md)

<p align="center">
  <img src="docs/images/screenshots-ko.png" alt="Sozoro 스크린샷" width="800">
</p>

## 설치

1. 세션을 실행할 머신에 에이전트 CLI를 하나 이상 설치합니다:
   [Codex](https://github.com/openai/codex), [Claude](https://docs.anthropic.com/en/docs/claude-code) 또는
   [Antigravity](https://antigravity.google/product/antigravity-cli).
2. 같은 머신에 [Node.js](https://nodejs.org/) 22.19.0 이상을 설치합니다.
3. Sozoro Bridge Server를 시작합니다.
   - **Apple Silicon Mac(추천):** [Sozoro for Mac](https://sozoro.k9i.app/mac?lang=ko)을 다운로드해 **Bridge 시작**을 클릭하세요(터미널 불필요).
   - **Linux / Windows / CLI:**

```bash
npx sozoro-bridge@latest
```

4. 휴대폰에 Sozoro를 설치하고 Bridge Server가 표시하는 QR 코드를 스캔합니다.
5. 프로젝트를 선택하고 Codex, Claude 또는 Antigravity를 고른 뒤 앱에서 세션을 시작합니다.

| 플랫폼 | 설치 |
|--------|------|
| **iOS / iPadOS** | <a href="https://apps.apple.com/app/id6759188790"><img height="40" alt="App Store에서 다운로드" src="docs/images/app-store-badge.svg" /></a> |
| **Android** | <a href="https://play.google.com/store/apps/details?id=com.k9i.ccpocket"><img height="40" alt="Google Play에서 받기" src="docs/images/google-play-badge-en.svg" /></a> |
| **macOS** | [sozoro.k9i.app/mac](https://sozoro.k9i.app/mac?lang=ko)에서 최신 `.dmg`를 바로 다운로드할 수 있습니다(Homebrew Cask: `brew install --cask cc-pocket` 지원). 전체 릴리스는 [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=macos)에서도 확인할 수 있습니다. Apple Silicon 전용입니다(Intel Mac은 1.179.0이 마지막 지원 버전입니다). |
| **Linux(실험적)** | 최신 `.tar.gz`는 [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=linux)에서 다운로드할 수 있습니다. `linux/v*` 태그가 붙은 릴리스를 찾으세요. Arch Linux를 사용한다면 커뮤니티에서 관리하는 [AUR 패키지](https://aur.archlinux.org/packages/sozoro-bin)를 `yay -S sozoro-bin`으로 설치할 수도 있습니다. |
| **Windows(실험적)** | 최신 `.zip`은 [GitHub Releases](https://github.com/K9i-0/sozoro/releases?q=windows)에서 다운로드할 수 있습니다. `windows/v*` 태그가 붙은 릴리스를 찾으세요. |

## 무료로 사용할 수 있습니다

Sozoro는 무료로 사용할 수 있습니다. 개발 워크플로에 도움이 된다면 앱 안에서 Supporter가 되어 주세요. Supporter 구매는 AI 도구 비용을 감당하고 지속적인 개발을 이어가는 데 사용됩니다.

## 할 수 있는 일

- **모바일 퍼스트 채팅 조작.** 세션마다 요청, 응답, 승인, 질문이 하나의 대화방에 모입니다. Markdown, 음성 입력, 이미지 첨부로 휴대폰에서도 편하게 에이전트를 지휘할 수 있습니다.
- **기기를 바꿔도 이어서.** CLI나 앱의 세션을 휴대폰, 태블릿, Mac에서 다시 여세요. 큰 화면에서는 채팅, 파일, Git 변경 내용을 나란히 보는 3패널 ADE로 확장됩니다.
- **연결이 끊겨도 입력은 유지.** 오프라인 메시지를 보관했다가 재연결 후 자동 전송하고, 놓친 응답도 복구합니다. 새 요청을 실행하려면 연결이 필요합니다.
- **만들고, 보고, 재생.** Codex Imagegen으로 이미지를 만들고 채팅에서 확인하세요. 동영상과 오디오 파일도 앱 안에서 재생할 수 있습니다.
- **검토부터 반영까지.** 파일 탐색, 코드·이미지 diff, stage, commit, push, revert를 지원합니다. 병렬 작업은 git worktree로 분리할 수 있습니다.
- **내 Mac / PC에서 셀프 호스팅.** Mac, Linux, Windows의 Bridge Server로 에이전트를 로컬 실행합니다. QR 코드, 저장된 호스트, Tailscale로 연결하고 SSH로 Bridge를 관리하세요.

## 작동 방식

Sozoro는 두 부분으로 구성됩니다.

```text
Sozoro app  <->  내 Mac / PC에서 실행되는 Bridge Server  <->  Codex / Claude / Antigravity
```

앱은 조작 화면입니다. Bridge Server는 프로젝트, shell, git 저장소, 에이전트 CLI에 접근할 수 있는
내 Mac / PC에서 실행됩니다. 코드와 인증 정보는 호스팅 클라우드 IDE로 옮기지 않고 내 Mac / PC에서 셀프 호스팅으로 유지됩니다.

앱과 Bridge Server는 직접 연결되며, 세션 통신은 Sozoro 서버를 거치지 않습니다. 유일한 예외는 푸시 알림으로,
알림을 켠 경우에만 짧은 알림 문구가 Firebase를 거칩니다. 전송되는 내용과 프라이버시 모드는
[보안 안내](https://sozoro.k9i.app/docs/security/)에 정리되어 있습니다.

## 원격 접속

같은 네트워크에서는 QR 코드 또는 직접 입력한 `ws://` / `wss://` URL로 연결할 수 있습니다.

집이나 사무실 밖에서 접속하려면 Tailscale 사용을 권장합니다.

1. 호스트 머신과 휴대폰에 [Tailscale](https://tailscale.com/)을 설치합니다
2. 같은 tailnet에 참여합니다
3. Sozoro에서 `ws://<host-tailscale-ip>:8765`로 연결합니다

항상 켜두는 호스트라면 Bridge Server를 백그라운드 서비스로 등록할 수도 있습니다.

```bash
npx sozoro-bridge@1 setup
```

서비스 설정은 macOS launchd와 Linux systemd를 지원합니다.
macOS에서는 Mac이 잠자기 상태인 동안 Bridge가 오프라인이 됩니다. 유휴 잠자기를 막으려면
시스템 설정 > 배터리 > 옵션에서 "디스플레이가 꺼져 있을 때 전원 어댑터 사용 시 자동으로 잠자기 방지"를
켜세요(또는 `caffeinate -s` 실행). MacBook은 덮개를 닫으면 잠자기 상태가 되므로,
전원·외부 디스플레이·키보드와 마우스를 연결한 클램쉘 모드로 사용하세요.
현재 잠자기 설정은 `doctor`로 확인할 수 있습니다.
`BRIDGE_ALLOWED_DIRS` 같은 Bridge 설정과 service setup이 저장하는 항목은
[Bridge package README](packages/bridge/README.md#configuration)를 참고하세요.

## 참고

- Claude 세션은 기본적으로 `ANTHROPIC_API_KEY`를 사용합니다. 공식 문서가 이 구조에
  어떻게 적용되는지 명확하지 않으므로 구독 인증은 Bridge에서
  `BRIDGE_ALLOW_CLAUDE_OAUTH=1`로 명시적으로 활성화해야 합니다.
  자세한 내용은 [Claude 인증 문제 해결](docs/auth-troubleshooting.ko.md)을 확인하세요.
- Antigravity 세션은 기본적으로 `agy` CLI의 Google 로그인을 사용합니다. Bridge를 실행하는
  기기에서 `agy`를 한 번 실행해 로그인하세요. Sozoro는 수정하지 않은 CLI를 실행하고,
  모든 프롬프트는 사용자가 직접 작성합니다. Gemini API 키도 사용할 수 있습니다.
  되감기, 포크, 메시지 편집, 비용 표시는 `agy`에 방법이 없어 지원하지 않습니다.
  자세한 내용은 [Bridge 안내](https://github.com/K9i-0/sozoro/blob/main/packages/bridge/README.md#antigravity)를 확인하세요.
- Sozoro는 셀프 호스팅과 최소한의 데이터 수집을 전제로 설계되었습니다. Supporter 구매는
  같은 Apple ID / Google 계정 안에서 복원할 수 있지만, 스토어 간에는 공유되지 않습니다.
  자세한 내용은 [Supporter / Purchases](docs/supporter_ko.md)를 확인하세요.
- macOS 스크린샷 캡처에는 Bridge Server를 실행하는 터미널 앱에 화면 기록 권한이 필요합니다.
- Sozoro는 Anthropic, OpenAI 또는 Google과 제휴, 보증 또는 공식 관계가 없습니다.

## 개발

```bash
git clone https://github.com/K9i-0/sozoro.git
cd ccpocket
npm install
cd apps/mobile && flutter pub get && cd ../..
```

자주 쓰는 명령:

| 명령 | 설명 |
|------|------|
| `npm run bridge` | Bridge Server를 개발 모드로 시작 |
| `npm run bridge:build` | Bridge Server 빌드 |
| `npm run dev` | Bridge를 재시작하고 Flutter 앱 실행 |
| `npm run test:bridge` | Bridge Server 테스트 실행 |
| `cd apps/mobile && flutter test` | Flutter 테스트 실행 |
| `cd apps/mobile && dart analyze` | Dart 정적 분석 실행 |

기여 방법은 [CONTRIBUTING.md](CONTRIBUTING.md)를 확인하세요.

## 라이선스

[MIT](LICENSE)
