// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SettingsState {

 Map<String, String> get localUrlSettings; bool get liteMode; ChatDisplayFilter get chatDisplayFilter; Map<String, bool> get sessionLiteModes;/// Theme mode: system, light, or dark.
 ThemeMode get themeMode;/// App display locale ID (e.g. 'ja', 'en').
/// Empty string means follow the device default.
 String get appLocaleId;/// Locale ID for speech recognition (e.g. 'ja-JP', 'en-US').
/// Empty string means use device default.
 String get speechLocaleId;/// Set of Machine IDs that have push notifications enabled.
 Set<String> get fcmEnabledMachines;/// Set of Machine IDs that have privacy mode enabled for push notifications.
 Set<String> get fcmPrivacyMachines;/// Currently connected Machine ID (null when disconnected).
 String? get activeMachineId;/// Whether Firebase Messaging is available in this runtime.
 bool get fcmAvailable;/// True while token registration/unregistration is being synchronized.
 bool get fcmSyncInProgress;/// Last push sync status key (resolved to localized string in UI).
 FcmStatusKey? get fcmStatusKey;/// Indent size for list formatting (1-4 spaces).
 int get indentSize;/// App-specific multiplier applied on top of the system text scale.
 double get textScale;/// Usable window width at which the workspace splits into panes.
 double get multiPaneBreakpoint;/// Font size used only for code-oriented surfaces.
 double get codeFontSize;/// Font family used only for code-oriented surfaces.
 CodeFontFamily get codeFontFamily;/// Whether to hide the voice input button in the chat input bar.
 bool get hideVoiceInput;/// Whether tapping the image button opens the gallery without a menu.
 bool get openGalleryDirectly;/// Shortcut used to attach images from the clipboard on macOS.
 ImagePasteShortcut get imagePasteShortcut;/// How the Git diff screen maps horizontal gestures to actions.
 GitDiffInteractionMode get gitDiffInteractionMode;/// Whether Git diff focus mode should rotate mobile layouts to landscape.
 bool get gitDiffFocusAutoLandscape;/// Whether to show a subtle badge when the current branch can push/pull.
 bool get showRemoteGitStatusBadge;/// Whether to show the connected Bridge name in the session list.
 bool get showBridgeNameInSessionList;/// Whether pinned sessions (and sessions of pinned projects) move to the
/// top of the running sessions list. Off keeps the Bridge's order, so
/// pinning never reorders running sessions. Recent sessions are unaffected.
 bool get prioritizePinnedRunningSessions;/// How the Sozoro logo in the list headers is drawn.
 LogoStyle get logoStyle;/// Selected app icon preference for monthly Supporter perks.
 AppIconVariant get selectedAppIcon;/// Whether app icon switching is supported on the current platform.
 bool get appIconSupported;/// External terminal app configuration (preset or custom URL template).
 TerminalAppConfig get terminalApp;/// Visible tabs (and their order) in the new session sheet.
 List<NewSessionTab> get newSessionTabs;/// Whether the new-session directory browser includes dot-directories.
 bool get showHiddenDirectories;/// Whether Codex usage limits are shown as remaining quota or used quota.
 UsageDisplayMode get usageDisplayMode;/// Usage entry keys hidden from the session list summary and settings card
/// (e.g. 'codex', 'antigravity:Claude and GPT models', 'antigravity').
 Set<String> get hiddenUsageKeys;/// Quota windows shown in the session list summary. Null until the user
/// customizes them, which shows the 5h window of each tool.
 List<UsageSummaryItem>? get usageSummaryItems;/// Whether the session list summary shows only 1w for a tool whose weekly
/// quota is exhausted.
 bool get usageSummarySmart;/// Whether new Codex sessions should be automatically named after the first turn.
 bool get autoRenameCodexSessions;/// Whether Max and Ultra appear in Codex Effort sliders when supported.
 bool get showExtendedCodexEfforts;/// Offer Antigravity in the new-session sheet when the Bridge has it.
 bool get showAntigravityTab;/// Whether new Claude sessions should be automatically named after the first turn.
 bool get autoRenameClaudeSessions;/// Default delivery for messages sent while the agent is working.
/// Long-pressing the send button uses the other delivery.
 InputDelivery get defaultInputDelivery;/// Which trigger the composer uses for skills (`/`, `\$`, or both).
 SkillTriggerStyle get skillTriggerStyle;/// How the model selector opens when tapping a model name in a panel.
 ModelPickerStyle get modelPickerStyle;/// Enabled Claude model IDs (empty means all available models are shown).
 Set<String> get enabledClaudeModels;/// Enabled Codex model IDs (empty means all available models are shown).
 Set<String> get enabledCodexModels;/// Enabled Antigravity model family IDs (empty means all models are shown).
 Set<String> get enabledAntigravityModels;
/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsStateCopyWith<SettingsState> get copyWith => _$SettingsStateCopyWithImpl<SettingsState>(this as SettingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsState&&const DeepCollectionEquality().equals(other.localUrlSettings, _this.localUrlSettings)&&(identical(other.liteMode, _this.liteMode) || other.liteMode == _this.liteMode)&&(identical(other.chatDisplayFilter, _this.chatDisplayFilter) || other.chatDisplayFilter == _this.chatDisplayFilter)&&const DeepCollectionEquality().equals(other.sessionLiteModes, _this.sessionLiteModes)&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.appLocaleId, _this.appLocaleId) || other.appLocaleId == _this.appLocaleId)&&(identical(other.speechLocaleId, _this.speechLocaleId) || other.speechLocaleId == _this.speechLocaleId)&&const DeepCollectionEquality().equals(other.fcmEnabledMachines, _this.fcmEnabledMachines)&&const DeepCollectionEquality().equals(other.fcmPrivacyMachines, _this.fcmPrivacyMachines)&&(identical(other.activeMachineId, _this.activeMachineId) || other.activeMachineId == _this.activeMachineId)&&(identical(other.fcmAvailable, _this.fcmAvailable) || other.fcmAvailable == _this.fcmAvailable)&&(identical(other.fcmSyncInProgress, _this.fcmSyncInProgress) || other.fcmSyncInProgress == _this.fcmSyncInProgress)&&(identical(other.fcmStatusKey, _this.fcmStatusKey) || other.fcmStatusKey == _this.fcmStatusKey)&&(identical(other.indentSize, _this.indentSize) || other.indentSize == _this.indentSize)&&(identical(other.textScale, _this.textScale) || other.textScale == _this.textScale)&&(identical(other.multiPaneBreakpoint, _this.multiPaneBreakpoint) || other.multiPaneBreakpoint == _this.multiPaneBreakpoint)&&(identical(other.codeFontSize, _this.codeFontSize) || other.codeFontSize == _this.codeFontSize)&&(identical(other.codeFontFamily, _this.codeFontFamily) || other.codeFontFamily == _this.codeFontFamily)&&(identical(other.hideVoiceInput, _this.hideVoiceInput) || other.hideVoiceInput == _this.hideVoiceInput)&&(identical(other.openGalleryDirectly, _this.openGalleryDirectly) || other.openGalleryDirectly == _this.openGalleryDirectly)&&(identical(other.imagePasteShortcut, _this.imagePasteShortcut) || other.imagePasteShortcut == _this.imagePasteShortcut)&&(identical(other.gitDiffInteractionMode, _this.gitDiffInteractionMode) || other.gitDiffInteractionMode == _this.gitDiffInteractionMode)&&(identical(other.gitDiffFocusAutoLandscape, _this.gitDiffFocusAutoLandscape) || other.gitDiffFocusAutoLandscape == _this.gitDiffFocusAutoLandscape)&&(identical(other.showRemoteGitStatusBadge, _this.showRemoteGitStatusBadge) || other.showRemoteGitStatusBadge == _this.showRemoteGitStatusBadge)&&(identical(other.showBridgeNameInSessionList, _this.showBridgeNameInSessionList) || other.showBridgeNameInSessionList == _this.showBridgeNameInSessionList)&&(identical(other.prioritizePinnedRunningSessions, _this.prioritizePinnedRunningSessions) || other.prioritizePinnedRunningSessions == _this.prioritizePinnedRunningSessions)&&(identical(other.logoStyle, _this.logoStyle) || other.logoStyle == _this.logoStyle)&&(identical(other.selectedAppIcon, _this.selectedAppIcon) || other.selectedAppIcon == _this.selectedAppIcon)&&(identical(other.appIconSupported, _this.appIconSupported) || other.appIconSupported == _this.appIconSupported)&&(identical(other.terminalApp, _this.terminalApp) || other.terminalApp == _this.terminalApp)&&const DeepCollectionEquality().equals(other.newSessionTabs, _this.newSessionTabs)&&(identical(other.showHiddenDirectories, _this.showHiddenDirectories) || other.showHiddenDirectories == _this.showHiddenDirectories)&&(identical(other.usageDisplayMode, _this.usageDisplayMode) || other.usageDisplayMode == _this.usageDisplayMode)&&const DeepCollectionEquality().equals(other.hiddenUsageKeys, _this.hiddenUsageKeys)&&const DeepCollectionEquality().equals(other.usageSummaryItems, _this.usageSummaryItems)&&(identical(other.usageSummarySmart, _this.usageSummarySmart) || other.usageSummarySmart == _this.usageSummarySmart)&&(identical(other.autoRenameCodexSessions, _this.autoRenameCodexSessions) || other.autoRenameCodexSessions == _this.autoRenameCodexSessions)&&(identical(other.showExtendedCodexEfforts, _this.showExtendedCodexEfforts) || other.showExtendedCodexEfforts == _this.showExtendedCodexEfforts)&&(identical(other.showAntigravityTab, _this.showAntigravityTab) || other.showAntigravityTab == _this.showAntigravityTab)&&(identical(other.autoRenameClaudeSessions, _this.autoRenameClaudeSessions) || other.autoRenameClaudeSessions == _this.autoRenameClaudeSessions)&&(identical(other.defaultInputDelivery, _this.defaultInputDelivery) || other.defaultInputDelivery == _this.defaultInputDelivery)&&(identical(other.skillTriggerStyle, _this.skillTriggerStyle) || other.skillTriggerStyle == _this.skillTriggerStyle)&&(identical(other.modelPickerStyle, _this.modelPickerStyle) || other.modelPickerStyle == _this.modelPickerStyle)&&const DeepCollectionEquality().equals(other.enabledClaudeModels, _this.enabledClaudeModels)&&const DeepCollectionEquality().equals(other.enabledCodexModels, _this.enabledCodexModels)&&const DeepCollectionEquality().equals(other.enabledAntigravityModels, _this.enabledAntigravityModels));
}


