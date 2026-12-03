import 'dart:async';
import 'dart:convert';

import 'package:ccpocket/features/local_bridge/local_bridge_screen.dart';
import 'package:ccpocket/features/local_bridge/state/local_bridge_cubit.dart';
import 'package:ccpocket/features/settings/models/settings_catalog.dart';
import 'package:ccpocket/features/settings/sections/about_settings_section.dart';
import 'package:ccpocket/features/settings/sections/connection_settings_section.dart';
import 'package:ccpocket/features/settings/sections/shortcuts_settings_section.dart';
import 'package:ccpocket/features/settings/settings_screen.dart';
import 'package:ccpocket/features/settings/state/settings_cubit.dart';
import 'package:ccpocket/features/settings/widgets/check_for_updates_dialog.dart';
import 'package:ccpocket/features/settings/widgets/connected_bridge_tools_card.dart';
import 'package:ccpocket/features/settings/widgets/keyboard_shortcuts_dialog.dart';
import 'package:ccpocket/features/settings/widgets/settings_status_card.dart';
import 'package:ccpocket/features/settings/widgets/usage_section.dart';
import 'package:ccpocket/features/session_list/widgets/machine_edit_sheet.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/machine.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/models/protocol_version.dart';
import 'package:ccpocket/providers/machine_manager_cubit.dart';
import 'package:ccpocket/services/app_update_service.dart';
import 'package:ccpocket/services/bridge_latest_version_service.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/services/database_service.dart';
import 'package:ccpocket/services/in_app_review_service.dart';
import 'package:ccpocket/services/machine_manager_service.dart';
import 'package:ccpocket/services/revenuecat_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/bridge_version_test_values.dart';
import 'local_bridge/local_bridge_fakes.dart';

LocalBridgeCubit _fakeLocalBridgeCubit(FakeLocalBridge fake) =>
    LocalBridgeCubit(
      clientFactory: fake.client,
      launcher: FakeLauncher(fake, available: false),
      startTimeout: const Duration(seconds: 1),
      restartPollInterval: const Duration(milliseconds: 10),
      restartTimeout: const Duration(seconds: 1),
    );

class _TestBridgeService extends BridgeService {
  _TestBridgeService({
    required bool connected,
    this.fakeLastUrl,
    this.fakeBridgeVersion,
    this.fakeAllowedDirs = const [],
    this.fakeProtocolCompatibility,
  }) : _isConnected = connected;

  final _connectionController =
      StreamController<BridgeConnectionState>.broadcast();
  bool _isConnected;
  final String? fakeLastUrl;
  final String? fakeBridgeVersion;
  final List<String> fakeAllowedDirs;
  final ProtocolCompatibility? fakeProtocolCompatibility;

  final List<String> connectedUrls = [];
  bool disconnectCalled = false;

  @override
  bool get isConnected => _isConnected;

  @override
  String? get lastUrl => fakeLastUrl;

  @override
  String? get httpBaseUrl {
    final url = fakeLastUrl;
    if (url == null) return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final scheme = uri.scheme == 'wss' ? 'https' : 'http';
    return '$scheme://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}';
  }

  @override
  Map<String, String> get bridgeAuthHeaders {
    final url = fakeLastUrl;
    if (url == null) return const {};
    final token = Uri.tryParse(url)?.queryParameters['token'];
    return token == null || token.isEmpty
        ? const {}
        : {'Authorization': 'Bearer $token'};
  }

  @override
  String? get bridgeVersion => fakeBridgeVersion;

  @override
  List<String> get allowedDirs => fakeAllowedDirs;

  @override
  ProtocolCompatibility? get protocolCompatibility => fakeProtocolCompatibility;

  @override
  Stream<BridgeConnectionState> get connectionStatus =>
      _connectionController.stream;

  @override
  UsageResultMessage? get lastUsageResult =>
      _isConnected ? UsageResultMessage(providers: fakeUsageProviders) : null;

  List<UsageInfo> fakeUsageProviders = const [];

  @override
  void requestUsage({bool refreshAntigravity = false}) {}

  @override
  Future<void> connect(
    String url, {
    bool isAutoReconnect = false,
    bool allowReconnectAfterIntentionalDisconnect = true,
  }) async {
    connectedUrls.add(url);
  }

  @override
  void disconnect() {
    disconnectCalled = true;
    _isConnected = false;
    _connectionController.add(BridgeConnectionState.disconnected);
  }

  @override
  void dispose() {
    _connectionController.close();
    super.dispose();
  }
}

class _FakeSecureStorage extends Fake implements FlutterSecureStorage {
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => null;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {}
}

class _SeededSettingsCubit extends SettingsCubit {
  _SeededSettingsCubit(super.prefs, {required String? activeMachineId}) {
    emit(state.copyWith(activeMachineId: activeMachineId));
  }
}

