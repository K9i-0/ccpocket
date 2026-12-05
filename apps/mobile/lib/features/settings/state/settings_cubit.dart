import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/logger.dart';
import '../../../models/app_icon.dart';
import '../../../models/logo_style.dart';
import '../../../models/chat_display_filter.dart';
import '../../../models/local_url_settings.dart';
import '../../../models/code_font_family.dart';
import '../../../models/git_diff_interaction_mode.dart';
import '../../../models/image_paste_shortcut.dart';
import '../../../models/messages.dart';
import '../../../models/model_picker_style.dart';
import '../../../models/new_session_tab.dart';
import '../../../models/skill_trigger_style.dart';
import '../../../models/terminal_app.dart';
import '../../../models/usage_summary_items.dart';
import '../../../services/app_icon_service.dart';
import '../../../services/bridge_service.dart';
import '../../../services/fcm_service.dart';
import '../../../services/machine_manager_service.dart';
import '../../../services/revenuecat_service.dart';
import '../../../services/shared_state_adapters.dart';
import '../../../services/shared_state_sync.dart';
import '../../../theme/code_text_style.dart';
import '../../../utils/platform_helper.dart';
import '../../../utils/uuid_v4.dart';
import '../../workspace/workspace_layout_metrics.dart';
import 'settings_state.dart';

/// Manages user settings with SharedPreferences persistence.
class SettingsCubit extends Cubit<SettingsState> {
  final SharedPreferences _prefs;
  final BridgeService? _bridge;
  final MachineManagerService? _machineManager;
  final FcmService _fcmService;
  final RevenueCatService? _revenueCat;
  final AppIconService _appIconService;
  StreamSubscription<BridgeConnectionState>? _bridgeSub;
  StreamSubscription<ServerMessage>? _bridgeMessagesSub;
  StreamSubscription<String>? _tokenRefreshSub;
  String? _activeToken;
  String? _activePushRegistrationRequestId;
  VoidCallback? _supporterListener;

  static const _localUrlKeyPrefix = 'local_url_settings:';
  static const _keyChatDisplayFilter = 'settings_chat_display_filter';
  static const _keyThemeMode = 'settings_theme_mode';
  static const _keyAppLocale = 'settings_app_locale';
  static const _keySpeechLocale = 'settings_speech_locale';
  static const _keyFcmMachines = 'settings_fcm_machines';
  static const _keyFcmPrivacyMachines = 'settings_fcm_privacy_machines';

  static const _keyHideVoiceInput = 'settings_hide_voice_input';
  static const _keyOpenGalleryDirectly = 'settings_open_gallery_directly';
  static const _keyImagePasteShortcut = 'settings_image_paste_shortcut';
  static const _keyGitDiffInteractionMode =
      'settings_git_diff_interaction_mode';
  static const _keyGitDiffFocusAutoLandscape =
      'settings_git_diff_focus_auto_landscape';
  static const _keyShowRemoteGitStatusBadge =
      'settings_show_remote_git_status_badge';
  static const _keyShowBridgeNameInSessionList =
      'settings_show_bridge_name_in_session_list';
  static const _keyPrioritizePinnedRunningSessions =
      'settings_prioritize_pinned_running_sessions';
  static const _keySelectedAppIcon = 'settings_selected_app_icon';
  static const _keyLogoStyle = 'settings_logo_style';
  static const _keyTerminalApp = 'settings_terminal_app';
  static const _keyNewSessionTabs = 'settings_new_session_tabs';
  static const _keyShowHiddenDirectories = 'settings_show_hidden_directories';
  static const _keyUsageDisplayMode = 'settings_usage_display_mode';
  static const _keyHiddenUsageKeys = 'settings_hidden_usage_keys';
  static const _keyUsageSummaryItems = 'settings_usage_summary_items';
  static const _keyUsageSummarySmart = 'settings_usage_summary_smart';
  static const _keyAutoRenameCodexSessions = 'autoRenameCodexSessions';
  static const _keyShowAntigravityTab = 'settings_show_antigravity_tab';
  static const _keyShowExtendedCodexEfforts =
      'settings_show_extended_codex_efforts';
  static const _keyAutoRenameClaudeSessions = 'autoRenameClaudeSessions';
  static const _keyDefaultInputDelivery = 'settings_default_input_delivery';
  static const _keySkillTriggerStyle = 'settings_skill_trigger_style';
  static const _keyModelPickerStyle = 'settings_model_picker_style';
  static const _keyEnabledClaudeModels = 'settings_enabled_claude_models';
  static const _keyEnabledCodexModels = 'settings_enabled_codex_models';
  static const _keyEnabledAntigravityModels =
      'settings_enabled_antigravity_models';
  static const _keyTextScale = 'settings_text_scale';
  static const _keyMultiPaneBreakpoint = 'settings_multi_pane_breakpoint';
  static const _keyCodeFontSize = 'settings_code_font_size';
  static const _keyCodeFontFamily = 'settings_code_font_family';
  static const minTextScale = 0.8;
  static const mobileMaxTextScale = 1.0;
  static const desktopMaxTextScale = 1.4;
  static const textScaleZoomStep = 0.1;