@override
int get hashCode {
  final _this = this as SettingsState;
  return Object.hashAll([runtimeType,const DeepCollectionEquality().hash(_this.localUrlSettings),_this.liteMode,_this.chatDisplayFilter,const DeepCollectionEquality().hash(_this.sessionLiteModes),_this.themeMode,_this.appLocaleId,_this.speechLocaleId,const DeepCollectionEquality().hash(_this.fcmEnabledMachines),const DeepCollectionEquality().hash(_this.fcmPrivacyMachines),_this.activeMachineId,_this.fcmAvailable,_this.fcmSyncInProgress,_this.fcmStatusKey,_this.indentSize,_this.textScale,_this.multiPaneBreakpoint,_this.codeFontSize,_this.codeFontFamily,_this.hideVoiceInput,_this.openGalleryDirectly,_this.imagePasteShortcut,_this.gitDiffInteractionMode,_this.gitDiffFocusAutoLandscape,_this.showRemoteGitStatusBadge,_this.showBridgeNameInSessionList,_this.prioritizePinnedRunningSessions,_this.logoStyle,_this.selectedAppIcon,_this.appIconSupported,_this.terminalApp,const DeepCollectionEquality().hash(_this.newSessionTabs),_this.showHiddenDirectories,_this.usageDisplayMode,const DeepCollectionEquality().hash(_this.hiddenUsageKeys),const DeepCollectionEquality().hash(_this.usageSummaryItems),_this.usageSummarySmart,_this.autoRenameCodexSessions,_this.showExtendedCodexEfforts,_this.showAntigravityTab,_this.autoRenameClaudeSessions,_this.defaultInputDelivery,_this.skillTriggerStyle,_this.modelPickerStyle,const DeepCollectionEquality().hash(_this.enabledClaudeModels),const DeepCollectionEquality().hash(_this.enabledCodexModels),const DeepCollectionEquality().hash(_this.enabledAntigravityModels)]);
}

@override
String toString() {
  final _this = this as SettingsState;
  return 'SettingsState(localUrlSettings: ${_this.localUrlSettings}, liteMode: ${_this.liteMode}, chatDisplayFilter: ${_this.chatDisplayFilter}, sessionLiteModes: ${_this.sessionLiteModes}, themeMode: ${_this.themeMode}, appLocaleId: ${_this.appLocaleId}, speechLocaleId: ${_this.speechLocaleId}, fcmEnabledMachines: ${_this.fcmEnabledMachines}, fcmPrivacyMachines: ${_this.fcmPrivacyMachines}, activeMachineId: ${_this.activeMachineId}, fcmAvailable: ${_this.fcmAvailable}, fcmSyncInProgress: ${_this.fcmSyncInProgress}, fcmStatusKey: ${_this.fcmStatusKey}, indentSize: ${_this.indentSize}, textScale: ${_this.textScale}, multiPaneBreakpoint: ${_this.multiPaneBreakpoint}, codeFontSize: ${_this.codeFontSize}, codeFontFamily: ${_this.codeFontFamily}, hideVoiceInput: ${_this.hideVoiceInput}, openGalleryDirectly: ${_this.openGalleryDirectly}, imagePasteShortcut: ${_this.imagePasteShortcut}, gitDiffInteractionMode: ${_this.gitDiffInteractionMode}, gitDiffFocusAutoLandscape: ${_this.gitDiffFocusAutoLandscape}, showRemoteGitStatusBadge: ${_this.showRemoteGitStatusBadge}, showBridgeNameInSessionList: ${_this.showBridgeNameInSessionList}, prioritizePinnedRunningSessions: ${_this.prioritizePinnedRunningSessions}, logoStyle: ${_this.logoStyle}, selectedAppIcon: ${_this.selectedAppIcon}, appIconSupported: ${_this.appIconSupported}, terminalApp: ${_this.terminalApp}, newSessionTabs: ${_this.newSessionTabs}, showHiddenDirectories: ${_this.showHiddenDirectories}, usageDisplayMode: ${_this.usageDisplayMode}, hiddenUsageKeys: ${_this.hiddenUsageKeys}, usageSummaryItems: ${_this.usageSummaryItems}, usageSummarySmart: ${_this.usageSummarySmart}, autoRenameCodexSessions: ${_this.autoRenameCodexSessions}, showExtendedCodexEfforts: ${_this.showExtendedCodexEfforts}, showAntigravityTab: ${_this.showAntigravityTab}, autoRenameClaudeSessions: ${_this.autoRenameClaudeSessions}, defaultInputDelivery: ${_this.defaultInputDelivery}, skillTriggerStyle: ${_this.skillTriggerStyle}, modelPickerStyle: ${_this.modelPickerStyle}, enabledClaudeModels: ${_this.enabledClaudeModels}, enabledCodexModels: ${_this.enabledCodexModels}, enabledAntigravityModels: ${_this.enabledAntigravityModels})';
}


}