class _StaticMachineManagerService extends Fake
    implements MachineManagerService {
  _StaticMachineManagerService(this._statuses);

  final _controller = StreamController<List<MachineWithStatus>>.broadcast();
  final List<MachineWithStatus> _statuses;

  @override
  Stream<List<MachineWithStatus>> get machines => _controller.stream;

  @override
  List<MachineWithStatus> get machinesWithStatus => _statuses;

  @override
  List<Machine> get currentMachines =>
      _statuses.map((item) => item.machine).toList();

  @override
  Future<void> init() async => _controller.add(_statuses);

  @override
  Future<void> checkAllHealth() async => _controller.add(_statuses);

  @override
  Future<MachineStatus> checkHealth(
    String machineId, {
    Duration timeout = const Duration(seconds: 5),
    String? password,
    Future<String?> Function()? promptForPassword,
  }) async => MachineStatus.online;

  @override
  Future<String?> getApiKey(String machineId) async => 'secret-token';

  @override
  Future<String?> getSshPassword(String machineId) async => null;

  @override
  Future<String?> getSshPrivateKey(String machineId) async => null;

  @override
  Future<String?> getSshJumpPassword(String machineId) async => null;

  @override
  Future<String?> getSshJumpPrivateKey(String machineId) async => null;

  @override
  Future<void> updateMachine(
    Machine machine, {
    String? apiKey,
    String? sshPassword,
    String? sshPrivateKey,
    String? sshJumpPassword,
    String? sshJumpPrivateKey,
    bool clearApiKey = false,
    bool clearCredentials = false,
    bool clearJumpCredentials = false,
  }) async {}

  @override
  void dispose() => _controller.close();
}