  /// Upper bound for app text scale: compact-only on mobile, zoomable up to
  /// 140% on desktop.
  static double get maxTextScale =>
      isDesktopPlatform ? desktopMaxTextScale : mobileMaxTextScale;
  // Legacy key for migration
  static const _keyIndentSize = 'settings_indent_size';
  // Legacy key for migration
  static const _keyFcmEnabled = 'settings_fcm_enabled';

  SettingsCubit(
    this._prefs, {
    BridgeService? bridgeService,
    MachineManagerService? machineManager,
    FcmService? fcmService,
    RevenueCatService? revenueCatService,
    AppIconService? appIconService,
  }) : _bridge = bridgeService,
       _machineManager = machineManager,
       _fcmService = fcmService ?? FcmService(),
       _revenueCat = revenueCatService,
       _appIconService = appIconService ?? AppIconService(),
       super(
         _load(_prefs).copyWith(
           appIconSupported:
               (appIconService ?? AppIconService()).isSupportedPlatform,
         ),
       ) {
    if (state.chatDisplayFilter.preset == ChatDisplayPreset.custom) {
      _lastCustomDisplayFilter = state.chatDisplayFilter;
    }
    _syncPerformanceMode();
    final bridge = _bridge;
    if (bridge != null) {
      _bridgeMessagesSub = bridge.messages.listen((message) {
        if (message case PushRegistrationResultMessage()) {
          _handlePushRegistrationResult(message);
        }
      });
      _bridgeSub = bridge.connectionStatus.listen((status) {
        if (status == BridgeConnectionState.connected) {
          emit(state.copyWith(activeMachineId: null, fcmStatusKey: null));
          _updateActiveMachine();
          if (state.fcmEnabled) {
            unawaited(_syncPushRegistration());
          }
        } else {
          _activePushRegistrationRequestId = null;
          emit(state.copyWith(activeMachineId: null, fcmStatusKey: null));
        }
      });
      // Resolve active machine if already connected at init time
      if (bridge.isConnected) {
        _updateActiveMachine();
      }
    }
    final revenueCat = _revenueCat;
    if (revenueCat != null) {
      _supporterListener = _handleSupporterStateChanged;
      revenueCat.supporterState.addListener(_supporterListener!);
    }
    if (state.fcmEnabledMachines.isNotEmpty) {
      unawaited(_initializePush());
    }
    unawaited(_initializeAppIconSupport());
    unawaited(_syncAppIcon(force: true));
  }

  /// Resolve the currently connected Machine ID from the bridge URL.
  void _updateActiveMachine() {
    final bridge = _bridge;
    final manager = _machineManager;
    if (bridge == null || manager == null) return;

    final url = bridge.lastUrl;
    if (url == null) return;

    final uri = Uri.tryParse(
      url.replaceFirst('ws://', 'http://').replaceFirst('wss://', 'https://'),
    );
    if (uri == null) return;

    final machine = manager.findByBridgeEndpoint(
      uri.host,
      uri.port != 0 ? uri.port : 8765,
    );
    if (machine != null) {
      emit(state.copyWith(activeMachineId: machine.id));
    }
  }