/// @nodoc
abstract mixin class $SettingsStateCopyWith<$Res>  {
  factory $SettingsStateCopyWith(SettingsState value, $Res Function(SettingsState) _then) = _$SettingsStateCopyWithImpl;
@useResult
$Res call({
 Map<String, String> localUrlSettings, bool liteMode, ChatDisplayFilter chatDisplayFilter, Map<String, bool> sessionLiteModes, ThemeMode themeMode, String appLocaleId, String speechLocaleId, Set<String> fcmEnabledMachines, Set<String> fcmPrivacyMachines, String? activeMachineId, bool fcmAvailable, bool fcmSyncInProgress, FcmStatusKey? fcmStatusKey, int indentSize, double textScale, double multiPaneBreakpoint, double codeFontSize, CodeFontFamily codeFontFamily, bool hideVoiceInput, bool openGalleryDirectly, ImagePasteShortcut imagePasteShortcut, GitDiffInteractionMode gitDiffInteractionMode, bool gitDiffFocusAutoLandscape, bool showRemoteGitStatusBadge, bool showBridgeNameInSessionList, bool prioritizePinnedRunningSessions, LogoStyle logoStyle, AppIconVariant selectedAppIcon, bool appIconSupported, TerminalAppConfig terminalApp, List<NewSessionTab> newSessionTabs, bool showHiddenDirectories, UsageDisplayMode usageDisplayMode, Set<String> hiddenUsageKeys, List<UsageSummaryItem>? usageSummaryItems, bool usageSummarySmart, bool autoRenameCodexSessions, bool showExtendedCodexEfforts, bool showAntigravityTab, bool autoRenameClaudeSessions, InputDelivery defaultInputDelivery, SkillTriggerStyle skillTriggerStyle, ModelPickerStyle modelPickerStyle, Set<String> enabledClaudeModels, Set<String> enabledCodexModels, Set<String> enabledAntigravityModels
});




}
/// @nodoc
class _$SettingsStateCopyWithImpl<$Res>
    implements $SettingsStateCopyWith<$Res> {
  _$SettingsStateCopyWithImpl(this._self, this._then);

  final SettingsState _self;
  final $Res Function(SettingsState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? localUrlSettings = null,Object? liteMode = null,Object? chatDisplayFilter = null,Object? sessionLiteModes = null,Object? themeMode = null,Object? appLocaleId = null,Object? speechLocaleId = null,Object? fcmEnabledMachines = null,Object? fcmPrivacyMachines = null,Object? activeMachineId = freezed,Object? fcmAvailable = null,Object? fcmSyncInProgress = null,Object? fcmStatusKey = freezed,Object? indentSize = null,Object? textScale = null,Object? multiPaneBreakpoint = null,Object? codeFontSize = null,Object? codeFontFamily = null,Object? hideVoiceInput = null,Object? openGalleryDirectly = null,Object? imagePasteShortcut = null,Object? gitDiffInteractionMode = null,Object? gitDiffFocusAutoLandscape = null,Object? showRemoteGitStatusBadge = null,Object? showBridgeNameInSessionList = null,Object? prioritizePinnedRunningSessions = null,Object? logoStyle = null,Object? selectedAppIcon = null,Object? appIconSupported = null,Object? terminalApp = null,Object? newSessionTabs = null,Object? showHiddenDirectories = null,Object? usageDisplayMode = null,Object? hiddenUsageKeys = null,Object? usageSummaryItems = freezed,Object? usageSummarySmart = null,Object? autoRenameCodexSessions = null,Object? showExtendedCodexEfforts = null,Object? showAntigravityTab = null,Object? autoRenameClaudeSessions = null,Object? defaultInputDelivery = null,Object? skillTriggerStyle = null,Object? modelPickerStyle = null,Object? enabledClaudeModels = null,Object? enabledCodexModels = null,Object? enabledAntigravityModels = null,}) {
  return _then(SettingsState(
localUrlSettings: null == localUrlSettings ? _self.localUrlSettings : localUrlSettings // ignore: cast_nullable_to_non_nullable
as Map<String, String>,liteMode: null == liteMode ? _self.liteMode : liteMode // ignore: cast_nullable_to_non_nullable
as bool,chatDisplayFilter: null == chatDisplayFilter ? _self.chatDisplayFilter : chatDisplayFilter // ignore: cast_nullable_to_non_nullable
as ChatDisplayFilter,sessionLiteModes: null == sessionLiteModes ? _self.sessionLiteModes : sessionLiteModes // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,appLocaleId: null == appLocaleId ? _self.appLocaleId : appLocaleId // ignore: cast_nullable_to_non_nullable
as String,speechLocaleId: null == speechLocaleId ? _self.speechLocaleId : speechLocaleId // ignore: cast_nullable_to_non_nullable
as String,fcmEnabledMachines: null == fcmEnabledMachines ? _self.fcmEnabledMachines : fcmEnabledMachines // ignore: cast_nullable_to_non_nullable
as Set<String>,fcmPrivacyMachines: null == fcmPrivacyMachines ? _self.fcmPrivacyMachines : fcmPrivacyMachines // ignore: cast_nullable_to_non_nullable
as Set<String>,activeMachineId: freezed == activeMachineId ? _self.activeMachineId : activeMachineId // ignore: cast_nullable_to_non_nullable
as String?,fcmAvailable: null == fcmAvailable ? _self.fcmAvailable : fcmAvailable // ignore: cast_nullable_to_non_nullable
as bool,fcmSyncInProgress: null == fcmSyncInProgress ? _self.fcmSyncInProgress : fcmSyncInProgress // ignore: cast_nullable_to_non_nullable
as bool,fcmStatusKey: freezed == fcmStatusKey ? _self.fcmStatusKey : fcmStatusKey // ignore: cast_nullable_to_non_nullable
as FcmStatusKey?,indentSize: null == indentSize ? _self.indentSize : indentSize // ignore: cast_nullable_to_non_nullable
as int,textScale: null == textScale ? _self.textScale : textScale // ignore: cast_nullable_to_non_nullable
as double,multiPaneBreakpoint: null == multiPaneBreakpoint ? _self.multiPaneBreakpoint : multiPaneBreakpoint // ignore: cast_nullable_to_non_nullable
as double,codeFontSize: null == codeFontSize ? _self.codeFontSize : codeFontSize // ignore: cast_nullable_to_non_nullable
as double,codeFontFamily: null == codeFontFamily ? _self.codeFontFamily : codeFontFamily // ignore: cast_nullable_to_non_nullable
as CodeFontFamily,hideVoiceInput: null == hideVoiceInput ? _self.hideVoiceInput : hideVoiceInput // ignore: cast_nullable_to_non_nullable
as bool,openGalleryDirectly: null == openGalleryDirectly ? _self.openGalleryDirectly : openGalleryDirectly // ignore: cast_nullable_to_non_nullable
as bool,imagePasteShortcut: null == imagePasteShortcut ? _self.imagePasteShortcut : imagePasteShortcut // ignore: cast_nullable_to_non_nullable
as ImagePasteShortcut,gitDiffInteractionMode: null == gitDiffInteractionMode ? _self.gitDiffInteractionMode : gitDiffInteractionMode // ignore: cast_nullable_to_non_nullable
as GitDiffInteractionMode,gitDiffFocusAutoLandscape: null == gitDiffFocusAutoLandscape ? _self.gitDiffFocusAutoLandscape : gitDiffFocusAutoLandscape // ignore: cast_nullable_to_non_nullable
as bool,showRemoteGitStatusBadge: null == showRemoteGitStatusBadge ? _self.showRemoteGitStatusBadge : showRemoteGitStatusBadge // ignore: cast_nullable_to_non_nullable
as bool,showBridgeNameInSessionList: null == showBridgeNameInSessionList ? _self.showBridgeNameInSessionList : showBridgeNameInSessionList // ignore: cast_nullable_to_non_nullable
as bool,prioritizePinnedRunningSessions: null == prioritizePinnedRunningSessions ? _self.prioritizePinnedRunningSessions : prioritizePinnedRunningSessions // ignore: cast_nullable_to_non_nullable
as bool,logoStyle: null == logoStyle ? _self.logoStyle : logoStyle // ignore: cast_nullable_to_non_nullable
as LogoStyle,selectedAppIcon: null == selectedAppIcon ? _self.selectedAppIcon : selectedAppIcon // ignore: cast_nullable_to_non_nullable
as AppIconVariant,appIconSupported: null == appIconSupported ? _self.appIconSupported : appIconSupported // ignore: cast_nullable_to_non_nullable
as bool,terminalApp: null == terminalApp ? _self.terminalApp : terminalApp // ignore: cast_nullable_to_non_nullable
as TerminalAppConfig,newSessionTabs: null == newSessionTabs ? _self.newSessionTabs : newSessionTabs // ignore: cast_nullable_to_non_nullable
as List<NewSessionTab>,showHiddenDirectories: null == showHiddenDirectories ? _self.showHiddenDirectories : showHiddenDirectories // ignore: cast_nullable_to_non_nullable
as bool,usageDisplayMode: null == usageDisplayMode ? _self.usageDisplayMode : usageDisplayMode // ignore: cast_nullable_to_non_nullable
as UsageDisplayMode,hiddenUsageKeys: null == hiddenUsageKeys ? _self.hiddenUsageKeys : hiddenUsageKeys // ignore: cast_nullable_to_non_nullable
as Set<String>,usageSummaryItems: freezed == usageSummaryItems ? _self.usageSummaryItems : usageSummaryItems // ignore: cast_nullable_to_non_nullable
as List<UsageSummaryItem>?,usageSummarySmart: null == usageSummarySmart ? _self.usageSummarySmart : usageSummarySmart // ignore: cast_nullable_to_non_nullable
as bool,autoRenameCodexSessions: null == autoRenameCodexSessions ? _self.autoRenameCodexSessions : autoRenameCodexSessions // ignore: cast_nullable_to_non_nullable
as bool,showExtendedCodexEfforts: null == showExtendedCodexEfforts ? _self.showExtendedCodexEfforts : showExtendedCodexEfforts // ignore: cast_nullable_to_non_nullable
as bool,showAntigravityTab: null == showAntigravityTab ? _self.showAntigravityTab : showAntigravityTab // ignore: cast_nullable_to_non_nullable
as bool,autoRenameClaudeSessions: null == autoRenameClaudeSessions ? _self.autoRenameClaudeSessions : autoRenameClaudeSessions // ignore: cast_nullable_to_non_nullable
as bool,defaultInputDelivery: null == defaultInputDelivery ? _self.defaultInputDelivery : defaultInputDelivery // ignore: cast_nullable_to_non_nullable
as InputDelivery,skillTriggerStyle: null == skillTriggerStyle ? _self.skillTriggerStyle : skillTriggerStyle // ignore: cast_nullable_to_non_nullable
as SkillTriggerStyle,modelPickerStyle: null == modelPickerStyle ? _self.modelPickerStyle : modelPickerStyle // ignore: cast_nullable_to_non_nullable
as ModelPickerStyle,enabledClaudeModels: null == enabledClaudeModels ? _self.enabledClaudeModels : enabledClaudeModels // ignore: cast_nullable_to_non_nullable
as Set<String>,enabledCodexModels: null == enabledCodexModels ? _self.enabledCodexModels : enabledCodexModels // ignore: cast_nullable_to_non_nullable
as Set<String>,enabledAntigravityModels: null == enabledAntigravityModels ? _self.enabledAntigravityModels : enabledAntigravityModels // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [SettingsState].
extension SettingsStatePatterns on SettingsState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettingsState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettingsState value)  $default,){
final _that = this;
switch (_that) {
case _SettingsState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettingsState value)?  $default,){
final _that = this;
switch (_that) {
case _SettingsState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, String> localUrlSettings,  bool liteMode,  ChatDisplayFilter chatDisplayFilter,  Map<String, bool> sessionLiteModes,  ThemeMode themeMode,  String appLocaleId,  String speechLocaleId,  Set<String> fcmEnabledMachines,  Set<String> fcmPrivacyMachines,  String? activeMachineId,  bool fcmAvailable,  bool fcmSyncInProgress,  FcmStatusKey? fcmStatusKey,  int indentSize,  double textScale,  double multiPaneBreakpoint,  double codeFontSize,  CodeFontFamily codeFontFamily,  bool hideVoiceInput,  bool openGalleryDirectly,  ImagePasteShortcut imagePasteShortcut,  GitDiffInteractionMode gitDiffInteractionMode,  bool gitDiffFocusAutoLandscape,  bool showRemoteGitStatusBadge,  bool showBridgeNameInSessionList,  bool prioritizePinnedRunningSessions,  LogoStyle logoStyle,  AppIconVariant selectedAppIcon,  bool appIconSupported,  TerminalAppConfig terminalApp,  List<NewSessionTab> newSessionTabs,  bool showHiddenDirectories,  UsageDisplayMode usageDisplayMode,  Set<String> hiddenUsageKeys,  List<UsageSummaryItem>? usageSummaryItems,  bool usageSummarySmart,  bool autoRenameCodexSessions,  bool showExtendedCodexEfforts,  bool showAntigravityTab,  bool autoRenameClaudeSessions,  InputDelivery defaultInputDelivery,  SkillTriggerStyle skillTriggerStyle,  ModelPickerStyle modelPickerStyle,  Set<String> enabledClaudeModels,  Set<String> enabledCodexModels,  Set<String> enabledAntigravityModels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettingsState() when $default != null:
return $default(_that.localUrlSettings,_that.liteMode,_that.chatDisplayFilter,_that.sessionLiteModes,_that.themeMode,_that.appLocaleId,_that.speechLocaleId,_that.fcmEnabledMachines,_that.fcmPrivacyMachines,_that.activeMachineId,_that.fcmAvailable,_that.fcmSyncInProgress,_that.fcmStatusKey,_that.indentSize,_that.textScale,_that.multiPaneBreakpoint,_that.codeFontSize,_that.codeFontFamily,_that.hideVoiceInput,_that.openGalleryDirectly,_that.imagePasteShortcut,_that.gitDiffInteractionMode,_that.gitDiffFocusAutoLandscape,_that.showRemoteGitStatusBadge,_that.showBridgeNameInSessionList,_that.prioritizePinnedRunningSessions,_that.logoStyle,_that.selectedAppIcon,_that.appIconSupported,_that.terminalApp,_that.newSessionTabs,_that.showHiddenDirectories,_that.usageDisplayMode,_that.hiddenUsageKeys,_that.usageSummaryItems,_that.usageSummarySmart,_that.autoRenameCodexSessions,_that.showExtendedCodexEfforts,_that.showAntigravityTab,_that.autoRenameClaudeSessions,_that.defaultInputDelivery,_that.skillTriggerStyle,_that.modelPickerStyle,_that.enabledClaudeModels,_that.enabledCodexModels,_that.enabledAntigravityModels);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, String> localUrlSettings,  bool liteMode,  ChatDisplayFilter chatDisplayFilter,  Map<String, bool> sessionLiteModes,  ThemeMode themeMode,  String appLocaleId,  String speechLocaleId,  Set<String> fcmEnabledMachines,  Set<String> fcmPrivacyMachines,  String? activeMachineId,  bool fcmAvailable,  bool fcmSyncInProgress,  FcmStatusKey? fcmStatusKey,  int indentSize,  double textScale,  double multiPaneBreakpoint,  double codeFontSize,  CodeFontFamily codeFontFamily,  bool hideVoiceInput,  bool openGalleryDirectly,  ImagePasteShortcut imagePasteShortcut,  GitDiffInteractionMode gitDiffInteractionMode,  bool gitDiffFocusAutoLandscape,  bool showRemoteGitStatusBadge,  bool showBridgeNameInSessionList,  bool prioritizePinnedRunningSessions,  LogoStyle logoStyle,  AppIconVariant selectedAppIcon,  bool appIconSupported,  TerminalAppConfig terminalApp,  List<NewSessionTab> newSessionTabs,  bool showHiddenDirectories,  UsageDisplayMode usageDisplayMode,  Set<String> hiddenUsageKeys,  List<UsageSummaryItem>? usageSummaryItems,  bool usageSummarySmart,  bool autoRenameCodexSessions,  bool showExtendedCodexEfforts,  bool showAntigravityTab,  bool autoRenameClaudeSessions,  InputDelivery defaultInputDelivery,  SkillTriggerStyle skillTriggerStyle,  ModelPickerStyle modelPickerStyle,  Set<String> enabledClaudeModels,  Set<String> enabledCodexModels,  Set<String> enabledAntigravityModels)  $default,) {final _that = this;
switch (_that) {
case _SettingsState():
return $default(_that.localUrlSettings,_that.liteMode,_that.chatDisplayFilter,_that.sessionLiteModes,_that.themeMode,_that.appLocaleId,_that.speechLocaleId,_that.fcmEnabledMachines,_that.fcmPrivacyMachines,_that.activeMachineId,_that.fcmAvailable,_that.fcmSyncInProgress,_that.fcmStatusKey,_that.indentSize,_that.textScale,_that.multiPaneBreakpoint,_that.codeFontSize,_that.codeFontFamily,_that.hideVoiceInput,_that.openGalleryDirectly,_that.imagePasteShortcut,_that.gitDiffInteractionMode,_that.gitDiffFocusAutoLandscape,_that.showRemoteGitStatusBadge,_that.showBridgeNameInSessionList,_that.prioritizePinnedRunningSessions,_that.logoStyle,_that.selectedAppIcon,_that.appIconSupported,_that.terminalApp,_that.newSessionTabs,_that.showHiddenDirectories,_that.usageDisplayMode,_that.hiddenUsageKeys,_that.usageSummaryItems,_that.usageSummarySmart,_that.autoRenameCodexSessions,_that.showExtendedCodexEfforts,_that.showAntigravityTab,_that.autoRenameClaudeSessions,_that.defaultInputDelivery,_that.skillTriggerStyle,_that.modelPickerStyle,_that.enabledClaudeModels,_that.enabledCodexModels,_that.enabledAntigravityModels);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, String> localUrlSettings,  bool liteMode,  ChatDisplayFilter chatDisplayFilter,  Map<String, bool> sessionLiteModes,  ThemeMode themeMode,  String appLocaleId,  String speechLocaleId,  Set<String> fcmEnabledMachines,  Set<String> fcmPrivacyMachines,  String? activeMachineId,  bool fcmAvailable,  bool fcmSyncInProgress,  FcmStatusKey? fcmStatusKey,  int indentSize,  double textScale,  double multiPaneBreakpoint,  double codeFontSize,  CodeFontFamily codeFontFamily,  bool hideVoiceInput,  bool openGalleryDirectly,  ImagePasteShortcut imagePasteShortcut,  GitDiffInteractionMode gitDiffInteractionMode,  bool gitDiffFocusAutoLandscape,  bool showRemoteGitStatusBadge,  bool showBridgeNameInSessionList,  bool prioritizePinnedRunningSessions,  LogoStyle logoStyle,  AppIconVariant selectedAppIcon,  bool appIconSupported,  TerminalAppConfig terminalApp,  List<NewSessionTab> newSessionTabs,  bool showHiddenDirectories,  UsageDisplayMode usageDisplayMode,  Set<String> hiddenUsageKeys,  List<UsageSummaryItem>? usageSummaryItems,  bool usageSummarySmart,  bool autoRenameCodexSessions,  bool showExtendedCodexEfforts,  bool showAntigravityTab,  bool autoRenameClaudeSessions,  InputDelivery defaultInputDelivery,  SkillTriggerStyle skillTriggerStyle,  ModelPickerStyle modelPickerStyle,  Set<String> enabledClaudeModels,  Set<String> enabledCodexModels,  Set<String> enabledAntigravityModels)?  $default,) {final _that = this;
switch (_that) {
case _SettingsState() when $default != null:
return $default(_that.localUrlSettings,_that.liteMode,_that.chatDisplayFilter,_that.sessionLiteModes,_that.themeMode,_that.appLocaleId,_that.speechLocaleId,_that.fcmEnabledMachines,_that.fcmPrivacyMachines,_that.activeMachineId,_that.fcmAvailable,_that.fcmSyncInProgress,_that.fcmStatusKey,_that.indentSize,_that.textScale,_that.multiPaneBreakpoint,_that.codeFontSize,_that.codeFontFamily,_that.hideVoiceInput,_that.openGalleryDirectly,_that.imagePasteShortcut,_that.gitDiffInteractionMode,_that.gitDiffFocusAutoLandscape,_that.showRemoteGitStatusBadge,_that.showBridgeNameInSessionList,_that.prioritizePinnedRunningSessions,_that.logoStyle,_that.selectedAppIcon,_that.appIconSupported,_that.terminalApp,_that.newSessionTabs,_that.showHiddenDirectories,_that.usageDisplayMode,_that.hiddenUsageKeys,_that.usageSummaryItems,_that.usageSummarySmart,_that.autoRenameCodexSessions,_that.showExtendedCodexEfforts,_that.showAntigravityTab,_that.autoRenameClaudeSessions,_that.defaultInputDelivery,_that.skillTriggerStyle,_that.modelPickerStyle,_that.enabledClaudeModels,_that.enabledCodexModels,_that.enabledAntigravityModels);case _:
  return null;

}
}

}

