// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notifyGoalProgress => 'Intermediate response · Goal in progress';

  @override
  String get notifyGoalComplete => 'Goal achieved';

  @override
  String get notifyGoalBlocked => 'Action needed to continue';

  @override
  String get notifyGoalBudgetLimited => 'Stopped: token budget reached';

  @override
  String get notifyGoalUsageLimited => 'Stopped: usage limit reached';

  @override
  String get appTitle => 'Sozoro';

  @override
  String get projects => 'Multi-projects';

  @override
  String get manageProjects => 'Manage';

  @override
  String get createProject => 'Create multi-project';

  @override
  String get editProject => 'Edit multi-project';

  @override
  String get projectName => 'Multi-project name';

  @override
  String get sourceFolders => 'Source folders';

  @override
  String get primary => 'Primary';

  @override
  String get makePrimary => 'Make primary';

  @override
  String get removeFolder => 'Remove folder';

  @override
  String get addFolder => 'Add folder';

  @override
  String get removeWorkspaceProject => 'Remove multi-project';

  @override
  String get noProjectsYet => 'No multi-projects yet';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get removeProjectTitle => 'Remove Project';

  @override
  String removeProjectConfirm(Object name) {
    return 'Remove \"$name\" from recent projects?';
  }

  @override
  String get rename => 'Rename';

  @override
  String get renameSession => 'Rename Session';

  @override
  String get unnamedSession => 'No Name';

  @override
  String get pin => 'Pin session';

  @override
  String get unpin => 'Unpin session';

  @override
  String get pinProject => 'Pin project';

  @override
  String get unpinProject => 'Unpin project';

  @override
  String get sessionNameHint => 'Session name';

  @override
  String get clearName => 'Clear name';

  @override
  String get connect => 'Connect';

  @override
  String get protocolIncompatibleTitle =>
      'App and Bridge versions are incompatible';

  @override
  String get protocolUpdateAppBody =>
      'Update Sozoro from the source where you installed it, then reconnect.';

  @override
  String get bridgeAuthRequiredTitle => 'An API key is required to connect';

  @override
  String bridgeAuthRequiredBody(String host) {
    return '$host requires an API key. Run this command on that Mac or PC, then scan the QR code it shows or enter the API key.';
  }

  @override
  String get machineApiKeyRequired =>
      'API key required. Scan the Bridge QR code again';

  @override
  String get bridgeAuthEnterApiKey => 'Enter API key';

  @override
  String get protocolUpdateBridgeBody =>
      'Update the Bridge to a compatible release, then reconnect.';

  @override
  String get protocolUpdateBothBody =>
      'The protocol declaration is invalid or incomplete. Update both Sozoro and the Bridge before reconnecting.';

  @override
  String protocolRangeDetails(
    int appMin,
    int appMax,
    int bridgeMin,
    int bridgeMax,
  ) {
    return 'App protocol $appMin–$appMax; Bridge protocol $bridgeMin–$bridgeMax';
  }

  @override
  String toolSuggestionTitle(Object toolName) {
    return 'Add $toolName to Codex?';
  }

  @override
  String toolSuggestionInstall(Object toolName) {
    return 'Install $toolName';
  }

  @override
  String get toolSuggestionInstalling => 'Installing…';

  @override
  String get toolSuggestionNotNow => 'Not now';

  @override
  String get toolSuggestionAuthDescription =>
      'Connect the required app, then confirm when you\'re done.';

  @override
  String toolSuggestionConnect(Object appName) {
    return 'Connect $appName';
  }

  @override
  String get toolSuggestionComplete => 'I\'ve finished connecting';

  @override
  String get toolSuggestionFailed => 'Installation failed';

  @override
  String get toolSuggestionOpenFailed => 'Could not open the connection page.';

  @override
  String get copy => 'Copy';

  @override
  String get copyEntireMessage => 'Copy entire message';

  @override
  String get markdownLinkOpenFailed => 'Could not open this link.';

  @override
  String get markdownLinkUnsupported => 'This link type is not supported.';

  @override
  String get markdownFileUnavailable => 'This file cannot be previewed here.';

  @override
  String get filePreviewShowSource => 'View source';

  @override
  String get filePreviewShowPreview => 'Show preview';

  @override
  String get filePreviewRenderedHtml => 'Rendered HTML preview';

  @override
  String get filePreviewMediaUnavailable =>
      'This media file cannot be played here.';

  @override
  String get filePreviewMediaLoadFailed =>
      'The media file could not be loaded.';

  @override
  String get filePreviewPlay => 'Play';

  @override
  String get filePreviewPause => 'Pause';

  @override
  String get filePreviewRewind10 => 'Rewind 10 seconds';

  @override
  String get filePreviewForward10 => 'Forward 10 seconds';

  @override
  String get filePreviewPlaybackSpeed => 'Playback speed';

  @override
  String get filePreviewMute => 'Mute';

  @override
  String get filePreviewUnmute => 'Unmute';

  @override
  String get filePreviewVolume => 'Volume';

  @override
  String get filePreviewFullscreen => 'Enter full screen';

  @override
  String get filePreviewExitFullscreen => 'Exit full screen';

  @override
  String get fileTransferShareOrSave => 'Share or save';

  @override
  String get fileUploadTitle => 'Upload files';

  @override
  String get fileUploadAction => 'Upload';

  @override
  String get fileUploadDestination => 'Destination';

  @override
  String get fileUploadConflictLabel => 'If a file already exists';

  @override
  String get fileUploadKeepBoth => 'Keep both';

  @override
  String get fileUploadReplace => 'Replace';

  @override
  String get fileUploadSkip => 'Skip';

  @override
  String get fileUploadPreparing => 'Preparing…';

  @override
  String get fileUploadUploading => 'Uploading…';

  @override
  String get fileUploadFinalizing => 'Verifying…';

  @override
  String get fileUploadComplete => 'Upload complete';

  @override
  String get fileUploadSkipped => 'Skipped';

  @override
  String get fileUploadTooMany => 'You can upload up to 20 files at once.';

  @override
  String get fileUploadTotalTooLarge =>
      'The selected files exceed the 1 GB total limit.';

  @override
  String get fileUploadSelectionFailed =>
      'The selected files could not be opened.';

  @override
  String get fileUploadFileTooLarge => 'Each file must be 512 MB or smaller.';

  @override
  String get fileUploadErrorNotAllowed =>
      'The current folder or file name is not allowed for uploads.';

  @override
  String get fileUploadErrorTooLarge =>
      'This file exceeds the Bridge upload size limit.';

  @override
  String get fileUploadErrorUnavailable =>
      'File uploads are unavailable. Update or restart the Bridge.';

  @override
  String get fileUploadErrorBridgeUpdate =>
      'Update the Bridge to upload files.';

  @override
  String get fileUploadErrorFailed => 'The file could not be uploaded.';

  @override
  String get fileTransferPreparing => 'Preparing download…';

  @override
  String get fileTransferDownloading => 'Downloading…';

  @override
  String get fileTransferOpeningShareSheet => 'Opening share sheet…';

  @override
  String get fileTransferErrorNotAllowed =>
      'This file is outside the allowed folders or is not allowed.';

  @override
  String get fileTransferErrorNotFound => 'The file no longer exists.';

  @override
  String get fileTransferErrorNotFile =>
      'Only regular files can be downloaded.';

  @override
  String get fileTransferErrorTooLarge =>
      'This file exceeds the Bridge download size limit.';

  @override
  String get fileTransferErrorUnavailable =>
      'File downloads are unavailable. Update or restart the Bridge.';

  @override
  String get fileTransferErrorBridgeUpdate =>
      'Update the Bridge to download files.';

  @override
  String get fileTransferErrorFailed => 'The file could not be downloaded.';

  @override
  String get fileTransferErrorShareFailed =>
      'The system share sheet could not be opened.';

  @override
  String get copied => 'Copied';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get lineCopied => 'Line copied';

  @override
  String get start => 'Start';

  @override
  String get stop => 'Stop';

  @override
  String get send => 'Send';

  @override
  String get settings => 'Settings';

  @override
  String get gallery => 'Gallery';

  @override
  String get git => 'Git';

  @override
  String get explorer => 'Explorer';

  @override
  String get gitUnavailableTip =>
      'Git not detected — Git features are unavailable';

  @override
  String get gitUnavailableTitle => 'Git Not Available';

  @override
  String get gitUnavailableHint =>
      'Git features are not available for this project';

  @override
  String get autoModeFallbackDefaultTip =>
      'Auto mode is not available in this environment, so Default mode was selected';

  @override
  String galleryWithCount(int count) {
    return 'Gallery ($count)';
  }

  @override
  String get disconnect => 'Disconnect';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get done => 'Done';

  @override
  String get skip => 'Skip';

  @override
  String get edit => 'Edit';

  @override
  String get share => 'Share';

  @override
  String get all => 'All';

  @override
  String get none => 'None';

  @override
  String get dismissKeyboard => 'Dismiss keyboard';

  @override
  String get serverUnreachable => 'Server Unreachable';

  @override
  String get serverUnreachableBody => 'Cannot reach your Mac or PC:';

  @override
  String get setupSteps => 'Setup Steps:';

  @override
  String get setupStep1Title => 'Start the Bridge on your Mac or PC';

  @override
  String get setupStep1Command => 'npx --yes sozoro-bridge@latest';

  @override
  String get setupStep2Title => 'For persistent startup, register as service';

  @override
  String get setupStep2Command => 'npx --yes sozoro-bridge@1 setup';

  @override
  String get setupNetworkHint =>
      'Make sure both devices are on the same network (or use Tailscale).';

  @override
  String get connectAnyway => 'Connect Anyway';

  @override
  String get stopSession => 'Stop Session';

  @override
  String get stopSessionConfirm =>
      'Stop this session? The Claude process will be terminated.';

  @override
  String get startNewWithSameSettings => 'Start New with Same Settings';

  @override
  String get copyResumeCommand => 'Copy Resume Command';

  @override
  String get copyResumeCommandSubtitle => 'Hand off to macOS / Linux';

  @override
  String get resumeCommandCopied => 'Resume command copied';

  @override
  String get editSettingsThenStart => 'Edit Settings Then Start';

  @override
  String get serverRequiresApiKey => 'This server requires an API key';

  @override
  String get bridgeServerUpdated => 'Bridge Server updated';

  @override
  String get bridgeUpdateStarted =>
      'Updating the Bridge. Closing the connection and returning to your Macs and PCs.';

  @override
  String get bridgeUpdateReconnectHint =>
      'The Bridge was updated. Reconnect from the list of your Macs and PCs.';

  @override
  String get failedToUpdateServer => 'Failed to update server';

  @override
  String get bridgeServerStarted => 'Bridge Server started';

  @override
  String get failedToStartServer => 'Failed to start server';

  @override
  String get bridgeServerStopped => 'Bridge Server stopped';

  @override
  String get failedToStopServer => 'Failed to stop server';

  @override
  String get sshPassword => 'SSH Password';

  @override
  String sshPasswordPrompt(String machineName) {
    return 'Enter SSH password for $machineName';
  }

  @override
  String get password => 'Password';

  @override
  String get machineDeviceKindLabel => 'Icon';

  @override
  String get machineDeviceKindLaptop => 'Laptop';

  @override
  String get machineDeviceKindDesktop => 'Desktop';

  @override
  String get machineDeviceKindServer => 'Server';

  @override
  String get machineEditAddTitle => 'Add a Mac or PC';

  @override
  String get machineEditEditTitle => 'Edit Mac or PC';

  @override
  String get machineEditDismissKeyboardTooltip => 'Dismiss keyboard';

  @override
  String get machineEditBasicInfo => 'Basic Info';

  @override
  String get machineEditName => 'Name';

  @override
  String get machineEditNameHint => 'Home Mac';

  @override
  String get machineEditHostLabel => 'Host (IP or hostname)';

  @override
  String get machineEditHostHint => '100.64.1.2';

  @override
  String get machineEditPort => 'Port';

  @override
  String get machineEditBridgePortHint => '8765';

  @override
  String get machineEditApiKey => 'API Key';

  @override
  String get machineEditOptional => 'Optional';

  @override
  String get machineEditUseSecureConnection => 'Use secure connection';

  @override
  String get machineEditUseSecureConnectionSubtitle =>
      'Connect with WSS and use HTTPS for health checks';

  @override
  String get machineEditConnectionMode => 'Connection method';

  @override
  String get machineEditConnectionModeAutomatic => 'Automatic (recommended)';

  @override
  String get machineEditConnectionModeAutomaticSubtitle =>
      'Checks without credentials and connects automatically, preferring HTTPS';

  @override
  String get machineEditConnectionModeAutomaticSshSubtitle =>
      'Uses WS inside the SSH tunnel; the SSH connection encrypts the traffic';

  @override
  String get machineEditConnectionModeSecureOnly => 'Secure only (WSS)';

  @override
  String get machineEditConnectionModeSecureOnlySubtitle =>
      'Requires TLS and never falls back to WS';

  @override
  String get machineEditConnectionModeStandardOnly => 'Standard (WS)';

  @override
  String get machineEditConnectionModeStandardOnlySubtitle =>
      'Use on a local network or through a VPN such as Tailscale';

  @override
  String get machineErrorBridgeNotFound =>
      'Mac or PC not found. Check that the Bridge is running and that you are on the same network or VPN';

  @override
  String get machineErrorSecureConnectionUnavailable =>
      'A secure connection could not be established. Check TLS, or explicitly choose Standard (WS) if intended.';

  @override
  String get machineAutomaticWsApiKeyWarningTitle =>
      'Standard connection detected';

  @override
  String get machineAutomaticWsApiKeyWarningBody =>
      'This Mac or PC was found over unencrypted WS. The API key will be sent without transport encryption. Continue only on a trusted local network or VPN.';

  @override
  String get machineAutomaticWsApiKeyWarningConnect => 'Connect with WS';

  @override
  String get machineEditSshConfiguration => 'SSH Configuration';

  @override
  String get machineEditEnableSshRemoteStartup => 'Enable SSH remote startup';

  @override
  String get machineEditEnableSshRemoteStartupSubtitle =>
      'Remotely start Bridge Server when offline';

  @override
  String get machineEditSshUsername => 'SSH Username';

  @override
  String get machineEditSshUsernameHint => 'myuser';

  @override
  String get machineEditSshPort => 'SSH Port';

  @override
  String get machineEditSshPortHint => '22';

  @override
  String get machineEditTargetAuthentication => 'Target Authentication';

  @override
  String get machineEditPrivateKey => 'Private Key';

  @override
  String get machineEditSshPrivateKeyPem => 'SSH Private Key (PEM)';

  @override
  String get machineEditOpenSshPrivateKeyHint =>
      '-----BEGIN OPENSSH PRIVATE KEY-----';

  @override
  String get machineEditSavedPrivateKeyIndicator =>
      'Private key is saved. Enter a new one to replace it.';

  @override
  String get machineEditUseSshJumpHost => 'Use SSH jump host';

  @override
  String get machineEditUseSshJumpHostSubtitle =>
      'Connect through a bastion or intermediate SSH host';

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
  String get machineEditJumpUsernameHint => 'Defaults to SSH Username';

  @override
  String get machineEditJumpHostAuthentication => 'Jump Host Authentication';

  @override
  String get machineEditJumpHostAuthenticationSubtitle =>
      'Leave blank to reuse target SSH credentials';

  @override
  String get machineEditJumpPassword => 'Jump Password';

  @override
  String get machineEditSavedJumpHostPasswordIndicator =>
      'Jump host password is saved. Enter a new one to replace it.';

  @override
  String get machineEditJumpPrivateKeyPem => 'Jump Private Key (PEM)';

  @override
  String get machineEditSavedJumpHostPrivateKeyIndicator =>
      'Jump host private key is saved. Enter a new one to replace it.';

  @override
  String get machineEditTesting => 'Testing...';

  @override
  String get machineEditTestConnection => 'Test Connection';

  @override
  String get machineEditConnectionSuccessful => 'Connection successful!';

  @override
  String get machineEditFillSshCredentials => 'Please fill in SSH credentials';

  @override
  String get machineEditAddAndConnect => 'Add & Connect';

  @override
  String get deleteMachine => 'Remove Mac or PC';

  @override
  String deleteMachineConfirm(String displayName) {
    return 'Delete \"$displayName\"? This will remove all saved credentials.';
  }

  @override
  String get connectToBridgeServer => 'Connect to your Mac or PC';

  @override
  String get orConnectManually => 'or connect manually';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get serverUrlHint => 'ws://<host-ip>:8765';

  @override
  String get apiKeyOptional => 'API Key (optional)';

  @override
  String get apiKeyHint => 'Leave empty if no auth';

  @override
  String get scanQrCode => 'Scan QR Code';

  @override
  String get setupGuide => 'Setup Guide';

  @override
  String get showSessions => 'Show left pane';

  @override
  String get hideSessions => 'Hide left pane';

  @override
  String get workspaceLandingSelectSessionMessage =>
      'Select a session in the left pane.';

  @override
  String get workspaceLandingCreateSessionMessage =>
      'Create a session from New in the left pane.';

  @override
  String get workspaceLandingDisconnectedMessage =>
      'Not connected to a Mac or PC. Connect from the left pane, or open the setup guide to set one up.';

  @override
  String get running => 'Running';

  @override
  String get recentSessions => 'Recent Sessions';

  @override
  String get search => 'Search';

  @override
  String get searchSessions => 'Search sessions...';

  @override
  String get sessionDisplayModeFirst => 'First';

  @override
  String get sessionDisplayModeLast => 'Last';

  @override
  String get sessionDisplayModeSummary => 'Summary';

  @override
  String get allAiTools => 'All AI Tools';

  @override
  String get allProjects => 'All Projects';

  @override
  String get named => 'Named';

  @override
  String get machines => 'Macs & PCs';

  @override
  String get refreshStatus => 'Refresh status';

  @override
  String get add => 'Add';

  @override
  String get noSavedMachinesDescription =>
      'No saved Macs or PCs.\nAdd one to connect quickly and start its Bridge remotely.';

  @override
  String get readyToStart => 'Ready to start';

  @override
  String get readyToStartDescription =>
      'Press the + button to create a new session and start coding with Claude.';

  @override
  String get newSession => 'New Session';

  @override
  String get neverConnected => 'Never connected';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String hoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String daysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get unfavorite => 'Unfavorite';

  @override
  String get favorite => 'Favorite';

  @override
  String get updateBridge => 'Update Bridge';

  @override
  String get bridgeIsUpToDate => 'Bridge is up to date';

  @override
  String get bridgeUpdateAvailable => 'Update available';

  @override
  String get bridgeUpdateRequiresSetup =>
      'Requires SSH and Bridge auto-start setup';

  @override
  String get bridgeVersionUnknown => 'Bridge version unknown';

  @override
  String bridgeVersionCurrentExpected(String current, String expected) {
    return 'Current v$current, recommended v$expected+';
  }

  @override
  String bridgeVersionCurrentLatest(String current, String latest) {
    return 'Current v$current, latest v$latest';
  }

  @override
  String get bridgeLatestVersionChecking => 'Checking latest Bridge version...';

  @override
  String get bridgeLatestVersionUnavailable =>
      'Could not check latest Bridge version';

  @override
  String get bridgeLatestVersionRetry => 'Retry latest version check';

  @override
  String get bridgeUpdateSetupTitle => 'Prepare Bridge updates';

  @override
  String get bridgeUpdateSetupDescription =>
      'Updating the Bridge on this Mac or PC needs SSH access and the Bridge auto-start setup.';

  @override
  String get bridgeUpdateSetupEnableSsh =>
      'Enable SSH in the Bridge connection settings.';

  @override
  String get bridgeUpdateSetupRunCommand =>
      'Run the setup command on that Mac or PC.';

  @override
  String get bridgeUpdateSetupCommand => 'npx sozoro-bridge@1 setup';

  @override
  String get bridgeUpdateFromDesktopApp =>
      'Restart it from Sozoro on the Mac to update';

  @override
  String get bridgeUpdateRestartHere =>
      'Restart it from \"Bridge on this Mac\" to update';

  @override
  String bridgeUpdateVersionRestartHint(String current, String target) {
    return 'v$current → v$target (restarts to update)';
  }

  @override
  String bridgeUpdateVersionManualRestartHint(String current, String target) {
    return 'v$current → v$target (restart manually to update)';
  }

  @override
  String bridgeUpdateShortRestartHint(String version) {
    return 'v$version available · restart to update';
  }

  @override
  String get bridgeUpdateDesktopTitle => 'Update from the desktop app';

  @override
  String get bridgeUpdateDesktopDescription =>
      'Sozoro on the Mac runs this Bridge. Restarting it there installs the latest version.';

  @override
  String get bridgeUpdateDesktopStepOpen =>
      'Open Sozoro on the Mac that runs the Bridge.';

  @override
  String get bridgeUpdateDesktopStepRestart =>
      'In Settings, open \"Bridge on this Mac\" and press Restart.';

  @override
  String get bridgeUpdateDesktopNoSetup =>
      'Do not run the setup command for this Bridge: it would start a second Bridge on the same port.';

  @override
  String get bridgeUpdateSetupDesktopNote =>
      'If Sozoro on the Mac (the desktop app) runs this Bridge, skip these steps and do not run the setup command. Restart the Bridge from \"Bridge on this Mac\" in that app to update it.';

  @override
  String get stopServer => 'Stop Server';

  @override
  String get update => 'Update';

  @override
  String get download => 'Download';

  @override
  String appUpdateAvailable(String version) {
    return 'v$version is available';
  }

  @override
  String get macosNativeAppBannerTitle => 'Use the native macOS app';

  @override
  String get macosNativeAppBannerSubtitle =>
      'Sozoro is optimized for macOS in the native desktop app. Download it from sozoro.k9i.app/mac.';

  @override
  String get openGitHubReleases => 'Open GitHub Releases';

  @override
  String get macosNativeAppSettingsTitle => 'macOS native app';

  @override
  String get macosNativeAppSettingsSubtitle =>
      'Recommended on Mac because it is optimized for macOS.';

  @override
  String get supportBannerTitle => 'Sozoro has been useful';

  @override
  String get supportBannerSubtitle =>
      'Support can help keep development moving.';

  @override
  String get supportBannerAction => 'View support';

  @override
  String get offline => 'Offline';

  @override
  String get unreachable => 'Unreachable';

  @override
  String get checking => 'Checking...';

  @override
  String get recentProjects => 'Recent Projects';

  @override
  String get orEnterPath => 'or enter path';

  @override
  String get projectPath => 'Project Path';

  @override
  String get projectPathHint => '/path/to/your/project';

  @override
  String get permission => 'Permission';

  @override
  String get approval => 'Approval';

  @override
  String get restart => 'Restart';

  @override
  String get worktree => 'Worktree';

  @override
  String get advanced => 'Advanced';

  @override
  String get modelOptional => 'Model (optional)';

  @override
  String get effort => 'Effort';

  @override
  String get defaultLabel => 'Default';

  @override
  String get codexProfilePrecedenceNote =>
      'If the selected profile includes the same setting, it takes precedence over the options below.';

  @override
  String get maxTurns => 'Max Turns';

  @override
  String get maxTurnsHint => 'e.g. 8';

  @override
  String get maxTurnsError => 'Must be an integer > 0';

  @override
  String get maxBudgetUsd => 'Max Budget (USD)';

  @override
  String get maxBudgetHint => 'e.g. 1.00';

  @override
  String get maxBudgetError => 'Must be a number >= 0';

  @override
  String get fallbackModel => 'Fallback Model';

  @override
  String get forkSessionOnResume => 'Fork Session on Resume';

  @override
  String get persistSessionHistory => 'Persist Session History';

  @override
  String get model => 'Model';

  @override
  String get sandbox => 'Sandbox';

  @override
  String get reasoning => 'Reasoning';

  @override
  String get webSearch => 'Web Search';

  @override
  String get networkAccess => 'Network Access';

  @override
  String get additionalWritableRootsTitle => 'Additional accessible folders';

  @override
  String get additionalWritableRootsDescription =>
      'These are added on top of writable_roots from Codex config.toml for this session.';

  @override
  String get additionalWritableRootsTooltip =>
      'Use this when this Codex session needs to read or edit files from another project in addition to the selected project.';

  @override
  String get additionalWritableRootsSuggestions => 'Recent projects';

  @override
  String get addDirectory => 'Add folder';

  @override
  String get directoryPath => 'Folder path';

  @override
  String get directoryPathOutsideAllowedRoots =>
      'Folder path is outside the allowed folders';

  @override
  String get browseDirectory => 'Browse folders';

  @override
  String get selectDirectory => 'Select';

  @override
  String get noSubdirectories => 'No subfolders';

  @override
  String get directoryBrowserRoots => 'Allowed folders';

  @override
  String get directoryBrowserFilterHint => 'Filter folders';

  @override
  String get directoryBrowserNoMatches => 'No matching folders';

  @override
  String get directoryBrowserBridgeUpdateRequired =>
      'This feature requires a newer Bridge server. Update Bridge and try again.';

  @override
  String get worktreeNew => 'New';

  @override
  String worktreeExisting(int count) {
    return 'Existing ($count)';
  }

  @override
  String get branchOptional => 'Branch (optional)';

  @override
  String get branchHint => 'feature/...';

  @override
  String get noExistingWorktrees => 'No existing worktrees';

  @override
  String get planApprovalSummary =>
      'Review the plan above and approve or continue planning';

  @override
  String get planApprovalSummaryCard =>
      'Review the plan and approve or continue planning';

  @override
  String get toolApprovalSummary => 'Tool execution requires approval';

  @override
  String get planApproval => 'Plan Approval';

  @override
  String get approvalRequired => 'Approval Required';

  @override
  String get approvalStatusPending => 'Pending';

  @override
  String get approvalStatusApproved => 'Approved';

  @override
  String get approvalStatusApprovedForSession => 'Approved for session';

  @override
  String get approvalStatusRejected => 'Rejected';

  @override
  String get approvalStatusResolved => 'Resolved';

  @override
  String get viewEditPlan => 'View Plan';

  @override
  String get keepPlanning => 'Keep Planning';

  @override
  String get keepPlanningHint => 'What should be changed...';

  @override
  String get sendFeedbackKeepPlanning => 'Send feedback & keep planning';

  @override
  String get acceptAndClear => 'Accept & Clear';

  @override
  String get acceptPlan => 'Accept Plan';

  @override
  String get continuePlanning => 'Keep Planning';

  @override
  String get reject => 'Reject';

  @override
  String get approve => 'Approve';

  @override
  String get always => 'Always';

  @override
  String get approveOnce => 'Allow Once';

  @override
  String get approveForSession => 'Allow for This Session';

  @override
  String get approveAlways => 'Permanently';

  @override
  String get approveAlwaysSub => 'allow';

  @override
  String get approveSessionMain => 'This Session';

  @override
  String get approveSessionSub => 'allow';

  @override
  String get permissionDefaultDescription => 'Standard permission prompts';

  @override
  String get permissionAutoDescription =>
      'Let Claude auto-handle approvals with built-in safety checks';

  @override
  String get permissionAutoDescriptionAntigravity =>
      'Let Antigravity decide which actions need your approval';

  @override
  String get antigravityModelAfterStartNote =>
      'You can switch the model after the session starts.';

  @override
  String get antigravityUsagePlanNote =>
      'Check remaining plan limits in Antigravity. Context usage is shown in each session.';

  @override
  String get antigravityUsageRefreshHint =>
      'Tap refresh to read how much of the plan is left (5-hour and weekly).';

  @override
  String get antigravityUsageApiKeyNote =>
      'API key usage has no plan limits. Context usage is shown in each session.';

  @override
  String get showAntigravityTabSubtitle =>
      'Shown only when the connected Mac or PC has the Antigravity CLI (agy)';

  @override
  String get permissionAcceptEditsDescription => 'Auto-approve file edits';

  @override
  String get permissionPlanDescription =>
      'Analyze and plan before executing changes';

  @override
  String get permissionBypassDescription => 'Run without most approval prompts';

  @override
  String get executionDefaultDescription => 'Standard permission prompts';

  @override
  String get executionAcceptEditsDescription => 'Auto-approve file edits';

  @override
  String get executionFullAccessDescription =>
      'Run without most approval prompts';

  @override
  String get codexPlanModeDescription =>
      'Draft a plan first, then wait for approval before executing';

  @override
  String get sandboxRestrictedDescription =>
      'Run commands in restricted environment';

  @override
  String get sandboxNativeDescription => 'Run commands natively';

  @override
  String get sandboxNativeCautionDescription =>
      'Run commands natively (CAUTION)';

  @override
  String get sheetSubtitleApproval =>
      'Controls which actions require your approval';

  @override
  String get sheetSubtitleSandboxCodex =>
      'Sandbox is on by default for safety. Disabling allows full system access.';

  @override
  String get sheetSubtitleSandboxClaude =>
      'Claude runs natively by default. Enabling sandbox restricts access.';

  @override
  String get sheetSubtitleModel =>
      'Different models vary in speed, capability, and cost.';

  @override
  String get sheetSubtitleEffort =>
      'Higher effort produces more thorough analysis but takes longer.';

  @override
  String get claudeEffortLowDesc => 'Faster responses, less thorough';

  @override
  String get claudeEffortMediumDesc => 'Balanced speed and quality';

  @override
  String get claudeEffortHighDesc => 'More thorough analysis';

  @override
  String get claudeEffortXHighDesc => 'Extended reasoning for complex work';

  @override
  String get claudeEffortMaxDesc => 'Most thorough, slowest';

  @override
  String get claudeUltracodeDesc =>
      'Standing multi-agent workflows for every task. Uses many more tokens.';

  @override
  String get claudeUltracodeOn => 'On';

  @override
  String get claudeUltracodeOff => 'Off';

  @override
  String get reasoningEffortNoneDesc => 'No reasoning';

  @override
  String get reasoningEffortMinimalDesc => 'Fastest, least analysis';

  @override
  String get reasoningEffortLowDesc => 'Faster responses, less thorough';

  @override
  String get reasoningEffortMediumDesc => 'Balanced speed and quality';

  @override
  String get reasoningEffortHighDesc => 'More thorough analysis';

  @override
  String get reasoningEffortXhighDesc => 'Most thorough, slowest';

  @override
  String get reasoningEffortMaxDesc =>
      'Maximum reasoning for the hardest problems';

  @override
  String get reasoningEffortUltraDesc =>
      'Maximum reasoning with automatic task delegation';

  @override
  String get reasoningEffortModelSpecificDesc =>
      'Model-specific reasoning level';

  @override
  String get changePermissionModeTitle => 'Change Permission Mode';

  @override
  String changePermissionModeBody(String mode) {
    return 'Switching to $mode will restart the session. Your conversation will be preserved.';
  }

  @override
  String get changeExecutionModeTitle => 'Change Execution Mode';

  @override
  String changeExecutionModeBody(String mode) {
    return 'Switching to $mode will restart the session. Your conversation will be preserved.';
  }

  @override
  String get changeApprovalPolicyTitle => 'Change Approval Policy';

  @override
  String changeApprovalPolicyBody(String mode) {
    return 'Switching to $mode will restart the session. Your conversation will be preserved.';
  }

  @override
  String get codexApprovalUntrustedDescription =>
      'Auto-run only trusted commands; ask for everything else';

  @override
  String get codexApprovalOnRequestDescription =>
      'Ask only when the agent decides approval is needed';

  @override
  String get codexApprovalOnFailureDescription =>
      'Run without asking first; ask only when a command fails (Deprecated)';

  @override
  String get codexApprovalNeverDescription =>
      'Never ask for approval; failures are returned immediately';

  @override
  String get codexAutoReview => 'Auto Review';

  @override
  String get codexAutoReviewDescription =>
      'Let Codex review approval requests automatically';

  @override
  String get codexAutoReviewDisabledByPolicy =>
      'Disabled by your organization\'s Browser Use policy';

  @override
  String get codexAutoReviewUnavailableDescription =>
      'Unavailable when approvals are disabled';

  @override
  String get guardianApprovalTitle => 'Auto Review approved';

  @override
  String get guardianApprovalMediumRisk => 'Medium risk';

  @override
  String get guardianApprovalHighRisk => 'High risk';

  @override
  String get guardianApprovalDetails => 'Details';

  @override
  String get guardianApprovalHideDetails => 'Hide details';

  @override
  String guardianApprovalAuthorization(String authorization) {
    return 'Authorization: $authorization';
  }

  @override
  String get enablePlanModeTitle => 'Enable Plan Mode';

  @override
  String get disablePlanModeTitle => 'Disable Plan Mode';

  @override
  String get enablePlanModeBody =>
      'Enabling Plan Mode will restart the session. Your conversation will be preserved.';

  @override
  String get disablePlanModeBody =>
      'Disabling Plan Mode will restart the session. Your conversation will be preserved.';

  @override
  String get changeSandboxModeTitle => 'Change Sandbox Mode';

  @override
  String changeSandboxModeBody(String mode) {
    return 'Switching to $mode will restart the session. Your conversation will be preserved.';
  }

  @override
  String get messagePlaceholder => 'Message Claude...';

  @override
  String get codexMessagePlaceholder => 'Message Codex...';

  @override
  String get antigravityMessagePlaceholder => 'Message Antigravity...';

  @override
  String get queuedInputForReconnect => 'Queued for reconnect';

  @override
  String get queuedInputPendingDelivery => 'Pending delivery';

  @override
  String get queuedInputWaitingForUsageLimit =>
      'Waiting for usage limit · checking reset time';

  @override
  String queuedInputForUsageLimit(String time) {
    return 'Usage limit · scheduled for $time';
  }

  @override
  String get queuedInputForNextTurn => 'Queued for next turn';

  @override
  String get sessionCardQueuedInput => 'Queued';

  @override
  String queuedInputImageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '$count image',
    );
    return '$_temp0';
  }

  @override
  String get tooltipSteerQueuedMessage => 'Steer queued message';

  @override
  String get tooltipMoveQueuedMessageToInput => 'Move queued message to input';

  @override
  String get tooltipCancelQueuedMessage => 'Cancel queued message';

  @override
  String get reconnecting =>
      'The connection to your Mac or PC was interrupted. Reconnecting automatically...';

  @override
  String get reconnectingQueuedMessages =>
      'The connection to your Mac or PC was interrupted. Reconnecting automatically. Queued messages are kept.';

  @override
  String get disconnectedMessagesQueued =>
      'Cannot reach your Mac or PC. Actions are saved on this device and sent after reconnecting.';

  @override
  String get sessionQueuedForReconnect => 'Session queued for reconnect';

  @override
  String get resumeAlreadyQueued => 'Resume is already queued';

  @override
  String get resumeQueuedForReconnect => 'Resume queued for reconnect';

  @override
  String get pendingActionWillCreateOnReconnect =>
      'Will be created after reconnecting';

  @override
  String get pendingActionWillResumeOnReconnect =>
      'Will resume after reconnecting';

  @override
  String get pendingActionStatus => 'Pending';

  @override
  String get pendingActionProcessingStatus => 'Restoring';

  @override
  String get pendingActionProcessingStartStatus => 'Preparing';

  @override
  String get pendingActionProcessingStartDescription =>
      'Preparing the session on your Mac or PC';

  @override
  String get pendingActionProcessingResumeDescription =>
      'Sessions with many images may take longer';

  @override
  String get pendingActionProcessingStartTitle => 'Creating new session';

  @override
  String get pendingActionProcessingResumeTitle => 'Loading session history';

  @override
  String get tooltipCancelPendingAction => 'Cancel pending action';

  @override
  String get queuedLocally => 'Queued locally';

  @override
  String get processingOnBridge => 'Processing on your Mac or PC';

  @override
  String get offlinePendingNewSessionTitle => 'New session pending';

  @override
  String get offlinePendingResumeTitle => 'Resume pending';

  @override
  String diffLines(int count) {
    return '$count diff lines';
  }

  @override
  String changedLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changed lines',
      one: '$count changed line',
    );
    return '$_temp0';
  }

  @override
  String hunkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hunks',
      one: '$count hunk',
    );
    return '$_temp0';
  }

  @override
  String fileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '$count file',
    );
    return '$_temp0';
  }

  @override
  String get tapInterruptHoldStop => 'Tap: interrupt, Hold: stop';

  @override
  String get rewind => 'Rewind';

  @override
  String get rewindToHere => 'Rewind to here';

  @override
  String get editMessage => 'Edit message';

  @override
  String get restoreFilesToHere => 'Restore files to this point';

  @override
  String get copyMessage => 'Copy message';

  @override
  String get rewindModeConversationAndCode => 'Restore conversation & code';

  @override
  String get rewindModeConversationOnly => 'Restore conversation only';

  @override
  String get rewindModeCodeOnly => 'Restore code only';

  @override
  String get rewindConfirmTitle => 'Confirm Rewind';

  @override
  String rewindConfirmBody(Object mode) {
    return 'Mode: $mode\n\nThis action cannot be undone. Proceed?';
  }

  @override
  String get rewindCannotRewindFiles => 'Cannot rewind files';

  @override
  String get codexRewindConfirmTitle => 'Rewind conversation?';

  @override
  String get codexRewindConfirmBody =>
      'Restore the chat to just before this message and put the message back in the composer. File changes stay untouched.';

  @override
  String get fork => 'Fork';

  @override
  String get forkConversation => 'Fork conversation';

  @override
  String get forkConversationTitle => 'Fork conversation?';

  @override
  String get forkConversationBody =>
      'Create a new session from this response. The current session will remain unchanged.';

  @override
  String get forkTargetNotFound => 'Cannot find a user turn to fork from';

  @override
  String get tapToRetry => 'Tap to retry';

  @override
  String diffSummaryAddedRemoved(int added, int removed) {
    return '+$added/-$removed lines';
  }

  @override
  String lineCountSummary(int count) {
    return '$count lines';
  }

  @override
  String get toolResult => 'Tool Result';

  @override
  String get answered => 'Answered';

  @override
  String agentIsAsking(Object agent) {
    return '$agent is asking';
  }

  @override
  String get submitAllAnswers => 'Submit All Answers';

  @override
  String submitWithCount(int count) {
    return 'Submit ($count selected)';
  }

  @override
  String get selectOptionsToSubmit => 'Select options to submit';

  @override
  String get typeYourAnswer => 'Type your answer...';

  @override
  String get orTypeCustomAnswer => 'Or type a custom answer...';

  @override
  String get otherAnswer => 'Other answer...';

  @override
  String get questionLabel => 'Question';

  @override
  String get answerHidden => 'Hidden for privacy';

  @override
  String get selectAllThatApply => 'Select all that apply';

  @override
  String get noScreenshotsYet => 'No screenshots yet';

  @override
  String get screenshotButtonHint =>
      'Use the screenshot button in the chat toolbar to capture screenshots.';

  @override
  String get screenshotsWillAppearHere =>
      'Screenshots from Claude sessions will appear here.';

  @override
  String allWithCount(int count) {
    return 'All ($count)';
  }

  @override
  String get noImages => 'No images';

  @override
  String get failedToDeleteImage => 'Failed to delete image';

  @override
  String get failedToDownloadImage => 'Failed to download image';

  @override
  String get failedToShareImage => 'Failed to share image';

  @override
  String get deleteScreenshot => 'Delete screenshot?';

  @override
  String get cannotBeUndone => 'This action cannot be undone.';

  @override
  String get changes => 'Changes';

  @override
  String get refresh => 'Refresh';

  @override
  String get diffCompareSideBySide => 'Side by Side';

  @override
  String get diffCompareSlider => 'Slider';

  @override
  String get diffCompareOverlay => 'Overlay';

  @override
  String get diffCompareToggle => 'Toggle';

  @override
  String get diffBefore => 'Before';

  @override
  String get diffAfter => 'After';

  @override
  String get diffNewFile => 'New file';

  @override
  String get diffDeleted => 'Deleted';

  @override
  String get diffNoImage => 'No image';

  @override
  String get noChanges => 'No changes';

  @override
  String get showAll => 'Show all';

  @override
  String get setupGuideTitle => 'Setup Guide';

  @override
  String get guideAboutTitle => 'Your agents,\nright in your pocket.';

  @override
  String get guideAboutDescription =>
      'Chat, approve steps, and review diffs for Codex, Claude, and Antigravity running on your own Mac or PC.';

  @override
  String get guideAboutSdkNoteTitle => 'About Claude Agent SDK';

  @override
  String get guideAboutSdkNoteBody =>
      'It is the library version of Claude Code. It can share history and project config files such as .claude and CLAUDE.md, and the approval flow feels mostly the same.';

  @override
  String get guideAboutDiagramTitle => 'How it works';

  @override
  String get guideAboutDiagramPhone => 'This device';

  @override
  String get guideAboutDiagramBridge => 'Bridge Server';

  @override
  String get guideAboutDiagramClaude => 'Codex · Claude\nAntigravity';

  @override
  String get guideAboutDiagramCaption =>
      'Your code and config stay on your own Mac or PC. The Bridge connects Sozoro to your local agents.';

  @override
  String get guideBridgeTitle => 'Start the Bridge\non your Mac or PC';

  @override
  String get guideBridgeDescription =>
      'Start the Bridge in a terminal on your Mac or PC, then connect from this app or your phone.';

  @override
  String get guideBridgePrerequisites => 'Prerequisites';

  @override
  String get guideBridgePrereq1 => 'Mac / PC with Node.js 22.19+ installed';

  @override
  String get guideBridgePrereq2 =>
      'For Claude, set ANTHROPIC_API_KEY or BRIDGE_ALLOW_CLAUDE_OAUTH=1';

  @override
  String get guideBridgePrereq3 =>
      'For Codex or Antigravity, complete CLI authentication';

  @override
  String get guideBridgeStep1 => 'Run with npx (recommended)';

  @override
  String get guideBridgeStep1Command => 'npx --yes sozoro-bridge@latest';

  @override
  String get guideBridgeStep2 => 'Or install globally';

  @override
  String get guideBridgeStep2Command =>
      'npm install -g sozoro-bridge\nsozoro-bridge';

  @override
  String get guideBridgeQrNote =>
      'A QR code and connection URL will appear in the terminal when started';

  @override
  String get guideConnectionTitle => 'Connect';

  @override
  String get guideConnectionDescription =>
      'Once the Bridge is running, scan its QR code to connect in seconds.';

  @override
  String get guideConnectionQr => 'QR Code Scan';

  @override
  String get guideConnectionQrDescription =>
      'Scan the QR code from the macOS app or terminal — both the URL and API key are filled in automatically.';

  @override
  String get guideConnectionManual => 'Manual Entry / SSH';

  @override
  String get guideConnectionManualDescription =>
      'Enter ws://<host>:8765 and your API key manually, or configure SSH to start the Bridge remotely.';

  @override
  String get guideConnectionRecommended => 'Recommended';

  @override
  String get guideTailscaleTitle => 'Remote Access';

  @override
  String get guideTailscaleDescription =>
      'To use from outside your home, Tailscale (a VPN) enables secure remote connections.';

  @override
  String get guideTailscaleStep1 =>
      'Install Tailscale on both your Mac / PC and phone';

  @override
  String get guideTailscaleStep2 => 'Log in with the same account';

  @override
  String get guideTailscaleStep3 =>
      'Connect using the Tailscale IP (ws://100.x.x.x:8765) or its QR code';

  @override
  String get guideTailscaleWebsite => 'Tailscale Website';

  @override
  String get guideTailscaleWebsiteHint =>
      'Visit the official site for detailed setup instructions.';

  @override
  String get guideLaunchdTitle => 'Auto-start Setup';

  @override
  String get guideLaunchdDescription =>
      'If starting the Bridge by hand each time is a chore, you can have it start when your Mac or PC starts.';

  @override
  String get guideLaunchdCommand => 'Setup Command';

  @override
  String get guideLaunchdCommandValue => 'npx --yes sozoro-bridge@1 setup';

  @override
  String get guideLaunchdRecommendation =>
      'We recommend verifying with manual startup first, then registering as a service once stable.';

  @override
  String get guideAutostartMacDescription =>
      'Registers with launchd. Shell environment (nvm, Homebrew, etc.) is inherited automatically.';

  @override
  String get guideAutostartLinuxDescription =>
      'Creates a systemd user service. Works with Raspberry Pi and other Linux hosts.';

  @override
  String get guideReadyTitle => 'All Set!';

  @override
  String get guideReadyDescription =>
      'Start the Bridge on your Mac or PC, then scan the QR code to start your first session. Not at your computer yet? You can also try Demo Mode.';

  @override
  String get guideReadyStart => 'Let\'s Get Started';

  @override
  String get guideReadyHint =>
      'You can revisit this guide anytime from Settings';

  @override
  String get creatingSession => 'Creating session...';

  @override
  String get resolvingLinkedSession => 'Finding session...';

  @override
  String get resumingLinkedSession => 'Resuming session...';

  @override
  String get sessionUnavailableTitle => 'Session unavailable';

  @override
  String get sessionUnavailableDescription =>
      'This session is not available on the connected Mac or PC. Open it from recent sessions.';

  @override
  String get openRecentSessions => 'Open Recent Sessions';

  @override
  String get copyForAgent => 'Copy for Agent';

  @override
  String get messageHistory => 'Message History';

  @override
  String get viewChanges => 'View Changes';

  @override
  String get screenshot => 'Screenshot';

  @override
  String get debug => 'Debug';

  @override
  String get logs => 'Logs';

  @override
  String get viewApplicationLogs => 'View application logs';

  @override
  String get mockPreview => 'Mock Preview';

  @override
  String get viewMockChatScenarios => 'View mock chat scenarios';

  @override
  String get promptHistory => 'Prompt History';

  @override
  String get frequent => 'Frequent';

  @override
  String get recent => 'Recent';

  @override
  String get searchHint => 'Search...';

  @override
  String get noMatchingPrompts => 'No matching prompts';

  @override
  String get noPromptHistoryYet => 'No prompt history yet';

  @override
  String get promptHistoryFilters => 'Filters';

  @override
  String get promptHistoryFilterThisDevice => 'Used on this device';

  @override
  String get promptHistoryFilterThisProject => 'Open project';

  @override
  String get promptHistoryFilterThisBridge => 'Connected Mac or PC';

  @override
  String get promptHistoryFilterFavorites => 'Favorites';

  @override
  String get promptHistoryFilterCommands => 'Commands and skills';

  @override
  String get promptHistoryOpenProjectEmptyHint =>
      'Open project filtering only works for history recorded by the newer app.';

  @override
  String get promptHistorySectionTitle => 'Prompt History';

  @override
  String get promptHistorySyncTitle => 'Sync prompt history';

  @override
  String get promptHistoryNotSyncedYet => 'Not synced yet';

  @override
  String promptHistoryLatestSync(String time) {
    return 'Last sync: $time';
  }

  @override
  String promptHistorySyncedBridges(int count) {
    return 'Synced Macs and PCs: $count';
  }

  @override
  String promptHistorySyncSummaryWithFailures(int synced, int failed) {
    return '$synced synced, $failed failed';
  }

  @override
  String promptHistoryBridgeId(String id) {
    return 'Bridge ID: $id';
  }

  @override
  String promptHistoryOtherBridgeRegistrations(String registrations) {
    return 'Other registrations: $registrations';
  }

  @override
  String get promptHistoryNoSyncTime => 'No sync time';

  @override
  String get approvalQueue => 'Approval Queue';

  @override
  String get resetQueue => 'Reset queue';

  @override
  String get swipeSkip => 'SKIP';

  @override
  String get swipeSend => 'SEND';

  @override
  String get swipeDismiss => 'DISMISS';

  @override
  String get swipeApprove => 'APPROVE';

  @override
  String get swipeReject => 'REJECT';

  @override
  String get allClear => 'All Clear!';

  @override
  String itemsProcessed(int count) {
    return '$count items processed';
  }

  @override
  String bestStreak(int count) {
    return 'Best streak: $count';
  }

  @override
  String get tryAgain => 'Try Again';

  @override
  String get waitingForTasks => 'Waiting for tasks';

  @override
  String get agentReadyForPrompt => 'The agent is ready for your next prompt.';

  @override
  String get backToSessions => 'Back to Sessions';

  @override
  String get working => 'Working...';

  @override
  String get waitingForApprovalRequests =>
      'Waiting for approval requests from the agent.';

  @override
  String get noActiveSessions => 'No active sessions';

  @override
  String get startSessionToBegin =>
      'Start a session to begin receiving approval requests.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsCategoryConnection => 'Connection';

  @override
  String get settingsCategoryAppearance => 'Appearance';

  @override
  String get settingsCategoryInput => 'Chat';

  @override
  String get settingsCategoryAgents => 'Agents';

  @override
  String get settingsCategoryGit => 'Git & Diff';

  @override
  String get settingsCategoryNotifications => 'Notifications';

  @override
  String get settingsCategoryUsage => 'Usage';

  @override
  String get settingsCategoryUsageSummary => 'Claude and Codex plan limits';

  @override
  String get settingsCategorySupport => 'Support & Share';

  @override
  String get settingsCategorySupportSummary =>
      'Supporter, reviews, and sharing';

  @override
  String get settingsCategoryAbout => 'About';

  @override
  String get settingsCategoryAboutSummary => 'Version, changelog, and licenses';

  @override
  String get settingsGroupDisplay => 'Display';

  @override
  String get settingsGroupCode => 'Code';

  @override
  String get settingsGroupSending => 'Sending messages';

  @override
  String get settingsGroupAttachments => 'Attachments';

  @override
  String get settingsGroupPerformance => 'Performance';

  @override
  String get settingsGroupSessions => 'Sessions';

  @override
  String get settingsGroupFilesAndApps => 'Files & apps';

  @override
  String get settingsGroupDiffView => 'Diff view';

  @override
  String get settingsEnabledAgents => 'Enabled agents';

  @override
  String get settingsBridgeMachine => 'Connected Mac or PC';

  @override
  String get settingsNotConnected => 'Not connected';

  @override
  String get settingsStatusOnline => 'Online';

  @override
  String get settingsStatusOffline => 'Offline';

  @override
  String get settingsStatusChecking => 'Checking';

  @override
  String get settingsStatusDisconnectedTitle => 'Not connected to a Mac or PC';

  @override
  String get settingsStatusDisconnectedBody =>
      'Connect to a Mac or PC to see its status and usage here.';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String get settingsSearchNoResults => 'No matching settings';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsOff => 'Off';

  @override
  String get sectionGeneral => 'GENERAL';

  @override
  String get sectionConnectionAccounts => 'Connection & Accounts';

  @override
  String get sectionNotifications => 'Notifications';

  @override
  String get sectionSupport => 'Support';

  @override
  String get sectionEditor => 'EDITOR';

  @override
  String get textDensity => 'Text density';

  @override
  String get textDensityDescription =>
      'Multiplies the system text size by this app scale. 100% keeps the OS setting unchanged.';

  @override
  String get multiPaneBreakpoint => 'Split view width';

  @override
  String multiPaneBreakpointDescription(int threePaneWidth) {
    return 'When the window is at least this wide, the session list and conversation appear side by side. Below ${threePaneWidth}pt, an opened tool takes the list\'s place.';
  }

  @override
  String multiPaneBreakpointCurrentSplit(int width) {
    return 'Current width ${width}pt · Split view';
  }

  @override
  String multiPaneBreakpointCurrentSingle(int width) {
    return 'Current width ${width}pt · Single view';
  }

  @override
  String multiPaneBreakpointMatchCurrent(int width) {
    return 'Split at current width (${width}pt)';
  }

  @override
  String multiPaneBreakpointReset(int width) {
    return 'Reset to default (${width}pt)';
  }

  @override
  String get codeFontSize => 'Code font size';

  @override
  String get codeFontFamily => 'Code font';

  @override
  String get codeFontPreview => 'Preview';

  @override
  String get indentSize => 'Indent size';

  @override
  String get indentSizeSubtitle => 'Number of spaces for list indentation';

  @override
  String get gitDiffInteractionMode => 'Git diff gestures';

  @override
  String get gitDiffQuickActions => 'Quick actions';

  @override
  String get gitDiffQuickActionsDescription =>
      'One-finger horizontal swipes stage, unstage, or revert hunks. Long lines wrap.';

  @override
  String get gitDiffScrollFirst => 'Scroll first';

  @override
  String get gitDiffScrollFirstDescription =>
      'Long lines stay unwrapped for hunk-level horizontal scrolling. Use long press menus or the bottom buttons for Git actions.';

  @override
  String get imagePasteShortcut => 'Image paste shortcut';

  @override
  String get imagePasteShortcutCtrlV => 'Ctrl+V';

  @override
  String get imagePasteShortcutCtrlVDescription =>
      'Recommended on macOS. Keeps Cmd+V for normal paste and dictation tools.';

  @override
  String get imagePasteShortcutCommandV => 'Cmd+V';

  @override
  String get imagePasteShortcutCommandVDescription =>
      'May conflict with dictation apps, clipboard managers, and text expanders.';

  @override
  String get gitDiffFocusAutoLandscape => 'Rotate diff focus mode to landscape';

  @override
  String get gitDiffFocusAutoLandscapeDescription =>
      'On mobile layouts, entering diff focus mode locks the screen to landscape. Exiting focus mode restores normal rotation.';

  @override
  String get remoteGitStatusBadge =>
      'Show a subtle badge for unsynced Git commits';

  @override
  String get remoteGitStatusBadgeDescription =>
      'Shows a lighter badge on the session Git button when the current branch can push or pull after fetch.';

  @override
  String get sectionAbout => 'ABOUT';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get logoStyleTitle => 'Logo';

  @override
  String get logoStyleDescription =>
      'How the logo in the list headers is drawn.';

  @override
  String get logoStyleStandard => 'Standard';

  @override
  String get logoStyleThemeColor => 'Theme colors';

  @override
  String get logoStyleMono => 'Single color';

  @override
  String get appIconTitle => 'App Icon';

  @override
  String get appIconMonthlySupporterPerk => 'This is a Monthly Supporter perk.';

  @override
  String appIconSettingsSubtitle(String device) {
    return 'Change the icon on your $device Home Screen.';
  }

  @override
  String get appIconSupporterDialogTitle => 'Monthly Supporter Perk';

  @override
  String get appIconSupporterSectionLabel => 'Monthly Supporter Perk';

  @override
  String get appIconPickerTitle => 'Choose app icon';

  @override
  String get appIconPickerSubtitle =>
      'Pick the icon shown on your home screen.';

  @override
  String get appIconOptionDefaultTitle => 'Dark · Glow';

  @override
  String get appIconOptionLightThemeTitle => 'Light · Theme colors';

  @override
  String get appIconOptionDarkThemeTitle => 'Dark · Theme colors';

  @override
  String get appIconOptionLightMonoTitle => 'Light · Single color';

  @override
  String get appIconOptionDarkMonoTitle => 'Dark · Single color';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System Default';

  @override
  String get voiceInput => 'Voice Input';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get pushNotificationsSubtitle =>
      'Get notifications for the sessions on your Mac or PC';

  @override
  String get pushNotificationsUnavailable => 'Available after Firebase setup';

  @override
  String get version => 'Version';

  @override
  String get loading => 'Loading...';

  @override
  String get loadingSessions => 'Loading sessions...';

  @override
  String get setupGuideSubtitle => 'New here? Start with this';

  @override
  String get openSourceLicenses => 'Open Source Licenses';

  @override
  String get githubRepository => 'GitHub Repository';

  @override
  String get changelog => 'Changelog';

  @override
  String get changelogTitle => 'Changelog';

  @override
  String get showAllMain => 'Show all (main)';

  @override
  String get changelogFetchError => 'Failed to load changelog';

  @override
  String get fcmBridgeNotInitialized => 'Bridge not initialized';

  @override
  String get fcmTokenFailed => 'Failed to get FCM token';

  @override
  String get fcmRegistrationFailed => 'Failed to register for notifications';

  @override
  String get fcmEnabled => 'Notifications enabled';

  @override
  String get fcmEnabledPending =>
      'Notifications will be registered after reconnecting';

  @override
  String get fcmDisabled => 'Notifications disabled';

  @override
  String get fcmDisabledPending =>
      'Notifications will be unregistered after reconnecting';

  @override
  String get pushPrivacyMode => 'Privacy mode';

  @override
  String get pushPrivacyModeSubtitle =>
      'Hide project names and content from notifications';

  @override
  String get updateNotificationLanguage => 'Update notification language';

  @override
  String get notificationLanguageUpdated => 'Notification language updated';

  @override
  String get defaultNotRecommended => 'Default (not recommended)';

  @override
  String get imageAttached => 'Image attached';

  @override
  String get usageConnectToView => 'Connect to a Mac or PC to view usage';

  @override
  String get usageFetchFailed => 'Failed to fetch';

  @override
  String get usageFiveHour => '5 hours';

  @override
  String get usageSevenDay => '7 days';

  @override
  String get settingsUsageSectionTitle => 'Usage';

  @override
  String get settingsUsageNoData => 'No usage data found.';

  @override
  String get settingsUsageAllHidden => 'All usage items are hidden.';

  @override
  String get usageVisibilityTitle => 'Visible usage items';

  @override
  String get usageVisibilityDescription =>
      'Choose which tools and quota groups appear in the session list and settings.';

  @override
  String get usageVisibilityButtonTooltip => 'Configure visible usage';

  @override
  String get usageSummaryItemsTitle => 'Session list usage items';

  @override
  String get usageSummaryItemsDescription =>
      'Choose which limits appear in the session list header. Tools follow the order of the new session sheet.';

  @override
  String get usageSummaryPreviewLabel => 'Preview';

  @override
  String get usageSummaryItemsReset => 'Reset';

  @override
  String get usageSummarySmartTitle => 'Smart display';

  @override
  String get usageSummarySmartDescription =>
      'Shows only 1w for a tool whose weekly limit is used up.';

  @override
  String get usageDisplayModeRemaining => 'Remaining';

  @override
  String get usageDisplayModeUsed => 'Used';

  @override
  String get usageOpenSettingsHint => 'Open usage details';

  @override
  String get usagePaceOnTrack => 'On pace';

  @override
  String get usagePaceSlightlyAhead => 'Slightly fast';

  @override
  String get usagePaceAhead => 'Fast';

  @override
  String get usagePaceFarAhead => 'Very fast';

  @override
  String get usagePaceSlightlyBehind => 'Slightly under pace';

  @override
  String get usagePaceBehind => 'Plenty of headroom';

  @override
  String get usagePaceFarBehind => 'Lots of headroom';

  @override
  String usagePaceExpected(int percent) {
    return 'Expected $percent% used';
  }

  @override
  String get usagePaceWillLast => 'On track to last until reset';

  @override
  String usagePaceRunsOutIn(String duration) {
    return 'Projected to reach the limit in about $duration';
  }

  @override
  String get usagePaceAtLimit => 'Limit reached';

  @override
  String usageCompactResetIn(String duration) {
    return 'Resets in $duration';
  }

  @override
  String usageCompactRunsOutIn(String duration) {
    return 'limit in $duration';
  }

  @override
  String get settingsNewSessionTabs => 'New Session Tabs';

  @override
  String get settingsNewSessionTabsDescription =>
      'Change the order of the AI tools offered for new sessions.';

  @override
  String get showHiddenDirectories => 'Show Hidden Folders';

  @override
  String get showHiddenDirectoriesSubtitle =>
      'Include folders beginning with . when choosing a folder for a new session.';

  @override
  String get bridgeStatusLocal => 'Connected on this device';

  @override
  String get bridgeStatusLan => 'Connected over LAN';

  @override
  String get bridgeStatusTailscale => 'Connected over Tailscale';

  @override
  String get bridgeStatusSsh => 'Connected over SSH';

  @override
  String get bridgeStatusConnected => 'Connected';

  @override
  String get bridgeStatusReconnecting => 'Reconnecting…';

  @override
  String get showBridgeNameInSessionList => 'Show the Mac or PC name';

  @override
  String get showBridgeNameInSessionListSubtitle =>
      'Show the name of the connected Mac or PC in the session list header.';

  @override
  String get prioritizePinnedRunningSessions => 'Pinned running sessions first';

  @override
  String get prioritizePinnedRunningSessionsSubtitle =>
      'Move pinned sessions and sessions of pinned projects to the top of the running sessions list. When off, pinning does not change their order.';

  @override
  String get autoRenameCodexSessions => 'Auto Rename (Codex)';

  @override
  String get autoRenameCodexSessionsSubtitle =>
      'Name Codex sessions automatically after the first agent response';

  @override
  String get showExtendedCodexEfforts => 'Max / Ultra in Effort slider';

  @override
  String get showExtendedCodexEffortsSubtitle =>
      'Show Max and Ultra on the slider when supported by the selected Codex model';

  @override
  String get autoRenameClaudeSessions => 'Auto Rename (Claude)';

  @override
  String get autoRenameClaudeSessionsSubtitle =>
      'Name Claude sessions automatically after the first agent response. Uses an additional Claude request when API key billing is active.';

  @override
  String get newSessionTabCodex => 'Codex';

  @override
  String get newSessionTabClaudeCode => 'Claude';

  @override
  String usageResetAt(String time) {
    return 'Reset: $time';
  }

  @override
  String get usageAlreadyReset => 'Already reset';

  @override
  String attachedImages(int count) {
    return 'Attached Images ($count)';
  }

  @override
  String get attachedImagesNoCount => 'Attached Images';

  @override
  String get failedToFetchImages => 'Could not fetch images';

  @override
  String get responseTimedOut => 'Response timed out';

  @override
  String failedToFetchImagesWithError(String error) {
    return 'Failed to fetch images: $error';
  }

  @override
  String get retry => 'Retry';

  @override
  String get codexWriterConflictGuidance =>
      'Close Codex Desktop or the Codex App, then try again.';

  @override
  String resumePathNotAllowed(String path) {
    return '\"$path\" is outside the folders this Bridge allows. Add it to BRIDGE_ALLOWED_DIRS (comma-separated) and restart the Bridge.';
  }

  @override
  String get clipboardNotAvailable => 'Cannot access clipboard';

  @override
  String get failedToLoadImage => 'Failed to load image';

  @override
  String get generatedImagePromptLabel => 'Prompt';

  @override
  String get generatedImageDetailsLabel => 'Details';

  @override
  String get generatedImageHideDetailsLabel => 'Hide details';

  @override
  String get generatedImageStatusLabel => 'Status';

  @override
  String get generatedImageSavedPathLabel => 'Saved file';

  @override
  String get previousImage => 'Previous image';

  @override
  String get nextImage => 'Next image';

  @override
  String generatedImagePositionLabel(int current, int total) {
    return 'Generated image $current of $total';
  }

  @override
  String get noImageInClipboard => 'No image in clipboard';

  @override
  String get failedToReadClipboard => 'Failed to read clipboard';

  @override
  String imageLimitReached(int max) {
    return 'Maximum $max images allowed';
  }

  @override
  String imageLimitTruncated(int max, int dropped) {
    return 'Only first $max images attached ($dropped dropped)';
  }

  @override
  String get selectFromGallery => 'Select from Gallery';

  @override
  String get pasteFromClipboard => 'Paste from Clipboard';

  @override
  String get pasteImage => 'Paste Image';

  @override
  String get voiceInputLanguage => 'Voice Input Language';

  @override
  String get hideVoiceInput => 'Hide voice input button';

  @override
  String get hideVoiceInputSubtitle =>
      'Useful when using a third-party voice input keyboard';

  @override
  String get openGalleryDirectly => 'Open gallery directly from image button';

  @override
  String get openGalleryDirectlySubtitle =>
      'Select images immediately. Long press to open the attachment menu';

  @override
  String get archive => 'Archive';

  @override
  String get archiveConfirm => 'Archive this session?';

  @override
  String get archiveConfirmMessage =>
      'This session will be hidden from the list. You can still access it from Claude Code.';

  @override
  String get sessionArchived => 'Session archived';

  @override
  String get archiveFailed => 'Failed to archive session';

  @override
  String archiveFailedWithError(String error) {
    return 'Failed to archive session: $error';
  }

  @override
  String get noRecentSessions => 'No recent sessions';

  @override
  String get noSessionsMatchFilters => 'No sessions match the current filters';

  @override
  String get adjustFiltersAndSearch => 'Try changing filters or search terms';

  @override
  String get tooltipDisplayMode => 'Change which message is shown on cards';

  @override
  String get tooltipProviderFilter => 'Filter by AI tool';

  @override
  String get tooltipProjectFilter => 'Filter by project';

  @override
  String get tooltipNamedOnly => 'Only sessions you\'ve named';

  @override
  String get tooltipIndent => 'Increase indent';

  @override
  String get tooltipDedent => 'Decrease indent';

  @override
  String get tooltipSlashCommand => 'Insert command or skill';

  @override
  String get tooltipMention => 'Mention file or plugin';

  @override
  String get tooltipDollarMention => 'Insert skill or app';

  @override
  String get tooltipSkill => 'Insert skill';

  @override
  String get tooltipPermissionMode => 'Permission mode';

  @override
  String get tooltipAttachImage => 'Attach image';

  @override
  String get promptHistorySearchHint => 'Search history';

  @override
  String get promptHistoryNoSearchResults => 'No matching prompts';

  @override
  String get promptHistoryKeyboardHint =>
      '↑↓ to select · Enter to insert · Esc to close';

  @override
  String get optionPaletteKeyboardHint =>
      'Number key to pick · ↑↓ to select · Enter to confirm · Esc to close';

  @override
  String get shortcutRecallPrompt => 'Recall earlier prompts (empty input)';

  @override
  String get tooltipPromptHistory => 'Open prompt history';

  @override
  String get tooltipVoiceInput => 'Start voice input';

  @override
  String get tooltipStopRecording => 'Stop recording';

  @override
  String get voiceInputUnavailable =>
      'Voice input is unavailable. Allow microphone and speech recognition access in Settings.';

  @override
  String get tooltipSendMessage => 'Send message';

  @override
  String get tooltipRemoveImage => 'Remove image';

  @override
  String get tooltipClearDiff => 'Clear diff selection';

  @override
  String get showMore => 'Show more';

  @override
  String get showLess => 'Show less';

  @override
  String get authErrorTitle => 'Claude login required';

  @override
  String get authErrorBody =>
      'Claude needs to sign in again on your Mac or PC.';

  @override
  String get authErrorPrimaryCommandLabel => 'Step 1';

  @override
  String get authErrorSecondaryCommandLabel => 'Step 2';

  @override
  String get authErrorAlternativeLabel => 'Shell alternative';

  @override
  String get claudeOAuthOptInTitle =>
      'Subscription authentication requires opt-in';

  @override
  String get claudeOAuthOptInBody =>
      'Anthropic permits users to sign in to unmodified Claude Code on hosted platforms, but its Agent SDK guide still directs third-party products to API keys. Sozoro therefore keeps subscription authentication off by default.';

  @override
  String get claudeOAuthOptInHint =>
      'Review the details, then set it on the connected Mac or PC and restart. To avoid the uncertainty, you can use an API key:';

  @override
  String get authHelpTitle => 'Auth Troubleshooting';

  @override
  String get authHelpFetchError => 'Failed to load the troubleshooting guide';

  @override
  String get authHelpButton => 'View steps';

  @override
  String get authHelpLanguageJa => '日本語';

  @override
  String get authHelpLanguageEn => 'English';

  @override
  String get authHelpLanguageZhHans => 'Simplified Chinese';

  @override
  String get authHelpLanguageKo => '한국어';

  @override
  String get terminalApp => 'Terminal App';

  @override
  String get terminalAppSubtitle => 'Open projects in an external terminal app';

  @override
  String get terminalAppNone => 'Not configured';

  @override
  String get terminalAppCustom => 'Custom';

  @override
  String get terminalAppName => 'App Name';

  @override
  String get terminalUrlTemplate => 'URL Template';

  @override
  String get terminalUrlTemplateHint =>
      'Variables: host, user, port, project_path';

  @override
  String get terminalSshUser => 'SSH User';

  @override
  String get terminalSshUserHint =>
      'Uses the SSH user of the Mac or PC when empty';

  @override
  String get openInTerminal => 'Open in Terminal';

  @override
  String get terminalAppNotInstalled => 'Could not open terminal app';

  @override
  String get terminalAppExperimental => 'Preview';

  @override
  String get terminalAppExperimentalNote =>
      'This feature is in preview. Presets may not work with all apps or configurations. Contributions for new presets are welcome on GitHub!';

  @override
  String get sectionSpread => 'ENJOYING SOZORO?';

  @override
  String get spreadAppealMessage =>
      'Sozoro still has a small user base, and continued development is hard without more users. If you like it, a quick store rating or sharing it with someone would really help.';

  @override
  String get shareApp => 'Share with Friends';

  @override
  String get shareAppSubtitle => 'Tell your friends & colleagues';

  @override
  String shareText(String url) {
    return 'Sozoro: Claude & Codex\nControl your coding agent from your phone 📱\n#Sozoro\n$url';
  }

  @override
  String get starOnGithub => 'Star on GitHub';

  @override
  String get rateOnStore => 'Rate on App Store';

  @override
  String get rateOnStoreAndroid => 'Rate on Google Play';

  @override
  String get supporterTitle => 'Supporter';

  @override
  String get supporterMonthlyTitle => 'Supporter Monthly';

  @override
  String get supporterMonthlyPlusTitle => 'Supporter Monthly Plus';

  @override
  String get supporterSnackTitle => 'Snack Support';

  @override
  String get supporterCoffeeTitle => 'Buy Me a Drink';

  @override
  String get supporterLunchTitle => 'Buy Me Lunch';

  @override
  String get supporterStatusActive => 'Thanks for backing Sozoro.';

  @override
  String get supporterStatusInactive =>
      'Sozoro stays fully free. You can support ongoing development here.';

  @override
  String get supporterStatusLoading => 'Checking supporter status...';

  @override
  String get supportEntryInactiveTitle => 'Support';

  @override
  String get supportEntryInactiveSubtitle =>
      'If Sozoro has been useful, I\'d appreciate your support for ongoing development.';

  @override
  String get supportEntryOneTimeTitle => 'Thanks for your support';

  @override
  String get supportEntryOneTimeSubtitle => 'Thanks for supporting Sozoro.';

  @override
  String get supportEntryActiveTitle => 'Supporting';

  @override
  String supportEntryActiveSubtitle(String date) {
    return 'Thank you. You’ve been supporting Sozoro since $date.';
  }

  @override
  String get supporterMonthlyDescription =>
      'Ongoing support to keep the app improving.';

  @override
  String get supporterMonthlyPerkLabel => 'Includes alternate app icon perks';

  @override
  String get supporterSnackDescription =>
      'If you feel like buying me a snack, I\'d really appreciate the support.';

  @override
  String get supporterCoffeeDescription =>
      'If you feel like buying me a drink, I\'d really appreciate the support.';

  @override
  String get supporterLunchDescription =>
      'If you feel like buying me lunch, I\'d really appreciate the support.';

  @override
  String get supporterBuyButton => 'Support';

  @override
  String get supporterActiveButton => 'Active';

  @override
  String get supporterSubscribedButton => 'Subscribed';

  @override
  String get supporterRestoreButton => 'Restore';

  @override
  String get supporterRetryButton => 'Retry';

  @override
  String get supporterProductsUnavailable =>
      'No support options are currently available.';

  @override
  String get supporterRestoreNoticeTitle => 'About restore';

  @override
  String get supporterRestoreNoticeBody =>
      'Restore works with the same Apple ID or Google account. Supporter status does not carry between iOS and Android.';

  @override
  String get supporterSummaryTitle => 'Your support';

  @override
  String supporterSummarySinceChip(String date) {
    return 'Since $date';
  }

  @override
  String supporterSummaryStreakChip(String duration) {
    return 'Streak: $duration';
  }

  @override
  String supporterSummaryOneTimeCount(int count) {
    return 'One-time ×$count';
  }

  @override
  String supporterSummarySnackCount(int count) {
    return 'Snacks ×$count';
  }

  @override
  String supporterSummaryCoffeeCount(int count) {
    return 'Drinks ×$count';
  }

  @override
  String supporterSummaryLunchCount(int count) {
    return 'Lunch ×$count';
  }

  @override
  String get supporterSummaryLessThanMonth => '<1 month';

  @override
  String supporterSummaryDurationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get supporterSummarySinceLabel => 'Started';

  @override
  String get supporterSummaryStreakLabel => 'Active for';

  @override
  String get supporterSummaryOngoingLabel => 'Supporting';

  @override
  String get supporterSummarySupportPeriodLabel => 'Support period';

  @override
  String get supporterImpactTitle => 'What support helps make possible';

  @override
  String get supporterImpactBody =>
      'If you like Sozoro, I\'d really appreciate your support for ongoing development. The app will continue as free OSS.';

  @override
  String get supporterImpactAiTitle => 'Development and operating costs';

  @override
  String get supporterImpactAiBody =>
      'AI usage, device checks, testing, and shipping all add recurring costs.';

  @override
  String get supporterImpactDevicesTitle => 'Devices and testing';

  @override
  String get supporterImpactDevicesBody =>
      'Keeping the app reliable across phones, tablets, and platform updates.';

  @override
  String get supporterImpactMotivationTitle => 'Momentum to keep building';

  @override
  String get supporterImpactMotivationBody =>
      'Knowing the app is useful makes it much easier to keep shipping new features and improvements.';

  @override
  String get supporterPackagesTitle => 'Choose a way to support';

  @override
  String get supporterSubscriptionGroupTitle => 'Monthly support';

  @override
  String get supporterSubscriptionGroupBody =>
      'I\'d really appreciate ongoing support here.';

  @override
  String get supporterOneTimeGroupTitle => 'One-time support';

  @override
  String get supporterOneTimeGroupBody =>
      'If you feel like buying me lunch or a drink, I’d really appreciate the support.';

  @override
  String get supporterPurchaseInfoTitle => 'About purchases';

  @override
  String get supporterPurchaseInfoBody =>
      'Restore works with the same Apple ID or Google account. Supporter status does not carry between iOS and Android.';

  @override
  String get supporterPurchaseInfoLink => 'Learn more';

  @override
  String get supporterPrivacyPolicyLink => 'Privacy Policy';

  @override
  String get supporterTermsOfUseLink => 'Terms of Use (Apple Standard EULA)';

  @override
  String get supporterLearnMoreTitle => 'About purchases and support';

  @override
  String get supporterLearnMoreBody =>
      'Read why Sozoro stays free, how restore works, and what Supporter includes.';

  @override
  String get supporterOpenLinkFailed => 'Could not open the info page.';

  @override
  String get supporterPurchaseSuccess => 'Thanks for supporting Sozoro!';

  @override
  String get supporterPurchaseCancelled => 'Purchase cancelled.';

  @override
  String supporterPurchaseFailed(String message) {
    return 'Purchase failed: $message';
  }

  @override
  String get supporterRestoreSuccess => 'Purchases restored.';

  @override
  String supporterRestoreFailed(String message) {
    return 'Restore failed: $message';
  }

  @override
  String get gitDiscardAllChangesTitle => 'Discard all changes?';

  @override
  String get gitDiscardVisibleUnstagedChangesMessage =>
      'Discard all visible unstaged changes.';

  @override
  String get gitDiscardChangeTitle => 'Discard this change?';

  @override
  String get gitDiscardFileUnstagedChangesMessage =>
      'Discard all unstaged changes in this file.';

  @override
  String get gitDiscardHunkUnstagedChangesMessage =>
      'Discard unstaged changes in this hunk.';

  @override
  String get googleSearchSelectionAction => 'Search with Google';

  @override
  String get copyAsMarkdownSelectionAction => 'Copy as Markdown';

  @override
  String get approvalQuestionNotificationTitle => 'Question - Sozoro';

  @override
  String get approvalRequiredNotificationTitle => 'Approval Required - Sozoro';

  @override
  String get exitPlanModeNotificationBody =>
      'The generated plan needs your review';

  @override
  String get renderErrorFallback => 'This content couldn\'t be displayed.';

  @override
  String get localUrlTitle => 'Local URL behavior';

  @override
  String get localUrlOriginal => 'Open unchanged';

  @override
  String get localUrlReplace => 'Replace host and open';

  @override
  String get localUrlAsk => 'Choose before opening';

  @override
  String get localUrlHost => 'Replacement host';

  @override
  String get localUrlDescription =>
      'Applies to HTTP/HTTPS links using localhost, 127.0.0.1, or [::1] in agent messages. Saved per Bridge connection; message text stays unchanged.';

  @override
  String get localUrlHostHelp =>
      'Initially uses the Bridge connection IP address or hostname. Enter a host that this device can reach over Wi-Fi, Tailscale, or another network. URL ports and paths are preserved. The web server must also listen on an address reachable from that network.';

  @override
  String get localUrlInvalidHost =>
      'Enter only an IP address or hostname, without a scheme, port, or path. Enclose IPv6 addresses in [ ].';

  @override
  String get annotateImage => 'Draw on image';

  @override
  String get drawSketch => 'Draw a sketch';

  @override
  String get sketchTitle => 'Sketch';

  @override
  String get sketchApply => 'Apply';

  @override
  String get sketchAttach => 'Attach';

  @override
  String get sketchPen => 'Pen';

  @override
  String get sketchEraser => 'Eraser';

  @override
  String get sketchText => 'Text';

  @override
  String get sketchArrow => 'Arrow';

  @override
  String get sketchRectangle => 'Rectangle';

  @override
  String get sketchEllipse => 'Ellipse';

  @override
  String get sketchUndo => 'Undo';

  @override
  String get sketchRedo => 'Redo';

  @override
  String get sketchStrokeWidth => 'Stroke width';

  @override
  String get sketchColor => 'Color';

  @override
  String get sketchDiscardTitle => 'Discard changes?';

  @override
  String get sketchDiscardMessage => 'Your sketch changes will not be saved.';

  @override
  String get sketchDiscard => 'Discard';

  @override
  String get sketchKeepEditing => 'Keep editing';

  @override
  String get sketchExportFailed =>
      'Could not export the sketch. Please try again.';

  @override
  String get sketchLoadFailed =>
      'Could not open the sketch. Your attached image is unchanged.';

  @override
  String get sketchTextHint => 'Enter text';

  @override
  String get sketchAddText => 'Add text';

  @override
  String get sketchCancel => 'Cancel';

  @override
  String get tooltipEditSketch => 'Edit sketch';

  @override
  String get tooltipAttachmentOptions => 'Long press for attachment options';

  @override
  String get sketchSelect => 'Select';

  @override
  String get sketchDelete => 'Delete';

  @override
  String get filePreviewModelLoadFailed =>
      'Could not load the 3D model. Check that the GLB contains geometry and embedded resources.';

  @override
  String get filePreviewModelTooLarge =>
      '3D previews support GLB files up to 50 MB.';

  @override
  String get filePreviewModelGestures => 'Drag to rotate · Pinch to zoom';

  @override
  String get filePreviewModelReset => 'Reset view';

  @override
  String get filePreviewModelWarning =>
      'Some materials or features may not display accurately.';

  @override
  String get saveToPhotos => 'Save to Photos';

  @override
  String get savedToPhotos => 'Saved to Photos';

  @override
  String get saveToPhotosFailed =>
      'Could not save to Photos. The format may not be supported.';

  @override
  String get photosPermissionDenied =>
      'Allow adding photos in Settings to save images and videos.';

  @override
  String get saveToFile => 'Save to file';

  @override
  String get savedToFile => 'Saved';

  @override
  String get saveToFileFailed => 'Could not save the file.';

  @override
  String get browserTitle => 'Files';

  @override
  String get browserSearch => 'Search file names and paths';

  @override
  String get browserBack => 'Back';

  @override
  String get browserParent => 'Parent folder';

  @override
  String get browserClose => 'Close';

  @override
  String get browserAddToChat => 'Add to chat';

  @override
  String get browserRecent => 'Recently opened';

  @override
  String get browserEmpty => 'This folder is empty';

  @override
  String get browserNoResults => 'No matching files or folders';

  @override
  String get browserRetry => 'Retry';

  @override
  String get browserTimeout =>
      'The request timed out. Check the connection and retry.';

  @override
  String get browserIndexLimited =>
      'Search covers the loaded file index. Browse folders to see all entries.';

  @override
  String get browserLegacy =>
      'Update Bridge for complete folder contents. Showing indexed entries.';

  @override
  String get browserToggleList => 'Show or hide file list';

  @override
  String get browserRefresh => 'Refresh';

  @override
  String get browserNotAllowed =>
      'This folder is outside the allowed browsing area.';

  @override
  String get browserNotFound => 'This path no longer exists.';

  @override
  String get browserUnreadable => 'This folder cannot be read.';

  @override
  String get browserCopyPath => 'Copy path';

  @override
  String get browserNoRecent => 'Files you open will appear here.';

  @override
  String get finderReveal => 'Show in Finder';

  @override
  String get finderRevealLocalOnly =>
      'Could not verify that the Bridge is on this Mac. Check the connection and try again.';

  @override
  String get finderRevealUpdateBridge =>
      'Update the Bridge to show files in Finder.';

  @override
  String get finderRevealFailed =>
      'Could not show the file in Finder. Check the file and Bridge connection.';

  @override
  String get finderRevealNotAllowed =>
      'This location is outside the folders the Bridge allows. Add it to \"Folders allowed for viewing only\" in the Bridge settings to show it.';

  @override
  String get performanceModeBridgeUpdate =>
      'Update Bridge to reduce network traffic. This Bridge only supports hiding details on screen.';

  @override
  String get liteMode => 'Performance mode';

  @override
  String get liteModeDescription =>
      'Reduce tool history and work-in-progress images sent by Bridge. Keep generated images, attachments, and Explorer images.';

  @override
  String get chatDisplayMode => 'Display mode';

  @override
  String get standardMode => 'Standard';

  @override
  String get followDefaultMode => 'Use default setting';

  @override
  String get liteModeRunning => 'Running';

  @override
  String get liteModeWaiting => 'Waiting for approval or input';

  @override
  String get liteModeIdle => 'Idle';

  @override
  String get liteModeCompacting => 'Compacting conversation';

  @override
  String get liteModeStarting => 'Starting';

  @override
  String liteModeLastActivity(String elapsed) {
    return 'Received $elapsed ago';
  }

  @override
  String liteModeObserved(String elapsed) {
    return 'Observed $elapsed';
  }

  @override
  String get demoTry => 'Try without connecting';

  @override
  String get demoTitle => 'Try Sozoro';

  @override
  String get demoExit => 'Exit demo';

  @override
  String get demoRestart => 'Start again';

  @override
  String get demoDisclaimer =>
      'Offline demo · Sample responses. No AI usage or file changes.';

  @override
  String get demoWelcome =>
      'Send a request, approve or reject a change, then review the diff. No computer or account needed.';

  @override
  String get demoSuggestion => 'Make the welcome message friendlier';

  @override
  String get demoInputHint => 'Try a message';

  @override
  String get demoInputHelp =>
      'Any message starts the same sample workflow. It is not sent to AI.';

  @override
  String get demoSend => 'Send sample request';

  @override
  String get demoProposal =>
      'In this sample, I will change the greeting in lib/welcome.dart from “Hello” to “Hello, Pocket!”. Choose whether to allow the edit.';

  @override
  String get demoApprovalTitle => 'Allow this sample edit?';

  @override
  String get demoApprovalDetail =>
      'Edit · lib/welcome.dart\nOnly sample data will change.';

  @override
  String get demoReject => 'Reject';

  @override
  String get demoApprove => 'Allow once';

  @override
  String get demoCompleted =>
      'The sample edit is complete. Review the added and removed lines below. No real file was changed.';

  @override
  String get demoRejected =>
      'The edit was rejected. Nothing changed. You control tool actions.';

  @override
  String get demoDiffSummary => 'Sample diff · 1 addition, 1 deletion';

  @override
  String get demoFinish =>
      'Connect to your own Mac or PC to work on real projects with AI agents.';

  @override
  String get demoConnect => 'Set up my Mac or PC';

  @override
  String liteModeDurationSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String liteModeDurationMinutes(int minutes, int seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String liteModeDurationHours(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String liteModeDurationDays(int days, int hours) {
    return '${days}d ${hours}h';
  }

  @override
  String get mediaFeedbackComments => 'Media instructions';

  @override
  String get mediaFeedbackAtTime => 'Comment here';

  @override
  String get mediaFeedbackWhole => 'Overall';

  @override
  String get mediaFeedbackVideoHint => 'Instructions for this video…';

  @override
  String get mediaFeedbackImageHint => 'Instructions for this image…';

  @override
  String get mediaFeedbackDone => 'Done';

  @override
  String get mediaFeedbackSendHint =>
      'Saved automatically · Added when you send the chat';

  @override
  String get mediaFeedbackSendError =>
      'Could not attach media. Check your connection and image count (maximum 5). Your instructions are still saved.';

  @override
  String get mediaFeedbackSourceChanged =>
      'This media has changed since you commented. Check the content and timestamps.';

  @override
  String get mediaFeedbackConfirmSource => 'Use updated media';

  @override
  String diffCommentHint(String line) {
    return 'Comment on $line…';
  }

  @override
  String get diffCommentOutdated => 'Outdated — the commented lines changed';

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
  String get newProjectCreate => 'Create project';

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
  String get gitNoCommits => 'No commits yet';

  @override
  String get gitHistoryTitle => 'History';

  @override
  String get gitHistoryTooltip => 'Commit history';

  @override
  String get gitHistoryErrorTitle => 'Couldn\'t load history';

  @override
  String get gitHistoryErrorUnsupportedBody =>
      'This Bridge does not support commit history yet. Update Bridge to the latest version, then try again.';

  @override
  String get gitHistoryErrorTooLargeBody =>
      'This commit is too large to display.';

  @override
  String get gitHistoryCopyHash => 'Copy hash';

  @override
  String get sessionProject => 'Project';

  @override
  String get createProjectShort => 'Create';

  @override
  String get multiProjectShort => 'Multi';

  @override
  String get changeProjectLocation => 'Change';

  @override
  String get chooseExistingFolder => 'Choose an existing folder';

  @override
  String get defaultInputDelivery => 'Messages during a turn';

  @override
  String get defaultInputDeliverySubtitle =>
      'Default for the send button. Long-press send to use the other option.';

  @override
  String get skillTriggerStyle => 'Skill trigger';

  @override
  String get skillTriggerStyleSubtitle =>
      'Both / and \$ open skill suggestions. Sent messages are converted to / for Claude and \$ for Codex.';

  @override
  String get skillTriggerStyleBoth => 'Both';

  @override
  String get skillTriggerStyleSlash => 'Always /';

  @override
  String get skillTriggerStyleDollar => 'Always \$';

  @override
  String get inputDeliverySteer => 'Steer';

  @override
  String get inputDeliveryQueue => 'Queue';

  @override
  String get inputDeliverySteerDescription =>
      'Add to the current turn without stopping it';

  @override
  String get inputDeliveryQueueDescription =>
      'Send after the current turn finishes';

  @override
  String get sendAsSteer => 'Steer into current turn';

  @override
  String get sendAsQueue => 'Queue for next turn';

  @override
  String get backgroundTasksRunning => 'Running in background';

  @override
  String backgroundTasksMore(int count) {
    return '+$count more';
  }

  @override
  String sessionCardBackgroundTasks(int count) {
    return 'Background $count';
  }

  @override
  String get liteModeBackground => 'Background running';

  @override
  String sessionCardBackgroundAgents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents',
      one: '1 agent',
    );
    return '$_temp0';
  }

  @override
  String get backgroundTasksStop => 'Stop background tasks';

  @override
  String get recentFilterPinnedOnly => 'Pinned';

  @override
  String recentFilterProjectsSummary(String name, int count) {
    return '$name +$count';
  }

  @override
  String get recentFilterPeriod => 'Period';

  @override
  String get recentDateToday => 'Today';

  @override
  String get recentDateYesterday => 'Yesterday';

  @override
  String get recentDateDayBeforeYesterday => '2 days ago';

  @override
  String get recentDateLast7Days => 'Last 7 days';

  @override
  String get recentDateLast30Days => 'Last 30 days';

  @override
  String get recentDateCustom => 'Custom range…';

  @override
  String get recentDateAnyTime => 'Any time';

  @override
  String get recentFilterClear => 'Clear';

  @override
  String get recentAdvancedSearch => 'Advanced search';

  @override
  String recentAdvancedConditions(int count) {
    return 'Advanced $count';
  }

  @override
  String get recentDisplaySettings => 'Display settings';

  @override
  String get recentLayout => 'Layout';

  @override
  String get recentLayoutList => 'List';

  @override
  String get recentLayoutGrouped => 'By project';

  @override
  String get recentCardText => 'Card text';

  @override
  String get recentPinnedSection => 'Pinned';

  @override
  String get recentFavoriteProjects => 'Favorites';

  @override
  String get recentOtherProjects => 'Other projects';

  @override
  String get recentSelectFavorites => 'Select all favorites';

  @override
  String get recentNoFavoriteProjects => 'Tap ☆ to add a favorite';

  @override
  String get recentProjectPickerTitle => 'Filter by project';

  @override
  String get recentApply => 'Apply';

  @override
  String get recentReset => 'Reset';

  @override
  String get recentKeywords => 'Keywords';

  @override
  String get recentKeywordsHint => 'Name, prompts, summary, project, branch';

  @override
  String get recentSearchContent => 'Search conversation text';

  @override
  String get recentSearchContentHint =>
      'Slower. Searches user and assistant messages';

  @override
  String get recentDateField => 'Compare by';

  @override
  String get recentDateFieldModified => 'Last updated';

  @override
  String get recentDateFieldCreated => 'Created';

  @override
  String get recentNamedOnly => 'Named only';

  @override
  String get recentPinnedOnly => 'Pinned only';

  @override
  String get recentAiTool => 'AI tool';

  @override
  String get recentRequiresBridgeUpdate => 'Update Bridge to use this';

  @override
  String recentMatchedIn(String field) {
    return 'Matched: $field';
  }

  @override
  String get recentMatchName => 'Name';

  @override
  String get recentMatchFirstPrompt => 'First prompt';

  @override
  String get recentMatchLastPrompt => 'Last prompt';

  @override
  String get recentMatchSummary => 'Summary';

  @override
  String get recentMatchProject => 'Project';

  @override
  String get recentMatchBranch => 'Branch';

  @override
  String get recentMatchContent => 'Conversation';

  @override
  String get recentFavoriteTooltip => 'Favorite';

  @override
  String get contextCompactionTitle => 'Context compacted';

  @override
  String get contextCompactionManual => 'Manual';

  @override
  String get contextCompactionAuto => 'Auto';

  @override
  String contextCompactionTokens(String before, String after) {
    return '$before → $after tokens';
  }

  @override
  String get contextCompactionShowSummary => 'Show summary';

  @override
  String get contextCompactionHideSummary => 'Hide summary';

  @override
  String get contextCompactionOpenTranscript => 'View earlier messages';

  @override
  String get contextCompactionInProgress => 'Compacting context…';

  @override
  String get olderHistoryTitle => 'Older messages are hidden';

  @override
  String get transcriptTitle => 'Earlier messages';

  @override
  String get transcriptLoadOlder => 'Load older messages';

  @override
  String get transcriptEmpty => 'No messages to show';

  @override
  String get transcriptLoadFailed => 'Couldn\'t load messages';

  @override
  String get transcriptBridgeUpdate =>
      'Update Bridge to view earlier messages.';

  @override
  String get githubIssuesAndPrs => 'Issues / PRs';

  @override
  String get githubTabIssues => 'Issues';

  @override
  String get githubTabPrs => 'PRs';

  @override
  String get githubDraft => 'Draft';

  @override
  String get githubFilterHideDrafts => 'Hide drafts';

  @override
  String get githubFilterDependabotOnly => 'Dependabot only';

  @override
  String get githubFilterLabel => 'Label';

  @override
  String get githubFilterAllLabels => 'All labels';

  @override
  String get githubEmptyPrs => 'No open pull requests';

  @override
  String get githubEmptyIssues => 'No open issues';

  @override
  String get githubEmptyFiltered => 'No items match the filters';

  @override
  String get githubOpenOnGitHub => 'Open on GitHub';

  @override
  String get githubRecentComments => 'Recent comments';

  @override
  String get githubNoComments => 'No comments yet';

  @override
  String get githubNoDescription => 'No description';

  @override
  String get githubSelectAll => 'Select all';

  @override
  String get githubStartFromIssueOrPr => 'Start from an Issue / PR';

  @override
  String get githubSelect => 'Select';

  @override
  String get githubDeselect => 'Deselect';

  @override
  String get githubClearSelection => 'Clear selection';

  @override
  String get githubSelectAllSkipsDrafts =>
      'Drafts are skipped. Tap one to include it.';

  @override
  String githubSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get githubErrorGhMissingTitle => 'GitHub CLI not found';

  @override
  String get githubErrorGhMissingBody =>
      'Install the GitHub CLI (gh) on the connected Mac or PC, then try again.';

  @override
  String get githubErrorUnauthenticatedTitle => 'GitHub CLI is not signed in';

  @override
  String get githubErrorUnauthenticatedBody =>
      'Run this command on the connected Mac or PC, then try again.';

  @override
  String get githubErrorNotGithubTitle => 'Not a GitHub repository';

  @override
  String get githubErrorNotGithubBody =>
      'The origin remote of this project does not point to GitHub.';

  @override
  String get githubErrorFailedTitle => 'Couldn\'t load from GitHub';

  @override
  String get githubErrorTimeoutBody =>
      'No response from your Mac or PC. Check the connection and try again.';

  @override
  String get githubErrorUnsupportedTitle => 'Bridge update required';

  @override
  String get githubErrorUnsupportedBody =>
      'This Bridge does not support Issues / PRs yet. Update Bridge to the latest version, then try again.';

  @override
  String get githubChecksSuccess => 'CI passed';

  @override
  String get githubChecksFailure => 'CI failed';

  @override
  String get githubChecksPending => 'CI running';

  @override
  String get settingsEnabledModels => 'Visible models';

  @override
  String get settingsEnabledModelsDescription =>
      'Choose which models appear in model pickers. Selecting all shows every available model.';

  @override
  String get settingsEnabledModelsAll => 'All models';

  @override
  String get settingsEnabledModelsSelectAll => 'Select all';

  @override
  String get settingsEnabledModelsClearAll => 'Clear all';

  @override
  String get settingsEnabledModelsAtLeastOne => 'Select at least one model';

  @override
  String get settingsEnabledModelsLoading => 'Loading models…';

  @override
  String get settingsEnabledModelsUnavailable =>
      'Connect to a Mac or PC to load the available models';

  @override
  String get settingsModelPickerStyle => 'Model picker style';

  @override
  String get settingsModelPickerStyleSubtitle =>
      'How the model list opens when tapping the model name. Menu opens in place without another bottom sheet.';

  @override
  String get modelPickerStyleBottomSheet => 'Sheet';

  @override
  String get modelPickerStylePopupMenu => 'Menu';

  @override
  String handoffTo(String agent) {
    return 'Hand off to $agent';
  }

  @override
  String handoffConfirmBody(String source, String agent) {
    return '$source writes a handoff note, then this session stops and $agent continues in the same directory. A running turn is interrupted.';
  }

  @override
  String handoffInstructionLabel(String agent) {
    return 'Instruction for $agent (optional)';
  }

  @override
  String get handoffInstructionHint => 'Leave empty to continue the task';

  @override
  String get handoffConfirmAction => 'Hand off';

  @override
  String handoffStarted(String agent) {
    return 'Handing off to $agent';
  }

  @override
  String handoffCardFrom(String source) {
    return 'Handed off from $source';
  }

  @override
  String handoffCardNoteRequest(String agent) {
    return 'Handoff note requested for $agent';
  }

  @override
  String sessionMessageFrom(String name) {
    return 'Message from $name';
  }

  @override
  String sessionMessageNoticeFrom(String name) {
    return 'Notice from $name';
  }

  @override
  String sessionMessageReplyFrom(String name) {
    return 'Reply from $name';
  }

  @override
  String sessionMessageFailureFrom(String name) {
    return 'No reply from $name';
  }

  @override
  String get sessionMessageOpenSender => 'Open the sending session';

  @override
  String get sessionMessageSenderGone => 'The sending session has ended';

  @override
  String sessionSendTo(String name) {
    return 'Sent to $name';
  }

  @override
  String get sessionSendNoReply => 'No reply needed';

  @override
  String get sessionListChecked => 'Checked the other sessions';

  @override
  String get sessionReplyPostponed => 'Postponed the reply';

  @override
  String sessionReadChecked(String name) {
    return 'Read the latest messages of $name';
  }

  @override
  String sessionInboxWaiting(int count) {
    return 'Messages from other sessions are waiting ($count)';
  }

  @override
  String get sessionInboxHeldByLimit =>
      'The limit of turns other sessions may start is reached. They are delivered once you write in this session';

  @override
  String get sessionInboxWaitingForIdle =>
      'They are delivered when this session is free';

  @override
  String get sessionInboxOpen => 'Show the waiting messages';

  @override
  String get sessionInboxSheetTitle => 'Waiting messages';

  @override
  String get sessionInboxDiscard => 'Discard';

  @override
  String get sessionInboxDiscardAll => 'Discard all';

  @override
  String sessionInboxBadge(int count) {
    return 'Inbox $count';
  }

  @override
  String get localBridgeTitle => 'Bridge on this Mac';

  @override
  String get localBridgeSettingsSubtitle => 'Status, pairing and settings';

  @override
  String get localBridgeStatusRunning => 'Running';

  @override
  String localBridgeStatusDetail(String version, int port) {
    return 'v$version · port $port';
  }

  @override
  String localBridgeStatusCounts(int sessions, int clients) {
    return '$sessions sessions · $clients connected devices';
  }

  @override
  String get localBridgeNotRunningTitle => 'The Bridge is not running';

  @override
  String localBridgeNotRunningBody(int port) {
    return 'Nothing answers on port $port. Run this command in a terminal to start it.';
  }

  @override
  String get localBridgeSecretUnavailableTitle =>
      'This Bridge cannot be managed';

  @override
  String get localBridgeSecretUnavailableBody =>
      'A Bridge is running, but its pairing information cannot be read. It may run as another user or be out of date.';

  @override
  String get localBridgeUpdateRequiredTitle => 'The Bridge needs an update';

  @override
  String get localBridgeUpdateRequiredBody =>
      'This Bridge does not support management from the app yet. Update it to the latest version and restart it.';

  @override
  String get localBridgeErrorTitle =>
      'Could not read the Bridge\'s information';

  @override
  String get localBridgeRestartRequired => 'Some changes apply after a restart';

  @override
  String get localBridgeRestartNow => 'Restart to apply';

  @override
  String get localBridgeRestarting => 'Restarting…';

  @override
  String get localBridgeRestartToUpdate => 'Restart to update';

  @override
  String get localBridgeRestartingToUpdate => 'Restarting to update…';

  @override
  String get localBridgeRestartConfirmTitle => 'Restart the Bridge?';

  @override
  String get localBridgeRestartToUpdateConfirmTitle =>
      'Restart the Bridge to update?';

  @override
  String localBridgeRestartToUpdateConfirmVersion(
    String current,
    String target,
  ) {
    return 'Updates from v$current to v$target.';
  }

  @override
  String localBridgeUpdateRestartBanner(String version) {
    return 'v$version is available. Restart to update to the latest version.';
  }

  @override
  String localBridgeUpdateManualRestartBanner(String version) {
    return 'v$version is available. Restart it manually to update.';
  }

  @override
  String get localBridgeRestartConfirmBody =>
      'Connected devices reconnect automatically.';

  @override
  String localBridgeRestartConfirmSessions(int count) {
    return '$count running sessions will be interrupted.';
  }

  @override
  String get localBridgeNotSupervised =>
      'This Bridge was started manually, so the app cannot restart it. Restart it in the terminal that runs it.';

  @override
  String get localBridgeRestartFailed => 'The Bridge did not come back';

  @override
  String get localBridgeActionFailed => 'The action failed';

  @override
  String get localBridgeInvalidSettings => 'Some settings could not be saved';

  @override
  String get localBridgeChangePort => 'Manage a Bridge on another port';

  @override
  String get localBridgePairingTitle => 'Connect your phone';

  @override
  String get localBridgePairingBody =>
      'Scan the QR code with Sozoro on your phone to connect.';

  @override
  String get localBridgePairingSensitive =>
      'The QR code contains the API key. Take care when sharing your screen.';

  @override
  String get localBridgePairingNoAddress =>
      'No address other devices can reach was found. Connect to Wi-Fi or Tailscale.';

  @override
  String get localBridgeCopyLink => 'Copy connection link';

  @override
  String get localBridgeShowQr => 'Show QR code';

  @override
  String get localBridgeHideQr => 'Hide QR code';

  @override
  String get localBridgeRotateKey => 'Replace the API key';

  @override
  String get localBridgeRotateKeyConfirmBody =>
      'After the restart, paired devices must scan the QR code again.';

  @override
  String get localBridgeRotateKeyDone =>
      'The API key was replaced. It applies after a restart.';

  @override
  String get localBridgeAuthDisabled =>
      'Authentication is off. Anyone who can reach this port can control your agents.';

  @override
  String get localBridgeToolsTitle => 'Required tools';

  @override
  String get localBridgeToolsReady => 'Everything needed is ready';

  @override
  String get localBridgeToolsNotReady =>
      'Node.js, Git and at least one agent are needed';

  @override
  String get localBridgeToolsUnsupported => 'Update the Bridge to check tools';

  @override
  String get localBridgeToolReady => 'Ready';

  @override
  String get localBridgeToolNotInstalled => 'Not installed';

  @override
  String get localBridgeToolNeedsSetup => 'Needs setup';

  @override
  String get localBridgeToolInstall => 'Install';

  @override
  String get localBridgeToolSetup => 'Set up';

  @override
  String get localBridgeToolDocs => 'Open the official guide';

  @override
  String get localBridgeToolRecheck => 'Check again';

  @override
  String get localBridgeToolRunInTerminal =>
      'Run it in a terminal, then check again.';

  @override
  String get localBridgeToolRequired => 'Required';

  @override
  String get localBridgeToolAgent => 'Agent';

  @override
  String get localBridgeToolOptional => 'Optional';

  @override
  String get localBridgeToolDescNode => 'Runs the Bridge';

  @override
  String get localBridgeToolDescGit => 'Used for diffs and branch operations';

  @override
  String get localBridgeToolDescClaude => 'Used for Claude Code sessions';

  @override
  String get localBridgeToolDescCodex => 'Used for Codex sessions';

  @override
  String get localBridgeToolDescAntigravity => 'Used for Antigravity sessions';

  @override
  String get localBridgeToolDescGh =>
      'Used to show GitHub issues and pull requests';

  @override
  String get localBridgeToolDescTailscale =>
      'Lets you connect securely from anywhere';

  @override
  String get localBridgeGroupNetwork => 'Network';

  @override
  String get localBridgeGroupAccess => 'Access';

  @override
  String get localBridgeGroupAgents => 'Agents';

  @override
  String get localBridgeGroupSecurity => 'Security';

  @override
  String get localBridgeSettingPort => 'Port';

  @override
  String get localBridgeSettingHost => 'Bind address';

  @override
  String get localBridgeSettingPublicWsUrl => 'Public URL';

  @override
  String get localBridgeSettingPublicWsUrlDesc =>
      'ws:// or wss:// URL used in the QR code';

  @override
  String get localBridgeSettingAllowedDirs =>
      'Folders projects may be opened from';

  @override
  String get localBridgeSettingReadOnlyDirs =>
      'Folders allowed for viewing only';

  @override
  String get localBridgeSettingFileDownloadAllowAllPaths =>
      'Allow sharing any file';

  @override
  String get localBridgeSettingFileDownloadAllowAllPathsDesc =>
      'Files outside projects can be downloaded too';

  @override
  String get localBridgeSettingInsecureNoAuth => 'Turn off authentication';

  @override
  String get localBridgeSettingInsecureNoAuthDesc =>
      'Not recommended. Anyone who can reach the port gets control';

  @override
  String get localBridgeSettingAllowClaudeOAuth =>
      'Use the Claude subscription login';

  @override
  String get localBridgeSettingCodexAppServerMode => 'Codex app-server sharing';

  @override
  String get localBridgeSettingCodexSharedAppServerUrl =>
      'Shared app-server URL';

  @override
  String get localBridgeSettingCodexAssistModel => 'Codex assist model';

  @override
  String get localBridgeSettingCodexAssistReasoningEffort =>
      'Codex assist reasoning effort';

  @override
  String get localBridgeSettingNotifyGoalTurnCompleted =>
      'Notify intermediate Goal turns';

  @override
  String get localBridgeSettingSessionMessaging =>
      'Session messaging (experimental)';

  @override
  String get localBridgeSettingSessionMessagingDesc =>
      'Lets the agents of sessions in one project message each other. A request from another session can start a turn in a session you are not using. Sessions started after you turn it on can use it. Turning it off needs a restart';

  @override
  String get localBridgeSettingAntigravityApiKey => 'Antigravity API key';

  @override
  String get localBridgeCodexModePrivate => 'Not shared';

  @override
  String get localBridgeCodexModeManaged => 'Started by the Bridge';

  @override
  String get localBridgeCodexModeExternal => 'Use an external app-server';

  @override
  String localBridgeSettingLockedByEnv(String env) {
    return 'Set by the environment variable $env';
  }

  @override
  String get localBridgeSettingNotSet => 'Not set';

  @override
  String get localBridgeSettingNeedsRestart =>
      'Applies after you save and restart';

  @override
  String get localBridgeSettingsApplied => 'Saved and applied';

  @override
  String get localBridgeSettingConfigured => 'Set';

  @override
  String get localBridgeSettingResetToDefault => 'Reset to default';

  @override
  String get localBridgeAllowedDirsAll => 'All folders (unrestricted)';

  @override
  String get localBridgeAddFolder => 'Add folder';

  @override
  String get localBridgePermissionsTitle => 'macOS permissions';

  @override
  String get localBridgePermissionsFooter =>
      'The Full Disk Access and Screen Recording lists show the Bridge as \"Sozoro\". Changes apply after the Bridge restarts.';

  @override
  String get localBridgePermissionsDialogTitle => 'Check macOS permissions';

  @override
  String get localBridgePermissionsDialogBody =>
      'The Bridge is running. To keep Sozoro running in the background and let agents access your project folders without repeated prompts, allow the permissions below in System Settings. You can also change them later.';

  @override
  String get localBridgePermissionLoginItem => 'Run in the background';

  @override
  String get localBridgePermissionLoginItemDesc =>
      'Starts the Bridge at login and keeps it running after the app is closed';

  @override
  String get localBridgePermissionFullDisk => 'Full Disk Access';

  @override
  String get localBridgePermissionFullDiskDesc =>
      'Lets agents work on projects in Documents, Desktop, Downloads and external disks without confirmation dialogs on the Mac';

  @override
  String get localBridgePermissionScreenCapture => 'Screen Recording';

  @override
  String get localBridgePermissionScreenCaptureDesc =>
      'Used to take screenshots of this Mac from your phone';

  @override
  String get localBridgePermissionLocalNetwork => 'Local Network';

  @override
  String get localBridgePermissionLocalNetworkDesc =>
      'Used when agents connect to devices on the same network, such as dev servers and test devices';

  @override
  String get localBridgePermissionRequired => 'Required';

  @override
  String get localBridgePermissionRecommended => 'Recommended';

  @override
  String get localBridgePermissionOptional => 'Optional';

  @override
  String get localBridgePermissionGranted => 'Allowed';

  @override
  String get localBridgePermissionMissing => 'Not allowed';

  @override
  String get localBridgePermissionUnknown =>
      'Check the state in System Settings';

  @override
  String get localBridgePermissionOpenSettings => 'Open Settings';

  @override
  String get localBridgePermissionsDialogLater => 'Later';

  @override
  String get localBridgePermissionsDialogFooter =>
      'In Full Disk Access, the Bridge is listed as \"Sozoro\". Changes apply after restarting the Bridge.';

  @override
  String get localBridgeOptionalPermissionsToggle => 'Optional permissions';

  @override
  String get localBridgeOptionalPermissionsSubtitle =>
      'Screen Recording, Local Network';

  @override
  String get localBridgeFirstRunReadyTitle => 'Your Mac Bridge is ready';

  @override
  String get localBridgeFirstRunReadyBody =>
      'Connect this Mac to start a session now, or scan the QR code below with Sozoro on your phone.';

  @override
  String get localBridgeFirstRunConnectHere => 'Connect on this Mac';

  @override
  String get localBridgeDownloadNodeInstaller =>
      'Download Node.js installer (.pkg)';

  @override
  String get localBridgeDownloadNodeInstallerHint =>
      'You can install Node.js with the official macOS installer without Homebrew or Terminal.';

  @override
  String get guideLocalBridgeStepPermissions => 'Allow the macOS permissions';

  @override
  String get guideLocalBridgeStepPermissionsDetail =>
      'After starting, a prompt takes you to System Settings to turn on Full Disk Access and others. You can review them any time on the Bridge screen.';

  @override
  String get localBridgeSettingPortDesc =>
      'Port that phones and other devices connect to (default: 8765)';

  @override
  String get localBridgeSettingHostDesc =>
      'Address to accept connections on. 0.0.0.0 is every network, 127.0.0.1 is this Mac only (default: 0.0.0.0)';

  @override
  String get localBridgeSettingAllowedDirsDesc =>
      'Only folders inside these can be opened as projects (default: your home folder)';

  @override
  String get localBridgeSettingReadOnlyDirsDesc =>
      'Outside projects, files here can still be previewed, downloaded and shown in Finder, and nothing else';

  @override
  String get localBridgeSettingAllowClaudeOAuthDesc =>
      'Runs Claude Code on your Claude subscription instead of an API key. Review the terms-of-service risk before turning it on';

  @override
  String get localBridgeSettingAntigravityApiKeyDesc =>
      'Gemini API key for Antigravity. Without one, the Google login of agy is used';

  @override
  String get localBridgeSettingCodexAppServerModeDesc =>
      'Whether the Codex app-server is shared with Codex in the terminal (experimental)';

  @override
  String get localBridgeSettingCodexSharedAppServerUrlDesc =>
      'ws:// URL of the shared app-server. Required when using an external app-server';

  @override
  String get localBridgeSettingCodexAssistModelDesc =>
      'Model used to name sessions and write commit messages';

  @override
  String get localBridgeSettingCodexAssistReasoningEffortDesc =>
      'Reasoning effort for those helper tasks (default: none)';

  @override
  String get localBridgeSettingNotifyGoalTurnCompletedDesc =>
      'Notifies after every turn even while a Codex Goal is still in progress';

  @override
  String get localBridgeChooseFolder => 'Choose folder…';

  @override
  String get localBridgeFolderPathLabel => 'Type a path to add';

  @override
  String get localBridgeFoldersEmpty => 'No folders yet';

  @override
  String get localBridgeFolderSuggestionsTitle => 'Commonly used folders';

  @override
  String get localBridgeFolderSuggestionAdded => 'Added';

  @override
  String get localBridgeFolderSuggestionTmpTitle => 'Temporary folder';

  @override
  String get localBridgeFolderSuggestionTmpDesc =>
      'Agents often put screenshots and generated files here';

  @override
  String get localBridgeFolderSuggestionAntigravityTitle =>
      'Antigravity artifacts';

  @override
  String get localBridgeFolderSuggestionAntigravityDesc =>
      'Antigravity saves its plans and generated images here';

  @override
  String get localBridgeUnsavedChanges => 'You have unsaved changes';

  @override
  String get localBridgeDiscard => 'Discard';

  @override
  String get localBridgeSaved => 'Saved';

  @override
  String get localBridgeLogsTitle => 'Logs';

  @override
  String get localBridgeLogsSubtitle => 'Recent Bridge output';

  @override
  String get localBridgeLogsEmpty => 'No logs';

  @override
  String get localBridgeConnectHere => 'Connect from this app';

  @override
  String get localBridgeStart => 'Start the Bridge';

  @override
  String get localBridgeStop => 'Stop';

  @override
  String get localBridgeStarting =>
      'Starting… (the first start can take about a minute)';

  @override
  String get localBridgeStopping => 'Stopping…';

  @override
  String get localBridgeStartBody =>
      'Press the button to start the Bridge on this Mac.';

  @override
  String get localBridgeManagedNote =>
      'The Bridge keeps running after you close the app and starts at login.';

  @override
  String get localBridgeManualStartHint =>
      'You can also start it from a terminal.';

  @override
  String get localBridgeStopConfirmTitle => 'Stop the Bridge?';

  @override
  String get localBridgeStopConfirmBody =>
      'Connected devices are disconnected and the Bridge no longer starts at login.';

  @override
  String get localBridgeRequiresApproval =>
      'Allow \"CC Pocket Bridge\" in System Settings > General > Login Items & Extensions.';

  @override
  String get localBridgeNodeMissing =>
      'Node.js was not found. The Bridge starts by itself once it is installed.';

  @override
  String localBridgeNodeTooOld(String version) {
    return 'Node.js $version is too old. The Bridge starts by itself once Node.js is 22.19 or newer.';
  }

  @override
  String localBridgePortInUse(int port) {
    return 'Port $port is in use by another program.';
  }

  @override
  String get localBridgeStartFailed => 'The Bridge did not start';

  @override
  String get localBridgeInstallFailed =>
      'The Bridge could not be downloaded with npm. The app keeps retrying; check the network connection. Details are in ~/.ccpocket/logs/bridge.log.';

  @override
  String get localBridgeSafeMode =>
      'The saved settings kept the Bridge from starting, so it is running on defaults. Review the settings and restart.';

  @override
  String get guideLocalBridgeTitle => 'Run the Bridge\non this Mac';

  @override
  String get guideLocalBridgeDescription =>
      'The Bridge is a small server that connects your phone to the agents on this Mac. On macOS the app starts and manages it for you.';

  @override
  String get guideLocalBridgeStep1 => 'Press \"Start the Bridge\"';

  @override
  String get guideLocalBridgeStep1Detail =>
      'It keeps running after you close the app and starts at login.';

  @override
  String get guideLocalBridgeStep2 => 'Check the required tools';

  @override
  String get guideLocalBridgeStep2Detail =>
      'See whether Node.js, Git, and agents like Codex, Claude Code, or Antigravity are installed, with copyable install commands.';

  @override
  String get guideLocalBridgeStep3 => 'Connect here or scan with your phone';

  @override
  String get guideLocalBridgeStep3Detail =>
      'Press \"Connect from this app\" to start right away, or scan the QR code on the same screen from your phone.';

  @override
  String get guideLocalBridgeOpen => 'Open Bridge management';

  @override
  String get guideBridgeMacAppNote =>
      'On a Mac, Sozoro for macOS can start the Bridge for you, without the commands below.';

  @override
  String bridgeAuthRequiredLocalBody(String host) {
    return 'The Bridge at $host requires an API key. You can connect this app from the management screen of the Bridge on this Mac.';
  }

  @override
  String get localBridgeUnregister => 'Stop starting at login';

  @override
  String guideStepProgress(int current, int total) {
    return 'STEP $current / $total';
  }

  @override
  String get guideCopyLink => 'Copy link';

  @override
  String get guideSendToMac => 'Send to Mac';

  @override
  String get guideSendToPc => 'Send to PC';

  @override
  String get guideOpenWebsite => 'Open page';

  @override
  String guideShareMacDownloadMessage(String url) {
    return 'Sozoro for macOS: $url';
  }

  @override
  String guideShareBridgeCommandMessage(String command) {
    return 'Sozoro Bridge:\n$command';
  }

  @override
  String get guideAboutDesktopTitle => 'Welcome to Sozoro';

  @override
  String get guideAboutMacDescription =>
      'Run Codex, Claude, and Antigravity on this Mac, and pick up the exact same session from your phone.';

  @override
  String get guideAboutDesktopDescription =>
      'Steer Codex, Claude, and Antigravity running on your own Mac or PC from this app or your phone.';

  @override
  String get guideAboutDiagramDesktop => 'Mac & Phone';

  @override
  String get guideAboutHighlightLocal =>
      'Your code and credentials stay on your own Mac or PC';

  @override
  String get guideAboutHighlightMac =>
      'On Mac, just install the macOS app — no terminal setup';

  @override
  String get guideAboutHighlightMacLocal =>
      'Start and manage the Bridge right from this Mac app';

  @override
  String get guideAboutHighlightHandoff =>
      'Resume the same sessions across CLI, desktop, and phone';

  @override
  String get guideHostSetupTitle => 'Set up your Mac or PC';

  @override
  String get guideHostSetupDescription =>
      'Choose what you use. If you use a Mac, the macOS app is by far the easiest way.';

  @override
  String get guideHostTabMac => 'Mac (Recommended)';

  @override
  String get guideHostTabCli => 'Linux / Windows / CLI';

  @override
  String get guideMacRecommendTitle => 'Sozoro for macOS';

  @override
  String get guideMacRecommendSubtitle =>
      'No terminal commands or daemon setup. Just install the app on your Mac and click Start.';

  @override
  String get guideMacBenefit1 => 'One-click Bridge start & auto-start at login';

  @override
  String get guideMacBenefit2 =>
      'Checks Node.js, Git, and agent CLIs automatically';

  @override
  String get guideMacBenefit3 => 'Shows a pairing QR code right inside the app';

  @override
  String get guideMacInstallMethodDownload => 'Download page (.dmg)';

  @override
  String get guideMacInstallMethodHomebrew => 'Install with Homebrew';

  @override
  String get guideMacAppleSiliconNote =>
      'For Apple Silicon Macs (macOS 13+). Using an Intel Mac or prefer the terminal? Switch to the Linux / Windows / CLI tab.';

  @override
  String get guideMacAfterInstallTitle => '3 quick steps on your Mac';

  @override
  String get guideMacAfterInstallStep1 =>
      'Open Sozoro on Mac and click \"Bridge on this Mac\"';

  @override
  String get guideMacAfterInstallStep2 =>
      'Click \"Start the Bridge\" and check required tools';

  @override
  String get guideMacAfterInstallStep3 =>
      'Scan the QR code shown there with this phone';

  @override
  String get guideCliPrerequisitesNote =>
      'Requires Node.js 22.19+ and at least one agent CLI (Codex, Claude, or Antigravity).';

  @override
  String get guideCliRunTitle => 'Start the Bridge in your terminal';

  @override
  String get guideCliAutostartToggle =>
      'Optional: Auto-start in the background';

  @override
  String get guideCliAuthToggle => 'Agent authentication notes';

  @override
  String get guideCliAuthCodex =>
      'Codex: Sign in with codex CLI (or set OPENAI_API_KEY)';

  @override
  String get guideCliAuthClaude =>
      'Claude: Set ANTHROPIC_API_KEY (or BRIDGE_ALLOW_CLAUDE_OAUTH=1 for subscription opt-in)';

  @override
  String get guideCliAuthAntigravity =>
      'Antigravity: Sign in once with agy CLI (or set a Gemini API key)';

  @override
  String get guideTailscaleSectionTitle => 'Using away from home? (Tailscale)';

  @override
  String get guideReadyScanQr => 'Scan QR code to connect';

  @override
  String get guideReadyLater => 'Connect later and go home';

  @override
  String get guideReadyDesktopTitle => 'Continue on your phone';

  @override
  String get guideReadyDesktopDescription =>
      'You\'re ready to go! Install Sozoro on iOS or Android and scan the QR code to keep working from anywhere.';

  @override
  String get guideMobileAppCardTitle => 'Sozoro Mobile (iOS / Android)';

  @override
  String get guideMobileAppCardBody =>
      'Open the install page for App Store and Google Play links.';

  @override
  String get guideDesktopLocalConnectTip =>
      'To connect to a Bridge on this computer, use ws://127.0.0.1:8765 and the API key shown at startup.';

  @override
  String get settingsCategoryLocalBridge => 'Bridge on this Mac';

  @override
  String get settingsCategoryShortcuts => 'Keyboard Shortcuts';

  @override
  String get settingsCategoryShortcutsSummary =>
      'Navigation, session & view shortcuts';

  @override
  String get settingsConnectedBridgeSectionTitle => 'Connected Mac or PC';

  @override
  String get settingsEditBridgeMachine => 'Edit connection';

  @override
  String get settingsReconnectBridge => 'Reconnect';

  @override
  String get settingsCopyBridgeUrl => 'Copy URL';

  @override
  String get settingsSwitchBridge => 'Switch Mac or PC';

  @override
  String get settingsBridgeDiagnosticsTitle => 'Connected Bridge Info';

  @override
  String get settingsBridgeEndpointLabel => 'Endpoint';

  @override
  String get settingsBridgeTransportLabel => 'Transport';

  @override
  String get settingsBridgeTransportSecure => 'WSS (Encrypted)';

  @override
  String get settingsBridgeTransportStandard => 'WS (Standard)';

  @override
  String get settingsBridgeTransportSshTunnel => 'SSH Tunnel';

  @override
  String get settingsBridgeProtocolLabel => 'Protocol';

  @override
  String get settingsBridgeAllowedDirsLabel => 'Allowed directories';

  @override
  String get settingsBridgeAllowedDirsAll => 'Unrestricted (*)';

  @override
  String get settingsConnectedBridgeToolsTitle =>
      'Tools on the Connected Mac or PC';

  @override
  String get settingsConnectedBridgeToolsError =>
      'Could not load tool status from the connected host';

  @override
  String get settingsCheckForUpdates => 'Check for Updates…';

  @override
  String get settingsCheckingForUpdates => 'Checking for updates…';

  @override
  String get settingsUpToDate => 'You\'re up to date';

  @override
  String get settingsUpdateCheckFailed => 'Failed to check for updates';

  @override
  String get shortcutsDialogTitle => 'Keyboard Shortcuts';

  @override
  String get shortcutsGroupApplication => 'Application';

  @override
  String get shortcutsGroupNavigation => 'Navigation';

  @override
  String get shortcutsGroupSession => 'Session';

  @override
  String get shortcutsGroupViewPanes => 'View & Panes';

  @override
  String get shortcutsGroupComposer => 'Composer & Editing';

  @override
  String get shortcutOpenSettings => 'Open Settings';

  @override
  String get shortcutOpenLocalBridge => 'Bridge on this Mac Settings';

  @override
  String get shortcutShowShortcuts => 'Show Keyboard Shortcuts';

  @override
  String get shortcutNewSession => 'New Session';

  @override
  String get shortcutQuickSearch => 'Quick Search / Switch Session';

  @override
  String get shortcutSwitchSessionNumber => 'Switch to Session 1–9';

  @override
  String get shortcutCloseActive => 'Close Overlay, Session, or Window';

  @override
  String get shortcutRefresh => 'Refresh Sessions / History';

  @override
  String get shortcutApproveTool => 'Approve Pending Tool Use';

  @override
  String get shortcutPermissionMode => 'Open Permission Mode Menu';

  @override
  String get shortcutStopGeneration => 'Stop Generation';

  @override
  String get shortcutToggleSidebar => 'Toggle Sidebar';

  @override
  String get shortcutToggleGitPane => 'Toggle Git Diff Pane';

  @override
  String get shortcutToggleExplorerPane => 'Toggle File Explorer Pane';

  @override
  String get shortcutToggleGalleryPane => 'Toggle Gallery Pane';

  @override
  String get shortcutZoomIn => 'Zoom In';

  @override
  String get shortcutZoomOut => 'Zoom Out';

  @override
  String get shortcutZoomReset => 'Actual Size';

  @override
  String get shortcutSendMessage => 'Send Message';

  @override
  String get shortcutInsertNewline => 'Insert Newline';

  @override
  String get shortcutFindInBrowser => 'Find in File Browser';

  @override
  String get shortcutDismissOverlay => 'Dismiss Popup or Sheet';

  @override
  String get menuFile => 'File';

  @override
  String get menuView => 'View';

  @override
  String get menuSession => 'Session';

  @override
  String get menuNewSession => 'New Session';

  @override
  String get menuCloseWindow => 'Close Window';

  @override
  String get menuCloseSession => 'Close Session';

  @override
  String get menuCloseSettings => 'Close Settings';

  @override
  String get menuReconnect => 'Reconnect / Refresh';

  @override
  String get menuDisconnect => 'Disconnect';

  @override
  String get menuToggleSidebar => 'Toggle Sidebar';

  @override
  String get menuQuickSearch => 'Quick Search';

  @override
  String get menuGitDiff => 'Git Diff';

  @override
  String get menuFileExplorer => 'File Explorer';

  @override
  String get menuGallery => 'Gallery';

  @override
  String get menuActualSize => 'Actual Size';

  @override
  String get menuZoomIn => 'Zoom In';

  @override
  String get menuZoomOut => 'Zoom Out';

  @override
  String get menuStopGeneration => 'Stop Generation';

  @override
  String get menuPermissionMode => 'Permission Mode…';

  @override
  String get menuLocalBridgeSettings => 'Bridge on this Mac…';

  @override
  String get menuCheckForUpdates => 'Check for Updates…';

  @override
  String get menuKeyboardShortcuts => 'Keyboard Shortcuts';

  @override
  String get menuSetupGuide => 'Setup Guide';

  @override
  String get menuChangelog => 'Changelog';

  @override
  String get menuGitHubRepo => 'GitHub Repository';

  @override
  String get plainText => 'Plain text';

  @override
  String get resizeSidebar => 'Resize sidebar';

  @override
  String get resizeRightPane => 'Resize right pane';

  @override
  String get displayPresetAll => 'All';

  @override
  String get displayPresetRecommended => 'Recommended';

  @override
  String get displayPresetCustom => 'Custom';

  @override
  String displayPresetCustomSummary(int enabled, int total) {
    return 'Custom ($enabled/$total)';
  }

  @override
  String get displayPresetAllDescription =>
      'Show every tool call, edit diff, and result.';

  @override
  String get displayPresetRecommendedDescription =>
      'Keep tasks, thinking, and subagents while reducing tool logs and work-in-progress images sent by Bridge.';

  @override
  String get displayPresetCustomDescription =>
      'Choose which transcript items to receive and display.';

  @override
  String get displayItemsSectionTitle => 'Visible items';

  @override
  String get displayItemsAlwaysVisibleNote =>
      'Messages, plans, approvals, questions, generated images, and errors are always shown.';

  @override
  String get displayItemTasks => 'Tasks / TODO';

  @override
  String get displayItemTasksSubtitle => 'Task lists and progress checklists';

  @override
  String get displayItemThinking => 'Thinking';

  @override
  String get displayItemThinkingSubtitle =>
      'Model reasoning blocks and live thinking';

  @override
  String get displayItemSubagents => 'Subagents & Swarm';

  @override
  String get displayItemSubagentsSubtitle =>
      'Subagent launches, summaries, and Swarm posts';

  @override
  String get displayItemCodeEdits => 'Code edits & diffs';

  @override
  String get displayItemCodeEditsSubtitle =>
      'File edits, creations, and inline diffs';

  @override
  String get displayItemOtherTools => 'Other tool calls';

  @override
  String get displayItemOtherToolsSubtitle =>
      'Commands, file reads, searches, web, and MCP';

  @override
  String get displayItemToolResults => 'Tool outputs & screenshots';

  @override
  String get displayItemToolResultsSubtitle =>
      'Tool result bodies and work-in-progress images';

  @override
  String get stopSessionConfirmActive =>
      'This session is currently active. Are you sure you want to stop it?';

  @override
  String get stopSessionConfirmBackground =>
      'This session still has running background tasks. Are you sure you want to stop it?';

  @override
  String get stopSessionConfirmActiveAndBackground =>
      'This session is currently active and has running background tasks. Are you sure you want to stop it?';

  @override
  String get settingsCategoryGallerySummary => 'Saved images and screenshots';

  @override
  String get addMachine => 'Add a Mac or PC';

  @override
  String get openMacDownloadPage => 'Open Mac Download Page';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Sozoro';

  @override
  String get onboardingWelcomeSubtitle =>
      'Control Codex, Claude, and Antigravity running on your Mac or PC right from your phone.';

  @override
  String get onboardingMacRecommendedBadge => 'Mac recommended';

  @override
  String get onboardingSetupHostTitle => 'Set up your Mac / PC';

  @override
  String get onboardingSetupHostSubtitle =>
      'First time? Install the Mac app (no terminal needed) or start the CLI Bridge on Linux / Windows.';

  @override
  String get onboardingOpenSetupGuide => 'Open Setup Guide';

  @override
  String get onboardingAlreadyReadyLabel => 'Is your Mac or PC already set up?';

  @override
  String get onboardingAddMachineManually => 'Add manually (IP / SSH)';

  @override
  String get onboardingMacWelcomeSubtitle =>
      'Start the Bridge on this Mac to steer Codex, Claude, and Antigravity here or from your phone.';

  @override
  String get onboardingMacHeroTitle => 'Get started on this Mac';

  @override
  String get onboardingMacHeroSubtitle =>
      'Start the built-in Bridge in one click and display a QR code to pair your phone.';

  @override
  String get clipboardConnectButton => 'Connect from copied link';

  @override
  String get clipboardConnectEmpty =>
      'Clipboard is empty. Copy the pairing link in Sozoro on Mac (or from your Bridge terminal) and try again.';

  @override
  String get clipboardConnectInvalid =>
      'No Sozoro connection link found in clipboard. Copy the pairing link from Sozoro on Mac (ccpocket://connect?...) or your Bridge terminal.';

  @override
  String get guideMacHomebrewToggle => 'Prefer Homebrew?';

  @override
  String get guideClipboardHint =>
      'Copied the pairing link on your Mac? Universal Clipboard lets you connect in one tap.';

  @override
  String get guideManualConnectToggle => 'Manual entry or SSH connection';

  @override
  String get guideOpenDocs => 'Open Official Docs';

  @override
  String get guideOpenDocsSubtitle =>
      'Setup guides, agents, remote access, and troubleshooting';

  @override
  String get serverUnreachableMacStepTitle => 'Using Sozoro for macOS?';

  @override
  String get serverUnreachableMacStepBody =>
      'Open \"Bridge on this Mac\" in the Mac app and make sure the Bridge is running.';

  @override
  String get openTroubleshootingDocs => 'Troubleshooting';

  @override
  String get fileEditorDiscardTitle => 'Discard changes?';

  @override
  String get fileEditorDiscardBody =>
      'Your edits to this file have not been saved.';

  @override
  String get fileEditorDiscard => 'Discard';

  @override
  String get fileEditorConflictTitle => 'File changed on disk';

  @override
  String get fileEditorConflictBody =>
      'This file was changed after you opened it. Reload it and lose your edits, or overwrite it with yours.';

  @override
  String get fileEditorReload => 'Reload';

  @override
  String get fileEditorOverwrite => 'Overwrite';

  @override
  String get fileEditorSaveFailed => 'Couldn\'t save the file';

  @override
  String get fileEditorErrorTitle => 'Can\'t edit this file';

  @override
  String get fileEditorErrorUnsupportedBody =>
      'This Bridge does not support editing files yet. Update Bridge to the latest version, then try again.';

  @override
  String get fileEditorErrorNotAllowedBody =>
      'This Bridge does not allow editing this file.';

  @override
  String get fileEditorErrorTooLargeBody =>
      'Files over 1 MB can\'t be edited here.';

  @override
  String get fileEditorErrorNotTextBody =>
      'Only UTF-8 text files can be edited.';

  @override
  String get fileEditorErrorReadOnlyBody =>
      'This file is read-only on the connected Mac or PC.';

  @override
  String get aiSettingsFilesTitle => 'AI settings files';

  @override
  String get aiSettingsFilesSubtitle =>
      'Edit the global settings and skills of Claude Code and Codex';

  @override
  String get aiSettingsFilesHostNote =>
      'These files are on the connected Mac or PC.';

  @override
  String get aiSettingsFilesEmpty => 'No settings files found.';

  @override
  String get aiSettingsFilesTruncated => 'Some files are not listed.';

  @override
  String get aiSettingsFilesErrorTitle => 'Couldn\'t load settings files';

  @override
  String get aiSettingsFilesUnsupportedBody =>
      'This Bridge does not support editing AI settings yet. Update Bridge to the latest version, then try again.';

  @override
  String get aiSettingsFilesDisconnectedBody =>
      'Connect to a Mac or PC to edit AI settings.';

  @override
  String get quickConnectTitle => 'Connect to a Mac or PC';

  @override
  String get quickConnectDescription =>
      'Enter the connection link, URL, or address of your Mac or PC.';

  @override
  String get quickConnectFieldLabel => 'Pairing link or address';

  @override
  String get quickConnectPaste => 'Paste';

  @override
  String get quickConnectLinkWithKey => 'Link with API key';

  @override
  String get quickConnectClear => 'Clear input';

  @override
  String get quickConnectInvalid =>
      'That is not a connection target. Enter a pairing link, a URL, or host:port.';

  @override
  String quickConnectUnreachable(String target) {
    return 'Could not connect to $target. Check that the Bridge is running and the address is correct.';
  }

  @override
  String get quickConnectKeyRequired =>
      'This Mac or PC requires an API key. Enter the key and connect again.';

  @override
  String get quickConnectLinkHint =>
      'The link is printed in the terminal when the Bridge starts. In Sozoro for Mac, use \"Copy pairing link\".';

  @override
  String get quickConnectAdvanced => 'Set up SSH startup and other details';

  @override
  String get quickConnectChecking => 'Checking…';
}