  static SettingsState _load(SharedPreferences prefs) {
    final themeModeIndex = prefs.getInt(_keyThemeMode);
    final appLocale = prefs.getString(_keyAppLocale) ?? '';
    final speechLocale = prefs.getString(_keySpeechLocale);

    // Load per-machine FCM set
    var fcmMachines = <String>{};
    final machinesJson = prefs.getString(_keyFcmMachines);
    if (machinesJson != null) {
      final list = jsonDecode(machinesJson) as List;
      fcmMachines = list.cast<String>().toSet();
    } else {
      // Migrate from legacy global fcmEnabled: read machine IDs directly
      // from SharedPreferences (MachineManagerService may not be initialized yet)
      final legacyEnabled = prefs.getBool(_keyFcmEnabled) ?? false;
      if (legacyEnabled) {
        final machinesRaw = prefs.getString('machines_v2');
        if (machinesRaw != null) {
          try {
            final list = jsonDecode(machinesRaw) as List;
            fcmMachines = list
                .cast<Map<String, dynamic>>()
                .map((m) => m['id'] as String)
                .toSet();
          } catch (_) {
            // Ignore parse errors during migration
          }
        }
        // Persist migrated data and remove legacy key
        prefs.setString(_keyFcmMachines, jsonEncode(fcmMachines.toList()));
        prefs.remove(_keyFcmEnabled);
      }
    }

    // Load per-machine privacy mode set
    var fcmPrivacyMachines = <String>{};
    final privacyJson = prefs.getString(_keyFcmPrivacyMachines);
    if (privacyJson != null) {
      final list = jsonDecode(privacyJson) as List;
      fcmPrivacyMachines = list.cast<String>().toSet();
    }

    final indentSize = prefs.getInt(_keyIndentSize) ?? 2;
    final textScale = prefs.getDouble(_keyTextScale) ?? 1.0;
    final multiPaneBreakpoint = normalizeWorkspaceMultiPaneBreakpoint(
      prefs.getDouble(_keyMultiPaneBreakpoint) ??
          kWorkspaceDefaultMultiPaneBreakpoint,
    );
    final codeFontSize =
        prefs.getDouble(_keyCodeFontSize) ?? defaultCodeFontSize;
    final codeFontFamily = codeFontFamilyFromRaw(
      prefs.getString(_keyCodeFontFamily),
    );
    final hideVoiceInput = prefs.getBool(_keyHideVoiceInput) ?? false;
    final openGalleryDirectly = prefs.getBool(_keyOpenGalleryDirectly) ?? false;
    final imagePasteShortcut = imagePasteShortcutFromRaw(
      prefs.getString(_keyImagePasteShortcut),
    );
    final gitDiffInteractionMode = gitDiffInteractionModeFromRaw(
      prefs.getString(_keyGitDiffInteractionMode),
    );
    final gitDiffFocusAutoLandscape =
        prefs.getBool(_keyGitDiffFocusAutoLandscape) ?? false;
    final showRemoteGitStatusBadge =
        prefs.getBool(_keyShowRemoteGitStatusBadge) ?? true;
    final showBridgeNameInSessionList =
        prefs.getBool(_keyShowBridgeNameInSessionList) ?? true;
    final prioritizePinnedRunningSessions =
        prefs.getBool(_keyPrioritizePinnedRunningSessions) ?? false;
    final selectedAppIcon = appIconVariantFromId(
      prefs.getString(_keySelectedAppIcon),
    );
    final logoStyle = logoStyleFromId(prefs.getString(_keyLogoStyle));
    final usageDisplayMode = _usageDisplayModeFromRaw(
      prefs.getString(_keyUsageDisplayMode),
    );
    final hiddenUsageKeys = _loadStringSet(prefs, _keyHiddenUsageKeys);
    final usageSummaryItems = usageSummaryItemsFromJson(
      prefs.getString(_keyUsageSummaryItems),
    );
    final usageSummarySmart = prefs.getBool(_keyUsageSummarySmart) ?? true;
    final autoRenameCodexSessions =
        prefs.getBool(_keyAutoRenameCodexSessions) ?? true;
    final showExtendedCodexEfforts =
        prefs.getBool(_keyShowExtendedCodexEfforts) ?? false;
    final autoRenameClaudeSessions =
        prefs.getBool(_keyAutoRenameClaudeSessions) ?? false;
    final defaultInputDelivery =
        InputDelivery.fromValue(prefs.getString(_keyDefaultInputDelivery)) ??
        InputDelivery.queue;
    final skillTriggerStyle =
        SkillTriggerStyle.fromValue(prefs.getString(_keySkillTriggerStyle)) ??
        SkillTriggerStyle.both;
    final modelPickerStyle =
        ModelPickerStyle.fromValue(prefs.getString(_keyModelPickerStyle)) ??
        ModelPickerStyle.bottomSheet;
    final enabledClaudeModels = _loadStringSet(prefs, _keyEnabledClaudeModels);
    final enabledCodexModels = _loadStringSet(prefs, _keyEnabledCodexModels);
    final enabledAntigravityModels = _loadStringSet(
      prefs,
      _keyEnabledAntigravityModels,
    );
    final showHiddenDirectories =
        prefs.getBool(_keyShowHiddenDirectories) ?? false;

    // Load terminal app config
    var terminalApp = TerminalAppConfig.empty;
    final terminalJson = prefs.getString(_keyTerminalApp);
    if (terminalJson != null) {
      try {
        final map = jsonDecode(terminalJson) as Map<String, dynamic>;
        terminalApp = TerminalAppConfig.fromJson(map);
      } catch (_) {
        // Ignore parse errors
      }
    }

    // Load new session tabs
    var newSessionTabs = defaultNewSessionTabs;
    final tabsJson = prefs.getString(_keyNewSessionTabs);
    if (tabsJson != null) {
      newSessionTabs = tabsFromJson(tabsJson) ?? defaultNewSessionTabs;
    }

    final savedDisplayFilter = ChatDisplayFilter.fromJsonString(
      prefs.getString(_keyChatDisplayFilter),
    );
    final legacyLiteMode = prefs.getBool('settings_lite_mode') ?? false;
    final chatDisplayFilter =
        savedDisplayFilter ??
        (legacyLiteMode
            ? ChatDisplayFilter.recommended
            : ChatDisplayFilter.all);

    return SettingsState(
      liteMode: chatDisplayFilter.isFiltered,
      chatDisplayFilter: chatDisplayFilter,
      sessionLiteModes: {
        for (final key in prefs.getKeys().where(
          (key) => key.startsWith('settings_session_lite_mode:'),
        ))
          key.substring('settings_session_lite_mode:'.length):
              prefs.getBool(key) ?? false,
      },
      localUrlSettings: {
        for (final key in prefs.getKeys().where(
          (key) => key.startsWith(_localUrlKeyPrefix),
        ))
          key.substring(_localUrlKeyPrefix.length): prefs.getString(key) ?? '',
      },
      themeMode:
          (themeModeIndex != null &&
              themeModeIndex >= 0 &&
              themeModeIndex < ThemeMode.values.length)
          ? ThemeMode.values[themeModeIndex]
          : ThemeMode.system,
      appLocaleId: appLocale,
      speechLocaleId: speechLocale ?? '',
      fcmEnabledMachines: fcmMachines,
      fcmPrivacyMachines: fcmPrivacyMachines,
      indentSize: indentSize.clamp(1, 4),
      textScale: textScale.clamp(minTextScale, maxTextScale),
      multiPaneBreakpoint: multiPaneBreakpoint,
      codeFontSize: codeFontSize.clamp(minCodeFontSize, maxCodeFontSize),
      codeFontFamily: codeFontFamily,
      hideVoiceInput: hideVoiceInput,
      openGalleryDirectly: openGalleryDirectly,
      imagePasteShortcut: imagePasteShortcut,
      gitDiffInteractionMode: gitDiffInteractionMode,
      gitDiffFocusAutoLandscape: gitDiffFocusAutoLandscape,
      showRemoteGitStatusBadge: showRemoteGitStatusBadge,
      showBridgeNameInSessionList: showBridgeNameInSessionList,
      prioritizePinnedRunningSessions: prioritizePinnedRunningSessions,
      selectedAppIcon: selectedAppIcon,
      logoStyle: logoStyle,
      terminalApp: terminalApp,
      newSessionTabs: newSessionTabs,
      showHiddenDirectories: showHiddenDirectories,
      usageDisplayMode: usageDisplayMode,
      hiddenUsageKeys: hiddenUsageKeys,
      usageSummaryItems: usageSummaryItems,
      usageSummarySmart: usageSummarySmart,
      autoRenameCodexSessions: autoRenameCodexSessions,
      showExtendedCodexEfforts: showExtendedCodexEfforts,
      // Antigravity used to be offered only next to both other agents. A
      // setting saved with a single agent keeps it off unless it was chosen.
      showAntigravityTab:
          prefs.getBool(_keyShowAntigravityTab) ??
          newSessionTabs.where(configurableNewSessionTabs.contains).length != 1,
      autoRenameClaudeSessions: autoRenameClaudeSessions,
      defaultInputDelivery: defaultInputDelivery,
      skillTriggerStyle: skillTriggerStyle,
      modelPickerStyle: modelPickerStyle,
      enabledClaudeModels: enabledClaudeModels,
      enabledCodexModels: enabledCodexModels,
      enabledAntigravityModels: enabledAntigravityModels,
    );
  }