/// @nodoc


class _SettingsState extends SettingsState {
  const _SettingsState({ Map<String, String> localUrlSettings = const {}, this.liteMode = false, this.chatDisplayFilter = ChatDisplayFilter.all,  Map<String, bool> sessionLiteModes = const {}, this.themeMode = ThemeMode.system, this.appLocaleId = '', this.speechLocaleId = '',  Set<String> fcmEnabledMachines = const {},  Set<String> fcmPrivacyMachines = const {}, this.activeMachineId, this.fcmAvailable = false, this.fcmSyncInProgress = false, this.fcmStatusKey, this.indentSize = 2, this.textScale = 1.0, this.multiPaneBreakpoint = kWorkspaceDefaultMultiPaneBreakpoint, this.codeFontSize = 12.0, this.codeFontFamily = CodeFontFamily.jetBrainsMono, this.hideVoiceInput = false, this.openGalleryDirectly = false, this.imagePasteShortcut = ImagePasteShortcut.ctrlV, this.gitDiffInteractionMode = GitDiffInteractionMode.quickActions, this.gitDiffFocusAutoLandscape = false, this.showRemoteGitStatusBadge = true, this.showBridgeNameInSessionList = true, this.prioritizePinnedRunningSessions = false, this.logoStyle = LogoStyle.standard, this.selectedAppIcon = AppIconVariant.defaultIcon, this.appIconSupported = false, this.terminalApp = TerminalAppConfig.empty,  List<NewSessionTab> newSessionTabs = defaultNewSessionTabs, this.showHiddenDirectories = false, this.usageDisplayMode = UsageDisplayMode.remaining,  Set<String> hiddenUsageKeys = const {},  List<UsageSummaryItem>? usageSummaryItems, this.usageSummarySmart = true, this.autoRenameCodexSessions = true, this.showExtendedCodexEfforts = false, this.showAntigravityTab = true, this.autoRenameClaudeSessions = false, this.defaultInputDelivery = InputDelivery.queue, this.skillTriggerStyle = SkillTriggerStyle.both, this.modelPickerStyle = ModelPickerStyle.bottomSheet,  Set<String> enabledClaudeModels = const {},  Set<String> enabledCodexModels = const {},  Set<String> enabledAntigravityModels = const {}}): _localUrlSettings = localUrlSettings,_sessionLiteModes = sessionLiteModes,_fcmEnabledMachines = fcmEnabledMachines,_fcmPrivacyMachines = fcmPrivacyMachines,_newSessionTabs = newSessionTabs,_hiddenUsageKeys = hiddenUsageKeys,_usageSummaryItems = usageSummaryItems,_enabledClaudeModels = enabledClaudeModels,_enabledCodexModels = enabledCodexModels,_enabledAntigravityModels = enabledAntigravityModels,super._();
  