MachineManagerCubit _createMachineManagerCubit(MachineManagerService service) {
  return MachineManagerCubit(
    service,
    null,
    latestVersionService: BridgeLatestVersionService(
      httpClient: MockClient(
        (_) async =>
            http.Response('{"version":"$recommendedBridgeVersion"}', 200),
      ),
    ),
  );
}

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    locale: const Locale('en'),
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Sozoro',
      packageName: 'com.k9i.ccpocket',
      version: '1.181.0',
      buildNumber: '337',
      buildSignature: '',
    );
    AppUpdateService.instance.debugCachedUpdate = null;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    AppUpdateService.instance.debugCachedUpdate = null;
  });

  group('SettingsCubit desktop text zoom', () {
    test(
      'supports 0.8 to 1.4 range and zoomIn/zoomOut/resetZoom on desktop',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final cubit = SettingsCubit(prefs);

        expect(SettingsCubit.maxTextScale, 1.4);
        expect(cubit.state.textScale, 1.0);

        cubit.zoomIn();
        expect(cubit.state.textScale, 1.1);
        cubit.zoomIn();
        cubit.zoomIn();
        cubit.zoomIn();
        expect(cubit.state.textScale, 1.4);
        cubit.zoomIn();
        expect(cubit.state.textScale, 1.4);

        cubit.resetZoom();
        expect(cubit.state.textScale, 1.0);

        cubit.zoomOut();
        expect(cubit.state.textScale, 0.9);
        cubit.zoomOut();
        expect(cubit.state.textScale, 0.8);
        cubit.zoomOut();
        expect(cubit.state.textScale, 0.8);

        await cubit.close();
      },
    );

    test('keeps 1.0 upper bound on mobile', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);

      expect(SettingsCubit.maxTextScale, 1.0);
      cubit.zoomIn();
      expect(cubit.state.textScale, 1.0);
      cubit.zoomOut();
      expect(cubit.state.textScale, 0.9);

      await cubit.close();
    });
  });

  group('Desktop two-pane Settings & initialCategory', () {
    testWidgets(
      'uses two-pane layout at 720px width and honors initialCategory',
      (tester) async {
        tester.view.physicalSize = const Size(720, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settingsCubit = _SeededSettingsCubit(
          prefs,
          activeMachineId: null,
        );
        final manager = MachineManagerService(prefs, _FakeSecureStorage());
        final machineCubit = _createMachineManagerCubit(manager);
        final bridge = _TestBridgeService(connected: false);

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: [
              RepositoryProvider<BridgeService>.value(value: bridge),
              RepositoryProvider<RevenueCatService>.value(
                value: RevenueCatService(),
              ),
              RepositoryProvider<DatabaseService>.value(
                value: DatabaseService(),
              ),
              RepositoryProvider<InAppReviewService>.value(
                value: InAppReviewService(prefs: prefs),
              ),
            ],
            child: MultiBlocProvider(
              providers: [
                BlocProvider<SettingsCubit>.value(value: settingsCubit),
                BlocProvider<MachineManagerCubit>.value(value: machineCubit),
              ],
              child: const MaterialApp(
                locale: Locale('en'),
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: SettingsScreen(
                  initialCategory: SettingsCategory.shortcuts,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 720px >= kSettingsTwoPaneBreakpoint (680) => two-pane Preferences layout.
        expect(
          find.byKey(const ValueKey('settings_detail_shortcuts')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('shortcuts_settings_section')),
          findsOneWidget,
        );
        // Not pointed at another machine's Bridge: "Bridge on this Mac" is part
        // of the Connection page, not a category of its own.
        expect(
          find.byKey(const ValueKey('settings_category_localBridge')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('settings_category_shortcuts')),
          findsOneWidget,
        );

        await settingsCubit.close();
        await machineCubit.close();
        bridge.dispose();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets('Settings search reveals keyboard shortcuts category', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(960, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settingsCubit = _SeededSettingsCubit(prefs, activeMachineId: null);
      final manager = MachineManagerService(prefs, _FakeSecureStorage());
      final machineCubit = _createMachineManagerCubit(manager);
      final bridge = _TestBridgeService(connected: false);

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<BridgeService>.value(value: bridge),
            RepositoryProvider<RevenueCatService>.value(
              value: RevenueCatService(),
            ),
            RepositoryProvider<DatabaseService>.value(value: DatabaseService()),
            RepositoryProvider<InAppReviewService>.value(
              value: InAppReviewService(prefs: prefs),
            ),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider<SettingsCubit>.value(value: settingsCubit),
              BlocProvider<MachineManagerCubit>.value(value: machineCubit),
            ],
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(
                createLocalBridgeCubit: () =>
                    _fakeLocalBridgeCubit(FakeLocalBridge()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('settings_search_field')),
        'shortcut',
      );
      await tester.pump();

      final result = find.byKey(
        const ValueKey('settings_search_result_keyboard_shortcuts'),
      );
      expect(result, findsOneWidget);
      await tester.tap(result);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('settings_detail_shortcuts')),
        findsOneWidget,
      );

      await settingsCubit.close();
      await machineCubit.close();
      bridge.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });

  group('ConnectedBridgeSettings & Diagnostics', () {
    testWidgets(
      'merges Bridge on this Mac into the page for a loopback Bridge, with diagnostics, edit sheet, and quick actions',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settingsCubit = _SeededSettingsCubit(
          prefs,
          activeMachineId: 'local-mac',
        );
        final machineService = _StaticMachineManagerService([
          MachineWithStatus(
            machine: const Machine(
              id: 'local-mac',
              name: 'My Mac',
              host: '127.0.0.1',
              port: 8765,
            ),
            status: MachineStatus.online,
            versionInfo: BridgeVersionInfo(version: recommendedBridgeVersion),
          ),
        ]);
        final machineCubit = _createMachineManagerCubit(machineService);
        final bridge = _TestBridgeService(
          connected: true,
          fakeLastUrl: 'ws://127.0.0.1:8765?token=abc',
          fakeBridgeVersion: recommendedBridgeVersion,
          fakeAllowedDirs: const ['/Users/dev/work'],
          fakeProtocolCompatibility: ProtocolCompatibility.forBridge(
            minimumProtocolVersion: 1,
            protocolVersion: 1,
          ),
        );
        final fakeLocal = FakeLocalBridge();
        final localCubit = _fakeLocalBridgeCubit(fakeLocal);
        await localCubit.load();
        final mockToolsClient = MockClient(
          (_) async => http.Response('Not Found', 404),
        );

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: [RepositoryProvider<BridgeService>.value(value: bridge)],
            child: MultiBlocProvider(
              providers: [
                BlocProvider<SettingsCubit>.value(value: settingsCubit),
                BlocProvider<MachineManagerCubit>.value(value: machineCubit),
                BlocProvider<LocalBridgeCubit>.value(value: localCubit),
              ],
              child: _wrapWithApp(
                SingleChildScrollView(
                  child: ConnectionSettingsSection(
                    state: settingsCubit.state,
                    visibility: const SettingsVisibility(
                      hasActiveMachine: true,
                      bridgeConnected: true,
                      hasBridgeUrl: true,
                      isMacOS: true,
                    ),
                    onUpdateBridge: (_) {},
                    toolsHttpClient: mockToolsClient,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The Bridge on this Mac is a section of the page: no banner or tile
        // that leads to another page.
        expect(
          find.byKey(const ValueKey('local_bridge_merged_view')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('local_bridge_status_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('settings_local_bridge_tile')),
          findsNothing,
        );
        // Already connected to it, and the port follows the connection.
        expect(
          find.byKey(const ValueKey('local_bridge_connect_here_button')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('local_bridge_menu_button')),
          findsNothing,
        );

        // Diagnostics keep the endpoint and protocol; the version, the
        // allowed folders and the tools are in the section above.
        expect(
          find.byKey(const ValueKey('settings_bridge_diagnostics_card')),
          findsOneWidget,
        );
        expect(find.text('v1'), findsOneWidget);
        expect(find.text('/Users/dev/work'), findsNothing);
        expect(
          find.byKey(const ValueKey('local_bridge_tools_card')),
          findsOneWidget,
        );
        expect(find.byType(ConnectedBridgeToolsCard), findsNothing);

        // Reconnect action calls bridge.connect.
        await tester.tap(
          find.byKey(const ValueKey('settings_reconnect_bridge_button')),
        );
        expect(bridge.connectedUrls, ['ws://127.0.0.1:8765?token=abc']);

        // Tapping connected machine tile opens MachineEditSheet.
        await tester.tap(
          find.byKey(const ValueKey('settings_bridge_machine_tile')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(MachineEditSheet), findsOneWidget);
        Navigator.of(tester.element(find.byType(MachineEditSheet))).pop();
        await tester.pumpAndSettle();

        // Disconnect action calls bridge.disconnect.
        await tester.tap(
          find.byKey(const ValueKey('settings_disconnect_bridge_button')),
        );
        expect(bridge.disconnectCalled, isTrue);

        await localCubit.close();
        await settingsCubit.close();
        await machineCubit.close();
        machineService.dispose();
        bridge.dispose();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'keeps Bridge on this Mac a separate page for an SSH-tunneled loopback remote Bridge',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settingsCubit = _SeededSettingsCubit(
          prefs,
          activeMachineId: 'remote-ssh',
        );
        final machineService = _StaticMachineManagerService([
          MachineWithStatus(
            machine: const Machine(
              id: 'remote-ssh',
              name: 'Remote Dev Box',
              host: 'devbox.example.com',
              port: 8765,
              sshEnabled: true,
              sshUsername: 'dev',
            ),
            status: MachineStatus.online,
            versionInfo: BridgeVersionInfo(version: recommendedBridgeVersion),
          ),
        ]);
        final machineCubit = _createMachineManagerCubit(machineService);
        final bridge = _TestBridgeService(
          connected: true,
          fakeLastUrl: 'ws://127.0.0.1:8765?token=abc',
          fakeBridgeVersion: recommendedBridgeVersion,
        );
        final mockToolsClient = MockClient(
          (_) async => http.Response('Not Found', 404),
        );

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: [RepositoryProvider<BridgeService>.value(value: bridge)],
            child: MultiBlocProvider(
              providers: [
                BlocProvider<SettingsCubit>.value(value: settingsCubit),
                BlocProvider<MachineManagerCubit>.value(value: machineCubit),
              ],
              child: _wrapWithApp(
                SingleChildScrollView(
                  child: ConnectionSettingsSection(
                    state: settingsCubit.state,
                    visibility: const SettingsVisibility(
                      hasActiveMachine: true,
                      bridgeConnected: true,
                      hasBridgeUrl: true,
                      isMacOS: true,
                      remoteBridgeTarget: true,
                    ),
                    onUpdateBridge: (_) {},
                    toolsHttpClient: mockToolsClient,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('local_bridge_merged_view')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('settings_local_bridge_tile')),
          findsOneWidget,
        );
        expect(find.text('SSH Tunnel'), findsOneWidget);

        await settingsCubit.close();
        await machineCubit.close();
        machineService.dispose();
        bridge.dispose();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    testWidgets(
      'ConnectedBridgeToolsCard fetches /tools with Bearer auth and handles 404/error',
      (tester) async {
        final bridge = _TestBridgeService(
          connected: true,
          fakeLastUrl: 'ws://100.64.0.1:8765?token=my-secret',
        );
        String? seenAuth;
        var mode = 'ok';
        final client = MockClient((request) async {
          seenAuth = request.headers['Authorization'];
          if (mode == '404') return http.Response('Not Found', 404);
          if (mode == '500') return http.Response('Internal Error', 500);
          return http.Response(
            jsonEncode({
              'ready': true,
              'tools': [
                {
                  'id': 'node',
                  'name': 'Node.js',
                  'requirement': 'required',
                  'installed': true,
                  'ready': true,
                  'version': 'v24.0.0',
                  'docsUrl': 'https://nodejs.org',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        await tester.pumpWidget(
          _wrapWithApp(
            SingleChildScrollView(
              child: ConnectedBridgeToolsCard(
                bridge: bridge,
                httpClient: client,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(seenAuth, 'Bearer my-secret');
        expect(find.text('Node.js'), findsOneWidget);
        expect(find.text('Required · v24.0.0'), findsOneWidget);

        // 404 hides the card gracefully.
        mode = '404';
        await tester.pumpWidget(
          _wrapWithApp(
            SingleChildScrollView(
              child: ConnectedBridgeToolsCard(
                key: const ValueKey('tools_404'),
                bridge: bridge,
                httpClient: client,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('connected_bridge_tools_section')),
          findsNothing,
        );

        // 500 shows error card with retry button.
        mode = '500';
        await tester.pumpWidget(
          _wrapWithApp(
            SingleChildScrollView(
              child: ConnectedBridgeToolsCard(
                key: const ValueKey('tools_500'),
                bridge: bridge,
                httpClient: client,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('connected_bridge_tools_error_card')),
          findsOneWidget,
        );

        // Retrying once server recovers loads the tools list.
        mode = 'ok';
        await tester.tap(
          find.byKey(const ValueKey('connected_bridge_tools_retry_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Node.js'), findsOneWidget);

        bridge.dispose();
      },
    );
  });

  group('KeyboardShortcuts UI & Dialog', () {
    testWidgets('renders macOS vs non-macOS keycaps and opens/closes dialog', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const SingleChildScrollView(
            child: ShortcutsSettingsSection(isMacOS: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('shortcut_row_open_settings')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('shortcut_row_open_local_bridge')),
        findsOneWidget,
      );
      expect(find.text('⌘'), findsWidgets);

      await tester.pumpWidget(
        _wrapWithApp(
          const SingleChildScrollView(
            child: ShortcutsSettingsSection(isMacOS: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('shortcut_row_open_local_bridge')),
        findsNothing,
      );
      expect(find.text('Ctrl'), findsWidgets);

      // Dialog show & close.
      await tester.pumpWidget(
        _wrapWithApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () =>
                  KeyboardShortcutsDialog.show(context, isMacOS: true),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('keyboard_shortcuts_dialog')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('keyboard_shortcuts_close_button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('keyboard_shortcuts_dialog')),
        findsNothing,
      );
    });
  });

  group('AboutSettingsSection Check for Updates', () {
    testWidgets('shows manual Check for Updates tile only on macOS', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithApp(
          const SingleChildScrollView(
            child: AboutSettingsSection(
              visibility: SettingsVisibility(isMacOS: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('settings_check_for_updates_tile')),
        findsOneWidget,
      );

      await tester.pumpWidget(
        _wrapWithApp(
          const SingleChildScrollView(
            child: AboutSettingsSection(
              visibility: SettingsVisibility(isMacOS: false, isMobile: true),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('settings_check_for_updates_tile')),
        findsNothing,
      );
    });
  });

  group('LocalBridgeScreen inline mode', () {
    testWidgets('renders without an AppBar when showAppBar is false', (
      tester,
    ) async {
      final bridge = FakeLocalBridge();
      await tester.pumpWidget(
        _wrapWithApp(
          LocalBridgeScreen(
            embedded: true,
            showAppBar: false,
            createCubit: () => LocalBridgeCubit(
              clientFactory: bridge.client,
              launcher: FakeLauncher(bridge, available: false),
              startTimeout: const Duration(seconds: 1),
              restartPollInterval: const Duration(milliseconds: 10),
              restartTimeout: const Duration(seconds: 1),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('local_bridge_inline_view')),
        findsOneWidget,
      );
      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Running'), findsOneWidget);
    });

    testWidgets(
      'LocalBridgeToolsCard does not crash when scrolled out and back inside PageStorage',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (tester) async {
        tester.view.physicalSize = const Size(960, 620);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settingsCubit = _SeededSettingsCubit(
          prefs,
          activeMachineId: null,
        );
        final manager = MachineManagerService(prefs, _FakeSecureStorage());
        final machineCubit = _createMachineManagerCubit(manager);
        // Pointed at another machine: "Bridge on this Mac" is its own page.
        final bridge = _TestBridgeService(
          connected: false,
          fakeLastUrl: 'ws://192.168.1.20:8765',
        );
        final fakeLocal = FakeLocalBridge();

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: [
              RepositoryProvider<BridgeService>.value(value: bridge),
              RepositoryProvider<RevenueCatService>.value(
                value: RevenueCatService(),
              ),
              RepositoryProvider<DatabaseService>.value(
                value: DatabaseService(),
              ),
              RepositoryProvider<InAppReviewService>.value(
                value: InAppReviewService(prefs: prefs),
              ),
            ],
            child: MultiBlocProvider(
              providers: [
                BlocProvider<SettingsCubit>.value(value: settingsCubit),
                BlocProvider<MachineManagerCubit>.value(value: machineCubit),
              ],
              child: MaterialApp(
                locale: const Locale('en'),
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: SettingsScreen(
                  initialCategory: SettingsCategory.localBridge,
                  createLocalBridgeCubit: () => LocalBridgeCubit(
                    clientFactory: fakeLocal.client,
                    launcher: FakeLauncher(fakeLocal, available: false),
                    startTimeout: const Duration(seconds: 1),
                    restartPollInterval: const Duration(milliseconds: 10),
                    restartTimeout: const Duration(seconds: 1),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final list = find.byKey(const ValueKey('local_bridge_list'));
        expect(list, findsOneWidget);

        // Scroll far past the tools card so its ExpansionTiles unmount, then
        // scroll back up so they remount and read PageStorage.
        await tester.drag(list, const Offset(0, -1400));
        await tester.pumpAndSettle();
        await tester.drag(list, const Offset(0, 1400));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('local_bridge_tools_card')),
          250,
          scrollable: find
              .descendant(of: list, matching: find.byType(Scrollable))
              .first,
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.byKey(const ValueKey('local_bridge_tool_tile:node')),
          findsOneWidget,
        );
        expect(find.text('Node.js'), findsOneWidget);

        await settingsCubit.close();
        await machineCubit.close();
        bridge.dispose();
      },
    );
    Future<void> pumpSettings(
      WidgetTester tester, {
      required _TestBridgeService bridge,
      required FakeLocalBridge fakeLocal,
      required SettingsCategory initialCategory,
      Size size = const Size(960, 900),
      List<MachineWithStatus> machines = const [],
      String? activeMachineId,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settingsCubit = _SeededSettingsCubit(
        prefs,
        activeMachineId: activeMachineId,
      );
      final machineCubit = _createMachineManagerCubit(
        machines.isEmpty
            ? MachineManagerService(prefs, _FakeSecureStorage())
            : _StaticMachineManagerService(machines),
      );
      addTearDown(() async {
        await settingsCubit.close();
        await machineCubit.close();
        bridge.dispose();
      });

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<BridgeService>.value(value: bridge),
            RepositoryProvider<RevenueCatService>.value(
              value: RevenueCatService(),
            ),
            RepositoryProvider<DatabaseService>.value(value: DatabaseService()),
            RepositoryProvider<InAppReviewService>.value(
              value: InAppReviewService(prefs: prefs),
            ),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider<SettingsCubit>.value(value: settingsCubit),
              BlocProvider<MachineManagerCubit>.value(value: machineCubit),
            ],
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(
                initialCategory: initialCategory,
                createLocalBridgeCubit: () => _fakeLocalBridgeCubit(fakeLocal),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'is part of the Connection page while the app is not pointed at another machine',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (tester) async {
        final fakeLocal = FakeLocalBridge()
          ..liveSettings = {'allowClaudeOAuth'};
        await pumpSettings(
          tester,
          bridge: _TestBridgeService(connected: false),
          fakeLocal: fakeLocal,
          // The page that no longer exists on its own leads to Connection.
          initialCategory: SettingsCategory.localBridge,
        );

        expect(
          find.byKey(const ValueKey('settings_category_localBridge')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('settings_connection_with_local_bridge')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('local_bridge_merged_view')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('local_bridge_status_card')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('local_bridge_list')), findsNothing);
        // Nothing is connected, so another port can still be managed.
        expect(
          find.byKey(const ValueKey('local_bridge_menu_button')),
          findsOneWidget,
        );

        // A staged edit shows the save bar below the page; a setting the
        // Bridge applies on save needs no restart.
        final toggle = find.byKey(
          const ValueKey('local_bridge_setting_toggle:allowClaudeOAuth'),
        );
        await tester.scrollUntilVisible(
          toggle,
          250,
          scrollable: find
              .descendant(
                of: find.byKey(
                  const ValueKey('settings_connection_with_local_bridge'),
                ),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.tap(toggle);
        await tester.pump();
        expect(
          find.byKey(const ValueKey('local_bridge_unsaved_bar')),
          findsOneWidget,
        );
        expect(find.text('Applies after you save and restart'), findsNothing);
        await tester.tap(
          find.byKey(const ValueKey('local_bridge_save_button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(fakeLocal.fileSettings['allowClaudeOAuth'], isTrue);
        expect(find.text('Saved and applied'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('local_bridge_unsaved_bar')),
          findsNothing,
        );
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'is part of the Connection page while connected to the Bridge on this Mac',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (tester) async {
        await pumpSettings(
          tester,
          bridge: _TestBridgeService(
            connected: true,
            fakeLastUrl: 'ws://127.0.0.1:8765?token=abc',
            fakeBridgeVersion: recommendedBridgeVersion,
            fakeAllowedDirs: const ['/Users/dev/work'],
          ),
          fakeLocal: FakeLocalBridge(),
          initialCategory: SettingsCategory.connection,
          size: const Size(960, 2600),
          activeMachineId: 'local-mac',
          machines: [
            MachineWithStatus(
              machine: const Machine(
                id: 'local-mac',
                name: 'My Mac',
                host: '127.0.0.1',
                port: 8765,
              ),
              status: MachineStatus.online,
              versionInfo: BridgeVersionInfo(version: recommendedBridgeVersion),
            ),
          ],
        );

        expect(
          find.byKey(const ValueKey('settings_category_localBridge')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('settings_bridge_machine_tile')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('local_bridge_merged_view')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('local_bridge_status_card')),
          findsOneWidget,
        );
        // One list of tools and one place for the folders.
        expect(
          find.byKey(const ValueKey('local_bridge_tools_card')),
          findsOneWidget,
        );
        expect(find.byType(ConnectedBridgeToolsCard), findsNothing);
        expect(find.text('/Users/dev/work'), findsNothing);
        expect(
          find.byKey(const ValueKey('local_bridge_connect_here_button')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'offers to start the Bridge inside the Connection page, also in one pane',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (tester) async {
        await pumpSettings(
          tester,
          bridge: _TestBridgeService(connected: false),
          fakeLocal: FakeLocalBridge()..running = false,
          initialCategory: SettingsCategory.connection,
          // Narrower than the two-pane breakpoint.
          size: const Size(560, 900),
        );

        expect(
          find.byKey(const ValueKey('local_bridge_merged_view')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('local_bridge_unavailable_title')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('local_bridge_status_card')),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'stays a page of its own while the app is pointed at another machine',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (tester) async {
        await pumpSettings(
          tester,
          bridge: _TestBridgeService(
            connected: false,
            fakeLastUrl: 'ws://192.168.1.20:8765',
          ),
          fakeLocal: FakeLocalBridge(),
          initialCategory: SettingsCategory.connection,
        );

        expect(
          find.byKey(const ValueKey('settings_category_localBridge')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('local_bridge_merged_view')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('settings_local_bridge_tile')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'restarts local Bridge directly from the Bridge update tile without scrolling',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (tester) async {
        final fakeLocal = FakeLocalBridge()
          ..version = olderThanRecommendedBridgeVersion
          ..versionAfterRestart = recommendedBridgeVersion;
        final machine = Machine(
          id: 'local-mac',
          name: 'localhost:8765',
          host: 'localhost',
          port: 8765,
        );
        await pumpSettings(
          tester,
          bridge: _TestBridgeService(
            connected: true,
            fakeLastUrl: 'ws://localhost:8765',
            fakeBridgeVersion: olderThanRecommendedBridgeVersion,
          ),
          fakeLocal: fakeLocal,
          initialCategory: SettingsCategory.connection,
          machines: [
            MachineWithStatus(
              machine: machine,
              status: MachineStatus.online,
              versionInfo: BridgeVersionInfo(
                version: olderThanRecommendedBridgeVersion,
                platform: 'darwin',
                managedBy: 'desktop-app',
              ),
            ),
          ],
          activeMachineId: machine.id,
        );

        // Status card shows a concise restart-to-update hint.
        expect(
          find.text('v$recommendedBridgeVersion available · restart to update'),
          findsOneWidget,
        );
        // The update tile exposes the direct Restart to update button.
        final restartButton = find.byKey(
          const ValueKey('settings_restart_update_bridge_button'),
        );
        expect(restartButton, findsOneWidget);
        expect(
          find.text(
            'v$olderThanRecommendedBridgeVersion → '
            'v$recommendedBridgeVersion (restarts to update)',
          ),
          findsOneWidget,
        );

        await tester.tap(restartButton);
        await tester.pumpAndSettle();
        expect(find.text('Restart the Bridge to update?'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('local_bridge_restart_confirm_button')),
        );
        await tester.pumpAndSettle();
        expect(fakeLocal.pid, 101);
        expect(
          find.byKey(const ValueKey('local_bridge_update_available_banner')),
          findsNothing,
        );
      },
    );
  });

  group('Two-pane Usage detail pane', () {
    testWidgets(
      'moves Usage out of narrow status card into right detail pane in two-pane mode',
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      (tester) async {
        tester.view.physicalSize = const Size(960, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final settingsCubit = _SeededSettingsCubit(
          prefs,
          activeMachineId: 'machine-1',
        );
        final machineService = _StaticMachineManagerService([
          MachineWithStatus(
            machine: Machine(
              id: 'machine-1',
              name: 'Local Mac',
              host: 'localhost',
              port: 8765,
            ),
            status: MachineStatus.online,
            versionInfo: BridgeVersionInfo(version: recommendedBridgeVersion),
          ),
        ]);
        final machineCubit = _createMachineManagerCubit(machineService);
        final bridge = _TestBridgeService(
          connected: true,
          fakeLastUrl: 'ws://localhost:8765',
        );
        // 80% of the window has elapsed, so the pace is reliable.
        bridge.fakeUsageProviders = [
          UsageInfo(
            provider: 'codex',
            fiveHour: UsageWindow(
              utilization: 40,
              resetsAt: DateTime.now()
                  .add(const Duration(hours: 1))
                  .toUtc()
                  .toIso8601String(),
            ),
          ),
        ];

        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: [
              RepositoryProvider<BridgeService>.value(value: bridge),
              RepositoryProvider<RevenueCatService>.value(
                value: RevenueCatService(),
              ),
              RepositoryProvider<DatabaseService>.value(
                value: DatabaseService(),
              ),
              RepositoryProvider<InAppReviewService>.value(
                value: InAppReviewService(prefs: prefs),
              ),
            ],
            child: MultiBlocProvider(
              providers: [
                BlocProvider<SettingsCubit>.value(value: settingsCubit),
                BlocProvider<MachineManagerCubit>.value(value: machineCubit),
              ],
              child: MaterialApp(
                locale: const Locale('en'),
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: SettingsScreen(
                  createLocalBridgeCubit: () =>
                      _fakeLocalBridgeCubit(FakeLocalBridge()),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Inline UsageSection is omitted from the narrow sidebar status card.
        expect(
          find.descendant(
            of: find.byType(SettingsStatusCard),
            matching: find.byType(UsageSection),
          ),
          findsNothing,
        );
        // Usage appears as a dedicated category in the sidebar.
        final usageTile = find.byKey(const ValueKey('settings_category_usage'));
        expect(usageTile, findsOneWidget);

        await tester.tap(usageTile);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('settings_detail_usage')),
          findsOneWidget,
        );
        expect(find.byType(UsageSection), findsOneWidget);
        // The full-size bar marks where linear usage would be now: 20% left
        // in the default remaining mode.
        final marker = find.byKey(const ValueKey('usage_expected_marker'));
        expect(marker, findsOneWidget);
        final barRect = tester.getRect(
          find.ancestor(of: marker, matching: find.byType(Stack)).first,
        );
        expect(
          tester.getCenter(marker).dx,
          moreOrLessEquals(barRect.left + barRect.width * 0.2, epsilon: 2),
        );

        await settingsCubit.close();
        await machineCubit.close();
        machineService.dispose();
        bridge.dispose();
      },
    );
  });

  group('showCheckForUpdatesDialog', () {
    testWidgets('shows up-to-date dialog without a toast', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showCheckForUpdatesDialog(
                context,
                checkForUpdates: () async => null,
              ),
              child: const Text('Check'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('check_for_updates_dialog')),
        findsOneWidget,
      );
      expect(find.text("You're up to date"), findsOneWidget);
      expect(find.byKey(const ValueKey('app_toast')), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('check_for_updates_ok_button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('check_for_updates_dialog')),
        findsNothing,
      );
    });

    testWidgets('shows available update and triggers install action', (
      tester,
    ) async {
      AppUpdateInfo? installed;
      const info = AppUpdateInfo(
        latestVersion: '1.183.0',
        currentVersion: '1.182.0',
        downloadUrl: 'https://example.com/app.dmg',
        releaseUrl: 'https://example.com/release',
        installMode: AppUpdateInstallMode.nativeUpdater,
      );

      await tester.pumpWidget(
        _wrapWithApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showCheckForUpdatesDialog(
                context,
                checkForUpdates: () async => info,
                performUpdate: (update) async {
                  installed = update;
                },
              ),
              child: const Text('Check'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('check_for_updates_dialog')),
        findsOneWidget,
      );
      expect(find.text('v1.182.0 → v1.183.0'), findsOneWidget);
      expect(find.byKey(const ValueKey('app_toast')), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('check_for_updates_install_button')),
      );
      await tester.pumpAndSettle();
      expect(installed, same(info));
      expect(
        find.byKey(const ValueKey('check_for_updates_dialog')),
        findsNothing,
      );
    });

    testWidgets('supports retry after failure', (tester) async {
      var attempts = 0;
      await tester.pumpWidget(
        _wrapWithApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showCheckForUpdatesDialog(
                context,
                checkForUpdates: () async {
                  attempts++;
                  if (attempts == 1) throw Exception('network');
                  return null;
                },
              ),
              child: const Text('Check'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();

      expect(find.text('Failed to check for updates'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('check_for_updates_retry_button')),
      );
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.text("You're up to date"), findsOneWidget);
    });

    testWidgets('keeps loading spinner square while checking for updates', (
      tester,
    ) async {
      final completer = Completer<AppUpdateInfo?>();
      await tester.pumpWidget(
        _wrapWithApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showCheckForUpdatesDialog(
                context,
                checkForUpdates: () => completer.future,
              ),
              child: const Text('Check'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Check'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final spinner = find.byType(CircularProgressIndicator);
      expect(spinner, findsOneWidget);
      expect(tester.getSize(spinner), const Size(32, 32));

      completer.complete(null);
      await tester.pumpAndSettle();
    });
  });
}