  static Set<String> _loadStringSet(SharedPreferences prefs, String key) {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return {
          for (final item in decoded)
            if (item is String && item.isNotEmpty) item,
        };
      }
    } catch (_) {
      // Ignore malformed persisted values.
    }
    return const {};
  }

  ChatDisplayFilter? _lastCustomDisplayFilter;

  ChatDisplayFilter? get lastCustomDisplayFilter => _lastCustomDisplayFilter;

  void _syncPerformanceMode() {
    _bridge?.configureDisplayFilters(state.chatDisplayFilter, {
      for (final entry in state.sessionLiteModes.entries)
        entry.key: entry.value
            ? ChatDisplayFilter.recommended
            : ChatDisplayFilter.all,
    });
  }

  void setChatDisplayFilter(ChatDisplayFilter filter) {
    if (filter.preset == ChatDisplayPreset.custom) {
      _lastCustomDisplayFilter = filter;
    }
    _prefs.setString(_keyChatDisplayFilter, filter.toJsonString());
    _prefs.setBool('settings_lite_mode', filter.isFiltered);
    emit(
      state.copyWith(chatDisplayFilter: filter, liteMode: filter.isFiltered),
    );
    _syncPerformanceMode();
  }

  void setChatDisplayPreset(ChatDisplayPreset preset) {
    switch (preset) {
      case ChatDisplayPreset.all:
        setChatDisplayFilter(ChatDisplayFilter.all);
      case ChatDisplayPreset.recommended:
        setChatDisplayFilter(ChatDisplayFilter.recommended);
      case ChatDisplayPreset.custom:
        final remembered = _lastCustomDisplayFilter;
        if (remembered != null) {
          setChatDisplayFilter(remembered);
        }
    }
  }

  void setLiteMode(bool enabled) {
    setChatDisplayFilter(
      enabled ? ChatDisplayFilter.recommended : ChatDisplayFilter.all,
    );
  }

  void setSessionLiteMode(String sessionId, bool? enabled) {
    final overrides = Map<String, bool>.from(state.sessionLiteModes);
    final key = 'settings_session_lite_mode:$sessionId';
    if (enabled == null) {
      overrides.remove(sessionId);
      _prefs.remove(key);
    } else {
      overrides[sessionId] = enabled;
      _prefs.setBool(key, enabled);
    }
    emit(state.copyWith(sessionLiteModes: overrides));
    _syncPerformanceMode();
  }

  static UsageDisplayMode _usageDisplayModeFromRaw(String? raw) {
    return switch (raw) {
      'used' => UsageDisplayMode.used,
      _ => UsageDisplayMode.remaining,
    };
  }

  Future<void> _initializeAppIconSupport() async {
    final supported = await _appIconService.isSupported();
    if (isClosed) return;
    if (supported == state.appIconSupported) return;
    emit(state.copyWith(appIconSupported: supported));
  }

  Future<void> _initializePush() async {
    final bridge = _bridge;
    if (bridge == null) return;
    final available = await _fcmService.init();
    emit(
      state.copyWith(
        fcmAvailable: available,
        fcmStatusKey: available ? null : FcmStatusKey.unavailable,
      ),
    );
    if (!available) return;

    _ensureTokenRefreshSubscription();

    if (state.fcmEnabled) {
      await _syncPushRegistration();
    }
  }

  void _ensureTokenRefreshSubscription() {
    if (_tokenRefreshSub != null) return;
    final bridge = _bridge;
    if (bridge == null) return;

    _tokenRefreshSub = _fcmService.onTokenRefresh.listen((token) {
      final previousToken = _fcmService.cacheToken(token);
      _activeToken = token;
      if (state.fcmEnabled) {
        emit(state.copyWith(fcmStatusKey: FcmStatusKey.enabledPending));
      }
      if (state.fcmEnabled && previousToken != null && previousToken != token) {
        bridge.unregisterPushToken(previousToken);
      }
      if (state.fcmEnabled) {
        unawaited(_syncPushRegistration());
      }
    });
  }

  void setThemeMode(ThemeMode mode) {
    _prefs.setInt(_keyThemeMode, mode.index);
    emit(state.copyWith(themeMode: mode));
  }

  void setAppLocaleId(String localeId) {
    _prefs.setString(_keyAppLocale, localeId);
    emit(state.copyWith(appLocaleId: localeId));
    // Auto-sync push notification locale when app language changes
    if (state.fcmEnabled) {
      unawaited(_syncPushRegistration());
    }
  }

  /// Re-register push token with the current locale.
  /// Called from the "Update notification language" button in settings.
  Future<void> syncPushLocale() async {
    if (!state.fcmEnabled) return;
    emit(state.copyWith(fcmSyncInProgress: true, fcmStatusKey: null));
    await _syncPushRegistration();
  }

  void setIndentSize(int size) {
    final clamped = size.clamp(1, 4);
    _prefs.setInt(_keyIndentSize, clamped);
    emit(state.copyWith(indentSize: clamped));
  }

  void setTextScale(double scale) {
    final clamped = scale.clamp(minTextScale, maxTextScale);
    _prefs.setDouble(_keyTextScale, clamped);
    emit(state.copyWith(textScale: clamped));
  }

  static double _roundTextScale(double value) => (value * 100).round() / 100.0;

  void zoomIn() =>
      setTextScale(_roundTextScale(state.textScale + textScaleZoomStep));

  void zoomOut() =>
      setTextScale(_roundTextScale(state.textScale - textScaleZoomStep));

  void resetZoom() => setTextScale(1.0);

  void setMultiPaneBreakpoint(double width) {
    final normalized = normalizeWorkspaceMultiPaneBreakpoint(width);
    if (normalized == kWorkspaceDefaultMultiPaneBreakpoint) {
      _prefs.remove(_keyMultiPaneBreakpoint);
    } else {
      _prefs.setDouble(_keyMultiPaneBreakpoint, normalized);
    }
    emit(state.copyWith(multiPaneBreakpoint: normalized));
  }

  void setCodeFontSize(double size) {
    final clamped = size.clamp(minCodeFontSize, maxCodeFontSize);
    _prefs.setDouble(_keyCodeFontSize, clamped);
    emit(state.copyWith(codeFontSize: clamped));
  }

  void setCodeFontFamily(CodeFontFamily family) {
    _prefs.setString(_keyCodeFontFamily, family.id);
    emit(state.copyWith(codeFontFamily: family));
  }

  void setHideVoiceInput(bool hide) {
    _prefs.setBool(_keyHideVoiceInput, hide);
    emit(state.copyWith(hideVoiceInput: hide));
  }

  void setOpenGalleryDirectly(bool enabled) {
    _prefs.setBool(_keyOpenGalleryDirectly, enabled);
    emit(state.copyWith(openGalleryDirectly: enabled));
  }

  void setImagePasteShortcut(ImagePasteShortcut shortcut) {
    _prefs.setString(_keyImagePasteShortcut, shortcut.name);
    emit(state.copyWith(imagePasteShortcut: shortcut));
  }

  void setGitDiffInteractionMode(GitDiffInteractionMode mode) {
    _prefs.setString(_keyGitDiffInteractionMode, mode.name);
    emit(state.copyWith(gitDiffInteractionMode: mode));
  }

  void setGitDiffFocusAutoLandscape(bool enabled) {
    _prefs.setBool(_keyGitDiffFocusAutoLandscape, enabled);
    emit(state.copyWith(gitDiffFocusAutoLandscape: enabled));
  }

  void setShowRemoteGitStatusBadge(bool show) {
    _prefs.setBool(_keyShowRemoteGitStatusBadge, show);
    emit(state.copyWith(showRemoteGitStatusBadge: show));
  }

  void setShowBridgeNameInSessionList(bool show) {
    _prefs.setBool(_keyShowBridgeNameInSessionList, show);
    emit(state.copyWith(showBridgeNameInSessionList: show));
  }

  void setPrioritizePinnedRunningSessions(bool prioritize) {
    _prefs.setBool(_keyPrioritizePinnedRunningSessions, prioritize);
    emit(state.copyWith(prioritizePinnedRunningSessions: prioritize));
  }

  void setLogoStyle(LogoStyle style) {
    _prefs.setString(_keyLogoStyle, style.id);
    emit(state.copyWith(logoStyle: style));
  }

  Future<void> setSelectedAppIcon(AppIconVariant icon) async {
    await _prefs.setString(_keySelectedAppIcon, icon.id);
    emit(state.copyWith(selectedAppIcon: icon));
    await _syncAppIcon(force: true, allowResetToDefault: true);
  }

  void setSpeechLocaleId(String localeId) {
    _prefs.setString(_keySpeechLocale, localeId);
    emit(state.copyWith(speechLocaleId: localeId));
  }

  LocalUrlSettings localUrlSettingsFor(String? bridgeUrl) =>
      LocalUrlSettings.decode(
        state.localUrlSettings[localUrlConnectionKey(bridgeUrl)],
      );

  Future<void> setLocalUrlSettings(
    String bridgeUrl,
    LocalUrlSettings settings,
  ) async {
    final key = localUrlConnectionKey(bridgeUrl);
    if (key == null) return;
    final encoded = settings.encode();
    await _prefs.setString('$_localUrlKeyPrefix$key', encoded);
    if (!isClosed) {
      emit(
        state.copyWith(
          localUrlSettings: {...state.localUrlSettings, key: encoded},
        ),
      );
    }
  }

  void setTerminalApp(TerminalAppConfig config) {
    _prefs.setString(_keyTerminalApp, jsonEncode(config.toJson()));
    emit(state.copyWith(terminalApp: config));
  }

  void clearTerminalApp() {
    _prefs.remove(_keyTerminalApp);
    emit(state.copyWith(terminalApp: TerminalAppConfig.empty));
  }

  void setNewSessionTabs(List<NewSessionTab> tabs) {
    _prefs.setString(_keyNewSessionTabs, tabsToJson(tabs));
    emit(state.copyWith(newSessionTabs: tabs));
  }

  void setShowHiddenDirectories(bool show) {
    _prefs.setBool(_keyShowHiddenDirectories, show);
    emit(state.copyWith(showHiddenDirectories: show));
  }

  /// Switches one agent on or off. The last enabled agent stays on.
  void setAgentEnabled(NewSessionTab agent, bool enabled) {
    final current = enabledAgents(
      state.newSessionTabs,
      antigravity: state.showAntigravityTab,
    );
    if (current.contains(agent) == enabled) return;
    if (!enabled && current.length == 1) return;
    // From here on the Antigravity choice is the user's, not a default.
    if (!_prefs.containsKey(_keyShowAntigravityTab)) {
      _prefs.setBool(_keyShowAntigravityTab, state.showAntigravityTab);
    }
    if (agent == NewSessionTab.antigravity) {
      setShowAntigravityTab(enabled);
    } else {
      setNewSessionTabs(tabsWithAgent(state.newSessionTabs, agent, enabled));
    }
  }

  void setUsageDisplayMode(UsageDisplayMode mode) {
    _prefs.setString(_keyUsageDisplayMode, mode.name);
    emit(state.copyWith(usageDisplayMode: mode));
  }

  void setHiddenUsageKeys(Set<String> keys) {
    final normalized = Set<String>.unmodifiable(keys);
    _saveStringSet(_keyHiddenUsageKeys, normalized);
    emit(state.copyWith(hiddenUsageKeys: normalized));
  }

  /// Saves the windows shown in the session list summary. Null restores the
  /// default selection.
  void setUsageSummaryItems(List<UsageSummaryItem>? items) {
    final normalized = items == null
        ? null
        : List<UsageSummaryItem>.unmodifiable(items);
    if (normalized == null) {
      _prefs.remove(_keyUsageSummaryItems);
    } else {
      _prefs.setString(
        _keyUsageSummaryItems,
        usageSummaryItemsToJson(normalized),
      );
    }
    emit(state.copyWith(usageSummaryItems: normalized));
  }

  void setUsageSummarySmart(bool enabled) {
    _prefs.setBool(_keyUsageSummarySmart, enabled);
    emit(state.copyWith(usageSummarySmart: enabled));
  }

  void setAutoRenameCodexSessions(bool enabled) {
    _prefs.setBool(_keyAutoRenameCodexSessions, enabled);
    emit(state.copyWith(autoRenameCodexSessions: enabled));
    SharedStateSync.instance?.set(SharedStateKeys.autoRenameCodex, enabled);
  }

  /// The auto-rename switches are shared through the Bridge
  /// (docs/shared-state.md). Only a switch the user has set is offered.
  late final SharedStateAdapter sharedStateAdapter = _AutoRenameAdapter(this);

  Map<String, Object> _sharedAutoRename() => {
    if (_prefs.containsKey(_keyAutoRenameClaudeSessions))
      SharedStateKeys.autoRenameClaude: state.autoRenameClaudeSessions,
    if (_prefs.containsKey(_keyAutoRenameCodexSessions))
      SharedStateKeys.autoRenameCodex: state.autoRenameCodexSessions,
  };

  Future<void> _applySharedAutoRename(String key, Object? value) async {
    if (value is! bool || isClosed) return;
    if (key == SharedStateKeys.autoRenameClaude) {
      await _prefs.setBool(_keyAutoRenameClaudeSessions, value);
      emit(state.copyWith(autoRenameClaudeSessions: value));
    } else if (key == SharedStateKeys.autoRenameCodex) {
      await _prefs.setBool(_keyAutoRenameCodexSessions, value);
      emit(state.copyWith(autoRenameCodexSessions: value));
    }
  }

  void setDefaultInputDelivery(InputDelivery delivery) {
    if (delivery == state.defaultInputDelivery) return;
    _prefs.setString(_keyDefaultInputDelivery, delivery.value);
    emit(state.copyWith(defaultInputDelivery: delivery));
  }

  void setSkillTriggerStyle(SkillTriggerStyle style) {
    if (style == state.skillTriggerStyle) return;
    _prefs.setString(_keySkillTriggerStyle, style.value);
    emit(state.copyWith(skillTriggerStyle: style));
  }

  void setModelPickerStyle(ModelPickerStyle style) {
    if (style == state.modelPickerStyle) return;
    _prefs.setString(_keyModelPickerStyle, style.value);
    emit(state.copyWith(modelPickerStyle: style));
  }

  void setEnabledClaudeModels(Set<String> models) {
    final normalized = Set<String>.unmodifiable(models);
    _saveStringSet(_keyEnabledClaudeModels, normalized);
    emit(state.copyWith(enabledClaudeModels: normalized));
  }

  void setEnabledCodexModels(Set<String> models) {
    final normalized = Set<String>.unmodifiable(models);
    _saveStringSet(_keyEnabledCodexModels, normalized);
    emit(state.copyWith(enabledCodexModels: normalized));
  }

  void setEnabledAntigravityModels(Set<String> models) {
    final normalized = Set<String>.unmodifiable(models);
    _saveStringSet(_keyEnabledAntigravityModels, normalized);
    emit(state.copyWith(enabledAntigravityModels: normalized));
  }

  void setEnabledModelsForProvider(Provider provider, Set<String> models) {
    switch (provider) {
      case Provider.claude:
        setEnabledClaudeModels(models);
      case Provider.codex:
        setEnabledCodexModels(models);
      case Provider.antigravity:
        setEnabledAntigravityModels(models);
    }
  }

  void _saveStringSet(String key, Set<String> values) {
    if (values.isEmpty) {
      _prefs.remove(key);
    } else {
      _prefs.setString(key, jsonEncode(values.toList()..sort()));
    }
  }

  void setShowAntigravityTab(bool enabled) {
    _prefs.setBool(_keyShowAntigravityTab, enabled);
    emit(state.copyWith(showAntigravityTab: enabled));
  }

  void setShowExtendedCodexEfforts(bool enabled) {
    _prefs.setBool(_keyShowExtendedCodexEfforts, enabled);
    emit(state.copyWith(showExtendedCodexEfforts: enabled));
  }

  void setAutoRenameClaudeSessions(bool enabled) {
    _prefs.setBool(_keyAutoRenameClaudeSessions, enabled);
    emit(state.copyWith(autoRenameClaudeSessions: enabled));
    SharedStateSync.instance?.set(SharedStateKeys.autoRenameClaude, enabled);
  }

  void toggleUsageDisplayMode() {
    final next = state.usageDisplayMode == UsageDisplayMode.remaining
        ? UsageDisplayMode.used
        : UsageDisplayMode.remaining;
    setUsageDisplayMode(next);
  }

  Future<void> toggleFcm(bool enabled) async {
    final machineId = state.activeMachineId;
    if (machineId == null) return;

    final updated = Set<String>.from(state.fcmEnabledMachines);
    if (enabled) {
      updated.add(machineId);
    } else {
      updated.remove(machineId);
    }
    await _prefs.setString(_keyFcmMachines, jsonEncode(updated.toList()));
    emit(
      state.copyWith(
        fcmEnabledMachines: updated,
        fcmSyncInProgress: true,
        fcmStatusKey: null,
      ),
    );

    if (!enabled) {
      await _syncPushUnregister();
      return;
    }

    var available = state.fcmAvailable;
    if (!available) {
      available = await _fcmService.init();
      emit(state.copyWith(fcmAvailable: available));
    }
    if (!available) {
      emit(
        state.copyWith(
          fcmSyncInProgress: false,
          fcmStatusKey: FcmStatusKey.unavailable,
        ),
      );
      return;
    }
    await _syncPushRegistration();
  }

  Future<void> toggleFcmPrivacy(bool enabled) async {
    final machineId = state.activeMachineId;
    if (machineId == null) return;

    final updated = Set<String>.from(state.fcmPrivacyMachines);
    if (enabled) {
      updated.add(machineId);
    } else {
      updated.remove(machineId);
    }
    await _prefs.setString(
      _keyFcmPrivacyMachines,
      jsonEncode(updated.toList()),
    );
    emit(state.copyWith(fcmPrivacyMachines: updated, fcmSyncInProgress: true));

    // Re-register to update privacy mode on the bridge
    if (state.fcmEnabled) {
      await _syncPushRegistration();
    } else {
      emit(state.copyWith(fcmSyncInProgress: false));
    }
  }

  /// Resolve the push notification locale from app settings or system locale.
  /// Returns a BCP-47 language subtag (e.g. "en", "ja", "zh", "ko").
  String _resolvePushLocale() {
    // Use explicit app locale if set
    final appLocale = state.appLocaleId;
    if (appLocale.isNotEmpty) {
      final lang = appLocale.split(RegExp(r'[-_]')).first.toLowerCase();
      if (lang == 'ja') return 'ja';
      if (lang == 'zh') return 'zh';
      if (lang == 'ko') return 'ko';
      return 'en';
    }
    // Fall back to system locale
    final systemLocale = getSystemLocaleName();
    if (systemLocale != null) {
      if (systemLocale.startsWith('ja')) return 'ja';
      if (systemLocale.startsWith('zh')) return 'zh';
      if (systemLocale.startsWith('ko')) return 'ko';
    }
    return 'en';
  }

  Future<void> _syncPushRegistration() async {
    final requestId = generateUuidV4();
    _activePushRegistrationRequestId = requestId;
    final bridge = _bridge;
    if (bridge == null) {
      emit(
        state.copyWith(
          fcmSyncInProgress: false,
          fcmStatusKey: FcmStatusKey.bridgeNotInitialized,
        ),
      );
      return;
    }

    final token = await _fcmService.getToken();
    if (_activePushRegistrationRequestId != requestId) return;
    if (token == null || token.isEmpty) {
      emit(
        state.copyWith(
          fcmSyncInProgress: false,
          fcmStatusKey: FcmStatusKey.tokenFailed,
        ),
      );
      return;
    }

    _ensureTokenRefreshSubscription();
    _activeToken = token;
    emit(
      state.copyWith(
        fcmAvailable: true,
        fcmSyncInProgress: false,
        fcmStatusKey: FcmStatusKey.enabledPending,
      ),
    );
    bridge.registerPushToken(
      token: token,
      platform: _fcmService.platform,
      requestId: requestId,
      locale: _resolvePushLocale(),
      privacyMode: state.fcmPrivacy ? true : null,
    );
  }

  void _handlePushRegistrationResult(PushRegistrationResultMessage result) {
    if (result.token != _activeToken ||
        result.requestId != _activePushRegistrationRequestId ||
        !state.fcmEnabled) {
      return;
    }
    emit(
      state.copyWith(
        fcmSyncInProgress: false,
        fcmStatusKey: result.success
            ? FcmStatusKey.enabled
            : FcmStatusKey.registrationFailed,
      ),
    );
  }

  Future<void> _syncPushUnregister() async {
    _activePushRegistrationRequestId = null;
    final bridge = _bridge;
    if (bridge == null) {
      emit(
        state.copyWith(
          fcmSyncInProgress: false,
          fcmStatusKey: FcmStatusKey.disabled,
        ),
      );
      return;
    }

    final token = _activeToken ?? await _fcmService.getToken();
    if (token != null && token.isNotEmpty) {
      bridge.unregisterPushToken(token);
    }
    _activeToken = null;
    final statusKey = bridge.isConnected
        ? FcmStatusKey.disabled
        : FcmStatusKey.disabledPending;
    emit(state.copyWith(fcmSyncInProgress: false, fcmStatusKey: statusKey));
  }

  void _handleSupporterStateChanged() {
    unawaited(_syncAppIcon());
  }

  Future<void> _syncAppIcon({
    bool force = false,
    bool allowResetToDefault = false,
  }) async {
    try {
      final supporterState = _revenueCat?.supporterState.value;
      if (supporterState != null &&
          (!supporterState.isAvailable || supporterState.isLoading)) {
        return;
      }
      await _appIconService.sync(
        selectedIcon: state.selectedAppIcon,
        isSupporter: supporterState?.isSupporter ?? false,
        force: force,
        allowResetToDefault: allowResetToDefault,
      );
    } catch (error, stackTrace) {
      logger.warning('[settings] failed to sync app icon', error, stackTrace);
    }
  }

  @override
  Future<void> close() async {
    await _bridgeSub?.cancel();
    await _bridgeMessagesSub?.cancel();
    await _tokenRefreshSub?.cancel();
    final listener = _supporterListener;
    if (listener != null) {
      _revenueCat?.supporterState.removeListener(listener);
    }
    return super.close();
  }
}

class _AutoRenameAdapter extends SharedStateAdapter {
  final SettingsCubit _cubit;
  _AutoRenameAdapter(this._cubit);

  @override
  bool owns(String key) =>
      key == SharedStateKeys.autoRenameClaude ||
      key == SharedStateKeys.autoRenameCodex;

  @override
  Future<Map<String, Object>> readLocal() async => _cubit._sharedAutoRename();

  @override
  Future<void> applyRemote(String key, Object? value) =>
      _cubit._applySharedAutoRename(key, value);
}