 final  Map<String, String> _localUrlSettings;
@override@JsonKey() Map<String, String> get localUrlSettings {
  if (_localUrlSettings is EqualUnmodifiableMapView) return _localUrlSettings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_localUrlSettings);
}

@override@JsonKey() final  bool liteMode;
@override@JsonKey() final  ChatDisplayFilter chatDisplayFilter;
 final  Map<String, bool> _sessionLiteModes;
@override@JsonKey() Map<String, bool> get sessionLiteModes {
  if (_sessionLiteModes is EqualUnmodifiableMapView) return _sessionLiteModes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_sessionLiteModes);
}

/// Theme mode: system, light, or dark.
@override@JsonKey() final  ThemeMode themeMode;
/// App display locale ID (e.g. 'ja', 'en').
/// Empty string means follow the device default.
@override@JsonKey() final  String appLocaleId;
/// Locale ID for speech recognition (e.g. 'ja-JP', 'en-US').
/// Empty string means use device default.
@override@JsonKey() final  String speechLocaleId;
/// Set of Machine IDs that have push notifications enabled.
 final  Set<String> _fcmEnabledMachines;
/// Set of Machine IDs that have push notifications enabled.
@override@JsonKey() Set<String> get fcmEnabledMachines {
  if (_fcmEnabledMachines is EqualUnmodifiableSetView) return _fcmEnabledMachines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_fcmEnabledMachines);
}

/// Set of Machine IDs that have privacy mode enabled for push notifications.
 final  Set<String> _fcmPrivacyMachines;
/// Set of Machine IDs that have privacy mode enabled for push notifications.
@override@JsonKey() Set<String> get fcmPrivacyMachines {
  if (_fcmPrivacyMachines is EqualUnmodifiableSetView) return _fcmPrivacyMachines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_fcmPrivacyMachines);
}

/// Currently connected Machine ID (null when disconnected).
@override final  String? activeMachineId;
/// Whether Firebase Messaging is available in this runtime.
@override@JsonKey() final  bool fcmAvailable;
/// True while token registration/unregistration is being synchronized.
@override@JsonKey() final  bool fcmSyncInProgress;
/// Last push sync status key (resolved to localized string in UI).
@override final  FcmStatusKey? fcmStatusKey;
/// Indent size for list formatting (1-4 spaces).
@override@JsonKey() final  int indentSize;
/// App-specific multiplier applied on top of the system text scale.
@override@JsonKey() final  double textScale;
/// Usable window width at which the workspace splits into panes.
@override@JsonKey() final  double multiPaneBreakpoint;
/// Font size used only for code-oriented surfaces.
@override@JsonKey() final  double codeFontSize;
/// Font family used only for code-oriented surfaces.
@override@JsonKey() final  CodeFontFamily codeFontFamily;
/// Whether to hide the voice input button in the chat input bar.
@override@JsonKey() final  bool hideVoiceInput;
/// Whether tapping the image button opens the gallery without a menu.
@override@JsonKey() final  bool openGalleryDirectly;
/// Shortcut used to attach images from the clipboard on macOS.
@override@JsonKey() final  ImagePasteShortcut imagePasteShortcut;
/// How the Git diff screen maps horizontal gestures to actions.
@override@JsonKey() final  GitDiffInteractionMode gitDiffInteractionMode;
/// Whether Git diff focus mode should rotate mobile layouts to landscape.
@override@JsonKey() final  bool gitDiffFocusAutoLandscape;
/// Whether to show a subtle badge when the current branch can push/pull.
@override@JsonKey() final  bool showRemoteGitStatusBadge;
/// Whether to show the connected Bridge name in the session list.
@override@JsonKey() final  bool showBridgeNameInSessionList;
/// Whether pinned sessions (and sessions of pinned projects) move to the
/// top of the running sessions list. Off keeps the Bridge's order, so
/// pinning never reorders running sessions. Recent sessions are unaffected.
@override@JsonKey() final  bool prioritizePinnedRunningSessions;
/// How the Sozoro logo in the list headers is drawn.
@override@JsonKey() final  LogoStyle logoStyle;
/// Selected app icon preference for monthly Supporter perks.
@override@JsonKey() final  AppIconVariant selectedAppIcon;
/// Whether app icon switching is supported on the current platform.
@override@JsonKey() final  bool appIconSupported;
/// External terminal app configuration (preset or custom URL template).
@override@JsonKey() final  TerminalAppConfig terminalApp;
/// Visible tabs (and their order) in the new session sheet.
 final  List<NewSessionTab> _newSessionTabs;
