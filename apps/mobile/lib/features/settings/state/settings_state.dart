import 'package:material_ui/material_ui.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../models/app_icon.dart';
import '../../../models/logo_style.dart';
import '../../../models/chat_display_filter.dart';
import '../../../models/code_font_family.dart';
import '../../../models/git_diff_interaction_mode.dart';
import '../../../models/image_paste_shortcut.dart';
import '../../../models/input_delivery.dart';
import '../../../models/messages.dart' show Provider;
import '../../../models/model_picker_style.dart';
import '../../../models/new_session_tab.dart';
import '../../../models/skill_trigger_style.dart';
import '../../../models/terminal_app.dart';
import '../../../models/usage_summary_items.dart';
import '../../workspace/workspace_layout_metrics.dart';

part 'settings_state.freezed.dart';

/// Keys for FCM status messages (resolved to localized strings in the UI).
enum FcmStatusKey {
  unavailable,
  bridgeNotInitialized,
  tokenFailed,
  registrationFailed,
  enabled,
  enabledPending,
  disabled,
  disabledPending,
}

enum UsageDisplayMode { remaining, used }

/// Application-wide user settings.
@freezed
abstract class SettingsState with _$SettingsState {
  const SettingsState._();

  const factory SettingsState({
    @Default({}) Map<String, String> localUrlSettings,

    @Default(false) bool liteMode,
    @Default(ChatDisplayFilter.all) ChatDisplayFilter chatDisplayFilter,
    @Default({}) Map<String, bool> sessionLiteModes,

    /// Theme mode: system, light, or dark.
    @Default(ThemeMode.system) ThemeMode themeMode,

    /// App display locale ID (e.g. 'ja', 'en').
    /// Empty string means follow the device default.
    @Default('') String appLocaleId,

    /// Locale ID for speech recognition (e.g. 'ja-JP', 'en-US').
    /// Empty string means use device default.
    @Default('') String speechLocaleId,

    /// Set of Machine IDs that have push notifications enabled.
    @Default({}) Set<String> fcmEnabledMachines,

    /// Set of Machine IDs that have privacy mode enabled for push notifications.
    @Default({}) Set<String> fcmPrivacyMachines,

    /// Currently connected Machine ID (null when disconnected).
    String? activeMachineId,

    /// Whether Firebase Messaging is available in this runtime.
    @Default(false) bool fcmAvailable,

    /// True while token registration/unregistration is being synchronized.
    @Default(false) bool fcmSyncInProgress,

    /// Last push sync status key (resolved to localized string in UI).
    FcmStatusKey? fcmStatusKey,

    /// Indent size for list formatting (1-4 spaces).
    @Default(2) int indentSize,

    /// App-specific multiplier applied on top of the system text scale.
    @Default(1.0) double textScale,

    /// Usable window width at which the workspace splits into panes.
    @Default(kWorkspaceDefaultMultiPaneBreakpoint) double multiPaneBreakpoint,

    /// Font size used only for code-oriented surfaces.
    @Default(12.0) double codeFontSize,

    /// Font family used only for code-oriented surfaces.
    @Default(CodeFontFamily.jetBrainsMono) CodeFontFamily codeFontFamily,

    /// Whether to hide the voice input button in the chat input bar.
    @Default(false) bool hideVoiceInput,

    /// Whether tapping the image button opens the gallery without a menu.
    @Default(false) bool openGalleryDirectly,

    /// Shortcut used to attach images from the clipboard on macOS.
    @Default(ImagePasteShortcut.ctrlV) ImagePasteShortcut imagePasteShortcut,

    /// How the Git diff screen maps horizontal gestures to actions.
    @Default(GitDiffInteractionMode.quickActions)
    GitDiffInteractionMode gitDiffInteractionMode,

    /// Whether Git diff focus mode should rotate mobile layouts to landscape.
    @Default(false) bool gitDiffFocusAutoLandscape,

    /// Whether to show a subtle badge when the current branch can push/pull.
    @Default(true) bool showRemoteGitStatusBadge,

    /// Whether to show the connected Bridge name in the session list.
    @Default(true) bool showBridgeNameInSessionList,

    /// Whether pinned sessions (and sessions of pinned projects) move to the
    /// top of the running sessions list. Off keeps the Bridge's order, so
    /// pinning never reorders running sessions. Recent sessions are unaffected.
    @Default(false) bool prioritizePinnedRunningSessions,

    /// How the Sozoro logo in the list headers is drawn.
    @Default(LogoStyle.standard) LogoStyle logoStyle,

    /// Selected app icon preference for monthly Supporter perks.
    @Default(AppIconVariant.defaultIcon) AppIconVariant selectedAppIcon,

    /// Whether app icon switching is supported on the current platform.
    @Default(false) bool appIconSupported,

    /// External terminal app configuration (preset or custom URL template).
    @Default(TerminalAppConfig.empty) TerminalAppConfig terminalApp,

    /// Visible tabs (and their order) in the new session sheet.
    @Default(defaultNewSessionTabs) List<NewSessionTab> newSessionTabs,

    /// Whether the new-session directory browser includes dot-directories.
    @Default(false) bool showHiddenDirectories,

    /// Whether Codex usage limits are shown as remaining quota or used quota.
    @Default(UsageDisplayMode.remaining) UsageDisplayMode usageDisplayMode,

    /// Usage entry keys hidden from the session list summary and settings card
    /// (e.g. 'codex', 'antigravity:Claude and GPT models', 'antigravity').
    @Default({}) Set<String> hiddenUsageKeys,

    /// Quota windows shown in the session list summary. Null until the user
    /// customizes them, which shows the 5h window of each tool.
    List<UsageSummaryItem>? usageSummaryItems,

    /// Whether the session list summary shows only 1w for a tool whose weekly
    /// quota is exhausted.
    @Default(true) bool usageSummarySmart,

    /// Whether new Codex sessions should be automatically named after the first turn.
    @Default(true) bool autoRenameCodexSessions,

    /// Whether Max and Ultra appear in Codex Effort sliders when supported.
    @Default(false) bool showExtendedCodexEfforts,

    /// Offer Antigravity in the new-session sheet when the Bridge has it.
    @Default(true) bool showAntigravityTab,

    /// Whether new Claude sessions should be automatically named after the first turn.
    @Default(false) bool autoRenameClaudeSessions,

    /// Default delivery for messages sent while the agent is working.
    /// Long-pressing the send button uses the other delivery.
    @Default(InputDelivery.queue) InputDelivery defaultInputDelivery,

    /// Which trigger the composer uses for skills (`/`, `\$`, or both).
    @Default(SkillTriggerStyle.both) SkillTriggerStyle skillTriggerStyle,

    /// How the model selector opens when tapping a model name in a panel.
    @Default(ModelPickerStyle.bottomSheet) ModelPickerStyle modelPickerStyle,

    /// Enabled Claude model IDs (empty means all available models are shown).
    @Default({}) Set<String> enabledClaudeModels,

    /// Enabled Codex model IDs (empty means all available models are shown).
    @Default({}) Set<String> enabledCodexModels,

    /// Enabled Antigravity model family IDs (empty means all models are shown).
    @Default({}) Set<String> enabledAntigravityModels,
  }) = _SettingsState;

  Set<String> enabledModelsForProvider(Provider provider) => switch (provider) {
    Provider.claude => enabledClaudeModels,
    Provider.codex => enabledCodexModels,
    Provider.antigravity => enabledAntigravityModels,
  };

  ChatDisplayFilter displayFilterForSession(String sessionId) {
    final override = sessionLiteModes[sessionId];
    if (override == null) return chatDisplayFilter;
    return override ? ChatDisplayFilter.recommended : ChatDisplayFilter.all;
  }

  bool liteModeForSession(String sessionId) =>
      displayFilterForSession(sessionId).isFiltered;

  /// Whether push notifications are enabled for the currently connected machine.
  bool get fcmEnabled =>
      activeMachineId != null && fcmEnabledMachines.contains(activeMachineId);

  /// Whether this Bridge has acknowledged the active token registration.
  bool get fcmReady =>
      fcmAvailable && fcmEnabled && fcmStatusKey == FcmStatusKey.enabled;

  /// Whether privacy mode is enabled for the currently connected machine.
  bool get fcmPrivacy =>
      activeMachineId != null && fcmPrivacyMachines.contains(activeMachineId);
}
