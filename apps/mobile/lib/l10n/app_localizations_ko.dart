// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get notifyGoalProgress => '중간 응답 · 목표 진행 중';

  @override
  String get notifyGoalComplete => '목표 달성';

  @override
  String get notifyGoalBlocked => '계속하려면 조치가 필요합니다';

  @override
  String get notifyGoalBudgetLimited => '토큰 예산에 도달하여 중지됨';

  @override
  String get notifyGoalUsageLimited => '사용 한도에 도달하여 중지됨';

  @override
  String get appTitle => 'Sozoro';

  @override
  String get projects => '멀티 프로젝트';

  @override
  String get manageProjects => '관리';

  @override
  String get createProject => '멀티 프로젝트 만들기';

  @override
  String get editProject => '멀티 프로젝트 편집';

  @override
  String get projectName => '멀티 프로젝트 이름';

  @override
  String get sourceFolders => '소스 폴더';

  @override
  String get primary => '기본';

  @override
  String get makePrimary => '기본으로 설정';

  @override
  String get removeFolder => '폴더 제거';

  @override
  String get addFolder => '폴더 추가';

  @override
  String get removeWorkspaceProject => '멀티 프로젝트 제거';

  @override
  String get noProjectsYet => '아직 멀티 프로젝트가 없습니다';

  @override
  String get unavailable => '사용할 수 없음';

  @override
  String get cancel => '취소';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get remove => '제거';

  @override
  String get removeProjectTitle => '프로젝트 제거';

  @override
  String removeProjectConfirm(Object name) {
    return '최근 프로젝트에서 \"$name\"을 제거할까요?';
  }

  @override
  String get rename => '이름 변경';

  @override
  String get renameSession => '세션 이름 변경';

  @override
  String get unnamedSession => '이름 없음';

  @override
  String get pin => '세션 고정';

  @override
  String get unpin => '세션 고정 해제';

  @override
  String get pinProject => '프로젝트 고정';

  @override
  String get unpinProject => '프로젝트 고정 해제';

  @override
  String get sessionNameHint => '세션 이름';

  @override
  String get clearName => '이름 지우기';

  @override
  String get connect => '연결';

  @override
  String get protocolIncompatibleTitle => '앱과 Bridge 버전이 호환되지 않습니다';

  @override
  String get protocolUpdateAppBody => 'Sozoro를 설치한 곳에서 업데이트한 후 다시 연결하세요.';

  @override
  String get bridgeAuthRequiredTitle => '연결하려면 API 키가 필요합니다';

  @override
  String bridgeAuthRequiredBody(String host) {
    return '$host에 연결하려면 API 키가 필요합니다. 연결할 Mac 또는 PC에서 아래 명령을 실행한 뒤 표시된 QR 코드를 스캔하거나 API 키를 입력하세요.';
  }

  @override
  String get machineApiKeyRequired => 'API 키가 필요합니다. QR 코드를 다시 스캔하세요';

  @override
  String get bridgeAuthEnterApiKey => 'API 키 입력';

  @override
  String get protocolUpdateBridgeBody => 'Bridge를 호환되는 릴리스로 업데이트한 후 다시 연결하세요.';

  @override
  String get protocolUpdateBothBody =>
      '프로토콜 정보가 잘못되었거나 불완전합니다. Sozoro와 Bridge를 모두 업데이트한 후 다시 연결하세요.';

  @override
  String protocolRangeDetails(
    int appMin,
    int appMax,
    int bridgeMin,
    int bridgeMax,
  ) {
    return '앱 프로토콜 $appMin–$appMax, Bridge 프로토콜 $bridgeMin–$bridgeMax';
  }

  @override
  String toolSuggestionTitle(Object toolName) {
    return 'Codex에 $toolName을(를) 추가할까요?';
  }

  @override
  String toolSuggestionInstall(Object toolName) {
    return '$toolName 설치';
  }

  @override
  String get toolSuggestionInstalling => '설치 중…';

  @override
  String get toolSuggestionNotNow => '나중에';

  @override
  String get toolSuggestionAuthDescription => '필요한 앱을 연결한 후 완료되면 확인해 주세요.';

  @override
  String toolSuggestionConnect(Object appName) {
    return '$appName 연결';
  }

  @override
  String get toolSuggestionComplete => '연결을 완료했습니다';

  @override
  String get toolSuggestionFailed => '설치하지 못했습니다';

  @override
  String get toolSuggestionOpenFailed => '연결 페이지를 열 수 없습니다.';

  @override
  String get copy => '복사';

  @override
  String get copyEntireMessage => '메시지 전체 복사';

  @override
  String get markdownLinkOpenFailed => '링크를 열 수 없습니다.';

  @override
  String get markdownLinkUnsupported => '지원하지 않는 링크 형식입니다.';

  @override
  String get markdownFileUnavailable => '여기서는 이 파일을 미리 볼 수 없습니다.';

  @override
  String get filePreviewShowSource => '소스 보기';

  @override
  String get filePreviewShowPreview => '미리 보기 표시';

  @override
  String get filePreviewRenderedHtml => '렌더링된 HTML 미리 보기';

  @override
  String get filePreviewMediaUnavailable => '이 미디어 파일은 여기에서 재생할 수 없습니다.';

  @override
  String get filePreviewMediaLoadFailed => '미디어 파일을 불러오지 못했습니다.';

  @override
  String get filePreviewPlay => '재생';

  @override
  String get filePreviewPause => '일시 정지';

  @override
  String get filePreviewRewind10 => '10초 뒤로';

  @override
  String get filePreviewForward10 => '10초 앞으로';

  @override
  String get filePreviewPlaybackSpeed => '재생 속도';

  @override
  String get filePreviewMute => '음소거';

  @override
  String get filePreviewUnmute => '음소거 해제';

  @override
  String get filePreviewVolume => '볼륨';

  @override
  String get filePreviewFullscreen => '전체 화면';

  @override
  String get filePreviewExitFullscreen => '전체 화면 종료';

  @override
  String get fileTransferShareOrSave => '공유 또는 저장';

  @override
  String get fileUploadTitle => '파일 업로드';

  @override
  String get fileUploadAction => '업로드';

  @override
  String get fileUploadDestination => '대상';

  @override
  String get fileUploadConflictLabel => '같은 이름의 파일이 있는 경우';

  @override
  String get fileUploadKeepBoth => '둘 다 유지';

  @override
  String get fileUploadReplace => '교체';

  @override
  String get fileUploadSkip => '건너뛰기';

  @override
  String get fileUploadPreparing => '준비 중…';

  @override
  String get fileUploadUploading => '업로드 중…';

  @override
  String get fileUploadFinalizing => '확인 중…';

  @override
  String get fileUploadComplete => '업로드 완료';

  @override
  String get fileUploadSkipped => '건너뜀';

  @override
  String get fileUploadTooMany => '한 번에 최대 20개 파일을 업로드할 수 있습니다.';

  @override
  String get fileUploadTotalTooLarge => '선택한 파일이 총 1GB 제한을 초과합니다.';

  @override
  String get fileUploadSelectionFailed => '선택한 파일을 열 수 없습니다.';

  @override
  String get fileUploadFileTooLarge => '각 파일은 512MB 이하여야 합니다.';

  @override
  String get fileUploadErrorNotAllowed => '현재 폴더 또는 파일 이름에는 업로드할 수 없습니다.';

  @override
  String get fileUploadErrorTooLarge => '이 파일은 Bridge 업로드 크기 제한을 초과합니다.';

  @override
  String get fileUploadErrorUnavailable =>
      '파일 업로드를 사용할 수 없습니다. Bridge를 업데이트하거나 다시 시작하세요.';

  @override
  String get fileUploadErrorBridgeUpdate => '파일을 업로드하려면 Bridge를 업데이트하세요.';

  @override
  String get fileUploadErrorFailed => '파일을 업로드할 수 없습니다.';

  @override
  String get fileTransferPreparing => '다운로드 준비 중…';

  @override
  String get fileTransferDownloading => '다운로드 중…';

  @override
  String get fileTransferOpeningShareSheet => '공유 시트를 여는 중…';

  @override
  String get fileTransferErrorNotAllowed =>
      '이 파일은 허용된 폴더 외부에 있거나 접근이 허용되지 않았습니다.';

  @override
  String get fileTransferErrorNotFound => '파일이 더 이상 존재하지 않습니다.';

  @override
  String get fileTransferErrorNotFile => '일반 파일만 다운로드할 수 있습니다.';

  @override
  String get fileTransferErrorTooLarge => '이 파일은 Bridge 다운로드 크기 제한을 초과합니다.';

  @override
  String get fileTransferErrorUnavailable =>
      '파일 다운로드를 사용할 수 없습니다. Bridge를 업데이트하거나 다시 시작하세요.';

  @override
  String get fileTransferErrorBridgeUpdate => '파일을 다운로드하려면 Bridge를 업데이트하세요.';

  @override
  String get fileTransferErrorFailed => '파일을 다운로드할 수 없습니다.';

  @override
  String get fileTransferErrorShareFailed => '시스템 공유 시트를 열 수 없습니다.';

  @override
  String get copied => '복사됨';

  @override
  String get copiedToClipboard => '클립보드에 복사됨';

  @override
  String get lineCopied => '줄이 복사됨';

  @override
  String get start => '시작';

  @override
  String get stop => '중지';

  @override
  String get send => '보내기';

  @override
  String get settings => '설정';

  @override
  String get gallery => '갤러리';

  @override
  String get git => 'Git';

  @override
  String get explorer => 'Explorer';

  @override
  String get gitUnavailableTip => 'Git을 찾을 수 없음 — Git 기능을 사용할 수 없습니다';

  @override
  String get gitUnavailableTitle => 'Git을 사용할 수 없음';

  @override
  String get gitUnavailableHint => '이 프로젝트에서는 Git 기능을 사용할 수 없습니다';

  @override
  String get autoModeFallbackDefaultTip =>
      '이 환경에서는 Auto mode를 사용할 수 없어 Default mode로 전환했습니다';

  @override
  String galleryWithCount(int count) {
    return '갤러리 ($count)';
  }

  @override
  String get disconnect => '연결 해제';

  @override
  String get back => '뒤로';

  @override
  String get next => '다음';

  @override
  String get done => '완료';

  @override
  String get skip => '건너뛰기';

  @override
  String get edit => '편집';

  @override
  String get share => '공유';

  @override
  String get all => '전체';

  @override
  String get none => '없음';

  @override
  String get dismissKeyboard => '키보드 닫기';

  @override
  String get serverUnreachable => '서버에 연결할 수 없음';

  @override
  String get serverUnreachableBody => 'Mac 또는 PC에 연결할 수 없습니다:';

  @override
  String get setupSteps => '설정 단계:';

  @override
  String get setupStep1Title => 'Mac / PC에서 Bridge 시작';

  @override
  String get setupStep1Command => 'npx --yes sozoro-bridge@latest';

  @override
  String get setupStep2Title => '항상 실행하려면 서비스로 등록';

  @override
  String get setupStep2Command => 'npx --yes sozoro-bridge@1 setup';

  @override
  String get setupNetworkHint => '두 기기가 같은 네트워크에 있는지 확인하세요(또는 Tailscale 사용).';

  @override
  String get connectAnyway => '그래도 연결';

  @override
  String get stopSession => '세션 중지';

  @override
  String get stopSessionConfirm => '이 세션을 중지할까요? Claude 프로세스가 종료됩니다.';

  @override
  String get startNewWithSameSettings => '같은 설정으로 새로 시작';

  @override
  String get copyResumeCommand => '재개 명령 복사';

  @override
  String get copyResumeCommandSubtitle => 'macOS / Linux에서 이어서 작업';

  @override
  String get resumeCommandCopied => '재개 명령이 복사됨';

  @override
  String get editSettingsThenStart => '설정을 편집한 뒤 시작';

  @override
  String get serverRequiresApiKey => '이 서버에는 API 키가 필요합니다';

  @override
  String get bridgeServerUpdated => 'Bridge 서버가 업데이트됨';

  @override
  String get bridgeUpdateStarted =>
      'Bridge를 업데이트하고 있습니다. 이 연결을 닫고 Mac / PC 목록으로 돌아갑니다.';

  @override
  String get bridgeUpdateReconnectHint =>
      'Bridge가 업데이트되었습니다. Mac / PC 목록에서 다시 연결하세요.';

  @override
  String get failedToUpdateServer => '서버 업데이트 실패';

  @override
  String get bridgeServerStarted => 'Bridge 서버가 시작됨';

  @override
  String get failedToStartServer => '서버 시작 실패';

  @override
  String get bridgeServerStopped => 'Bridge 서버가 중지됨';

  @override
  String get failedToStopServer => '서버 중지 실패';

  @override
  String get sshPassword => 'SSH 비밀번호';

  @override
  String sshPasswordPrompt(String machineName) {
    return '$machineName의 SSH 비밀번호 입력';
  }

  @override
  String get password => '비밀번호';

  @override
  String get machineDeviceKindLabel => '아이콘';

  @override
  String get machineDeviceKindLaptop => '노트북';

  @override
  String get machineDeviceKindDesktop => '데스크톱';

  @override
  String get machineDeviceKindServer => '서버';

  @override
  String get machineEditAddTitle => 'Mac / PC 추가';

  @override
  String get machineEditEditTitle => 'Mac / PC 편집';

  @override
  String get machineEditDismissKeyboardTooltip => '키보드 닫기';

  @override
  String get machineEditBasicInfo => '기본 정보';

  @override
  String get machineEditName => '이름';

  @override
  String get machineEditNameHint => 'Home Mac';

  @override
  String get machineEditHostLabel => 'Host(IP 또는 호스트 이름)';

  @override
  String get machineEditHostHint => '100.64.1.2';

  @override
  String get machineEditPort => 'Port';

  @override
  String get machineEditBridgePortHint => '8765';

  @override
  String get machineEditApiKey => 'API Key';

  @override
  String get machineEditOptional => '선택 사항';

  @override
  String get machineEditUseSecureConnection => '보안 연결 사용';

  @override
  String get machineEditUseSecureConnectionSubtitle =>
      'WSS로 연결하고 상태 확인에는 HTTPS를 사용합니다';

  @override
  String get machineEditConnectionMode => '연결 방식';

  @override
  String get machineEditConnectionModeAutomatic => '자동(권장)';

  @override
  String get machineEditConnectionModeAutomaticSubtitle =>
      '인증 정보를 보내지 않고 확인하며 HTTPS를 우선해 자동 연결합니다';

  @override
  String get machineEditConnectionModeAutomaticSshSubtitle =>
      'SSH 터널 안에서는 WS를 사용하며 통신은 SSH 연결로 암호화됩니다';

  @override
  String get machineEditConnectionModeSecureOnly => '보안 연결만(WSS)';

  @override
  String get machineEditConnectionModeSecureOnlySubtitle =>
      'TLS 연결을 필수로 하며 WS로 자동 전환하지 않습니다';

  @override
  String get machineEditConnectionModeStandardOnly => '표준(WS)';

  @override
  String get machineEditConnectionModeStandardOnlySubtitle =>
      '로컬 네트워크 또는 Tailscale 같은 VPN에서 사용하세요';

  @override
  String get machineErrorBridgeNotFound =>
      'Mac 또는 PC를 찾을 수 없습니다. Bridge가 실행 중인지, 같은 네트워크 또는 VPN에 연결되어 있는지 확인하세요.';

  @override
  String get machineErrorSecureConnectionUnavailable =>
      '보안 연결을 설정할 수 없습니다. TLS를 확인하거나 필요한 경우에만 명시적으로 표준(WS)을 선택하세요.';

  @override
  String get machineAutomaticWsApiKeyWarningTitle => '표준 연결(WS)이 감지되었습니다';

  @override
  String get machineAutomaticWsApiKeyWarningBody =>
      '이 Mac 또는 PC는 암호화되지 않은 WS로 발견되었습니다. API 키가 전송 암호화 없이 전송됩니다. 신뢰할 수 있는 로컬 네트워크 또는 VPN에서만 계속하세요.';

  @override
  String get machineAutomaticWsApiKeyWarningConnect => 'WS로 연결';

  @override
  String get machineEditSshConfiguration => 'SSH 설정';

  @override
  String get machineEditEnableSshRemoteStartup => 'SSH 원격 시작 활성화';

  @override
  String get machineEditEnableSshRemoteStartupSubtitle =>
      '오프라인일 때 Bridge Server를 원격으로 시작합니다';

  @override
  String get machineEditSshUsername => 'SSH Username';

  @override
  String get machineEditSshUsernameHint => 'myuser';

  @override
  String get machineEditSshPort => 'SSH Port';

  @override
  String get machineEditSshPortHint => '22';

  @override
  String get machineEditTargetAuthentication => '대상 인증';

  @override
  String get machineEditPrivateKey => 'Private Key';

  @override
  String get machineEditSshPrivateKeyPem => 'SSH Private Key (PEM)';

  @override
  String get machineEditOpenSshPrivateKeyHint =>
      '-----BEGIN OPENSSH PRIVATE KEY-----';

  @override
  String get machineEditSavedPrivateKeyIndicator =>
      'Private Key가 저장되어 있습니다. 새로 입력하면 교체됩니다.';

  @override
  String get machineEditUseSshJumpHost => 'SSH Jump Host 사용';

  @override
  String get machineEditUseSshJumpHostSubtitle =>
      'Bastion 또는 중간 SSH 호스트를 통해 연결합니다';

  @override
  String get machineEditSshJumpHost => 'SSH Jump Host';

  @override
  String get machineEditJumpHost => 'Jump Host';

  @override
  String get machineEditJumpHostHint => 'bastion.example.com';

  @override
  String get machineEditJumpPort => 'Jump Port';

  @override
  String get machineEditJumpUsername => 'Jump Username';

  @override
  String get machineEditJumpUsernameHint => '비워 두면 SSH Username을 사용합니다';

  @override
  String get machineEditJumpHostAuthentication => 'Jump Host 인증';

  @override
  String get machineEditJumpHostAuthenticationSubtitle =>
      '비워 두면 대상 SSH 인증 정보를 재사용합니다';

  @override
  String get machineEditJumpPassword => 'Jump Password';

  @override
  String get machineEditSavedJumpHostPasswordIndicator =>
      'Jump Host 비밀번호가 저장되어 있습니다. 새로 입력하면 교체됩니다.';

  @override
  String get machineEditJumpPrivateKeyPem => 'Jump Private Key (PEM)';

  @override
  String get machineEditSavedJumpHostPrivateKeyIndicator =>
      'Jump Host Private Key가 저장되어 있습니다. 새로 입력하면 교체됩니다.';

  @override
  String get machineEditTesting => '테스트 중...';

  @override
  String get machineEditTestConnection => '연결 테스트';

  @override
  String get machineEditConnectionSuccessful => '연결에 성공했습니다';

  @override
  String get machineEditFillSshCredentials => 'SSH 인증 정보를 입력하세요';

  @override
  String get machineEditAddAndConnect => '추가하고 연결';

  @override
  String get deleteMachine => 'Mac / PC 삭제';

  @override
  String deleteMachineConfirm(String displayName) {
    return '\"$displayName\"을 삭제할까요? 저장된 인증 정보가 모두 제거됩니다.';
  }

  @override
  String get connectToBridgeServer => 'Mac 또는 PC에 연결';

  @override
  String get orConnectManually => '또는 수동으로 연결';

  @override
  String get serverUrl => '서버 URL';

  @override
  String get serverUrlHint => 'ws://<host-ip>:8765';

  @override
  String get apiKeyOptional => 'API 키(선택 사항)';

  @override
  String get apiKeyHint => '인증이 없으면 비워 두세요';

  @override
  String get scanQrCode => 'QR 코드 스캔';

  @override
  String get setupGuide => '설정 가이드';

  @override
  String get showSessions => '왼쪽 패널 표시';

  @override
  String get hideSessions => '왼쪽 패널 숨기기';

  @override
  String get workspaceLandingSelectSessionMessage => '왼쪽 패널에서 세션을 선택하세요.';

  @override
  String get workspaceLandingCreateSessionMessage =>
      '왼쪽 패널의 새로 만들기에서 세션을 만드세요.';

  @override
  String get workspaceLandingDisconnectedMessage =>
      'Mac 또는 PC에 연결되어 있지 않습니다. 왼쪽 패널에서 연결하거나 설정 가이드를 열어 설정하세요.';

  @override
  String get running => '실행 중';

  @override
  String get recentSessions => '최근 세션';

  @override
  String get search => '검색';

  @override
  String get searchSessions => '세션 검색...';

  @override
  String get sessionDisplayModeFirst => '처음';

  @override
  String get sessionDisplayModeLast => '마지막';

  @override
  String get sessionDisplayModeSummary => '요약';

  @override
  String get allAiTools => '모든 AI 도구';

  @override
  String get allProjects => '모든 프로젝트';

  @override
  String get named => '이름 있음';

  @override
  String get machines => 'Mac / PC';

  @override
  String get refreshStatus => '상태 새로고침';

  @override
  String get add => '추가';

  @override
  String get noSavedMachinesDescription =>
      '저장된 Mac / PC가 없습니다.\n추가하면 빠르게 연결하거나 Bridge를 원격으로 시작할 수 있습니다.';

  @override
  String get readyToStart => '시작할 준비 완료';

  @override
  String get readyToStartDescription => '+ 버튼을 눌러 새 세션을 만들고 Claude로 코딩을 시작하세요.';

  @override
  String get newSession => '새 세션';

  @override
  String get neverConnected => '연결한 적 없음';

  @override
  String get justNow => '방금';

  @override
  String minutesAgo(int minutes) {
    return '$minutes분 전';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours시간 전';
  }

  @override
  String daysAgo(int days) {
    return '$days일 전';
  }

  @override
  String get unfavorite => '즐겨찾기 해제';

  @override
  String get favorite => '즐겨찾기';

  @override
  String get updateBridge => 'Bridge 업데이트';

  @override
  String get bridgeIsUpToDate => 'Bridge가 최신 상태입니다';

  @override
  String get bridgeUpdateAvailable => '업데이트 사용 가능';

  @override
  String get bridgeUpdateRequiresSetup => 'SSH 및 Bridge 자동 시작 설정이 필요합니다';

  @override
  String get bridgeVersionUnknown => 'Bridge 버전 알 수 없음';

  @override
  String bridgeVersionCurrentExpected(String current, String expected) {
    return '현재 v$current, 권장 v$expected+';
  }

  @override
  String bridgeVersionCurrentLatest(String current, String latest) {
    return '현재 v$current, 최신 v$latest';
  }

  @override
  String get bridgeLatestVersionChecking => '최신 Bridge 버전 확인 중...';

  @override
  String get bridgeLatestVersionUnavailable => '최신 Bridge 버전을 확인할 수 없습니다';

  @override
  String get bridgeLatestVersionRetry => '최신 버전 확인 재시도';

  @override
  String get bridgeUpdateSetupTitle => 'Bridge 업데이트 준비';

  @override
  String get bridgeUpdateSetupDescription =>
      '이 Mac 또는 PC에서 Bridge 업데이트 기능을 사용하려면 SSH 접속과 Bridge 자동 시작 설정이 필요합니다.';

  @override
  String get bridgeUpdateSetupEnableSsh => 'Bridge 연결 설정에서 SSH를 활성화하세요.';

  @override
  String get bridgeUpdateSetupRunCommand => '대상 Mac 또는 PC에서 설정 명령을 실행하세요.';

  @override
  String get bridgeUpdateSetupCommand => 'npx sozoro-bridge@1 setup';

  @override
  String get bridgeUpdateFromDesktopApp => 'Mac의 Sozoro에서 재시작하면 업데이트됩니다';

  @override
  String get bridgeUpdateRestartHere => '\"이 Mac의 Bridge\"에서 재시작하면 업데이트됩니다';

  @override
  String bridgeUpdateVersionRestartHint(String current, String target) {
    return 'v$current → v$target (재시작하면 업데이트)';
  }

  @override
  String bridgeUpdateVersionManualRestartHint(String current, String target) {
    return 'v$current → v$target (수동으로 재시작하면 업데이트됩니다)';
  }

  @override
  String bridgeUpdateShortRestartHint(String version) {
    return 'v$version 있음 · 재시작으로 업데이트';
  }

  @override
  String get bridgeUpdateDesktopTitle => '데스크톱 앱에서 업데이트';

  @override
  String get bridgeUpdateDesktopDescription =>
      '이 Bridge는 Mac의 Sozoro가 실행하고 있습니다. 그쪽에서 재시작하면 최신 버전이 됩니다.';

  @override
  String get bridgeUpdateDesktopStepOpen => 'Bridge가 실행 중인 Mac에서 Sozoro를 엽니다.';

  @override
  String get bridgeUpdateDesktopStepRestart =>
      '설정에서 \"이 Mac의 Bridge\"를 열고 \"재시작\"을 누릅니다.';

  @override
  String get bridgeUpdateDesktopNoSetup =>
      '이 Bridge에서는 설정 명령을 실행하지 마세요. 같은 포트에서 Bridge가 하나 더 실행됩니다.';

  @override
  String get bridgeUpdateSetupDesktopNote =>
      'Mac의 Sozoro(데스크톱 앱)으로 Bridge를 실행 중이라면 이 준비는 필요 없습니다. 설정 명령을 실행하지 말고, Mac 앱의 \"이 Mac의 Bridge\"에서 재시작하면 업데이트됩니다.';

  @override
  String get stopServer => '서버 중지';

  @override
  String get update => '업데이트';

  @override
  String get download => '다운로드';

  @override
  String appUpdateAvailable(String version) {
    return 'v$version 사용 가능';
  }

  @override
  String get macosNativeAppBannerTitle => '네이티브 macOS 앱 사용';

  @override
  String get macosNativeAppBannerSubtitle =>
      'Sozoro는 네이티브 데스크톱 앱에서 macOS에 최적화되어 있습니다. sozoro.k9i.app/mac에서 다운로드하세요.';

  @override
  String get openGitHubReleases => 'GitHub Releases 열기';

  @override
  String get macosNativeAppSettingsTitle => 'macOS 네이티브 앱';

  @override
  String get macosNativeAppSettingsSubtitle =>
      'macOS에 최적화되어 있으므로 Mac에서는 권장됩니다.';

  @override
  String get supportBannerTitle => 'Sozoro가 도움이 되었나요?';

  @override
  String get supportBannerSubtitle => '후원은 지속적인 개발에 도움이 됩니다.';

  @override
  String get supportBannerAction => '후원 보기';

  @override
  String get offline => '오프라인';

  @override
  String get unreachable => '연결 불가';

  @override
  String get checking => '확인 중...';

  @override
  String get recentProjects => '최근 프로젝트';

  @override
  String get orEnterPath => '또는 경로 입력';

  @override
  String get projectPath => '프로젝트 경로';

  @override
  String get projectPathHint => '/path/to/your/project';

  @override
  String get permission => '권한';

  @override
  String get approval => '승인';

  @override
  String get restart => '재시작';

  @override
  String get worktree => 'Worktree';

  @override
  String get advanced => '고급';

  @override
  String get modelOptional => '모델(선택 사항)';

  @override
  String get effort => 'Effort';

  @override
  String get defaultLabel => '기본값';

  @override
  String get codexProfilePrecedenceNote => '선택한 프로필에 같은 설정이 있으면 아래 옵션보다 우선합니다.';

  @override
  String get maxTurns => '최대 턴 수';

  @override
  String get maxTurnsHint => '예: 8';

  @override
  String get maxTurnsError => '0보다 큰 정수여야 합니다';

  @override
  String get maxBudgetUsd => '최대 예산(USD)';

  @override
  String get maxBudgetHint => '예: 1.00';

  @override
  String get maxBudgetError => '0 이상의 숫자여야 합니다';

  @override
  String get fallbackModel => '대체 모델';

  @override
  String get forkSessionOnResume => '재개 시 세션 포크';

  @override
  String get persistSessionHistory => '세션 기록 유지';

  @override
  String get model => '모델';

  @override
  String get sandbox => '샌드박스';

  @override
  String get reasoning => '추론';

  @override
  String get webSearch => '웹 검색';

  @override
  String get networkAccess => '네트워크 액세스';

  @override
  String get additionalWritableRootsTitle => '추가로 접근할 폴더';

  @override
  String get additionalWritableRootsDescription =>
      '이 세션의 Codex config.toml writable_roots에 더해 추가됩니다.';

  @override
  String get additionalWritableRootsTooltip =>
      '선택한 프로젝트 외의 파일도 읽거나 편집해야 할 때 사용하세요.';

  @override
  String get additionalWritableRootsSuggestions => '최근 프로젝트';

  @override
  String get addDirectory => '폴더 추가';

  @override
  String get directoryPath => '폴더 경로';

  @override
  String get directoryPathOutsideAllowedRoots => '폴더 경로가 허용된 범위 밖에 있습니다';

  @override
  String get browseDirectory => '폴더 찾아보기';

  @override
  String get selectDirectory => '선택';

  @override
  String get noSubdirectories => '하위 폴더 없음';

  @override
  String get directoryBrowserRoots => '허용된 폴더';

  @override
  String get directoryBrowserFilterHint => '폴더 이름으로 필터';

  @override
  String get directoryBrowserNoMatches => '일치하는 폴더가 없습니다';

  @override
  String get directoryBrowserBridgeUpdateRequired =>
      '이 기능을 사용하려면 최신 Bridge Server가 필요합니다. Bridge를 업데이트한 후 다시 시도해 주세요.';

  @override
  String get worktreeNew => '새로 만들기';

  @override
  String worktreeExisting(int count) {
    return '기존 ($count)';
  }

  @override
  String get branchOptional => '브랜치(선택 사항)';

  @override
  String get branchHint => 'feature/...';

  @override
  String get noExistingWorktrees => '기존 worktree 없음';

  @override
  String get planApprovalSummary => '위 계획을 검토해 승인하거나 계속 수정하세요';

  @override
  String get planApprovalSummaryCard => '계획을 검토해 승인하거나 계속 수정하세요';

  @override
  String get toolApprovalSummary => '도구 실행에 승인이 필요합니다';

  @override
  String get planApproval => '계획 승인';

  @override
  String get approvalRequired => '승인 필요';

  @override
  String get approvalStatusPending => '승인 대기 중';

  @override
  String get approvalStatusApproved => '승인됨';

  @override
  String get approvalStatusApprovedForSession => '세션 동안 승인됨';

  @override
  String get approvalStatusRejected => '거부됨';

  @override
  String get approvalStatusResolved => '해결됨';

  @override
  String get viewEditPlan => '계획 보기';

  @override
  String get keepPlanning => '계획 계속하기';

  @override
  String get keepPlanningHint => '무엇을 변경할까요...';

  @override
  String get sendFeedbackKeepPlanning => '피드백을 보내고 계획 계속하기';

  @override
  String get acceptAndClear => '수락하고 지우기';

  @override
  String get acceptPlan => '계획 수락';

  @override
  String get continuePlanning => '계속 계획';

  @override
  String get reject => '거부';

  @override
  String get approve => '승인';

  @override
  String get always => '항상';

  @override
  String get approveOnce => '한 번 허용';

  @override
  String get approveForSession => '이 세션에서 허용';

  @override
  String get approveAlways => '영구 허용';

  @override
  String get approveAlwaysSub => '허용';

  @override
  String get approveSessionMain => '이 세션';

  @override
  String get approveSessionSub => '허용';

  @override
  String get permissionDefaultDescription => '표준 권한 확인';

  @override
  String get permissionAutoDescription => '내장 안전 확인으로 Claude가 승인을 자동 처리합니다';

  @override
  String get permissionAutoDescriptionAntigravity =>
      'Antigravity가 승인이 필요한 작업을 자동으로 판단합니다';

  @override
  String get antigravityModelAfterStartNote => '모델은 세션 시작 후에 전환할 수 있습니다.';

  @override
  String get antigravityUsagePlanNote =>
      '플랜 잔여량은 Antigravity에서 확인하세요. 컨텍스트 사용량은 각 세션에 표시됩니다.';

  @override
  String get antigravityUsageRefreshHint => '새로고침을 누르면 플랜 잔여량(5시간·주간)을 가져옵니다.';

  @override
  String get antigravityUsageApiKeyNote =>
      'API 키 사용에는 플랜 한도가 없습니다. 컨텍스트 사용량은 각 세션에 표시됩니다.';

  @override
  String get showAntigravityTabSubtitle =>
      '연결된 Mac 또는 PC에 Antigravity CLI(agy)가 있을 때만 표시됩니다';

  @override
  String get permissionAcceptEditsDescription => '파일 편집 자동 승인';

  @override
  String get permissionPlanDescription => '변경 실행 전에 분석하고 계획';

  @override
  String get permissionBypassDescription => '대부분의 승인 확인 없이 실행';

  @override
  String get executionDefaultDescription => '표준 권한 확인';

  @override
  String get executionAcceptEditsDescription => '파일 편집 자동 승인';

  @override
  String get executionFullAccessDescription => '대부분의 승인 확인 없이 실행';

  @override
  String get codexPlanModeDescription => '먼저 계획을 작성한 뒤 승인 후 실행';

  @override
  String get sandboxRestrictedDescription => '제한된 환경에서 명령 실행';

  @override
  String get sandboxNativeDescription => '네이티브로 명령 실행';

  @override
  String get sandboxNativeCautionDescription => '네이티브로 명령 실행(주의)';

  @override
  String get sheetSubtitleApproval => '승인이 필요한 작업을 제어합니다';

  @override
  String get sheetSubtitleSandboxCodex =>
      '안전을 위해 샌드박스가 기본으로 켜져 있습니다. 끄면 전체 시스템 액세스가 허용됩니다.';

  @override
  String get sheetSubtitleSandboxClaude =>
      'Claude는 기본적으로 네이티브로 실행됩니다. 샌드박스를 켜면 액세스가 제한됩니다.';

  @override
  String get sheetSubtitleModel => '모델마다 속도, 성능, 비용이 다릅니다.';

  @override
  String get sheetSubtitleEffort => 'Effort가 높을수록 더 철저히 분석하지만 시간이 더 걸립니다.';

  @override
  String get claudeEffortLowDesc => '더 빠른 응답, 덜 철저함';

  @override
  String get claudeEffortMediumDesc => '속도와 품질의 균형';

  @override
  String get claudeEffortHighDesc => '더 철저한 분석';

  @override
  String get claudeEffortXHighDesc => '복잡한 작업을 위한 확장 추론';

  @override
  String get claudeEffortMaxDesc => '가장 철저하지만 가장 느림';

  @override
  String get claudeUltracodeDesc =>
      '모든 작업을 멀티 에이전트 워크플로로 진행합니다. 토큰 사용량이 크게 늘어납니다';

  @override
  String get claudeUltracodeOn => '켜짐';

  @override
  String get claudeUltracodeOff => '꺼짐';

  @override
  String get reasoningEffortNoneDesc => '추론 없음';

  @override
  String get reasoningEffortMinimalDesc => '가장 빠름, 분석 최소';

  @override
  String get reasoningEffortLowDesc => '더 빠른 응답, 덜 철저함';

  @override
  String get reasoningEffortMediumDesc => '속도와 품질의 균형';

  @override
  String get reasoningEffortHighDesc => '더 철저한 분석';

  @override
  String get reasoningEffortXhighDesc => '가장 철저하지만 가장 느림';

  @override
  String get reasoningEffortMaxDesc => '가장 어려운 문제를 위한 최대 추론';

  @override
  String get reasoningEffortUltraDesc => '최대 추론 및 자동 작업 위임';

  @override
  String get reasoningEffortModelSpecificDesc => '모델별 추론 수준';

  @override
  String get changePermissionModeTitle => '권한 모드 변경';

  @override
  String changePermissionModeBody(String mode) {
    return '$mode(으)로 전환하면 세션이 재시작됩니다. 대화는 유지됩니다.';
  }

  @override
  String get changeExecutionModeTitle => '실행 모드 변경';

  @override
  String changeExecutionModeBody(String mode) {
    return '$mode(으)로 전환하면 세션이 재시작됩니다. 대화는 유지됩니다.';
  }

  @override
  String get changeApprovalPolicyTitle => '승인 정책 변경';

  @override
  String changeApprovalPolicyBody(String mode) {
    return '$mode(으)로 전환하면 세션이 재시작됩니다. 대화는 유지됩니다.';
  }

  @override
  String get codexApprovalUntrustedDescription =>
      '신뢰할 수 있는 명령만 자동 실행하고 나머지는 확인';

  @override
  String get codexApprovalOnRequestDescription => '에이전트가 승인이 필요하다고 판단할 때만 확인';

  @override
  String get codexApprovalOnFailureDescription =>
      '먼저 묻지 않고 실행하고 명령 실패 시에만 확인(사용 중단 예정)';

  @override
  String get codexApprovalNeverDescription => '승인을 묻지 않고 실패는 즉시 반환';

  @override
  String get codexAutoReview => '자동 리뷰';

  @override
  String get codexAutoReviewDescription => 'Codex가 승인 요청을 자동으로 검토';

  @override
  String get codexAutoReviewDisabledByPolicy => '조직의 Browser Use 정책에 의해 비활성화됨';

  @override
  String get codexAutoReviewUnavailableDescription => '승인이 비활성화되어 있으면 사용할 수 없음';

  @override
  String get guardianApprovalTitle => '자동 리뷰 승인';

  @override
  String get guardianApprovalMediumRisk => '중간 위험';

  @override
  String get guardianApprovalHighRisk => '높은 위험';

  @override
  String get guardianApprovalDetails => '세부 정보';

  @override
  String get guardianApprovalHideDetails => '세부 정보 숨기기';

  @override
  String guardianApprovalAuthorization(String authorization) {
    return '승인 수준: $authorization';
  }

  @override
  String get enablePlanModeTitle => 'Plan Mode 활성화';

  @override
  String get disablePlanModeTitle => 'Plan Mode 비활성화';

  @override
  String get enablePlanModeBody => 'Plan Mode를 활성화하면 세션이 재시작됩니다. 대화는 유지됩니다.';

  @override
  String get disablePlanModeBody => 'Plan Mode를 비활성화하면 세션이 재시작됩니다. 대화는 유지됩니다.';

  @override
  String get changeSandboxModeTitle => '샌드박스 모드 변경';

  @override
  String changeSandboxModeBody(String mode) {
    return '$mode(으)로 전환하면 세션이 재시작됩니다. 대화는 유지됩니다.';
  }

  @override
  String get messagePlaceholder => 'Claude에게 메시지...';

  @override
  String get codexMessagePlaceholder => 'Codex에게 메시지...';

  @override
  String get antigravityMessagePlaceholder => 'Antigravity에게 메시지...';

  @override
  String get queuedInputForReconnect => '재연결 대기열에 추가됨';

  @override
  String get queuedInputPendingDelivery => '전송 확인 중';

  @override
  String get queuedInputWaitingForUsageLimit => '사용 한도 해제 대기 · 해제 시간 확인 중';

  @override
  String queuedInputForUsageLimit(String time) {
    return '사용 한도 해제 대기 · $time 전송 예정';
  }

  @override
  String get queuedInputForNextTurn => '다음 턴 대기열에 추가됨';

  @override
  String get sessionCardQueuedInput => '대기 중';

  @override
  String queuedInputImageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이미지 $count개',
    );
    return '$_temp0';
  }

  @override
  String get tooltipSteerQueuedMessage => '대기 중인 메시지를 지시로 보내기';

  @override
  String get tooltipMoveQueuedMessageToInput => '대기 중인 메시지를 입력창으로 이동';

  @override
  String get tooltipCancelQueuedMessage => '대기 중인 메시지 취소';

  @override
  String get reconnecting => 'Mac 또는 PC와의 연결이 일시적으로 끊겼습니다. 자동으로 다시 연결하는 중...';

  @override
  String get reconnectingQueuedMessages =>
      'Mac 또는 PC와의 연결이 일시적으로 끊겼습니다. 자동으로 다시 연결 중이며 대기 메시지는 그대로 보관됩니다.';

  @override
  String get disconnectedMessagesQueued =>
      'Mac 또는 PC에 연결할 수 없습니다. 작업은 이 기기에 저장되며 재연결 후 전송됩니다.';

  @override
  String get sessionQueuedForReconnect => '세션을 재연결 대기열에 추가했습니다';

  @override
  String get resumeAlreadyQueued => '재개가 이미 대기열에 있습니다';

  @override
  String get resumeQueuedForReconnect => '재개를 재연결 대기열에 추가했습니다';

  @override
  String get pendingActionWillCreateOnReconnect => '재연결되면 생성합니다';

  @override
  String get pendingActionWillResumeOnReconnect => '재연결되면 재개합니다';

  @override
  String get pendingActionStatus => '대기 중';

  @override
  String get pendingActionProcessingStatus => '복원 중';

  @override
  String get pendingActionProcessingStartStatus => '준비 중';

  @override
  String get pendingActionProcessingStartDescription =>
      'Mac 또는 PC에서 세션을 준비하고 있습니다';

  @override
  String get pendingActionProcessingResumeDescription =>
      '이미지가 많은 세션은 시간이 더 걸릴 수 있습니다';

  @override
  String get pendingActionProcessingStartTitle => '새 세션을 만드는 중';

  @override
  String get pendingActionProcessingResumeTitle => '세션 기록을 불러오는 중';

  @override
  String get tooltipCancelPendingAction => '대기 중인 작업 취소';

  @override
  String get queuedLocally => '로컬에서 대기 중';

  @override
  String get processingOnBridge => 'Mac / PC에서 처리 중';

  @override
  String get offlinePendingNewSessionTitle => '새 세션 대기 중';

  @override
  String get offlinePendingResumeTitle => '재개 대기 중';

  @override
  String diffLines(int count) {
    return 'diff $count줄';
  }

  @override
  String changedLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '변경된 줄 $count개',
      one: '변경된 줄 $count개',
    );
    return '$_temp0';
  }

  @override
  String hunkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '변경 블록 $count개',
      one: '변경 블록 $count개',
    );
    return '$_temp0';
  }

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '파일 $count개',
      one: '파일 $count개',
    );
    return '$_temp0';
  }

  @override
  String get tapInterruptHoldStop => '탭: 중단, 길게 누르기: 정지';

  @override
  String get rewind => '되돌리기';

  @override
  String get rewindToHere => '여기로 되돌리기';

  @override
  String get editMessage => '메시지 편집';

  @override
  String get restoreFilesToHere => '이 시점의 파일로 되돌리기';

  @override
  String get copyMessage => '메시지 복사';

  @override
  String get rewindModeConversationAndCode => '대화와 코드 복원';

  @override
  String get rewindModeConversationOnly => '대화만 복원';

  @override
  String get rewindModeCodeOnly => '코드만 복원';

  @override
  String get rewindConfirmTitle => '되돌리기 확인';

  @override
  String rewindConfirmBody(Object mode) {
    return '모드: $mode\n\n이 작업은 취소할 수 없습니다. 계속할까요?';
  }

  @override
  String get rewindCannotRewindFiles => '파일을 되돌릴 수 없습니다';

  @override
  String get codexRewindConfirmTitle => '대화를 되돌릴까요?';

  @override
  String get codexRewindConfirmBody =>
      '채팅을 이 메시지 직전으로 복원하고, 메시지를 입력창에 다시 넣습니다. 파일 변경 사항은 그대로 유지됩니다.';

  @override
  String get fork => '분기';

  @override
  String get forkConversation => '대화 분기';

  @override
  String get forkConversationTitle => '대화를 분기할까요?';

  @override
  String get forkConversationBody => '이 응답 시점에서 새 세션을 만듭니다. 현재 세션은 변경되지 않습니다.';

  @override
  String get forkTargetNotFound => '분기할 사용자 메시지를 찾을 수 없습니다';

  @override
  String get tapToRetry => '탭하여 재시도';

  @override
  String diffSummaryAddedRemoved(int added, int removed) {
    return '+$added/-$removed줄';
  }

  @override
  String lineCountSummary(int count) {
    return '$count줄';
  }

  @override
  String get toolResult => '도구 결과';

  @override
  String get answered => '응답 완료';

  @override
  String agentIsAsking(Object agent) {
    return '$agent 질문 중';
  }

  @override
  String get submitAllAnswers => '모든 답변 제출';

  @override
  String submitWithCount(int count) {
    return '제출($count개 선택)';
  }

  @override
  String get selectOptionsToSubmit => '제출할 옵션 선택';

  @override
  String get typeYourAnswer => '답변을 입력하세요...';

  @override
  String get orTypeCustomAnswer => '또는 직접 답변 입력...';

  @override
  String get otherAnswer => '기타 답변...';

  @override
  String get questionLabel => '질문';

  @override
  String get answerHidden => '개인정보 보호를 위해 숨김';

  @override
  String get selectAllThatApply => '해당하는 항목 모두 선택';

  @override
  String get noScreenshotsYet => '아직 스크린샷 없음';

  @override
  String get screenshotButtonHint => '채팅 도구 모음의 스크린샷 버튼으로 캡처하세요.';

  @override
  String get screenshotsWillAppearHere => 'Claude 세션의 스크린샷이 여기에 표시됩니다.';

  @override
  String allWithCount(int count) {
    return '전체 ($count)';
  }

  @override
  String get noImages => '이미지 없음';

  @override
  String get failedToDeleteImage => '이미지 삭제 실패';

  @override
  String get failedToDownloadImage => '이미지 다운로드 실패';

  @override
  String get failedToShareImage => '이미지 공유 실패';

  @override
  String get deleteScreenshot => '스크린샷을 삭제할까요?';

  @override
  String get cannotBeUndone => '이 작업은 되돌릴 수 없습니다.';

  @override
  String get changes => '변경 사항';

  @override
  String get refresh => '새로고침';

  @override
  String get diffCompareSideBySide => '나란히';

  @override
  String get diffCompareSlider => '슬라이더';

  @override
  String get diffCompareOverlay => '오버레이';

  @override
  String get diffCompareToggle => '토글';

  @override
  String get diffBefore => '이전';

  @override
  String get diffAfter => '이후';

  @override
  String get diffNewFile => '새 파일';

  @override
  String get diffDeleted => '삭제됨';

  @override
  String get diffNoImage => '이미지 없음';

  @override
  String get noChanges => '변경 없음';

  @override
  String get showAll => '모두 보기';

  @override
  String get setupGuideTitle => '설정 가이드';

  @override
  String get guideAboutTitle => 'PC의 에이전트를\n손안에서.';

  @override
  String get guideAboutDescription =>
      '내 Mac / PC에서 실행 중인 Codex, Claude, Antigravity와 모바일에서 채팅하고 작업을 승인할 수 있습니다.';

  @override
  String get guideAboutSdkNoteTitle => 'Claude Agent SDK에 대해';

  @override
  String get guideAboutSdkNoteBody =>
      'Claude Code의 라이브러리 버전입니다. .claude 및 CLAUDE.md 같은 기록과 프로젝트 설정 파일을 공유할 수 있으며 승인 흐름도 거의 동일합니다.';

  @override
  String get guideAboutDiagramTitle => '작동 방식';

  @override
  String get guideAboutDiagramPhone => '이 기기';

  @override
  String get guideAboutDiagramBridge => 'Bridge 서버';

  @override
  String get guideAboutDiagramClaude => 'Codex · Claude\nAntigravity';

  @override
  String get guideAboutDiagramCaption =>
      '코드와 설정은 내 Mac / PC 안에 그대로 유지됩니다. Bridge가 앱과 로컬 에이전트를 연결합니다.';

  @override
  String get guideBridgeTitle => 'Mac / PC에서\nBridge 시작하기';

  @override
  String get guideBridgeDescription =>
      'Mac 또는 PC의 터미널에서 Bridge를 실행해 이 앱이나 스마트폰에서 연결하세요.';

  @override
  String get guideBridgePrerequisites => '필수 조건';

  @override
  String get guideBridgePrereq1 => 'Node.js 22.19 이상이 설치된 Mac / PC';

  @override
  String get guideBridgePrereq2 =>
      'Claude에는 ANTHROPIC_API_KEY 또는 BRIDGE_ALLOW_CLAUDE_OAUTH=1 설정';

  @override
  String get guideBridgePrereq3 => 'Codex / Antigravity를 사용한다면 각 CLI 인증 완료';

  @override
  String get guideBridgeStep1 => 'npx로 실행(권장)';

  @override
  String get guideBridgeStep1Command => 'npx --yes sozoro-bridge@latest';

  @override
  String get guideBridgeStep2 => '또는 전역 설치';

  @override
  String get guideBridgeStep2Command =>
      'npm install -g sozoro-bridge\nsozoro-bridge';

  @override
  String get guideBridgeQrNote => '시작하면 터미널에 QR 코드와 연결 URL이 표시됩니다';

  @override
  String get guideConnectionTitle => '연결하기';

  @override
  String get guideConnectionDescription =>
      'Bridge를 실행한 뒤 QR 코드만 스캔하면 바로 연결됩니다.';

  @override
  String get guideConnectionQr => 'QR 코드 스캔';

  @override
  String get guideConnectionQrDescription =>
      'macOS 앱 또는 터미널의 QR 코드를 스캔하면 URL과 API 키가 자동으로 설정됩니다.';

  @override
  String get guideConnectionManual => '수동 입력 / SSH';

  @override
  String get guideConnectionManualDescription =>
      'ws://<IP 주소>:8765 와 API 키를 직접 입력하거나, SSH로 원격 Bridge를 시작할 수 있습니다.';

  @override
  String get guideConnectionRecommended => '권장';

  @override
  String get guideTailscaleTitle => '원격 접속';

  @override
  String get guideTailscaleDescription =>
      '집 밖에서 사용하려면 Tailscale(VPN)로 안전하게 원격 연결할 수 있습니다.';

  @override
  String get guideTailscaleStep1 => 'Mac / PC와 스마트폰 모두에 Tailscale 설치';

  @override
  String get guideTailscaleStep2 => '같은 계정으로 로그인';

  @override
  String get guideTailscaleStep3 =>
      'Tailscale IP(ws://100.x.x.x:8765) 또는 Tailscale QR 코드로 연결';

  @override
  String get guideTailscaleWebsite => 'Tailscale 웹사이트';

  @override
  String get guideTailscaleWebsiteHint => '자세한 설정 방법은 공식 사이트를 확인하세요.';

  @override
  String get guideLaunchdTitle => '자동 시작 설정';

  @override
  String get guideLaunchdDescription =>
      'Bridge를 매번 직접 시작하기 번거롭다면 Mac 또는 PC를 켤 때 자동으로 시작되도록 설정할 수 있습니다.';

  @override
  String get guideLaunchdCommand => '설정 명령';

  @override
  String get guideLaunchdCommandValue => 'npx --yes sozoro-bridge@1 setup';

  @override
  String get guideLaunchdRecommendation =>
      '먼저 수동 시작으로 확인한 뒤 안정되면 서비스로 등록하는 것을 권장합니다.';

  @override
  String get guideAutostartMacDescription =>
      'launchd에 등록합니다. 셸 환경(nvm, Homebrew 등)이 자동으로 상속됩니다.';

  @override
  String get guideAutostartLinuxDescription =>
      'systemd 사용자 서비스를 만듭니다. Raspberry Pi 및 다른 Linux 호스트에서 작동합니다.';

  @override
  String get guideReadyTitle => '준비 완료!';

  @override
  String get guideReadyDescription =>
      'Mac / PC에서 Bridge를 실행한 뒤 QR 코드를 스캔해 첫 세션을 시작하세요. 아직 준비 전이라면 데모 모드도 체험할 수 있습니다.';

  @override
  String get guideReadyStart => '시작하기';

  @override
  String get guideReadyHint => '이 가이드는 설정에서 언제든 다시 볼 수 있습니다.';

  @override
  String get creatingSession => '세션 생성 중...';

  @override
  String get resolvingLinkedSession => '세션을 찾는 중...';

  @override
  String get resumingLinkedSession => '세션을 재개하는 중...';

  @override
  String get sessionUnavailableTitle => '세션을 사용할 수 없음';

  @override
  String get sessionUnavailableDescription =>
      '연결된 Mac 또는 PC에서는 이 세션을 사용할 수 없습니다. 최근 세션에서 열어 주세요.';

  @override
  String get openRecentSessions => '최근 세션 열기';

  @override
  String get copyForAgent => '에이전트용 복사';

  @override
  String get messageHistory => '메시지 기록';

  @override
  String get viewChanges => '변경 사항 보기';

  @override
  String get screenshot => '스크린샷';

  @override
  String get debug => '디버그';

  @override
  String get logs => '로그';

  @override
  String get viewApplicationLogs => '애플리케이션 로그 보기';

  @override
  String get mockPreview => '모의 미리보기';

  @override
  String get viewMockChatScenarios => '모의 채팅 시나리오 보기';

  @override
  String get promptHistory => '프롬프트 기록';

  @override
  String get frequent => '자주 사용';

  @override
  String get recent => '최근';

  @override
  String get searchHint => '검색...';

  @override
  String get noMatchingPrompts => '일치하는 프롬프트 없음';

  @override
  String get noPromptHistoryYet => '아직 프롬프트 기록 없음';

  @override
  String get promptHistoryFilters => '필터';

  @override
  String get promptHistoryFilterThisDevice => '이 기기에서 사용한 기록';

  @override
  String get promptHistoryFilterThisProject => '열려 있는 프로젝트';

  @override
  String get promptHistoryFilterThisBridge => '연결된 Mac / PC';

  @override
  String get promptHistoryFilterFavorites => '즐겨찾기';

  @override
  String get promptHistoryFilterCommands => '명령 및 스킬';

  @override
  String get promptHistoryOpenProjectEmptyHint =>
      '열려 있는 프로젝트 필터는 새 앱에서 기록한 내역에만 적용됩니다.';

  @override
  String get promptHistorySectionTitle => '프롬프트 기록';

  @override
  String get promptHistorySyncTitle => '프롬프트 기록 동기화';

  @override
  String get promptHistoryNotSyncedYet => '아직 동기화되지 않음';

  @override
  String promptHistoryLatestSync(String time) {
    return '마지막 동기화: $time';
  }

  @override
  String promptHistorySyncedBridges(int count) {
    return 'Mac / PC $count대 동기화됨';
  }

  @override
  String promptHistorySyncSummaryWithFailures(int synced, int failed) {
    return '$synced개 동기화, $failed개 실패';
  }

  @override
  String promptHistoryBridgeId(String id) {
    return 'Bridge ID: $id';
  }

  @override
  String promptHistoryOtherBridgeRegistrations(String registrations) {
    return '다른 등록: $registrations';
  }

  @override
  String get promptHistoryNoSyncTime => '동기화 시간 없음';

  @override
  String get approvalQueue => '승인 대기열';

  @override
  String get resetQueue => '대기열 초기화';

  @override
  String get swipeSkip => '건너뛰기';

  @override
  String get swipeSend => '보내기';

  @override
  String get swipeDismiss => '닫기';

  @override
  String get swipeApprove => '승인';

  @override
  String get swipeReject => '거부';

  @override
  String get allClear => '모두 완료!';

  @override
  String itemsProcessed(int count) {
    return '$count개 처리됨';
  }

  @override
  String bestStreak(int count) {
    return '최고 연속 기록: $count';
  }

  @override
  String get tryAgain => '다시 시도';

  @override
  String get waitingForTasks => '작업 대기 중';

  @override
  String get agentReadyForPrompt => '에이전트가 다음 프롬프트를 기다리고 있습니다.';

  @override
  String get backToSessions => '세션으로 돌아가기';

  @override
  String get working => '작업 중...';

  @override
  String get waitingForApprovalRequests => '에이전트의 승인 요청을 기다리는 중입니다.';

  @override
  String get noActiveSessions => '활성 세션 없음';

  @override
  String get startSessionToBegin => '승인 요청을 받으려면 세션을 시작하세요.';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsCategoryConnection => '연결';

  @override
  String get settingsCategoryAppearance => '화면';

  @override
  String get settingsCategoryInput => '채팅';

  @override
  String get settingsCategoryAgents => '에이전트';

  @override
  String get settingsCategoryGit => 'Git 및 Diff';

  @override
  String get settingsCategoryNotifications => '알림';

  @override
  String get settingsCategoryUsage => '사용량';

  @override
  String get settingsCategoryUsageSummary => 'Claude·Codex 플랜 사용량';

  @override
  String get settingsCategorySupport => '응원 및 공유';

  @override
  String get settingsCategorySupportSummary => '서포터·리뷰·공유';

  @override
  String get settingsCategoryAbout => '앱 정보';

  @override
  String get settingsCategoryAboutSummary => '버전·변경 내역·라이선스';

  @override
  String get settingsGroupDisplay => '표시';

  @override
  String get settingsGroupCode => '코드';

  @override
  String get settingsGroupSending => '메시지 전송';

  @override
  String get settingsGroupAttachments => '첨부';

  @override
  String get settingsGroupPerformance => '성능';

  @override
  String get settingsGroupSessions => '세션';

  @override
  String get settingsGroupFilesAndApps => '파일 및 앱';

  @override
  String get settingsGroupDiffView => 'Diff 보기';

  @override
  String get settingsEnabledAgents => '사용할 에이전트';

  @override
  String get settingsBridgeMachine => '연결된 Mac / PC';

  @override
  String get settingsNotConnected => '연결 안 됨';

  @override
  String get settingsStatusOnline => '온라인';

  @override
  String get settingsStatusOffline => '오프라인';

  @override
  String get settingsStatusChecking => '확인 중';

  @override
  String get settingsStatusDisconnectedTitle => 'Mac / PC에 연결되지 않음';

  @override
  String get settingsStatusDisconnectedBody =>
      'Mac 또는 PC에 연결하면 상태와 사용량이 여기에 표시됩니다.';

  @override
  String get settingsSearchHint => '설정 검색';

  @override
  String get settingsSearchNoResults => '일치하는 설정이 없습니다';

  @override
  String get settingsOn => '켜짐';

  @override
  String get settingsOff => '꺼짐';

  @override
  String get sectionGeneral => '일반';

  @override
  String get sectionConnectionAccounts => '연결 및 계정';

  @override
  String get sectionNotifications => '알림';

  @override
  String get sectionSupport => '후원';

  @override
  String get sectionEditor => '편집기';

  @override
  String get textDensity => '텍스트 밀도';

  @override
  String get textDensityDescription =>
      '시스템 텍스트 크기에 앱 배율을 곱합니다. 100%는 OS 설정을 그대로 유지합니다.';

  @override
  String get multiPaneBreakpoint => '분할 보기 너비';

  @override
  String multiPaneBreakpointDescription(int threePaneWidth) {
    return '창 너비가 이 값 이상이면 세션 목록과 대화를 나란히 표시합니다. ${threePaneWidth}pt 미만에서 도구를 열면 목록 자리에 표시됩니다.';
  }

  @override
  String multiPaneBreakpointCurrentSplit(int width) {
    return '현재 너비 ${width}pt · 분할 보기';
  }

  @override
  String multiPaneBreakpointCurrentSingle(int width) {
    return '현재 너비 ${width}pt · 단일 보기';
  }

  @override
  String multiPaneBreakpointMatchCurrent(int width) {
    return '현재 너비에서 분할(${width}pt)';
  }

  @override
  String multiPaneBreakpointReset(int width) {
    return '기본값(${width}pt)으로 재설정';
  }

  @override
  String get codeFontSize => '코드 글꼴 크기';

  @override
  String get codeFontFamily => '코드 글꼴';

  @override
  String get codeFontPreview => '미리 보기';

  @override
  String get indentSize => '들여쓰기 크기';

  @override
  String get indentSizeSubtitle => '목록 들여쓰기 공백 수';

  @override
  String get gitDiffInteractionMode => 'Git diff 제스처';

  @override
  String get gitDiffQuickActions => '빠른 작업';

  @override
  String get gitDiffQuickActionsDescription =>
      '한 손가락으로 가로 스와이프해 변경 블록을 stage, unstage 또는 revert합니다. 긴 줄은 줄바꿈됩니다.';

  @override
  String get gitDiffScrollFirst => '먼저 스크롤';

  @override
  String get gitDiffScrollFirstDescription =>
      '변경 블록 단위로 가로 스크롤할 수 있도록 긴 줄은 줄바꿈하지 않습니다. Git 작업은 길게 누르기 메뉴나 하단 버튼을 사용하세요.';

  @override
  String get imagePasteShortcut => '이미지 붙여넣기 단축키';

  @override
  String get imagePasteShortcutCtrlV => 'Ctrl+V';

  @override
  String get imagePasteShortcutCtrlVDescription =>
      'macOS에서 권장됩니다. Cmd+V는 일반 붙여넣기와 받아쓰기 도구에 사용합니다.';

  @override
  String get imagePasteShortcutCommandV => 'Cmd+V';

  @override
  String get imagePasteShortcutCommandVDescription =>
      '받아쓰기 앱, 클립보드 관리자, 텍스트 확장 도구와 충돌할 수 있습니다.';

  @override
  String get gitDiffFocusAutoLandscape => 'diff 집중 모드에서 가로 화면으로 전환';

  @override
  String get gitDiffFocusAutoLandscapeDescription =>
      '모바일 레이아웃에서는 diff 집중 모드에 들어가면 화면을 가로 방향으로 고정합니다. 집중 모드를 종료하면 일반 회전으로 돌아갑니다.';

  @override
  String get remoteGitStatusBadge => '동기화되지 않은 Git 커밋을 연한 배지로 표시';

  @override
  String get remoteGitStatusBadgeDescription =>
      'fetch 후 현재 브랜치에 push 또는 pull 가능한 커밋이 있으면 세션 화면의 Git 버튼에 연한 배지를 표시합니다.';

  @override
  String get sectionAbout => '정보';

  @override
  String get theme => '테마';

  @override
  String get themeSystem => '시스템';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get logoStyleTitle => '로고';

  @override
  String get logoStyleDescription => '목록 화면 왼쪽 위에 표시되는 로고의 스타일입니다.';

  @override
  String get logoStyleStandard => '기본';

  @override
  String get logoStyleThemeColor => '테마 색';

  @override
  String get logoStyleMono => '단색';

  @override
  String get appIconTitle => '앱 아이콘';

  @override
  String get appIconMonthlySupporterPerk => '월간 Supporter 혜택입니다.';

  @override
  String appIconSettingsSubtitle(String device) {
    return '$device 홈 화면에 표시되는 아이콘을 변경할 수 있습니다.';
  }

  @override
  String get appIconSupporterDialogTitle => '월간 Supporter 혜택';

  @override
  String get appIconSupporterSectionLabel => '월간 Supporter 혜택';

  @override
  String get appIconPickerTitle => '앱 아이콘 선택';

  @override
  String get appIconPickerSubtitle => '홈 화면에 표시할 아이콘을 선택하세요.';

  @override
  String get appIconOptionDefaultTitle => '다크 · 글로우';

  @override
  String get appIconOptionLightThemeTitle => '라이트 · 테마 색';

  @override
  String get appIconOptionDarkThemeTitle => '다크 · 테마 색';

  @override
  String get appIconOptionLightMonoTitle => '라이트 · 단색';

  @override
  String get appIconOptionDarkMonoTitle => '다크 · 단색';

  @override
  String get language => '언어';

  @override
  String get languageSystem => '시스템 기본값';

  @override
  String get voiceInput => '음성 입력';

  @override
  String get pushNotifications => '푸시 알림';

  @override
  String get pushNotificationsSubtitle => 'Mac 또는 PC에서 실행되는 세션의 알림 받기';

  @override
  String get pushNotificationsUnavailable => 'Firebase 설정 후 사용 가능';

  @override
  String get version => '버전';

  @override
  String get loading => '로딩 중...';

  @override
  String get loadingSessions => '세션 목록을 불러오는 중...';

  @override
  String get setupGuideSubtitle => '처음이라면 여기서 시작하세요';

  @override
  String get openSourceLicenses => '오픈소스 라이선스';

  @override
  String get githubRepository => 'GitHub 저장소';

  @override
  String get changelog => '변경 로그';

  @override
  String get changelogTitle => '변경 로그';

  @override
  String get showAllMain => '모두 보기(main)';

  @override
  String get changelogFetchError => '변경 로그를 불러오지 못했습니다';

  @override
  String get fcmBridgeNotInitialized => 'Bridge가 초기화되지 않음';

  @override
  String get fcmTokenFailed => 'FCM 토큰을 가져오지 못했습니다';

  @override
  String get fcmRegistrationFailed => '알림을 등록하지 못했습니다';

  @override
  String get fcmEnabled => '알림 활성화됨';

  @override
  String get fcmEnabledPending => '재연결 후 알림이 등록됩니다';

  @override
  String get fcmDisabled => '알림 비활성화됨';

  @override
  String get fcmDisabledPending => '재연결 후 알림 등록이 해제됩니다';

  @override
  String get pushPrivacyMode => '개인정보 보호 모드';

  @override
  String get pushPrivacyModeSubtitle => '알림에서 프로젝트 이름과 내용을 숨깁니다';

  @override
  String get updateNotificationLanguage => '알림 언어 업데이트';

  @override
  String get notificationLanguageUpdated => '알림 언어가 업데이트됨';

  @override
  String get defaultNotRecommended => '기본값(권장하지 않음)';

  @override
  String get imageAttached => '이미지 첨부됨';

  @override
  String get usageConnectToView => '사용량을 보려면 Mac 또는 PC에 연결하세요';

  @override
  String get usageFetchFailed => '가져오기 실패';

  @override
  String get usageFiveHour => '5시간';

  @override
  String get usageSevenDay => '7일';

  @override
  String get settingsUsageSectionTitle => '사용량';

  @override
  String get settingsUsageNoData => '사용량 데이터를 찾을 수 없습니다.';

  @override
  String get settingsUsageAllHidden => '모든 사용량 항목이 숨겨져 있습니다.';

  @override
  String get usageVisibilityTitle => '표시할 사용량';

  @override
  String get usageVisibilityDescription =>
      '세션 목록과 설정 화면에 표시할 도구와 할당량 그룹을 선택합니다.';

  @override
  String get usageVisibilityButtonTooltip => '표시 항목 설정';

  @override
  String get usageSummaryItemsTitle => '세션 목록 표시 항목';

  @override
  String get usageSummaryItemsDescription =>
      '세션 목록 헤더에 표시할 한도를 선택합니다. 도구 순서는 새 세션 시트를 따릅니다.';

  @override
  String get usageSummaryPreviewLabel => '미리보기';

  @override
  String get usageSummaryItemsReset => '기본값으로';

  @override
  String get usageSummarySmartTitle => '스마트 표시';

  @override
  String get usageSummarySmartDescription => '주간 한도를 모두 쓴 도구는 1w만 표시합니다.';

  @override
  String get usageDisplayModeRemaining => '남은 양';

  @override
  String get usageDisplayModeUsed => '사용량';

  @override
  String get usageOpenSettingsHint => '사용량 세부 정보 열기';

  @override
  String get usagePaceOnTrack => '순조로움';

  @override
  String get usagePaceSlightlyAhead => '조금 빠름';

  @override
  String get usagePaceAhead => '빠름';

  @override
  String get usagePaceFarAhead => '매우 빠름';

  @override
  String get usagePaceSlightlyBehind => '조금 여유 있음';

  @override
  String get usagePaceBehind => '여유 있음';

  @override
  String get usagePaceFarBehind => '매우 여유 있음';

  @override
  String usagePaceExpected(int percent) {
    return '예상 사용량 $percent%';
  }

  @override
  String get usagePaceWillLast => '현재 속도라면 초기화까지 유지될 전망';

  @override
  String usagePaceRunsOutIn(String duration) {
    return '현재 속도라면 약 $duration 후 한도 도달 예상';
  }

  @override
  String get usagePaceAtLimit => '한도에 도달했습니다';

  @override
  String usageCompactResetIn(String duration) {
    return '$duration 후 초기화';
  }

  @override
  String usageCompactRunsOutIn(String duration) {
    return '$duration 후 한도 도달';
  }

  @override
  String get settingsNewSessionTabs => '새 세션 탭';

  @override
  String get settingsNewSessionTabsDescription =>
      '새 세션에 표시되는 AI 도구의 순서를 변경할 수 있습니다.';

  @override
  String get showHiddenDirectories => '숨김 폴더 표시';

  @override
  String get showHiddenDirectoriesSubtitle =>
      '새 세션의 폴더 선택 화면에 .으로 시작하는 폴더를 표시합니다.';

  @override
  String get bridgeStatusLocal => '이 기기에 연결됨';

  @override
  String get bridgeStatusLan => 'LAN으로 연결됨';

  @override
  String get bridgeStatusTailscale => 'Tailscale로 연결됨';

  @override
  String get bridgeStatusSsh => 'SSH로 연결됨';

  @override
  String get bridgeStatusConnected => '연결됨';

  @override
  String get bridgeStatusReconnecting => '다시 연결하는 중…';

  @override
  String get showBridgeNameInSessionList => 'Mac / PC 이름 표시';

  @override
  String get showBridgeNameInSessionListSubtitle =>
      '연결된 Mac 또는 PC의 이름을 세션 목록 헤더에 표시합니다.';

  @override
  String get prioritizePinnedRunningSessions => '고정한 실행 중 세션을 위에 표시';

  @override
  String get prioritizePinnedRunningSessionsSubtitle =>
      '고정한 세션과 고정한 프로젝트의 세션을 실행 중 세션 목록의 맨 위에 표시합니다. 끄면 고정해도 순서가 바뀌지 않습니다.';

  @override
  String get autoRenameCodexSessions => '자동 Rename (Codex)';

  @override
  String get autoRenameCodexSessionsSubtitle =>
      '첫 에이전트 응답 후 Codex 세션 이름을 자동으로 지정합니다';

  @override
  String get showExtendedCodexEfforts => 'Effort 슬라이더에 Max / Ultra 표시';

  @override
  String get showExtendedCodexEffortsSubtitle =>
      '선택한 Codex 모델이 지원하는 경우 슬라이더에 Max와 Ultra를 추가합니다';

  @override
  String get autoRenameClaudeSessions => '자동 Rename (Claude)';

  @override
  String get autoRenameClaudeSessionsSubtitle =>
      '첫 에이전트 응답 후 Claude 세션 이름을 자동으로 지정합니다. API Key 결제 사용 시 추가 종량 요금이 발생합니다.';

  @override
  String get newSessionTabCodex => 'Codex';

  @override
  String get newSessionTabClaudeCode => 'Claude';

  @override
  String usageResetAt(String time) {
    return '초기화: $time';
  }

  @override
  String get usageAlreadyReset => '이미 초기화됨';

  @override
  String attachedImages(int count) {
    return '첨부 이미지 ($count)';
  }

  @override
  String get attachedImagesNoCount => '첨부 이미지';

  @override
  String get failedToFetchImages => '이미지를 가져올 수 없음';

  @override
  String get responseTimedOut => '응답 시간 초과';

  @override
  String failedToFetchImagesWithError(String error) {
    return '이미지 가져오기 실패: $error';
  }

  @override
  String get retry => '재시도';

  @override
  String get codexWriterConflictGuidance =>
      'Codex Desktop 또는 Codex App을 닫은 후 다시 시도하세요.';

  @override
  String resumePathNotAllowed(String path) {
    return '\"$path\"은(는) Bridge에서 허용한 폴더 밖에 있습니다. BRIDGE_ALLOWED_DIRS(쉼표로 구분)에 추가한 뒤 Bridge를 다시 시작하세요.';
  }

  @override
  String get clipboardNotAvailable => '클립보드를 사용할 수 없습니다';

  @override
  String get failedToLoadImage => '이미지 로드 실패';

  @override
  String get generatedImagePromptLabel => '프롬프트';

  @override
  String get generatedImageDetailsLabel => '세부정보';

  @override
  String get generatedImageHideDetailsLabel => '세부정보 닫기';

  @override
  String get generatedImageStatusLabel => '상태';

  @override
  String get generatedImageSavedPathLabel => '저장된 파일';

  @override
  String get previousImage => '이전 이미지';

  @override
  String get nextImage => '다음 이미지';

  @override
  String generatedImagePositionLabel(int current, int total) {
    return '생성된 이미지 $current / $total';
  }

  @override
  String get noImageInClipboard => '클립보드에 이미지가 없습니다';

  @override
  String get failedToReadClipboard => '클립보드 읽기 실패';

  @override
  String imageLimitReached(int max) {
    return '최대 $max개 이미지까지 허용됩니다';
  }

  @override
  String imageLimitTruncated(int max, int dropped) {
    return '처음 $max개 이미지만 첨부됨($dropped개 제외)';
  }

  @override
  String get selectFromGallery => '갤러리에서 선택';

  @override
  String get pasteFromClipboard => '클립보드에서 붙여넣기';

  @override
  String get pasteImage => '이미지 붙여넣기';

  @override
  String get voiceInputLanguage => '음성 입력 언어';

  @override
  String get hideVoiceInput => '음성 입력 버튼 숨기기';

  @override
  String get hideVoiceInputSubtitle => '타사 음성 입력 키보드를 사용할 때 유용합니다';

  @override
  String get openGalleryDirectly => '이미지 버튼으로 갤러리 바로 열기';

  @override
  String get openGalleryDirectlySubtitle => '바로 이미지를 선택합니다. 길게 누르면 첨부 메뉴가 열립니다';

  @override
  String get archive => '보관';

  @override
  String get archiveConfirm => '이 세션을 보관할까요?';

  @override
  String get archiveConfirmMessage =>
      '이 세션은 목록에서 숨겨집니다. Claude Code에서는 계속 열 수 있습니다.';

  @override
  String get sessionArchived => '세션이 보관됨';

  @override
  String get archiveFailed => '세션 보관 실패';

  @override
  String archiveFailedWithError(String error) {
    return '세션 보관 실패: $error';
  }

  @override
  String get noRecentSessions => '최근 세션 없음';

  @override
  String get noSessionsMatchFilters => '현재 필터와 일치하는 세션 없음';

  @override
  String get adjustFiltersAndSearch => '필터나 검색어를 변경해 보세요';

  @override
  String get tooltipDisplayMode => '카드에 표시할 메시지 변경';

  @override
  String get tooltipProviderFilter => 'AI 도구로 필터';

  @override
  String get tooltipProjectFilter => '프로젝트로 필터';

  @override
  String get tooltipNamedOnly => '이름을 붙인 세션만';

  @override
  String get tooltipIndent => '들여쓰기 증가';

  @override
  String get tooltipDedent => '들여쓰기 감소';

  @override
  String get tooltipSlashCommand => '명령 또는 스킬 삽입';

  @override
  String get tooltipMention => '파일 또는 플러그인 멘션';

  @override
  String get tooltipDollarMention => '스킬 또는 앱 삽입';

  @override
  String get tooltipSkill => '스킬 삽입';

  @override
  String get tooltipPermissionMode => '권한 모드';

  @override
  String get tooltipAttachImage => '이미지 첨부';

  @override
  String get promptHistorySearchHint => '기록 검색';

  @override
  String get promptHistoryNoSearchResults => '일치하는 프롬프트가 없습니다';

  @override
  String get promptHistoryKeyboardHint => '↑↓ 선택 · Enter 삽입 · Esc 닫기';

  @override
  String get optionPaletteKeyboardHint =>
      '숫자 키로 바로 선택 · ↑↓ 선택 · Enter 확정 · Esc 닫기';

  @override
  String get shortcutRecallPrompt => '이전 프롬프트 불러오기(입력란이 비어 있을 때)';

  @override
  String get tooltipPromptHistory => '프롬프트 기록 열기';

  @override
  String get tooltipVoiceInput => '음성 입력 시작';

  @override
  String get tooltipStopRecording => '녹음 중지';

  @override
  String get voiceInputUnavailable =>
      '음성 입력을 사용할 수 없습니다. 설정에서 마이크 및 음성 인식 접근을 허용해 주세요.';

  @override
  String get tooltipSendMessage => '메시지 보내기';

  @override
  String get tooltipRemoveImage => '이미지 제거';

  @override
  String get tooltipClearDiff => 'diff 선택 지우기';

  @override
  String get showMore => '더 보기';

  @override
  String get showLess => '접기';

  @override
  String get authErrorTitle => 'Claude 로그인이 필요합니다';

  @override
  String get authErrorBody => '연결된 Mac 또는 PC에서 Claude에 다시 로그인하세요.';

  @override
  String get authErrorPrimaryCommandLabel => '1단계';

  @override
  String get authErrorSecondaryCommandLabel => '2단계';

  @override
  String get authErrorAlternativeLabel => '셸 대안';

  @override
  String get claudeOAuthOptInTitle => '구독 인증에는 명시적 활성화가 필요합니다';

  @override
  String get claudeOAuthOptInBody =>
      'Anthropic은 호스팅된 수정되지 않은 Claude Code에 사용자가 로그인하는 것을 허용하지만 Agent SDK 가이드는 여전히 타사 제품에 API 키를 안내합니다. 따라서 Sozoro는 구독 인증을 기본적으로 비활성화합니다.';

  @override
  String get claudeOAuthOptInHint =>
      '세부 정보를 확인하고 연결된 Mac 또는 PC에서 설정한 뒤 다시 시작하세요. 불확실성을 피하려면 API 키를 사용할 수 있습니다:';

  @override
  String get authHelpTitle => '인증 문제 해결';

  @override
  String get authHelpFetchError => '문제 해결 가이드를 불러오지 못했습니다';

  @override
  String get authHelpButton => '단계 보기';

  @override
  String get authHelpLanguageJa => '日本語';

  @override
  String get authHelpLanguageEn => 'English';

  @override
  String get authHelpLanguageZhHans => '简体中文';

  @override
  String get authHelpLanguageKo => '한국어';

  @override
  String get terminalApp => '터미널 앱';

  @override
  String get terminalAppSubtitle => '외부 터미널 앱에서 프로젝트 열기';

  @override
  String get terminalAppNone => '설정되지 않음';

  @override
  String get terminalAppCustom => '사용자 지정';

  @override
  String get terminalAppName => '앱 이름';

  @override
  String get terminalUrlTemplate => 'URL 템플릿';

  @override
  String get terminalUrlTemplateHint => '변수: host, user, port, project_path';

  @override
  String get terminalSshUser => 'SSH 사용자';

  @override
  String get terminalSshUserHint => '비워 두면 Mac / PC의 SSH 사용자를 사용';

  @override
  String get openInTerminal => '터미널에서 열기';

  @override
  String get terminalAppNotInstalled => '터미널 앱을 열 수 없습니다';

  @override
  String get terminalAppExperimental => '미리보기';

  @override
  String get terminalAppExperimentalNote =>
      '이 기능은 미리보기입니다. 프리셋이 모든 앱이나 구성에서 작동하지 않을 수 있습니다. 새 프리셋 기여는 GitHub에서 환영합니다!';

  @override
  String get sectionSpread => 'Sozoro가 마음에 드시나요?';

  @override
  String get spreadAppealMessage =>
      'Sozoro는 아직 사용자층이 작아, 더 많은 사용자 없이는 지속적인 개발이 어렵습니다. 마음에 드신다면 스토어 평점이나 지인에게 공유해 주시면 큰 도움이 됩니다.';

  @override
  String get shareApp => '친구와 공유';

  @override
  String get shareAppSubtitle => '친구와 동료에게 알려주세요';

  @override
  String shareText(String url) {
    return 'Sozoro: Claude & Codex\n휴대폰에서 코딩 에이전트를 제어하세요 📱\n#Sozoro\n$url';
  }

  @override
  String get starOnGithub => 'GitHub에서 Star';

  @override
  String get rateOnStore => 'App Store에서 평가';

  @override
  String get rateOnStoreAndroid => 'Google Play에서 평가';

  @override
  String get supporterTitle => 'Supporter';

  @override
  String get supporterMonthlyTitle => '월간 Supporter';

  @override
  String get supporterMonthlyPlusTitle => '월간 Supporter Plus';

  @override
  String get supporterSnackTitle => '간식 후원';

  @override
  String get supporterCoffeeTitle => '음료 한 잔 후원';

  @override
  String get supporterLunchTitle => '점심 후원';

  @override
  String get supporterStatusActive => 'Sozoro를 후원해 주셔서 감사합니다.';

  @override
  String get supporterStatusInactive =>
      'Sozoro는 계속 무료로 사용할 수 있습니다. 여기에서 지속적인 개발을 후원할 수 있습니다.';

  @override
  String get supporterStatusLoading => 'Supporter 상태 확인 중...';

  @override
  String get supportEntryInactiveTitle => '후원';

  @override
  String get supportEntryInactiveSubtitle => 'Sozoro가 유용했다면 지속적인 개발을 후원해 주세요.';

  @override
  String get supportEntryOneTimeTitle => '후원해 주셔서 감사합니다';

  @override
  String get supportEntryOneTimeSubtitle => 'Sozoro를 후원해 주셔서 감사합니다.';

  @override
  String get supportEntryActiveTitle => '후원 중';

  @override
  String supportEntryActiveSubtitle(String date) {
    return '$date부터 Sozoro를 후원 중입니다.';
  }

  @override
  String get supporterMonthlyDescription => '앱을 계속 개선하기 위한 정기 후원입니다.';

  @override
  String get supporterMonthlyPerkLabel => '대체 앱 아이콘 혜택 포함';

  @override
  String get supporterSnackDescription => '간식 하나를 사주고 싶은 마음이라면 큰 힘이 됩니다.';

  @override
  String get supporterCoffeeDescription => '음료 한 잔을 사주고 싶은 마음이라면 큰 힘이 됩니다.';

  @override
  String get supporterLunchDescription => '점심 한 끼를 사주고 싶은 마음이라면 큰 힘이 됩니다.';

  @override
  String get supporterBuyButton => '후원하기';

  @override
  String get supporterActiveButton => '활성';

  @override
  String get supporterSubscribedButton => '구독 중';

  @override
  String get supporterRestoreButton => '복원';

  @override
  String get supporterRetryButton => '재시도';

  @override
  String get supporterProductsUnavailable => '현재 사용할 수 있는 후원 옵션이 없습니다.';

  @override
  String get supporterRestoreNoticeTitle => '복원 안내';

  @override
  String get supporterRestoreNoticeBody =>
      '복원은 같은 Apple ID 또는 Google 계정에서 작동합니다. Supporter 상태는 iOS와 Android 간에 공유되지 않습니다.';

  @override
  String get supporterSummaryTitle => '후원 요약';

  @override
  String supporterSummarySinceChip(String date) {
    return '$date부터';
  }

  @override
  String supporterSummaryStreakChip(String duration) {
    return '연속: $duration';
  }

  @override
  String supporterSummaryOneTimeCount(int count) {
    return '일회성 ×$count';
  }

  @override
  String supporterSummarySnackCount(int count) {
    return '간식 ×$count';
  }

  @override
  String supporterSummaryCoffeeCount(int count) {
    return '음료 ×$count';
  }

  @override
  String supporterSummaryLunchCount(int count) {
    return '점심 ×$count';
  }

  @override
  String get supporterSummaryLessThanMonth => '1개월 미만';

  @override
  String supporterSummaryDurationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count개월',
      one: '1개월',
    );
    return '$_temp0';
  }

  @override
  String get supporterSummarySinceLabel => '시작';

  @override
  String get supporterSummaryStreakLabel => '후원 기간';

  @override
  String get supporterSummaryOngoingLabel => '후원 중';

  @override
  String get supporterSummarySupportPeriodLabel => '후원 기간';

  @override
  String get supporterImpactTitle => '후원으로 가능해지는 것';

  @override
  String get supporterImpactBody =>
      'Sozoro가 마음에 드신다면 지속적인 개발을 후원해 주시면 감사하겠습니다. 앱은 계속 무료 OSS로 유지됩니다.';

  @override
  String get supporterImpactAiTitle => '개발 및 운영 비용';

  @override
  String get supporterImpactAiBody => 'AI 사용량, 기기 확인, 테스트, 배포에는 지속적인 비용이 듭니다.';

  @override
  String get supporterImpactDevicesTitle => '기기 테스트';

  @override
  String get supporterImpactDevicesBody =>
      '휴대폰, 태블릿, 플랫폼 업데이트 전반에서 앱을 안정적으로 유지합니다.';

  @override
  String get supporterImpactMotivationTitle => '계속 만들 수 있는 동력';

  @override
  String get supporterImpactMotivationBody =>
      '앱이 유용하다는 사실은 새 기능과 개선을 계속 배포하는 데 큰 힘이 됩니다.';

  @override
  String get supporterPackagesTitle => '후원 방법 선택';

  @override
  String get supporterSubscriptionGroupTitle => '월간 후원';

  @override
  String get supporterSubscriptionGroupBody => '지속적으로 후원해 주시면 정말 감사하겠습니다.';

  @override
  String get supporterOneTimeGroupTitle => '일회성 후원';

  @override
  String get supporterOneTimeGroupBody =>
      '점심 한 끼나 음료 한 잔을 사주고 싶은 마음이라면 큰 힘이 됩니다.';

  @override
  String get supporterPurchaseInfoTitle => '구매 안내';

  @override
  String get supporterPurchaseInfoBody =>
      '복원은 같은 Apple ID 또는 Google 계정에서 작동합니다. Supporter 상태는 iOS와 Android 간에 공유되지 않습니다.';

  @override
  String get supporterPurchaseInfoLink => '자세히 보기';

  @override
  String get supporterPrivacyPolicyLink => '개인정보 처리방침';

  @override
  String get supporterTermsOfUseLink => '이용 약관(Apple 표준 EULA)';

  @override
  String get supporterLearnMoreTitle => '구매와 후원 안내';

  @override
  String get supporterLearnMoreBody =>
      'Sozoro가 무료로 유지되는 이유, 복원 방식, Supporter 포함 내용을 확인하세요.';

  @override
  String get supporterOpenLinkFailed => '안내 페이지를 열 수 없습니다.';

  @override
  String get supporterPurchaseSuccess => 'Sozoro를 후원해 주셔서 감사합니다!';

  @override
  String get supporterPurchaseCancelled => '구매가 취소되었습니다.';

  @override
  String supporterPurchaseFailed(String message) {
    return '구매 실패: $message';
  }

  @override
  String get supporterRestoreSuccess => '구매 정보를 복원했습니다.';

  @override
  String supporterRestoreFailed(String message) {
    return '복원 실패: $message';
  }

  @override
  String get gitDiscardAllChangesTitle => '모든 변경 사항을 버릴까요?';

  @override
  String get gitDiscardVisibleUnstagedChangesMessage =>
      '현재 표시된 모든 스테이징되지 않은 변경 사항을 버립니다.';

  @override
  String get gitDiscardChangeTitle => '이 변경 사항을 버릴까요?';

  @override
  String get gitDiscardFileUnstagedChangesMessage =>
      '이 파일의 모든 스테이징되지 않은 변경 사항을 버립니다.';

  @override
  String get gitDiscardHunkUnstagedChangesMessage =>
      '이 헝크의 스테이징되지 않은 변경 사항을 버립니다.';

  @override
  String get googleSearchSelectionAction => 'Google 검색';

  @override
  String get copyAsMarkdownSelectionAction => '마크다운으로 복사';

  @override
  String get approvalQuestionNotificationTitle => '질문이 있습니다 - Sozoro';

  @override
  String get approvalRequiredNotificationTitle => '승인 대기 중 - Sozoro';

  @override
  String get exitPlanModeNotificationBody => '작성된 계획을 확인해야 합니다';

  @override
  String get renderErrorFallback => '이 콘텐츠를 표시할 수 없습니다.';

  @override
  String get localUrlTitle => '로컬 URL 열기 방식';

  @override
  String get localUrlOriginal => '그대로 열기';

  @override
  String get localUrlReplace => '호스트를 바꿔서 열기';

  @override
  String get localUrlAsk => '열기 전에 선택';

  @override
  String get localUrlHost => '대체 호스트';

  @override
  String get localUrlDescription =>
      '에이전트 메시지의 localhost, 127.0.0.1, [::1] HTTP/HTTPS 링크에 적용합니다. Bridge 연결별로 저장하며 메시지 원문은 변경하지 않습니다.';

  @override
  String get localUrlHostHelp =>
      '초기값은 Bridge 연결의 IP 주소 또는 호스트 이름입니다. Wi-Fi, Tailscale 등에서 이 기기가 접근할 수 있는 호스트를 입력하세요. URL의 포트와 경로는 유지됩니다. 웹 서버도 해당 네트워크에서 접근 가능한 주소에서 연결을 수신해야 합니다.';

  @override
  String get localUrlInvalidHost =>
      '스킴, 포트, 경로 없이 IP 주소 또는 호스트 이름만 입력하세요. IPv6 주소는 [ ]로 감싸세요.';

  @override
  String get annotateImage => '이미지에 그리기';

  @override
  String get drawSketch => '스케치 그리기';

  @override
  String get sketchTitle => '스케치';

  @override
  String get sketchApply => '적용';

  @override
  String get sketchAttach => '첨부';

  @override
  String get sketchPen => '펜';

  @override
  String get sketchEraser => '지우개';

  @override
  String get sketchText => '텍스트';

  @override
  String get sketchArrow => '화살표';

  @override
  String get sketchRectangle => '사각형';

  @override
  String get sketchEllipse => '원';

  @override
  String get sketchUndo => '실행 취소';

  @override
  String get sketchRedo => '다시 실행';

  @override
  String get sketchStrokeWidth => '선 굵기';

  @override
  String get sketchColor => '색상';

  @override
  String get sketchDiscardTitle => '변경 사항을 버릴까요?';

  @override
  String get sketchDiscardMessage => '스케치 변경 사항이 저장되지 않습니다.';

  @override
  String get sketchDiscard => '버리기';

  @override
  String get sketchKeepEditing => '계속 편집';

  @override
  String get sketchExportFailed => '스케치를 이미지로 내보내지 못했습니다. 다시 시도해 주세요.';

  @override
  String get sketchLoadFailed => '스케치를 열지 못했습니다. 첨부된 이미지는 그대로 유지됩니다.';

  @override
  String get sketchTextHint => '텍스트 입력';

  @override
  String get sketchAddText => '텍스트 추가';

  @override
  String get sketchCancel => '취소';

  @override
  String get tooltipEditSketch => '스케치 편집';

  @override
  String get tooltipAttachmentOptions => '길게 눌러 첨부 메뉴 열기';

  @override
  String get sketchSelect => '선택';

  @override
  String get sketchDelete => '삭제';

  @override
  String get filePreviewModelLoadFailed =>
      '3D 모델을 불러올 수 없습니다. 형상과 리소스가 포함된 GLB 파일인지 확인하세요.';

  @override
  String get filePreviewModelTooLarge => '3D 미리보기는 50 MB 이하의 GLB 파일을 지원합니다.';

  @override
  String get filePreviewModelGestures => '드래그하여 회전 · 핀치하여 확대/축소';

  @override
  String get filePreviewModelReset => '시점 초기화';

  @override
  String get filePreviewModelWarning => '일부 재질이나 기능이 정확하게 표시되지 않을 수 있습니다.';

  @override
  String get saveToPhotos => '사진에 저장';

  @override
  String get savedToPhotos => '사진에 저장했습니다';

  @override
  String get saveToPhotosFailed => '사진에 저장하지 못했습니다. 지원하지 않는 형식일 수 있습니다.';

  @override
  String get photosPermissionDenied => '이미지와 동영상을 저장하려면 설정에서 사진 추가를 허용하세요.';

  @override
  String get saveToFile => '파일로 저장';

  @override
  String get savedToFile => '저장했습니다';

  @override
  String get saveToFileFailed => '파일을 저장하지 못했습니다.';

  @override
  String get browserTitle => '파일';

  @override
  String get browserSearch => '파일 이름 및 경로 검색';

  @override
  String get browserBack => '뒤로';

  @override
  String get browserParent => '상위 폴더';

  @override
  String get browserClose => '닫기';

  @override
  String get browserAddToChat => '채팅에 추가';

  @override
  String get browserRecent => '최근에 연 파일';

  @override
  String get browserEmpty => '폴더가 비어 있습니다';

  @override
  String get browserNoResults => '일치하는 파일이나 폴더가 없습니다';

  @override
  String get browserRetry => '다시 시도';

  @override
  String get browserTimeout => '응답 시간이 초과되었습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get browserIndexLimited =>
      '검색은 불러온 파일 목록을 대상으로 합니다. 모든 항목을 보려면 폴더를 여세요.';

  @override
  String get browserLegacy => '전체 폴더 내용을 보려면 Bridge를 업데이트하세요. 불러온 목록을 표시합니다.';

  @override
  String get browserToggleList => '파일 목록 표시 전환';

  @override
  String get browserRefresh => '새로고침';

  @override
  String get browserNotAllowed => '탐색이 허용된 범위 밖의 폴더입니다.';

  @override
  String get browserNotFound => '이 경로는 더 이상 존재하지 않습니다.';

  @override
  String get browserUnreadable => '폴더를 읽을 수 없습니다.';

  @override
  String get browserCopyPath => '경로 복사';

  @override
  String get browserNoRecent => '연 파일이 여기에 표시됩니다.';

  @override
  String get finderReveal => 'Finder에서 보기';

  @override
  String get finderRevealLocalOnly =>
      'Bridge가 이 Mac에서 실행 중인지 확인하지 못했습니다. 연결을 확인한 후 다시 시도하세요.';

  @override
  String get finderRevealUpdateBridge => 'Finder에서 파일을 보려면 Bridge를 업데이트하세요.';

  @override
  String get finderRevealFailed =>
      'Finder에서 파일을 표시하지 못했습니다. 파일과 Bridge 연결을 확인하세요.';

  @override
  String get finderRevealNotAllowed =>
      '이 위치는 Bridge가 허용한 폴더 밖에 있습니다. Bridge 설정의 \"보기만 허용하는 폴더\"에 추가하면 표시할 수 있습니다.';

  @override
  String get performanceModeBridgeUpdate =>
      '통신량을 줄이려면 Bridge를 업데이트하세요. 현재는 화면에서만 세부 정보를 숨깁니다.';

  @override
  String get liteMode => '성능 모드';

  @override
  String get liteModeDescription =>
      'Bridge가 전송하는 도구 기록과 작업 중 이미지를 줄입니다. 생성 이미지, 첨부 파일, 탐색기 이미지는 표시합니다.';

  @override
  String get chatDisplayMode => '표시 모드';

  @override
  String get standardMode => '표준';

  @override
  String get followDefaultMode => '기본 설정 사용';

  @override
  String get liteModeRunning => '실행 중';

  @override
  String get liteModeWaiting => '승인 또는 응답 대기 중';

  @override
  String get liteModeIdle => '대기 중';

  @override
  String get liteModeCompacting => '대화 정리 중';

  @override
  String get liteModeStarting => '시작 중';

  @override
  String liteModeLastActivity(String elapsed) {
    return '수신 $elapsed 전';
  }

  @override
  String liteModeObserved(String elapsed) {
    return '관찰 $elapsed';
  }

  @override
  String get demoTry => '연결 없이 체험';

  @override
  String get demoTitle => 'Sozoro 체험';

  @override
  String get demoExit => '체험 종료';

  @override
  String get demoRestart => '다시 체험';

  @override
  String get demoDisclaimer => '오프라인 체험 · 샘플 응답입니다. AI 사용이나 파일 변경은 없습니다.';

  @override
  String get demoWelcome =>
      '요청을 보내고 변경을 승인하거나 거부한 뒤 차이를 확인해 보세요. 컴퓨터나 계정이 필요하지 않습니다.';

  @override
  String get demoSuggestion => '환영 메시지를 더 친근하게 바꿔 줘';

  @override
  String get demoInputHint => '메시지 체험';

  @override
  String get demoInputHelp => '어떤 메시지든 동일한 샘플을 시작합니다. AI로 전송되지 않습니다.';

  @override
  String get demoSend => '샘플 요청 보내기';

  @override
  String get demoProposal =>
      '이 샘플에서는 lib/welcome.dart의 인사말을 “Hello”에서 “Hello, Pocket!”으로 변경합니다. 편집을 허용할지 선택하세요.';

  @override
  String get demoApprovalTitle => '샘플 편집을 허용할까요?';

  @override
  String get demoApprovalDetail => '편집 · lib/welcome.dart\n샘플 데이터만 변경합니다.';

  @override
  String get demoReject => '거부';

  @override
  String get demoApprove => '한 번 허용';

  @override
  String get demoCompleted =>
      '샘플 편집이 완료되었습니다. 아래에서 추가 및 삭제된 줄을 확인하세요. 실제 파일은 변경되지 않았습니다.';

  @override
  String get demoRejected => '편집을 거부했습니다. 변경된 내용이 없습니다. 도구 작업은 직접 결정할 수 있습니다.';

  @override
  String get demoDiffSummary => '샘플 차이 · 1줄 추가, 1줄 삭제';

  @override
  String get demoFinish => '자신의 Mac 또는 PC에 연결하면 실제 프로젝트와 AI 에이전트로 작업할 수 있습니다.';

  @override
  String get demoConnect => '내 Mac / PC 설정';

  @override
  String liteModeDurationSeconds(int seconds) {
    return '$seconds초';
  }

  @override
  String liteModeDurationMinutes(int minutes, int seconds) {
    return '$minutes분 $seconds초';
  }

  @override
  String liteModeDurationHours(int hours, int minutes) {
    return '$hours시간 $minutes분';
  }

  @override
  String liteModeDurationDays(int days, int hours) {
    return '$days일 $hours시간';
  }

  @override
  String get mediaFeedbackComments => '미디어 지시';

  @override
  String get mediaFeedbackAtTime => '이 시점에 댓글';

  @override
  String get mediaFeedbackWhole => '전체';

  @override
  String get mediaFeedbackVideoHint => '이 동영상에 대한 지시…';

  @override
  String get mediaFeedbackImageHint => '이 이미지에 대한 지시…';

  @override
  String get mediaFeedbackDone => '완료';

  @override
  String get mediaFeedbackSendHint => '자동 저장 · 채팅 전송 시 끝에 추가';

  @override
  String get mediaFeedbackSendError =>
      '미디어를 첨부할 수 없습니다. 연결 및 이미지 수(최대 5개)를 확인하세요. 지시는 초안에 저장되어 있습니다.';

  @override
  String get mediaFeedbackSourceChanged =>
      '댓글 작성 후 미디어가 변경되었습니다. 내용과 시간을 확인하세요.';

  @override
  String get mediaFeedbackConfirmSource => '업데이트된 미디어에 적용';

  @override
  String diffCommentHint(String line) {
    return '$line에 대한 코멘트…';
  }

  @override
  String get diffCommentOutdated => '변경되어 코멘트한 줄을 찾을 수 없음';

  @override
  String get newProject => 'Create a new project';

  @override
  String get existingProject => 'Start in an existing project';

  @override
  String get multiProjectStart => 'Start in a multi-project';

  @override
  String get multiProjectHint =>
      'Work with multiple projects, such as an app and its API, in one AI session. Folders and Git repositories remain separate.';

  @override
  String get newProjectName => 'Folder name';

  @override
  String get newProjectParent => 'Parent folder';

  @override
  String get newProjectDescription =>
      'What would you like to build? (optional)';

  @override
  String get newProjectGit => 'Track changes with Git';

  @override
  String get newProjectSettingsSource => 'Copy AI settings from';

  @override
  String get newProjectNoSource => 'None';

  @override
  String get newProjectSettingsHint =>
      'Copies instructions, shared AI settings and skills as drafts. Excludes credentials, local-only settings and history. The first message asks the AI to adapt them to this project.';

  @override
  String get newProjectCreate => '프로젝트 만들기';

  @override
  String get projectSetupWorking => 'Preparing…';

  @override
  String get projectSetupCreated => 'Created';

  @override
  String get projectSetupUpdateHint =>
      'No response. Check the Bridge connection and version; older Bridges need an update. If the folder was created, open it as an existing project.';

  @override
  String get projectSetupAdaptPrompt =>
      'First inspect the AI configuration drafts in .ccpocket-bootstrap and adapt them to this new project. Remove source-specific paths, architecture and release instructions; place useful development rules and skills in their appropriate locations. Do not modify the source project. Explain executable settings such as hooks, external commands and MCP servers and obtain confirmation before enabling them. Explain the adaptations, then proceed with the requested project.';

  @override
  String get trustProject => 'Trust this project in Codex';

  @override
  String get trustProjectHint =>
      'Allows Codex to load this folder’s configuration, hooks and rules. This is separate from command execution permissions.';

  @override
  String get initializeGit => 'Initialize Git';

  @override
  String get projectSetupDone => 'Settings saved';

  @override
  String get gitNoCommits => '아직 커밋이 없습니다';

  @override
  String get gitHistoryTitle => '기록';

  @override
  String get gitHistoryTooltip => '커밋 기록';

  @override
  String get gitHistoryErrorTitle => '기록을 불러오지 못했습니다';

  @override
  String get gitHistoryErrorUnsupportedBody =>
      '이 Bridge는 아직 커밋 기록 보기를 지원하지 않습니다. Bridge를 최신 버전으로 업데이트한 뒤 다시 시도하세요.';

  @override
  String get gitHistoryErrorTooLargeBody => '이 커밋은 변경 내용이 너무 커서 표시할 수 없습니다.';

  @override
  String get gitHistoryCopyHash => '해시 복사';

  @override
  String get sessionProject => '프로젝트';

  @override
  String get createProjectShort => '만들기';

  @override
  String get multiProjectShort => '멀티';

  @override
  String get changeProjectLocation => '변경';

  @override
  String get chooseExistingFolder => '기존 폴더 선택';

  @override
  String get defaultInputDelivery => '실행 중 보내는 메시지';

  @override
  String get defaultInputDeliverySubtitle =>
      '보내기 버튼의 기본 동작입니다. 길게 누르면 다른 옵션을 선택할 수 있습니다.';

  @override
  String get skillTriggerStyle => '스킬 호출 기호';

  @override
  String get skillTriggerStyleSubtitle =>
      '/ 와 \$ 어느 쪽으로도 스킬 후보를 열 수 있습니다. 보낼 때 Claude는 /, Codex는 \$로 자동 변환됩니다.';

  @override
  String get skillTriggerStyleBoth => '둘 다';

  @override
  String get skillTriggerStyleSlash => '항상 /';

  @override
  String get skillTriggerStyleDollar => '항상 \$';

  @override
  String get inputDeliverySteer => '끼워 넣기';

  @override
  String get inputDeliveryQueue => '대기열';

  @override
  String get inputDeliverySteerDescription => '현재 턴을 멈추지 않고 지시를 추가합니다';

  @override
  String get inputDeliveryQueueDescription => '현재 턴이 끝난 후 보냅니다';

  @override
  String get sendAsSteer => '현재 턴에 끼워 넣기';

  @override
  String get sendAsQueue => '다음 턴 대기열에 추가';

  @override
  String get backgroundTasksRunning => '백그라운드에서 실행 중';

  @override
  String backgroundTasksMore(int count) {
    return '외 $count개';
  }

  @override
  String sessionCardBackgroundTasks(int count) {
    return '백그라운드 $count';
  }

  @override
  String get liteModeBackground => '백그라운드 실행 중';

  @override
  String sessionCardBackgroundAgents(int count) {
    return '서브에이전트 $count';
  }

  @override
  String get backgroundTasksStop => '백그라운드 작업 중지';

  @override
  String get recentFilterPinnedOnly => '고정됨';

  @override
  String recentFilterProjectsSummary(String name, int count) {
    return '$name +$count';
  }

  @override
  String get recentFilterPeriod => '기간';

  @override
  String get recentDateToday => '오늘';

  @override
  String get recentDateYesterday => '어제';

  @override
  String get recentDateDayBeforeYesterday => '그저께';

  @override
  String get recentDateLast7Days => '최근 7일';

  @override
  String get recentDateLast30Days => '최근 30일';

  @override
  String get recentDateCustom => '기간 지정…';

  @override
  String get recentDateAnyTime => '전체 기간';

  @override
  String get recentFilterClear => '지우기';

  @override
  String get recentAdvancedSearch => '고급 검색';

  @override
  String recentAdvancedConditions(int count) {
    return '상세 조건 $count';
  }

  @override
  String get recentDisplaySettings => '표시 설정';

  @override
  String get recentLayout => '레이아웃';

  @override
  String get recentLayoutList => '목록';

  @override
  String get recentLayoutGrouped => '프로젝트별';

  @override
  String get recentCardText => '카드에 표시할 내용';

  @override
  String get recentPinnedSection => '고정됨';

  @override
  String get recentFavoriteProjects => '즐겨찾기';

  @override
  String get recentOtherProjects => '기타 프로젝트';

  @override
  String get recentSelectFavorites => '즐겨찾기 모두 선택';

  @override
  String get recentNoFavoriteProjects => '☆을 눌러 즐겨찾기에 추가';

  @override
  String get recentProjectPickerTitle => '프로젝트로 필터';

  @override
  String get recentApply => '적용';

  @override
  String get recentReset => '초기화';

  @override
  String get recentKeywords => '키워드';

  @override
  String get recentKeywordsHint => '이름·프롬프트·요약·프로젝트·브랜치';

  @override
  String get recentSearchContent => '대화 본문도 검색';

  @override
  String get recentSearchContentHint => '시간이 걸립니다. 사용자와 AI 메시지가 대상입니다';

  @override
  String get recentDateField => '기준 일시';

  @override
  String get recentDateFieldModified => '마지막 업데이트';

  @override
  String get recentDateFieldCreated => '생성';

  @override
  String get recentNamedOnly => '이름 있는 세션만';

  @override
  String get recentPinnedOnly => '고정된 세션만';

  @override
  String get recentAiTool => 'AI 도구';

  @override
  String get recentRequiresBridgeUpdate => 'Bridge를 업데이트하면 사용할 수 있습니다';

  @override
  String recentMatchedIn(String field) {
    return '일치: $field';
  }

  @override
  String get recentMatchName => '이름';

  @override
  String get recentMatchFirstPrompt => '첫 프롬프트';

  @override
  String get recentMatchLastPrompt => '마지막 프롬프트';

  @override
  String get recentMatchSummary => '요약';

  @override
  String get recentMatchProject => '프로젝트';

  @override
  String get recentMatchBranch => '브랜치';

  @override
  String get recentMatchContent => '본문';

  @override
  String get recentFavoriteTooltip => '즐겨찾기';

  @override
  String get contextCompactionTitle => '컨텍스트를 압축했습니다';

  @override
  String get contextCompactionManual => '수동';

  @override
  String get contextCompactionAuto => '자동';

  @override
  String contextCompactionTokens(String before, String after) {
    return '$before → $after tokens';
  }

  @override
  String get contextCompactionShowSummary => '요약 보기';

  @override
  String get contextCompactionHideSummary => '요약 숨기기';

  @override
  String get contextCompactionOpenTranscript => '이전 대화 보기';

  @override
  String get contextCompactionInProgress => '컨텍스트 압축 중…';

  @override
  String get olderHistoryTitle => '이전 메시지가 생략되었습니다';

  @override
  String get transcriptTitle => '이전 대화';

  @override
  String get transcriptLoadOlder => '이전 메시지 더 불러오기';

  @override
  String get transcriptEmpty => '표시할 메시지가 없습니다';

  @override
  String get transcriptLoadFailed => '메시지를 불러오지 못했습니다';

  @override
  String get transcriptBridgeUpdate => '이전 대화를 보려면 Bridge를 업데이트해야 합니다.';

  @override
  String get githubIssuesAndPrs => '이슈 / PR';

  @override
  String get githubTabIssues => '이슈';

  @override
  String get githubTabPrs => 'PR';

  @override
  String get githubDraft => 'Draft';

  @override
  String get githubFilterHideDrafts => 'Draft 숨기기';

  @override
  String get githubFilterDependabotOnly => 'dependabot만';

  @override
  String get githubFilterLabel => '라벨';

  @override
  String get githubFilterAllLabels => '모든 라벨';

  @override
  String get githubEmptyPrs => '열린 PR이 없습니다';

  @override
  String get githubEmptyIssues => '열린 이슈가 없습니다';

  @override
  String get githubEmptyFiltered => '조건에 맞는 항목이 없습니다';

  @override
  String get githubOpenOnGitHub => 'GitHub에서 열기';

  @override
  String get githubRecentComments => '최근 댓글';

  @override
  String get githubNoComments => '아직 댓글이 없습니다';

  @override
  String get githubNoDescription => '설명이 없습니다';

  @override
  String get githubSelectAll => '모두 선택';

  @override
  String get githubStartFromIssueOrPr => 'Issue / PR에서 시작';

  @override
  String get githubSelect => '선택';

  @override
  String get githubDeselect => '선택 해제';

  @override
  String get githubClearSelection => '선택 모두 해제';

  @override
  String get githubSelectAllSkipsDrafts => 'Draft는 제외됩니다. 포함하려면 개별로 탭하세요.';

  @override
  String githubSelectedCount(int count) {
    return '$count개 선택됨';
  }

  @override
  String get githubErrorGhMissingTitle => 'GitHub CLI를 찾을 수 없습니다';

  @override
  String get githubErrorGhMissingBody =>
      '연결된 Mac 또는 PC에 GitHub CLI(gh)를 설치한 뒤 다시 시도하세요.';

  @override
  String get githubErrorUnauthenticatedTitle => 'GitHub CLI에 로그인되어 있지 않습니다';

  @override
  String get githubErrorUnauthenticatedBody =>
      '연결된 Mac 또는 PC에서 다음 명령을 실행한 뒤 다시 시도하세요.';

  @override
  String get githubErrorNotGithubTitle => 'GitHub 저장소가 아닙니다';

  @override
  String get githubErrorNotGithubBody =>
      '이 프로젝트의 origin 리모트가 GitHub을 가리키지 않습니다.';

  @override
  String get githubErrorFailedTitle => 'GitHub에서 불러오지 못했습니다';

  @override
  String get githubErrorTimeoutBody =>
      'Mac 또는 PC가 응답하지 않습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get githubErrorUnsupportedTitle => 'Bridge 업데이트가 필요합니다';

  @override
  String get githubErrorUnsupportedBody =>
      '이 Bridge는 아직 이슈 / PR 보기를 지원하지 않습니다. Bridge를 최신 버전으로 업데이트한 뒤 다시 시도하세요.';

  @override
  String get githubChecksSuccess => 'CI 성공';

  @override
  String get githubChecksFailure => 'CI 실패';

  @override
  String get githubChecksPending => 'CI 실행 중';

  @override
  String get settingsEnabledModels => '표시할 모델';

  @override
  String get settingsEnabledModelsDescription =>
      '모델 선택에 표시할 모델을 제한합니다. 모두 선택하면 제한 없이 표시됩니다.';

  @override
  String get settingsEnabledModelsAll => '모든 모델';

  @override
  String get settingsEnabledModelsSelectAll => '모두 선택';

  @override
  String get settingsEnabledModelsClearAll => '모두 해제';

  @override
  String get settingsEnabledModelsAtLeastOne => '모델을 1개 이상 선택하세요';

  @override
  String get settingsEnabledModelsLoading => '모델 목록 불러오는 중…';

  @override
  String get settingsEnabledModelsUnavailable =>
      'Mac 또는 PC에 연결하면 사용 가능한 모델 목록을 불러올 수 있습니다';

  @override
  String get settingsModelPickerStyle => '모델 선택 방식';

  @override
  String get settingsModelPickerStyleSubtitle =>
      '모델 이름을 탭했을 때 열리는 방식입니다. 메뉴를 선택하면 시트를 겹치지 않고 그 자리에서 선택합니다.';

  @override
  String get modelPickerStyleBottomSheet => '시트';

  @override
  String get modelPickerStylePopupMenu => '메뉴';

  @override
  String handoffTo(String agent) {
    return '$agent에 인계';
  }

  @override
  String handoffConfirmBody(String source, String agent) {
    return '$source가 인계 메모를 작성한 뒤 이 세션을 중지하고, $agent가 같은 디렉터리에서 작업을 이어갑니다. 실행 중인 턴은 중단됩니다.';
  }

  @override
  String handoffInstructionLabel(String agent) {
    return '$agent에 전달할 지시 (선택)';
  }

  @override
  String get handoffInstructionHint => '비워 두면 작업을 이어서 진행합니다';

  @override
  String get handoffConfirmAction => '인계';

  @override
  String handoffStarted(String agent) {
    return '$agent에 인계를 시작했습니다';
  }

  @override
  String handoffCardFrom(String source) {
    return '$source에서 인계됨';
  }

  @override
  String handoffCardNoteRequest(String agent) {
    return '$agent용 인계 메모 요청';
  }

  @override
  String sessionMessageFrom(String name) {
    return '$name의 메시지';
  }

  @override
  String sessionMessageNoticeFrom(String name) {
    return '$name의 알림';
  }

  @override
  String sessionMessageReplyFrom(String name) {
    return '$name의 답장';
  }

  @override
  String sessionMessageFailureFrom(String name) {
    return '$name의 답장 없음';
  }

  @override
  String get sessionMessageOpenSender => '보낸 세션 열기';

  @override
  String get sessionMessageSenderGone => '보낸 세션이 종료되었습니다';

  @override
  String sessionSendTo(String name) {
    return '$name에게 보냄';
  }

  @override
  String get sessionSendNoReply => '답장 불필요';

  @override
  String get sessionListChecked => '다른 세션 확인';

  @override
  String get sessionReplyPostponed => '답장 보류';

  @override
  String sessionReadChecked(String name) {
    return '$name의 최근 메시지 확인';
  }

  @override
  String sessionInboxWaiting(int count) {
    return '다른 세션의 메시지가 대기 중($count건)';
  }

  @override
  String get sessionInboxHeldByLimit =>
      '다른 세션이 시작할 수 있는 턴 한도에 도달했습니다. 이 세션에 입력하면 전달됩니다';

  @override
  String get sessionInboxWaitingForIdle => '이 세션이 비면 전달됩니다';

  @override
  String get sessionInboxOpen => '대기 중인 메시지 보기';

  @override
  String get sessionInboxSheetTitle => '대기 중인 메시지';

  @override
  String get sessionInboxDiscard => '삭제';

  @override
  String get sessionInboxDiscardAll => '모두 삭제';

  @override
  String sessionInboxBadge(int count) {
    return '수신 $count';
  }

  @override
  String get localBridgeTitle => '이 Mac의 Bridge';

  @override
  String get localBridgeSettingsSubtitle => '상태 · 페어링 · 설정';

  @override
  String get localBridgeStatusRunning => '실행 중';

  @override
  String localBridgeStatusDetail(String version, int port) {
    return 'v$version · 포트 $port';
  }

  @override
  String localBridgeStatusCounts(int sessions, int clients) {
    return '세션 $sessions · 연결된 기기 $clients';
  }

  @override
  String get localBridgeNotRunningTitle => 'Bridge가 실행되고 있지 않습니다';

  @override
  String localBridgeNotRunningBody(int port) {
    return '포트 $port에서 응답이 없습니다. 터미널에서 다음 명령을 실행해 시작하세요.';
  }

  @override
  String get localBridgeSecretUnavailableTitle => '이 Bridge는 관리할 수 없습니다';

  @override
  String get localBridgeSecretUnavailableBody =>
      'Bridge가 실행 중이지만 페어링 정보를 읽을 수 없습니다. 다른 사용자가 실행했거나 Bridge가 오래되었을 수 있습니다.';

  @override
  String get localBridgeUpdateRequiredTitle => 'Bridge 업데이트가 필요합니다';

  @override
  String get localBridgeUpdateRequiredBody =>
      '이 Bridge는 앱에서의 관리를 지원하지 않습니다. 최신 버전으로 업데이트한 뒤 다시 시작하세요.';

  @override
  String get localBridgeErrorTitle => 'Bridge 정보를 가져오지 못했습니다';

  @override
  String get localBridgeRestartRequired => '일부 변경 사항은 재시작 후 적용됩니다';

  @override
  String get localBridgeRestartNow => '재시작하여 적용';

  @override
  String get localBridgeRestarting => '재시작 중…';

  @override
  String get localBridgeRestartToUpdate => '재시작하여 업데이트';

  @override
  String get localBridgeRestartingToUpdate => '재시작하여 업데이트 중…';

  @override
  String get localBridgeRestartConfirmTitle => 'Bridge를 재시작할까요?';

  @override
  String get localBridgeRestartToUpdateConfirmTitle => 'Bridge를 재시작하여 업데이트할까요?';

  @override
  String localBridgeRestartToUpdateConfirmVersion(
    String current,
    String target,
  ) {
    return 'v$current → v$target(으)로 업데이트됩니다.';
  }

  @override
  String localBridgeUpdateRestartBanner(String version) {
    return 'v$version이(가) 있습니다. 재시작하면 최신 버전으로 업데이트됩니다';
  }

  @override
  String localBridgeUpdateManualRestartBanner(String version) {
    return 'v$version이(가) 있습니다. 수동으로 재시작하면 최신 버전으로 업데이트됩니다';
  }

  @override
  String get localBridgeRestartConfirmBody => '연결된 기기는 자동으로 다시 연결됩니다.';

  @override
  String localBridgeRestartConfirmSessions(int count) {
    return '실행 중인 세션 $count개가 중단됩니다.';
  }

  @override
  String get localBridgeNotSupervised =>
      '이 Bridge는 수동으로 실행되어 앱에서 재시작할 수 없습니다. 실행한 터미널에서 재시작하세요.';

  @override
  String get localBridgeRestartFailed => 'Bridge가 다시 시작되지 않았습니다';

  @override
  String get localBridgeActionFailed => '작업에 실패했습니다';

  @override
  String get localBridgeInvalidSettings => '저장할 수 없는 설정이 있습니다';

  @override
  String get localBridgeChangePort => '다른 포트의 Bridge 관리';

  @override
  String get localBridgePairingTitle => '휴대폰 연결';

  @override
  String get localBridgePairingBody => '휴대폰의 Sozoro로 QR 코드를 스캔하면 연결됩니다.';

  @override
  String get localBridgePairingSensitive =>
      'QR 코드에는 API 키가 포함됩니다. 화면 공유 시 주의하세요.';

  @override
  String get localBridgePairingNoAddress =>
      '다른 기기에서 접근할 수 있는 주소가 없습니다. Wi-Fi 또는 Tailscale에 연결하세요.';

  @override
  String get localBridgeCopyLink => '연결 링크 복사';

  @override
  String get localBridgeShowQr => 'QR 코드 표시';

  @override
  String get localBridgeHideQr => 'QR 코드 숨기기';

  @override
  String get localBridgeRotateKey => 'API 키 재생성';

  @override
  String get localBridgeRotateKeyConfirmBody =>
      '재시작 후 페어링된 기기는 QR 코드를 다시 스캔해야 합니다.';

  @override
  String get localBridgeRotateKeyDone => 'API 키를 재생성했습니다. 재시작 후 적용됩니다.';

  @override
  String get localBridgeAuthDisabled =>
      '인증이 꺼져 있습니다. 이 포트에 접근할 수 있는 누구나 에이전트를 조작할 수 있습니다.';

  @override
  String get localBridgeToolsTitle => '필요한 도구';

  @override
  String get localBridgeToolsReady => '준비가 완료되었습니다';

  @override
  String get localBridgeToolsNotReady => 'Node.js, Git과 에이전트가 하나 이상 필요합니다';

  @override
  String get localBridgeToolsUnsupported => '도구를 확인하려면 Bridge를 업데이트하세요';

  @override
  String get localBridgeToolReady => '사용 가능';

  @override
  String get localBridgeToolNotInstalled => '설치되지 않음';

  @override
  String get localBridgeToolNeedsSetup => '설정 필요';

  @override
  String get localBridgeToolInstall => '설치';

  @override
  String get localBridgeToolSetup => '설정';

  @override
  String get localBridgeToolDocs => '공식 가이드 열기';

  @override
  String get localBridgeToolRecheck => '다시 확인';

  @override
  String get localBridgeToolRunInTerminal => '터미널에서 실행한 뒤 다시 확인하세요.';

  @override
  String get localBridgeToolRequired => '필수';

  @override
  String get localBridgeToolAgent => '에이전트';

  @override
  String get localBridgeToolOptional => '선택';

  @override
  String get localBridgeToolDescNode => 'Bridge 실행에 필요합니다';

  @override
  String get localBridgeToolDescGit => 'diff 표시와 브랜치 작업에 사용합니다';

  @override
  String get localBridgeToolDescClaude => 'Claude Code 세션에 사용합니다';

  @override
  String get localBridgeToolDescCodex => 'Codex 세션에 사용합니다';

  @override
  String get localBridgeToolDescAntigravity => 'Antigravity 세션에 사용합니다';

  @override
  String get localBridgeToolDescGh => 'GitHub 이슈 · PR 표시에 사용합니다';

  @override
  String get localBridgeToolDescTailscale => '외부에서도 안전하게 연결할 수 있습니다';

  @override
  String get localBridgeGroupNetwork => '네트워크';

  @override
  String get localBridgeGroupAccess => '접근 범위';

  @override
  String get localBridgeGroupAgents => '에이전트';

  @override
  String get localBridgeGroupSecurity => '보안';

  @override
  String get localBridgeSettingPort => '포트';

  @override
  String get localBridgeSettingHost => '바인드 주소';

  @override
  String get localBridgeSettingPublicWsUrl => '공개 URL';

  @override
  String get localBridgeSettingPublicWsUrlDesc =>
      'QR 코드에 사용할 ws:// 또는 wss:// URL';

  @override
  String get localBridgeSettingAllowedDirs => '프로젝트를 열 수 있는 폴더';

  @override
  String get localBridgeSettingReadOnlyDirs => '보기만 허용하는 폴더';

  @override
  String get localBridgeSettingFileDownloadAllowAllPaths => '모든 파일 공유 허용';

  @override
  String get localBridgeSettingFileDownloadAllowAllPathsDesc =>
      '프로젝트 밖의 파일도 다운로드할 수 있습니다';

  @override
  String get localBridgeSettingInsecureNoAuth => '인증 끄기';

  @override
  String get localBridgeSettingInsecureNoAuthDesc =>
      '권장하지 않음. 포트에 접근할 수 있는 누구나 조작할 수 있습니다';

  @override
  String get localBridgeSettingAllowClaudeOAuth => 'Claude 구독 로그인 사용';

  @override
  String get localBridgeSettingCodexAppServerMode => 'Codex app-server 공유';

  @override
  String get localBridgeSettingCodexSharedAppServerUrl => '공유 app-server URL';

  @override
  String get localBridgeSettingCodexAssistModel => 'Codex 어시스트 모델';

  @override
  String get localBridgeSettingCodexAssistReasoningEffort => 'Codex 어시스트 추론 강도';

  @override
  String get localBridgeSettingNotifyGoalTurnCompleted => 'Goal 중간 턴도 알림';

  @override
  String get localBridgeSettingSessionMessaging => '세션 간 메시지(실험적)';

  @override
  String get localBridgeSettingSessionMessagingDesc =>
      '같은 프로젝트의 세션 에이전트끼리 메시지를 주고받을 수 있게 합니다. 다른 세션의 요청으로 사용 중이 아닌 세션의 턴이 시작될 수 있습니다. 켠 뒤에 시작한 세션부터 사용할 수 있습니다. 끄려면 재시작이 필요합니다';

  @override
  String get localBridgeSettingAntigravityApiKey => 'Antigravity API 키';

  @override
  String get localBridgeCodexModePrivate => '공유 안 함';

  @override
  String get localBridgeCodexModeManaged => 'Bridge가 시작';

  @override
  String get localBridgeCodexModeExternal => '외부 app-server 사용';

  @override
  String localBridgeSettingLockedByEnv(String env) {
    return '환경 변수 $env로 지정되어 있습니다';
  }

  @override
  String get localBridgeSettingNotSet => '설정 안 됨';

  @override
  String get localBridgeSettingNeedsRestart => '저장 후 재시작하면 적용됩니다';

  @override
  String get localBridgeSettingsApplied => '저장하고 적용했습니다';

  @override
  String get localBridgeSettingConfigured => '설정됨';

  @override
  String get localBridgeSettingResetToDefault => '기본값으로 되돌리기';

  @override
  String get localBridgeAllowedDirsAll => '모든 폴더(제한 없음)';

  @override
  String get localBridgeAddFolder => '폴더 추가';

  @override
  String get localBridgePermissionsTitle => 'macOS 권한';

  @override
  String get localBridgePermissionsFooter =>
      '전체 디스크 접근 권한과 화면 기록 목록에는 \'Sozoro\'로 표시됩니다. 변경 사항은 Bridge를 재시작하면 적용됩니다.';

  @override
  String get localBridgePermissionsDialogTitle => 'macOS 권한 확인';

  @override
  String get localBridgePermissionsDialogBody =>
      'Bridge를 시작했습니다. Sozoro가 백그라운드에서 계속 실행되고 에이전트가 프로젝트 폴더와 세션에 막힘없이 접근할 수 있도록 시스템 설정에서 아래 권한을 허용해 주세요. 나중에 언제든 변경할 수 있습니다.';

  @override
  String get localBridgePermissionLoginItem => '백그라운드 실행';

  @override
  String get localBridgePermissionLoginItemDesc =>
      '로그인할 때 Bridge를 시작하고 앱을 닫아도 계속 실행합니다';

  @override
  String get localBridgePermissionFullDisk => '전체 디스크 접근 권한';

  @override
  String get localBridgePermissionFullDiskDesc =>
      '문서·데스크탑·다운로드 폴더나 외장 디스크의 프로젝트를 Mac의 확인 대화상자 없이 다룰 수 있습니다';

  @override
  String get localBridgePermissionScreenCapture => '화면 기록';

  @override
  String get localBridgePermissionScreenCaptureDesc =>
      '휴대폰에서 이 Mac의 스크린샷을 찍는 기능에 사용합니다';

  @override
  String get localBridgePermissionLocalNetwork => '로컬 네트워크';

  @override
  String get localBridgePermissionLocalNetworkDesc =>
      '에이전트가 같은 네트워크의 기기(개발 서버나 테스트 기기 등)에 연결할 때 사용합니다';

  @override
  String get localBridgePermissionRequired => '필수';

  @override
  String get localBridgePermissionRecommended => '권장';

  @override
  String get localBridgePermissionOptional => '선택';

  @override
  String get localBridgePermissionGranted => '허용됨';

  @override
  String get localBridgePermissionMissing => '허용되지 않음';

  @override
  String get localBridgePermissionUnknown => '상태는 시스템 설정에서 확인하세요';

  @override
  String get localBridgePermissionOpenSettings => '설정 열기';

  @override
  String get localBridgePermissionsDialogLater => '나중에';

  @override
  String get localBridgePermissionsDialogFooter =>
      '전체 디스크 접근 권한 목록에는 \'Sozoro\'로 표시됩니다. 변경 사항은 Bridge를 재시작하면 적용됩니다.';

  @override
  String get localBridgeOptionalPermissionsToggle => '선택 권한';

  @override
  String get localBridgeOptionalPermissionsSubtitle => '화면 기록, 로컬 네트워크';

  @override
  String get localBridgeFirstRunReadyTitle => '이 Mac의 Bridge가 준비되었습니다';

  @override
  String get localBridgeFirstRunReadyBody =>
      '지금 바로 이 Mac에 연결해 세션을 시작하거나, 아래 QR 코드를 휴대폰의 Sozoro로 스캔해 연결하세요.';

  @override
  String get localBridgeFirstRunConnectHere => '이 Mac에서 시작하기';

  @override
  String get localBridgeDownloadNodeInstaller => 'Node.js 설치 프로그램(.pkg) 다운로드';

  @override
  String get localBridgeDownloadNodeInstallerHint =>
      'Homebrew나 터미널 없이 공식 macOS 설치 프로그램으로 Node.js를 설치할 수 있습니다.';

  @override
  String get guideLocalBridgeStepPermissions => 'macOS 권한 허용하기';

  @override
  String get guideLocalBridgeStepPermissionsDetail =>
      '시작 후 나오는 안내에서 전체 디스크 접근 권한 등을 시스템 설정에서 켭니다. Bridge 관리 화면에서 언제든지 확인할 수 있습니다.';

  @override
  String get localBridgeSettingPortDesc => '휴대폰 등이 연결하는 포트 번호 (기본값: 8765)';

  @override
  String get localBridgeSettingHostDesc =>
      '연결을 받을 주소. 0.0.0.0은 모든 네트워크, 127.0.0.1은 이 Mac만 (기본값: 0.0.0.0)';

  @override
  String get localBridgeSettingAllowedDirsDesc =>
      '이 안에 있는 폴더만 프로젝트로 열 수 있습니다 (기본값: 홈 폴더)';

  @override
  String get localBridgeSettingReadOnlyDirsDesc =>
      '프로젝트 밖이어도 파일 미리보기·다운로드·Finder에서 보기만 허용합니다';

  @override
  String get localBridgeSettingAllowClaudeOAuthDesc =>
      'API 키 대신 Claude 구독으로 Claude Code를 실행합니다. 이용 약관상의 위험을 확인한 뒤 켜세요';

  @override
  String get localBridgeSettingAntigravityApiKeyDesc =>
      'Antigravity에 사용할 Gemini API 키. 설정하지 않으면 agy의 Google 로그인을 사용합니다';

  @override
  String get localBridgeSettingCodexAppServerModeDesc =>
      'Codex app-server를 터미널의 Codex와 공유할지 여부 (실험적)';

  @override
  String get localBridgeSettingCodexSharedAppServerUrlDesc =>
      '공유할 app-server의 ws:// URL. 외부 app-server를 사용할 때는 필수입니다';

  @override
  String get localBridgeSettingCodexAssistModelDesc =>
      '세션 이름 자동 생성과 커밋 메시지 작성에 사용하는 모델';

  @override
  String get localBridgeSettingCodexAssistReasoningEffortDesc =>
      '위 보조 기능의 추론 강도 (기본값: none)';

  @override
  String get localBridgeSettingNotifyGoalTurnCompletedDesc =>
      'Codex Goal이 진행 중이어도 턴이 끝날 때마다 알립니다';

  @override
  String get localBridgeChooseFolder => '폴더 선택…';

  @override
  String get localBridgeFolderPathLabel => '경로를 입력해 추가';

  @override
  String get localBridgeFoldersEmpty => '아직 등록된 폴더가 없습니다';

  @override
  String get localBridgeFolderSuggestionsTitle => '자주 쓰는 폴더';

  @override
  String get localBridgeFolderSuggestionAdded => '추가됨';

  @override
  String get localBridgeFolderSuggestionTmpTitle => '임시 폴더';

  @override
  String get localBridgeFolderSuggestionTmpDesc =>
      '에이전트가 스크린샷이나 생성한 파일을 두는 곳으로 자주 사용합니다';

  @override
  String get localBridgeFolderSuggestionAntigravityTitle => 'Antigravity 결과물';

  @override
  String get localBridgeFolderSuggestionAntigravityDesc =>
      'Antigravity가 계획서와 생성한 이미지를 저장합니다';

  @override
  String get localBridgeUnsavedChanges => '저장하지 않은 변경 사항이 있습니다';

  @override
  String get localBridgeDiscard => '취소';

  @override
  String get localBridgeSaved => '저장했습니다';

  @override
  String get localBridgeLogsTitle => '로그';

  @override
  String get localBridgeLogsSubtitle => '최근 Bridge 출력';

  @override
  String get localBridgeLogsEmpty => '로그가 없습니다';

  @override
  String get localBridgeConnectHere => '이 앱에서 연결';

  @override
  String get localBridgeStart => 'Bridge 시작';

  @override
  String get localBridgeStop => '중지';

  @override
  String get localBridgeStarting => '시작 중… (처음에는 1분 정도 걸릴 수 있습니다)';

  @override
  String get localBridgeStopping => '중지 중…';

  @override
  String get localBridgeStartBody => '버튼을 누르면 이 Mac에서 Bridge가 시작됩니다.';

  @override
  String get localBridgeManagedNote =>
      '앱을 닫아도 Bridge는 계속 실행되며 로그인 시 자동으로 시작됩니다.';

  @override
  String get localBridgeManualStartHint => '터미널에서 시작할 수도 있습니다.';

  @override
  String get localBridgeStopConfirmTitle => 'Bridge를 중지할까요?';

  @override
  String get localBridgeStopConfirmBody =>
      '연결된 기기의 연결이 끊기고 로그인 시 자동 시작도 해제됩니다.';

  @override
  String get localBridgeRequiresApproval =>
      '시스템 설정의 \'일반 > 로그인 항목 및 확장 프로그램\'에서 \'CC Pocket Bridge\'를 허용하세요.';

  @override
  String get localBridgeNodeMissing => 'Node.js를 찾을 수 없습니다. 설치하면 자동으로 시작됩니다.';

  @override
  String localBridgeNodeTooOld(String version) {
    return 'Node.js $version은(는) 너무 오래되었습니다. 22.19 이상으로 업데이트하면 자동으로 시작됩니다.';
  }

  @override
  String localBridgePortInUse(int port) {
    return '포트 $port은(는) 다른 프로그램이 사용 중입니다.';
  }

  @override
  String get localBridgeStartFailed => 'Bridge 시작을 확인하지 못했습니다';

  @override
  String get localBridgeInstallFailed =>
      'npm으로 Bridge를 다운로드하지 못했습니다. 자동으로 다시 시도합니다. 네트워크 연결을 확인하세요. 자세한 내용은 ~/.ccpocket/logs/bridge.log에 있습니다.';

  @override
  String get localBridgeSafeMode =>
      '저장된 설정으로 시작할 수 없어 기본 설정으로 실행 중입니다. 설정을 확인한 뒤 재시작하세요.';

  @override
  String get guideLocalBridgeTitle => '이 Mac에서\nBridge 실행';

  @override
  String get guideLocalBridgeDescription =>
      'Bridge는 휴대폰과 이 Mac의 에이전트를 연결하는 작은 서버입니다. macOS에서는 앱에서 시작하고 관리할 수 있습니다.';

  @override
  String get guideLocalBridgeStep1 => '\'Bridge 시작\'을 누릅니다';

  @override
  String get guideLocalBridgeStep1Detail => '앱을 닫아도 계속 실행되며 로그인 시 자동으로 시작됩니다.';

  @override
  String get guideLocalBridgeStep2 => '필요한 도구 확인';

  @override
  String get guideLocalBridgeStep2Detail =>
      'Node.js, Git 및 Codex, Claude Code, Antigravity 등의 설치 상태와 복사 가능한 설치 명령을 확인할 수 있습니다.';

  @override
  String get guideLocalBridgeStep3 => '이 Mac에서 연결하거나 스마트폰으로 QR 스캔';

  @override
  String get guideLocalBridgeStep3Detail =>
      '\'이 앱에서 연결\'을 눌러 바로 시작하거나, 같은 화면의 QR 코드를 스마트폰으로 스캔하세요.';

  @override
  String get guideLocalBridgeOpen => 'Bridge 관리 열기';

  @override
  String get guideBridgeMacAppNote =>
      'Mac을 사용 중이라면 macOS용 Sozoro에서 Bridge를 시작할 수 있어 아래 명령이 필요 없습니다.';

  @override
  String bridgeAuthRequiredLocalBody(String host) {
    return '$host의 Bridge에 API 키가 필요합니다. 이 Mac의 Bridge 관리 화면에서 이 앱을 연결할 수 있습니다.';
  }

  @override
  String get localBridgeUnregister => '자동 시작 해제';

  @override
  String guideStepProgress(int current, int total) {
    return 'STEP $current / $total';
  }

  @override
  String get guideCopyLink => '링크 복사';

  @override
  String get guideSendToMac => 'Mac으로 보내기';

  @override
  String get guideSendToPc => 'PC로 보내기';

  @override
  String get guideOpenWebsite => '페이지 열기';

  @override
  String guideShareMacDownloadMessage(String url) {
    return 'Sozoro for macOS: $url';
  }

  @override
  String guideShareBridgeCommandMessage(String command) {
    return 'Sozoro Bridge:\n$command';
  }

  @override
  String get guideAboutDesktopTitle => 'Sozoro에 오신 것을 환영합니다';

  @override
  String get guideAboutMacDescription =>
      '이 Mac의 Codex, Claude, Antigravity를 편하게 사용하고, 같은 세션을 스마트폰에서도 이어서 진행할 수 있습니다.';

  @override
  String get guideAboutDesktopDescription =>
      '내 Mac 또는 PC에서 실행되는 Codex, Claude, Antigravity를 이 앱이나 스마트폰에서 제어할 수 있습니다.';

  @override
  String get guideAboutDiagramDesktop => 'Mac / 모바일';

  @override
  String get guideAboutHighlightLocal => '코드와 인증 정보는 내 Mac / PC에만 보관';

  @override
  String get guideAboutHighlightMac => 'Mac에서는 macOS 앱만 설치하면 끝 (터미널 설정 불필요)';

  @override
  String get guideAboutHighlightMacLocal => '이 Mac 앱에서 Bridge 시작부터 관리까지 한 번에';

  @override
  String get guideAboutHighlightHandoff => 'CLI, 데스크톱, 스마트폰에서 같은 세션 이어서 진행';

  @override
  String get guideHostSetupTitle => 'Mac / PC 준비하기';

  @override
  String get guideHostSetupDescription =>
      '사용 중인 환경을 선택하세요. Mac 사용자라면 macOS 앱이 가장 간편합니다.';

  @override
  String get guideHostTabMac => 'Mac (추천)';

  @override
  String get guideHostTabCli => 'Linux / Windows / CLI';

  @override
  String get guideMacRecommendTitle => 'macOS용 Sozoro';

  @override
  String get guideMacRecommendSubtitle =>
      '터미널 명령이나 자동 실행 설정 없이 Mac에 앱만 설치하면 Bridge가 바로 동작합니다.';

  @override
  String get guideMacBenefit1 => '버튼 한 번으로 Bridge 시작 및 로그인 시 자동 실행';

  @override
  String get guideMacBenefit2 => 'Node.js, Git 및 에이전트 CLI 설치 상태 자동 확인';

  @override
  String get guideMacBenefit3 => '앱 안에 표시되는 QR 코드만 스캔하면 바로 연결';

  @override
  String get guideMacInstallMethodDownload => '다운로드 페이지 (.dmg)';

  @override
  String get guideMacInstallMethodHomebrew => 'Homebrew로 설치';

  @override
  String get guideMacAppleSiliconNote =>
      'Apple Silicon Mac(macOS 13 이상) 지원. Intel Mac이거나 터미널을 선호한다면 Linux / Windows / CLI 탭을 이용하세요.';

  @override
  String get guideMacAfterInstallTitle => 'Mac 설치 후 3단계';

  @override
  String get guideMacAfterInstallStep1 =>
      'Mac에서 Sozoro를 열고 \'이 Mac의 Bridge\' 클릭';

  @override
  String get guideMacAfterInstallStep2 => '\'Bridge 시작\'을 누르고 필요한 도구 상태 확인';

  @override
  String get guideMacAfterInstallStep3 => '표시된 QR 코드를 이 스마트폰으로 스캔';

  @override
  String get guideCliPrerequisitesNote =>
      'Node.js 22.19 이상과 사용할 에이전트 CLI(Codex, Claude, Antigravity 중 하나 이상)가 필요합니다.';

  @override
  String get guideCliRunTitle => '터미널에서 Bridge 시작';

  @override
  String get guideCliAutostartToggle => '선택 사항: 부팅 시 자동 실행 설정';

  @override
  String get guideCliAuthToggle => '에이전트 인증 안내';

  @override
  String get guideCliAuthCodex =>
      'Codex: 미리 codex CLI 로그인 (또는 OPENAI_API_KEY 설정)';

  @override
  String get guideCliAuthClaude =>
      'Claude: ANTHROPIC_API_KEY 설정 (구독 로그인은 BRIDGE_ALLOW_CLAUDE_OAUTH=1)';

  @override
  String get guideCliAuthAntigravity =>
      'Antigravity: 미리 agy CLI로 로그인 (또는 Gemini API 키 설정)';

  @override
  String get guideTailscaleSectionTitle => '외출 중에도 사용하고 싶다면 (Tailscale)';

  @override
  String get guideReadyScanQr => 'QR 코드 스캔하여 연결';

  @override
  String get guideReadyLater => '나중에 연결하고 홈으로';

  @override
  String get guideReadyDesktopTitle => '스마트폰에서도 이어서 사용하세요';

  @override
  String get guideReadyDesktopDescription =>
      '준비되었습니다! iOS 또는 Android에 Sozoro를 설치하고 QR 코드를 스캔하면 어디서든 같은 세션을 이어갈 수 있습니다.';

  @override
  String get guideMobileAppCardTitle => 'Sozoro 모바일 (iOS / Android)';

  @override
  String get guideMobileAppCardBody =>
      '설치 페이지에서 App Store / Google Play로 바로 이동할 수 있습니다.';

  @override
  String get guideDesktopLocalConnectTip =>
      '이 컴퓨터의 Bridge에 연결할 때는 ws://127.0.0.1:8765 와 시작 시 표시되는 API 키를 사용합니다.';

  @override
  String get settingsCategoryLocalBridge => '이 Mac의 Bridge';

  @override
  String get settingsCategoryShortcuts => '키보드 단축키';

  @override
  String get settingsCategoryShortcutsSummary => '탐색, 세션 및 보기 단축키';

  @override
  String get settingsConnectedBridgeSectionTitle => '연결된 Mac / PC';

  @override
  String get settingsEditBridgeMachine => '연결 설정 편집';

  @override
  String get settingsReconnectBridge => '다시 연결';

  @override
  String get settingsCopyBridgeUrl => 'URL 복사';

  @override
  String get settingsSwitchBridge => 'Mac / PC 전환';

  @override
  String get settingsBridgeDiagnosticsTitle => '연결된 Bridge 정보';

  @override
  String get settingsBridgeEndpointLabel => '엔드포인트';

  @override
  String get settingsBridgeTransportLabel => '전송 방식';

  @override
  String get settingsBridgeTransportSecure => 'WSS (암호화)';

  @override
  String get settingsBridgeTransportStandard => 'WS (표준)';

  @override
  String get settingsBridgeTransportSshTunnel => 'SSH 터널';

  @override
  String get settingsBridgeProtocolLabel => '프로토콜';

  @override
  String get settingsBridgeAllowedDirsLabel => '허용된 디렉터리';

  @override
  String get settingsBridgeAllowedDirsAll => '제한 없음 (*)';

  @override
  String get settingsConnectedBridgeToolsTitle => '연결된 Mac / PC의 도구';

  @override
  String get settingsConnectedBridgeToolsError =>
      '연결된 Mac 또는 PC의 도구 상태를 불러올 수 없습니다';

  @override
  String get settingsCheckForUpdates => '업데이트 확인…';

  @override
  String get settingsCheckingForUpdates => '업데이트 확인 중…';

  @override
  String get settingsUpToDate => '최신 버전입니다';

  @override
  String get settingsUpdateCheckFailed => '업데이트 확인에 실패했습니다';

  @override
  String get shortcutsDialogTitle => '키보드 단축키';

  @override
  String get shortcutsGroupApplication => '애플리케이션';

  @override
  String get shortcutsGroupNavigation => '탐색';

  @override
  String get shortcutsGroupSession => '세션';

  @override
  String get shortcutsGroupViewPanes => '보기 및 패널';

  @override
  String get shortcutsGroupComposer => '입력창 및 편집';

  @override
  String get shortcutOpenSettings => '설정 열기';

  @override
  String get shortcutOpenLocalBridge => '이 Mac의 Bridge 설정';

  @override
  String get shortcutShowShortcuts => '키보드 단축키 보기';

  @override
  String get shortcutNewSession => '새 세션';

  @override
  String get shortcutQuickSearch => '빠른 검색 / 세션 전환';

  @override
  String get shortcutSwitchSessionNumber => '1~9번 세션으로 전환';

  @override
  String get shortcutCloseActive => '현재 화면, 세션 또는 창 닫기';

  @override
  String get shortcutRefresh => '세션 목록 / 기록 새로고침';

  @override
  String get shortcutApproveTool => '대기 중인 도구 실행 승인';

  @override
  String get shortcutPermissionMode => '권한 모드 메뉴 열기';

  @override
  String get shortcutStopGeneration => '생성 중지';

  @override
  String get shortcutToggleSidebar => '사이드바 표시 전환';

  @override
  String get shortcutToggleGitPane => 'Git 차이 패널 열기/닫기';

  @override
  String get shortcutToggleExplorerPane => '파일 탐색기 패널 열기/닫기';

  @override
  String get shortcutToggleGalleryPane => '갤러리 패널 열기/닫기';

  @override
  String get shortcutZoomIn => '텍스트 확대';

  @override
  String get shortcutZoomOut => '텍스트 축소';

  @override
  String get shortcutZoomReset => '실제 크기';

  @override
  String get shortcutSendMessage => '메시지 전송';

  @override
  String get shortcutInsertNewline => '줄바꿈 삽입';

  @override
  String get shortcutFindInBrowser => '파일 탐색기에서 찾기';

  @override
  String get shortcutDismissOverlay => '팝업 또는 시트 닫기';

  @override
  String get menuFile => '파일';

  @override
  String get menuView => '보기';

  @override
  String get menuSession => '세션';

  @override
  String get menuNewSession => '새 세션';

  @override
  String get menuCloseWindow => '창 닫기';

  @override
  String get menuCloseSession => '세션 닫기';

  @override
  String get menuCloseSettings => '설정 닫기';

  @override
  String get menuReconnect => '다시 연결 / 새로고침';

  @override
  String get menuDisconnect => '연결 해제';

  @override
  String get menuToggleSidebar => '사이드바 전환';

  @override
  String get menuQuickSearch => '빠른 검색';

  @override
  String get menuGitDiff => 'Git 차이';

  @override
  String get menuFileExplorer => '파일 탐색기';

  @override
  String get menuGallery => '갤러리';

  @override
  String get menuActualSize => '실제 크기';

  @override
  String get menuZoomIn => '확대';

  @override
  String get menuZoomOut => '축소';

  @override
  String get menuStopGeneration => '생성 중지';

  @override
  String get menuPermissionMode => '권한 모드…';

  @override
  String get menuLocalBridgeSettings => '이 Mac의 Bridge…';

  @override
  String get menuCheckForUpdates => '업데이트 확인…';

  @override
  String get menuKeyboardShortcuts => '키보드 단축키';

  @override
  String get menuSetupGuide => '설정 가이드';

  @override
  String get menuChangelog => '변경 기록';

  @override
  String get menuGitHubRepo => 'GitHub 저장소';

  @override
  String get plainText => '일반 텍스트';

  @override
  String get resizeSidebar => '사이드바 크기 조절';

  @override
  String get resizeRightPane => '오른쪽 패널 크기 조절';

  @override
  String get displayPresetAll => '전체';

  @override
  String get displayPresetRecommended => '추천';

  @override
  String get displayPresetCustom => '사용자 지정';

  @override
  String displayPresetCustomSummary(int enabled, int total) {
    return '사용자 지정 ($enabled/$total)';
  }

  @override
  String get displayPresetAllDescription => '모든 도구 호출, 편집 차이 및 실행 결과를 표시합니다.';

  @override
  String get displayPresetRecommendedDescription =>
      '작업, 사고 과정, 서브에이전트는 유지하면서 Bridge가 전송하는 도구 로그와 중간 이미지를 줄입니다.';

  @override
  String get displayPresetCustomDescription => '표시하고 수신할 항목을 개별적으로 설정했습니다.';

  @override
  String get displayItemsSectionTitle => '표시할 항목';

  @override
  String get displayItemsAlwaysVisibleNote =>
      '메시지 본문, 계획, 승인, 질문, 생성된 이미지 및 오류는 항상 표시됩니다.';

  @override
  String get displayItemTasks => '작업 / TODO';

  @override
  String get displayItemTasksSubtitle => '작업 목록 및 진행 체크리스트';

  @override
  String get displayItemThinking => 'Thinking (사고)';

  @override
  String get displayItemThinkingSubtitle => '사고 과정 및 실시간 스트리밍';

  @override
  String get displayItemSubagents => '서브에이전트 / Swarm';

  @override
  String get displayItemSubagentsSubtitle => '서브에이전트 실행, 요약 및 Swarm 대화';

  @override
  String get displayItemCodeEdits => '코드 편집 및 차이';

  @override
  String get displayItemCodeEditsSubtitle => '파일 생성·편집 및 인라인 diff';

  @override
  String get displayItemOtherTools => '기타 도구 호출';

  @override
  String get displayItemOtherToolsSubtitle => '명령 실행, 파일 읽기, 검색, MCP 등';

  @override
  String get displayItemToolResults => '도구 결과 및 첨부 이미지';

  @override
  String get displayItemToolResultsSubtitle => '도구 출력 본문 및 스크린샷 등 이미지';

  @override
  String get stopSessionConfirmActive => '이 세션은 현재 실행 중입니다. 중지하시겠습니까?';

  @override
  String get stopSessionConfirmBackground =>
      '이 세션에 실행 중인 백그라운드 작업이 남아 있습니다. 중지하시겠습니까?';

  @override
  String get stopSessionConfirmActiveAndBackground =>
      '이 세션은 현재 실행 중이며 백그라운드 작업도 남아 있습니다. 중지하시겠습니까?';

  @override
  String get settingsCategoryGallerySummary => '저장된 이미지 및 스크린샷';

  @override
  String get addMachine => 'Mac / PC 추가';

  @override
  String get openMacDownloadPage => 'Mac 다운로드 페이지 열기';

  @override
  String get onboardingWelcomeTitle => 'Sozoro에 오신 것을 환영합니다';

  @override
  String get onboardingWelcomeSubtitle =>
      'Mac이나 PC에서 실행되는 Codex, Claude, Antigravity를 스마트폰에서 바로 조작하세요.';

  @override
  String get onboardingMacRecommendedBadge => 'Mac 앱 추천';

  @override
  String get onboardingSetupHostTitle => 'Mac / PC 준비하기';

  @override
  String get onboardingSetupHostSubtitle =>
      '처음이신가요? Mac은 앱만 설치하면 되고(터미널 불필요), Linux / Windows에서는 CLI로 시작할 수 있습니다.';

  @override
  String get onboardingOpenSetupGuide => '설정 가이드 열기';

  @override
  String get onboardingAlreadyReadyLabel => 'Mac / PC 준비를 이미 마치셨나요?';

  @override
  String get onboardingAddMachineManually => '수동으로 추가 (IP / SSH)';

  @override
  String get onboardingMacWelcomeSubtitle =>
      '이 Mac에서 Bridge를 시작하면 Mac 본체는 물론 스마트폰에서도 Codex, Claude, Antigravity를 조작할 수 있습니다.';

  @override
  String get onboardingMacHeroTitle => '이 Mac에서 바로 시작하기';

  @override
  String get onboardingMacHeroSubtitle =>
      '내장 Bridge를 한 번의 클릭으로 시작하고 스마트폰과 연결할 QR 코드를 표시합니다.';

  @override
  String get clipboardConnectButton => '복사한 링크로 연결';

  @override
  String get clipboardConnectEmpty =>
      '클립보드가 비어 있습니다. Mac용 Sozoro(또는 Bridge 터미널)에서 연결 링크를 복사한 뒤 다시 시도해 주세요.';

  @override
  String get clipboardConnectInvalid =>
      '클립보드에서 Sozoro 연결 링크를 찾지 못했습니다. Mac용 Sozoro의 링크 복사(ccpocket://connect?...) 또는 Bridge 연결 URL을 복사해 주세요.';

  @override
  String get guideMacHomebrewToggle => 'Homebrew로 설치하려면';

  @override
  String get guideClipboardHint =>
      'Mac에서 연결 링크를 복사했다면 유니버설 클립보드로 한 번에 연결할 수 있습니다.';

  @override
  String get guideManualConnectToggle => '수동 입력 또는 SSH로 연결하려면';

  @override
  String get guideOpenDocs => '공식 문서 열기';

  @override
  String get guideOpenDocsSubtitle => '설치 가이드, 에이전트 설정, 원격 접속 및 문제 해결';

  @override
  String get serverUnreachableMacStepTitle => 'macOS용 Sozoro를 사용 중이라면';

  @override
  String get serverUnreachableMacStepBody =>
      'Mac 앱에서 \'이 Mac의 Bridge\'를 열어 Bridge가 실행 중인지 확인하세요.';

  @override
  String get openTroubleshootingDocs => '문제 해결 가이드';

  @override
  String get fileEditorDiscardTitle => '변경 사항을 버릴까요?';

  @override
  String get fileEditorDiscardBody => '이 파일의 편집 내용이 저장되지 않았습니다.';

  @override
  String get fileEditorDiscard => '버리기';

  @override
  String get fileEditorConflictTitle => '파일이 변경되었습니다';

  @override
  String get fileEditorConflictBody =>
      '파일을 연 뒤에 내용이 바뀌었습니다. 다시 불러와 내 편집을 버리거나, 내 편집으로 덮어쓸 수 있습니다.';

  @override
  String get fileEditorReload => '다시 불러오기';

  @override
  String get fileEditorOverwrite => '덮어쓰기';

  @override
  String get fileEditorSaveFailed => '파일을 저장하지 못했습니다';

  @override
  String get fileEditorErrorTitle => '이 파일은 편집할 수 없습니다';

  @override
  String get fileEditorErrorUnsupportedBody =>
      '이 Bridge는 아직 파일 편집을 지원하지 않습니다. Bridge를 최신 버전으로 업데이트한 뒤 다시 시도하세요.';

  @override
  String get fileEditorErrorNotAllowedBody => '이 Bridge에서는 이 파일을 편집할 수 없습니다.';

  @override
  String get fileEditorErrorTooLargeBody => '1 MB를 넘는 파일은 여기서 편집할 수 없습니다.';

  @override
  String get fileEditorErrorNotTextBody => 'UTF-8 텍스트 파일만 편집할 수 있습니다.';

  @override
  String get fileEditorErrorReadOnlyBody => '이 파일은 연결된 Mac 또는 PC에서 읽기 전용입니다.';

  @override
  String get aiSettingsFilesTitle => 'AI 설정 파일';

  @override
  String get aiSettingsFilesSubtitle => 'Claude Code와 Codex의 전역 설정과 스킬 편집';

  @override
  String get aiSettingsFilesHostNote => '연결된 Mac 또는 PC에 있는 파일입니다.';

  @override
  String get aiSettingsFilesEmpty => '설정 파일을 찾을 수 없습니다.';

  @override
  String get aiSettingsFilesTruncated => '일부 파일은 표시되지 않습니다.';

  @override
  String get aiSettingsFilesErrorTitle => '설정 파일을 불러오지 못했습니다';

  @override
  String get aiSettingsFilesUnsupportedBody =>
      '이 Bridge는 아직 AI 설정 편집을 지원하지 않습니다. Bridge를 최신 버전으로 업데이트한 뒤 다시 시도하세요.';

  @override
  String get aiSettingsFilesDisconnectedBody =>
      'AI 설정을 편집하려면 Mac 또는 PC에 연결하세요.';

  @override
  String get quickConnectTitle => 'Mac / PC에 연결';

  @override
  String get quickConnectDescription =>
      '연결할 Mac 또는 PC의 연결 링크, URL 또는 주소를 입력하세요.';

  @override
  String get quickConnectFieldLabel => '연결 링크 또는 주소';

  @override
  String get quickConnectPaste => '붙여넣기';

  @override
  String get quickConnectLinkWithKey => 'API 키가 포함된 링크';

  @override
  String get quickConnectClear => '입력 지우기';

  @override
  String get quickConnectInvalid =>
      '연결 대상을 인식할 수 없습니다. 연결 링크, URL 또는 호스트:포트 형식으로 입력하세요.';

  @override
  String quickConnectUnreachable(String target) {
    return '$target에 연결할 수 없습니다. Bridge가 실행 중인지, 주소가 올바른지 확인하세요.';
  }

  @override
  String get quickConnectKeyRequired =>
      '이 Mac 또는 PC는 API 키가 필요합니다. 키를 입력하고 다시 연결하세요.';

  @override
  String get quickConnectLinkHint =>
      '링크는 Bridge를 시작할 때 터미널에 표시됩니다. Mac용 Sozoro에서는 \"연결 링크 복사\"로 가져올 수 있습니다.';

  @override
  String get quickConnectAdvanced => 'SSH 시작 등 세부 설정';

  @override
  String get quickConnectChecking => '확인 중…';
}