/// Visible tabs (and their order) in the new session sheet.
@override@JsonKey() List<NewSessionTab> get newSessionTabs {
  if (_newSessionTabs is EqualUnmodifiableListView) return _newSessionTabs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_newSessionTabs);
}

/// Whether the new-session directory browser includes dot-directories.
@override@JsonKey() final  bool showHiddenDirectories;
/// Whether Codex usage limits are shown as remaining quota or used quota.
@override@JsonKey() final  UsageDisplayMode usageDisplayMode;
/// Usage entry keys hidden from the session list summary and settings card
/// (e.g. 'codex', 'antigravity:Claude and GPT models', 'antigravity').
 final  Set<String> _hiddenUsageKeys;
/// Usage entry keys hidden from the session list summary and settings card
/// (e.g. 'codex', 'antigravity:Claude and GPT models', 'antigravity').
@override@JsonKey() Set<String> get hiddenUsageKeys {
  if (_hiddenUsageKeys is EqualUnmodifiableSetView) return _hiddenUsageKeys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_hiddenUsageKeys);
}

/// Quota windows shown in the session list summary. Null until the user
/// customizes them, which shows the 5h window of each tool.
 final  List<UsageSummaryItem>? _usageSummaryItems;
/// Quota windows shown in the session list summary. Null until the user
/// customizes them, which shows the 5h window of each tool.
@override List<UsageSummaryItem>? get usageSummaryItems {
  final value = _usageSummaryItems;
  if (value == null) return null;
  if (_usageSummaryItems is EqualUnmodifiableListView) return _usageSummaryItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Whether the session list summary shows only 1w for a tool whose weekly
/// quota is exhausted.
@override@JsonKey() final  bool usageSummarySmart;
/// Whether new Codex sessions should be automatically named after the first turn.
@override@JsonKey() final  bool autoRenameCodexSessions;
/// Whether Max and Ultra appear in Codex Effort sliders when supported.
@override@JsonKey() final  bool showExtendedCodexEfforts;
/// Offer Antigravity in the new-session sheet when the Bridge has it.
@override@JsonKey() final  bool showAntigravityTab;
/// Whether new Claude sessions should be automatically named after the first turn.
@override@JsonKey() final  bool autoRenameClaudeSessions;
/// Default delivery for messages sent while the agent is working.
/// Long-pressing the send button uses the other delivery.
@override@JsonKey() final  InputDelivery defaultInputDelivery;
/// Which trigger the composer uses for skills (`/`, `\$`, or both).
@override@JsonKey() final  SkillTriggerStyle skillTriggerStyle;
/// How the model selector opens when tapping a model name in a panel.
@override@JsonKey() final  ModelPickerStyle modelPickerStyle;
/// Enabled Claude model IDs (empty means all available models are shown).
 final  Set<String> _enabledClaudeModels;
/// Enabled Claude model IDs (empty means all available models are shown).
@override@JsonKey() Set<String> get enabledClaudeModels {
  if (_enabledClaudeModels is EqualUnmodifiableSetView) return _enabledClaudeModels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_enabledClaudeModels);
}

/// Enabled Codex model IDs (empty means all available models are shown).
 final  Set<String> _enabledCodexModels;
/// Enabled Codex model IDs (empty means all available models are shown).
@override@JsonKey() Set<String> get enabledCodexModels {
  if (_enabledCodexModels is EqualUnmodifiableSetView) return _enabledCodexModels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_enabledCodexModels);
}

/// Enabled Antigravity model family IDs (empty means all models are shown).
 final  Set<String> _enabledAntigravityModels;
/// Enabled Antigravity model family IDs (empty means all models are shown).
@override@JsonKey() Set<String> get enabledAntigravityModels {
  if (_enabledAntigravityModels is EqualUnmodifiableSetView) return _enabledAntigravityModels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_enabledAntigravityModels);
}


/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettingsStateCopyWith<_SettingsState> get copyWith => __$SettingsStateCopyWithImpl<_SettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettingsState&&const DeepCollectionEquality().equals(other.localUrlSettings, _localUrlSettings)&&(identical(other.liteMode, liteMode) || other.liteMode == liteMode)&&(identical(other.chatDisplayFilter, chatDisplayFilter) || other.chatDisplayFilter == chatDisplayFilter)&&const DeepCollectionEquality().equals(other.sessionLiteModes, _sessionLiteModes)&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.appLocaleId, appLocaleId) || other.appLocaleId == appLocaleId)&&(identical(other.speechLocaleId, speechLocaleId) || other.speechLocaleId == speechLocaleId)&&const DeepCollectionEquality().equals(other.fcmEnabledMachines, _fcmEnabledMachines)&&const DeepCollectionEquality().equals(other.fcmPrivacyMachines, _fcmPrivacyMachines)&&(identical(other.activeMachineId, activeMachineId) || other.activeMachineId == activeMachineId)&&(identical(other.fcmAvailable, fcmAvailable) || other.fcmAvailable == fcmAvailable)&&(identical(other.fcmSyncInProgress, fcmSyncInProgress) || other.fcmSyncInProgress == fcmSyncInProgress)&&(identical(other.fcmStatusKey, fcmStatusKey) || other.fcmStatusKey == fcmStatusKey)&&(identical(other.indentSize, indentSize) || other.indentSize == indentSize)&&(identical(other.textScale, textScale) || other.textScale == textScale)&&(identical(other.multiPaneBreakpoint, multiPaneBreakpoint) || other.multiPaneBreakpoint == multiPaneBreakpoint)&&(identical(other.codeFontSize, codeFontSize) || other.codeFontSize == codeFontSize)&&(identical(other.codeFontFamily, codeFontFamily) || other.codeFontFamily == codeFontFamily)&&(identical(other.hideVoiceInput, hideVoiceInput) || other.hideVoiceInput == hideVoiceInput)&&(identical(other.openGalleryDirectly, openGalleryDirectly) || other.openGalleryDirectly == openGalleryDirectly)&&(identical(other.imagePasteShortcut, imagePasteShortcut) || other.imagePasteShortcut == imagePasteShortcut)&&(identical(other.gitDiffInteractionMode, gitDiffInteractionMode) || other.gitDiffInteractionMode == gitDiffInteractionMode)&&(identical(other.gitDiffFocusAutoLandscape, gitDiffFocusAutoLandscape) || other.gitDiffFocusAutoLandscape == gitDiffFocusAutoLandscape)&&(identical(other.showRemoteGitStatusBadge, showRemoteGitStatusBadge) || other.showRemoteGitStatusBadge == showRemoteGitStatusBadge)&&(identical(other.showBridgeNameInSessionList, showBridgeNameInSessionList) || other.showBridgeNameInSessionList == showBridgeNameInSessionList)&&(identical(other.prioritizePinnedRunningSessions, prioritizePinnedRunningSessions) || other.prioritizePinnedRunningSessions == prioritizePinnedRunningSessions)&&(identical(other.logoStyle, logoStyle) || other.logoStyle == logoStyle)&&(identical(other.selectedAppIcon, selectedAppIcon) || other.selectedAppIcon == selectedAppIcon)&&(identical(other.appIconSupported, appIconSupported) || other.appIconSupported == appIconSupported)&&(identical(other.terminalApp, terminalApp) || other.terminalApp == terminalApp)&&const DeepCollectionEquality().equals(other.newSessionTabs, _newSessionTabs)&&(identical(other.showHiddenDirectories, showHiddenDirectories) || other.showHiddenDirectories == showHiddenDirectories)&&(identical(other.usageDisplayMode, usageDisplayMode) || other.usageDisplayMode == usageDisplayMode)&&const DeepCollectionEquality().equals(other.hiddenUsageKeys, _hiddenUsageKeys)&&const DeepCollectionEquality().equals(other.usageSummaryItems, _usageSummaryItems)&&(identical(other.usageSummarySmart, usageSummarySmart) || other.usageSummarySmart == usageSummarySmart)&&(identical(other.autoRenameCodexSessions, autoRenameCodexSessions) || other.autoRenameCodexSessions == autoRenameCodexSessions)&&(identical(other.showExtendedCodexEfforts, showExtendedCodexEfforts) || other.showExtendedCodexEfforts == showExtendedCodexEfforts)&&(identical(other.showAntigravityTab, showAntigravityTab) || other.showAntigravityTab == showAntigravityTab)&&(identical(other.autoRenameClaudeSessions, autoRenameClaudeSessions) || other.autoRenameClaudeSessions == autoRenameClaudeSessions)&&(identical(other.defaultInputDelivery, defaultInputDelivery) || other.defaultInputDelivery == defaultInputDelivery)&&(identical(other.skillTriggerStyle, skillTriggerStyle) || other.skillTriggerStyle == skillTriggerStyle)&&(identical(other.modelPickerStyle, modelPickerStyle) || other.modelPickerStyle == modelPickerStyle)&&const DeepCollectionEquality().equals(other.enabledClaudeModels, _enabledClaudeModels)&&const DeepCollectionEquality().equals(other.enabledCodexModels, _enabledCodexModels)&&const DeepCollectionEquality().equals(other.enabledAntigravityModels, _enabledAntigravityModels));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,const DeepCollectionEquality().hash(_localUrlSettings),liteMode,chatDisplayFilter,const DeepCollectionEquality().hash(_sessionLiteModes),themeMode,appLocaleId,speechLocaleId,const DeepCollectionEquality().hash(_fcmEnabledMachines),const DeepCollectionEquality().hash(_fcmPrivacyMachines),activeMachineId,fcmAvailable,fcmSyncInProgress,fcmStatusKey,indentSize,textScale,multiPaneBreakpoint,codeFontSize,codeFontFamily,hideVoiceInput,openGalleryDirectly,imagePasteShortcut,gitDiffInteractionMode,gitDiffFocusAutoLandscape,showRemoteGitStatusBadge,showBridgeNameInSessionList,prioritizePinnedRunningSessions,logoStyle,selectedAppIcon,appIconSupported,terminalApp,const DeepCollectionEquality().hash(_newSessionTabs),showHiddenDirectories,usageDisplayMode,const DeepCollectionEquality().hash(_hiddenUsageKeys),const DeepCollectionEquality().hash(_usageSummaryItems),usageSummarySmart,autoRenameCodexSessions,showExtendedCodexEfforts,showAntigravityTab,autoRenameClaudeSessions,defaultInputDelivery,skillTriggerStyle,modelPickerStyle,const DeepCollectionEquality().hash(_enabledClaudeModels),const DeepCollectionEquality().hash(_enabledCodexModels),const DeepCollectionEquality().hash(_enabledAntigravityModels)]);
}

@override
String toString() {
    return 'SettingsState(localUrlSettings: $localUrlSettings, liteMode: $liteMode, chatDisplayFilter: $chatDisplayFilter, sessionLiteModes: $sessionLiteModes, themeMode: $themeMode, appLocaleId: $appLocaleId, speechLocaleId: $speechLocaleId, fcmEnabledMachines: $fcmEnabledMachines, fcmPrivacyMachines: $fcmPrivacyMachines, activeMachineId: $activeMachineId, fcmAvailable: $fcmAvailable, fcmSyncInProgress: $fcmSyncInProgress, fcmStatusKey: $fcmStatusKey, indentSize: $indentSize, textScale: $textScale, multiPaneBreakpoint: $multiPaneBreakpoint, codeFontSize: $codeFontSize, codeFontFamily: $codeFontFamily, hideVoiceInput: $hideVoiceInput, openGalleryDirectly: $openGalleryDirectly, imagePasteShortcut: $imagePasteShortcut, gitDiffInteractionMode: $gitDiffInteractionMode, gitDiffFocusAutoLandscape: $gitDiffFocusAutoLandscape, showRemoteGitStatusBadge: $showRemoteGitStatusBadge, showBridgeNameInSessionList: $showBridgeNameInSessionList, prioritizePinnedRunningSessions: $prioritizePinnedRunningSessions, logoStyle: $logoStyle, selectedAppIcon: $selectedAppIcon, appIconSupported: $appIconSupported, terminalApp: $terminalApp, newSessionTabs: $newSessionTabs, showHiddenDirectories: $showHiddenDirectories, usageDisplayMode: $usageDisplayMode, hiddenUsageKeys: $hiddenUsageKeys, usageSummaryItems: $usageSummaryItems, usageSummarySmart: $usageSummarySmart, autoRenameCodexSessions: $autoRenameCodexSessions, showExtendedCodexEfforts: $showExtendedCodexEfforts, showAntigravityTab: $showAntigravityTab, autoRenameClaudeSessions: $autoRenameClaudeSessions, defaultInputDelivery: $defaultInputDelivery, skillTriggerStyle: $skillTriggerStyle, modelPickerStyle: $modelPickerStyle, enabledClaudeModels: $enabledClaudeModels, enabledCodexModels: $enabledCodexModels, enabledAntigravityModels: $enabledAntigravityModels)';
}


}

/// @nodoc
abstract mixin class _$SettingsStateCopyWith<$Res> implements $SettingsStateCopyWith<$Res> {
  factory _$SettingsStateCopyWith(_SettingsState value, $Res Function(_SettingsState) _then) = __$SettingsStateCopyWithImpl;
@override @useResult
$Res call({
 Map<String, String> localUrlSettings, bool liteMode, ChatDisplayFilter chatDisplayFilter, Map<String, bool> sessionLiteModes, ThemeMode themeMode, String appLocaleId, String speechLocaleId, Set<String> fcmEnabledMachines, Set<String> fcmPrivacyMachines, String? activeMachineId, bool fcmAvailable, bool fcmSyncInProgress, FcmStatusKey? fcmStatusKey, int indentSize, double textScale, double multiPaneBreakpoint, double codeFontSize, CodeFontFamily codeFontFamily, bool hideVoiceInput, bool openGalleryDirectly, ImagePasteShortcut imagePasteShortcut, GitDiffInteractionMode gitDiffInteractionMode, bool gitDiffFocusAutoLandscape, bool showRemoteGitStatusBadge, bool showBridgeNameInSessionList, bool prioritizePinnedRunningSessions, LogoStyle logoStyle, AppIconVariant selectedAppIcon, bool appIconSupported, TerminalAppConfig terminalApp, List<NewSessionTab> newSessionTabs, bool showHiddenDirectories, UsageDisplayMode usageDisplayMode, Set<String> hiddenUsageKeys, List<UsageSummaryItem>? usageSummaryItems, bool usageSummarySmart, bool autoRenameCodexSessions, bool showExtendedCodexEfforts, bool showAntigravityTab, bool autoRenameClaudeSessions, InputDelivery defaultInputDelivery, SkillTriggerStyle skillTriggerStyle, ModelPickerStyle modelPickerStyle, Set<String> enabledClaudeModels, Set<String> enabledCodexModels, Set<String> enabledAntigravityModels
});




}
/// @nodoc
class __$SettingsStateCopyWithImpl<$Res>
    implements _$SettingsStateCopyWith<$Res> {
  __$SettingsStateCopyWithImpl(this._self, this._then);

  final _SettingsState _self;
  final $Res Function(_SettingsState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? localUrlSettings = null,Object? liteMode = null,Object? chatDisplayFilter = null,Object? sessionLiteModes = null,Object? themeMode = null,Object? appLocaleId = null,Object? speechLocaleId = null,Object? fcmEnabledMachines = null,Object? fcmPrivacyMachines = null,Object? activeMachineId = freezed,Object? fcmAvailable = null,Object? fcmSyncInProgress = null,Object? fcmStatusKey = freezed,Object? indentSize = null,Object? textScale = null,Object? multiPaneBreakpoint = null,Object? codeFontSize = null,Object? codeFontFamily = null,Object? hideVoiceInput = null,Object? openGalleryDirectly = null,Object? imagePasteShortcut = null,Object? gitDiffInteractionMode = null,Object? gitDiffFocusAutoLandscape = null,Object? showRemoteGitStatusBadge = null,Object? showBridgeNameInSessionList = null,Object? prioritizePinnedRunningSessions = null,Object? logoStyle = null,Object? selectedAppIcon = null,Object? appIconSupported = null,Object? terminalApp = null,Object? newSessionTabs = null,Object? showHiddenDirectories = null,Object? usageDisplayMode = null,Object? hiddenUsageKeys = null,Object? usageSummaryItems = freezed,Object? usageSummarySmart = null,Object? autoRenameCodexSessions = null,Object? showExtendedCodexEfforts = null,Object? showAntigravityTab = null,Object? autoRenameClaudeSessions = null,Object? defaultInputDelivery = null,Object? skillTriggerStyle = null,Object? modelPickerStyle = null,Object? enabledClaudeModels = null,Object? enabledCodexModels = null,Object? enabledAntigravityModels = null,}) {
  return _then(_SettingsState(
localUrlSettings: null == localUrlSettings ? _self._localUrlSettings : localUrlSettings // ignore: cast_nullable_to_non_nullable
as Map<String, String>,liteMode: null == liteMode ? _self.liteMode : liteMode // ignore: cast_nullable_to_non_nullable
as bool,chatDisplayFilter: null == chatDisplayFilter ? _self.chatDisplayFilter : chatDisplayFilter // ignore: cast_nullable_to_non_nullable
as ChatDisplayFilter,sessionLiteModes: null == sessionLiteModes ? _self._sessionLiteModes : sessionLiteModes // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,appLocaleId: null == appLocaleId ? _self.appLocaleId : appLocaleId // ignore: cast_nullable_to_non_nullable
as String,speechLocaleId: null == speechLocaleId ? _self.speechLocaleId : speechLocaleId // ignore: cast_nullable_to_non_nullable
as String,fcmEnabledMachines: null == fcmEnabledMachines ? _self._fcmEnabledMachines : fcmEnabledMachines // ignore: cast_nullable_to_non_nullable
as Set<String>,fcmPrivacyMachines: null == fcmPrivacyMachines ? _self._fcmPrivacyMachines : fcmPrivacyMachines // ignore: cast_nullable_to_non_nullable
as Set<String>,activeMachineId: freezed == activeMachineId ? _self.activeMachineId : activeMachineId // ignore: cast_nullable_to_non_nullable
as String?,fcmAvailable: null == fcmAvailable ? _self.fcmAvailable : fcmAvailable // ignore: cast_nullable_to_non_nullable
as bool,fcmSyncInProgress: null == fcmSyncInProgress ? _self.fcmSyncInProgress : fcmSyncInProgress // ignore: cast_nullable_to_non_nullable
as bool,fcmStatusKey: freezed == fcmStatusKey ? _self.fcmStatusKey : fcmStatusKey // ignore: cast_nullable_to_non_nullable
as FcmStatusKey?,indentSize: null == indentSize ? _self.indentSize : indentSize // ignore: cast_nullable_to_non_nullable
as int,textScale: null == textScale ? _self.textScale : textScale // ignore: cast_nullable_to_non_nullable
as double,multiPaneBreakpoint: null == multiPaneBreakpoint ? _self.multiPaneBreakpoint : multiPaneBreakpoint // ignore: cast_nullable_to_non_nullable
as double,codeFontSize: null == codeFontSize ? _self.codeFontSize : codeFontSize // ignore: cast_nullable_to_non_nullable
as double,codeFontFamily: null == codeFontFamily ? _self.codeFontFamily : codeFontFamily // ignore: cast_nullable_to_non_nullable
as CodeFontFamily,hideVoiceInput: null == hideVoiceInput ? _self.hideVoiceInput : hideVoiceInput // ignore: cast_nullable_to_non_nullable
as bool,openGalleryDirectly: null == openGalleryDirectly ? _self.openGalleryDirectly : openGalleryDirectly // ignore: cast_nullable_to_non_nullable
as bool,imagePasteShortcut: null == imagePasteShortcut ? _self.imagePasteShortcut : imagePasteShortcut // ignore: cast_nullable_to_non_nullable
as ImagePasteShortcut,gitDiffInteractionMode: null == gitDiffInteractionMode ? _self.gitDiffInteractionMode : gitDiffInteractionMode // ignore: cast_nullable_to_non_nullable
as GitDiffInteractionMode,gitDiffFocusAutoLandscape: null == gitDiffFocusAutoLandscape ? _self.gitDiffFocusAutoLandscape : gitDiffFocusAutoLandscape // ignore: cast_nullable_to_non_nullable
as bool,showRemoteGitStatusBadge: null == showRemoteGitStatusBadge ? _self.showRemoteGitStatusBadge : showRemoteGitStatusBadge // ignore: cast_nullable_to_non_nullable
as bool,showBridgeNameInSessionList: null == showBridgeNameInSessionList ? _self.showBridgeNameInSessionList : showBridgeNameInSessionList // ignore: cast_nullable_to_non_nullable
as bool,prioritizePinnedRunningSessions: null == prioritizePinnedRunningSessions ? _self.prioritizePinnedRunningSessions : prioritizePinnedRunningSessions // ignore: cast_nullable_to_non_nullable
as bool,logoStyle: null == logoStyle ? _self.logoStyle : logoStyle // ignore: cast_nullable_to_non_nullable
as LogoStyle,selectedAppIcon: null == selectedAppIcon ? _self.selectedAppIcon : selectedAppIcon // ignore: cast_nullable_to_non_nullable
as AppIconVariant,appIconSupported: null == appIconSupported ? _self.appIconSupported : appIconSupported // ignore: cast_nullable_to_non_nullable
as bool,terminalApp: null == terminalApp ? _self.terminalApp : terminalApp // ignore: cast_nullable_to_non_nullable
as TerminalAppConfig,newSessionTabs: null == newSessionTabs ? _self._newSessionTabs : newSessionTabs // ignore: cast_nullable_to_non_nullable
as List<NewSessionTab>,showHiddenDirectories: null == showHiddenDirectories ? _self.showHiddenDirectories : showHiddenDirectories // ignore: cast_nullable_to_non_nullable
as bool,usageDisplayMode: null == usageDisplayMode ? _self.usageDisplayMode : usageDisplayMode // ignore: cast_nullable_to_non_nullable
as UsageDisplayMode,hiddenUsageKeys: null == hiddenUsageKeys ? _self._hiddenUsageKeys : hiddenUsageKeys // ignore: cast_nullable_to_non_nullable
as Set<String>,usageSummaryItems: freezed == usageSummaryItems ? _self._usageSummaryItems : usageSummaryItems // ignore: cast_nullable_to_non_nullable
as List<UsageSummaryItem>?,usageSummarySmart: null == usageSummarySmart ? _self.usageSummarySmart : usageSummarySmart // ignore: cast_nullable_to_non_nullable
as bool,autoRenameCodexSessions: null == autoRenameCodexSessions ? _self.autoRenameCodexSessions : autoRenameCodexSessions // ignore: cast_nullable_to_non_nullable
as bool,showExtendedCodexEfforts: null == showExtendedCodexEfforts ? _self.showExtendedCodexEfforts : showExtendedCodexEfforts // ignore: cast_nullable_to_non_nullable
as bool,showAntigravityTab: null == showAntigravityTab ? _self.showAntigravityTab : showAntigravityTab // ignore: cast_nullable_to_non_nullable
as bool,autoRenameClaudeSessions: null == autoRenameClaudeSessions ? _self.autoRenameClaudeSessions : autoRenameClaudeSessions // ignore: cast_nullable_to_non_nullable
as bool,defaultInputDelivery: null == defaultInputDelivery ? _self.defaultInputDelivery : defaultInputDelivery // ignore: cast_nullable_to_non_nullable
as InputDelivery,skillTriggerStyle: null == skillTriggerStyle ? _self.skillTriggerStyle : skillTriggerStyle // ignore: cast_nullable_to_non_nullable
as SkillTriggerStyle,modelPickerStyle: null == modelPickerStyle ? _self.modelPickerStyle : modelPickerStyle // ignore: cast_nullable_to_non_nullable
as ModelPickerStyle,enabledClaudeModels: null == enabledClaudeModels ? _self._enabledClaudeModels : enabledClaudeModels // ignore: cast_nullable_to_non_nullable
as Set<String>,enabledCodexModels: null == enabledCodexModels ? _self._enabledCodexModels : enabledCodexModels // ignore: cast_nullable_to_non_nullable
as Set<String>,enabledAntigravityModels: null == enabledAntigravityModels ? _self._enabledAntigravityModels : enabledAntigravityModels // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
