import 'package:ccpocket/features/local_bridge/data/local_bridge_launcher.dart';
import 'package:ccpocket/features/local_bridge/local_bridge_screen.dart';
import 'package:ccpocket/features/local_bridge/state/local_bridge_cubit.dart';
import 'package:ccpocket/features/local_bridge/widgets/local_bridge_unavailable_view.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/models/machine.dart';
import 'package:ccpocket/providers/machine_manager_cubit.dart';
import 'package:ccpocket/services/connect_deep_link_scope.dart';
import 'package:ccpocket/services/connection_url_parser.dart';
import 'package:ccpocket/services/machine_manager_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/bridge_version_test_values.dart';
import 'local_bridge_fakes.dart';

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

final connectLinks = ValueNotifier<ConnectionParams?>(null);

Future<void> pumpScreen(
  WidgetTester tester,
  FakeLocalBridge bridge, {
  FakeLauncher? launcher,
  bool? firstRunFlow,
  VoidCallback? onClose,
  ExternalUrlLauncher? launchExternalUrl,
  MachineManagerCubit? machineManagerCubit,
}) async {
  connectLinks.value = null;
  tester.view.physicalSize = const Size(900, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  Widget home = LocalBridgeScreen(
    firstRunFlow: firstRunFlow,
    onClose: onClose,
    launchExternalUrl: launchExternalUrl,
    createCubit: () => LocalBridgeCubit(
      clientFactory: bridge.client,
      launcher: launcher ?? FakeLauncher(bridge, available: false),
      startTimeout: const Duration(seconds: 1),
      restartPollInterval: const Duration(milliseconds: 10),
      restartTimeout: const Duration(seconds: 1),
    ),
  );
  if (machineManagerCubit != null) {
    home = BlocProvider<MachineManagerCubit>.value(
      value: machineManagerCubit,
      child: home,
    );
  }
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) =>
          ConnectDeepLinkScope(notifier: connectLinks, child: child!),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Finder key(String value) => find.byKey(ValueKey(value));

void main() {
  testWidgets('shows status, pairing, tools and settings', (tester) async {
    await pumpScreen(tester, FakeLocalBridge());

    expect(find.text('Running'), findsOneWidget);
    expect(find.text('v1.120.0 · port 8765'), findsOneWidget);
    expect(find.text('2 sessions · 1 connected devices'), findsOneWidget);

    // Pairing: the QR code carries the API key, so it starts hidden.
    expect(find.text('ws://100.64.0.1:8765'), findsOneWidget);
    expect(key('local_bridge_qr_code'), findsNothing);
    await tester.tap(key('local_bridge_toggle_qr_button'));
    await tester.pump();
    expect(key('local_bridge_qr_code'), findsOneWidget);
    await tester.tap(key('local_bridge_address_chip:LAN'));
    await tester.pump();
    expect(find.text('ws://192.168.1.5:8765'), findsOneWidget);

    // Tools: a ready one, one needing sign-in, one missing without a command.
    expect(
      find.text('Node.js, Git and at least one agent are needed'),
      findsOneWidget,
    );
    expect(find.text('Required · v24.1.0'), findsOneWidget);
    expect(find.text('Agent · Needs setup'), findsOneWidget);
    expect(find.text('codex login'), findsOneWidget);
    expect(find.text('Agent · Not installed'), findsOneWidget);
    expect(key('local_bridge_tool_docs_button:antigravity'), findsOneWidget);

    // A setting pinned by an environment variable is locked.
    expect(
      find.text('Set by the environment variable BRIDGE_PORT'),
      findsOneWidget,
    );
  });

  testWidgets('saves an edited setting and restarts to apply it', (
    tester,
  ) async {
    final bridge = FakeLocalBridge()..version = recommendedBridgeVersion;
    await pumpScreen(tester, bridge);
    expect(key('local_bridge_unsaved_bar'), findsNothing);

    await tester.tap(key('local_bridge_setting_toggle:allowClaudeOAuth'));
    await tester.pump();
    expect(key('local_bridge_unsaved_bar'), findsOneWidget);
    expect(key('local_bridge_setting_edited:allowClaudeOAuth'), findsOneWidget);

    await tester.tap(key('local_bridge_save_button'));
    await tester.pumpAndSettle();
    expect(bridge.fileSettings, {'allowClaudeOAuth': true});
    expect(key('local_bridge_unsaved_bar'), findsNothing);
    expect(key('local_bridge_restart_required_banner'), findsOneWidget);

    await tester.tap(key('local_bridge_restart_to_apply_button'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        '2 running sessions will be interrupted.\n'
        'Connected devices reconnect automatically.',
      ),
      findsOneWidget,
    );
    await tester.tap(key('local_bridge_restart_confirm_button'));
    await tester.pumpAndSettle();
    expect(bridge.pid, 101);
    expect(key('local_bridge_restart_required_banner'), findsNothing);
  });

  testWidgets('edits a text setting and a folder list', (tester) async {
    final bridge = FakeLocalBridge();
    await pumpScreen(tester, bridge);

    await tester.tap(key('local_bridge_setting_tile:host'));
    await tester.pumpAndSettle();
    await tester.enterText(key('local_bridge_setting_field'), '127.0.0.1');
    await tester.tap(key('local_bridge_setting_apply_button'));
    await tester.pumpAndSettle();

    await tester.tap(key('local_bridge_setting_tile:allowedDirs'));
    await tester.pumpAndSettle();
    expect(key('local_bridge_folder_row:/home/u'), findsOneWidget);
    await tester.enterText(key('local_bridge_folder_field'), '/work');
    await tester.pump();
    await tester.tap(key('local_bridge_folder_add_button'));
    await tester.pump();
    await tester.tap(key('local_bridge_folder_remove:/home/u'));
    await tester.pump();
    await tester.tap(key('local_bridge_setting_apply_button'));
    await tester.pumpAndSettle();

    await tester.tap(key('local_bridge_save_button'));
    await tester.pumpAndSettle();
    expect(bridge.fileSettings, {
      'host': '127.0.0.1',
      'allowedDirs': ['/work'],
    });
  });

  testWidgets('explains settings and offers common view-only folders', (
    tester,
  ) async {
    final bridge = FakeLocalBridge();
    await pumpScreen(tester, bridge);

    expect(key('local_bridge_setting_description:host'), findsOneWidget);
    expect(
      find.text(
        'Only folders inside these can be opened as projects '
        '(default: your home folder)',
      ),
      findsOneWidget,
    );

    await tester.tap(key('local_bridge_setting_tile:readOnlyDirs'));
    await tester.pumpAndSettle();
    expect(key('local_bridge_folders_empty'), findsOneWidget);
    // Nothing typed yet: the add button has nothing to add.
    expect(
      tester
          .widget<OutlinedButton>(key('local_bridge_folder_add_button'))
          .onPressed,
      isNull,
    );
    expect(
      find.text('Agents often put screenshots and generated files here'),
      findsOneWidget,
    );
    await tester.tap(key('local_bridge_folder_suggestion_add:tmp'));
    await tester.pump();
    expect(key('local_bridge_folder_row:/tmp'), findsOneWidget);
    expect(key('local_bridge_folder_suggestion_added:tmp'), findsOneWidget);
    await tester.tap(key('local_bridge_setting_apply_button'));
    await tester.pumpAndSettle();
    await tester.tap(key('local_bridge_save_button'));
    await tester.pumpAndSettle();
    expect((bridge.fileSettings['readOnlyDirs'] as List).first, '/tmp');

    // Removing every folder is allowed here and clears the setting.
    await tester.tap(key('local_bridge_setting_tile:readOnlyDirs'));
    await tester.pumpAndSettle();
    for (final folder in bridge.fileSettings['readOnlyDirs'] as List) {
      await tester.tap(key('local_bridge_folder_remove:$folder'));
      await tester.pump();
    }
    await tester.tap(key('local_bridge_setting_apply_button'));
    await tester.pumpAndSettle();
    await tester.tap(key('local_bridge_save_button'));
    await tester.pumpAndSettle();
    expect(bridge.fileSettings.containsKey('readOnlyDirs'), isFalse);
  });

  testWidgets('connects this app over loopback with the pairing token', (
    tester,
  ) async {
    await pumpScreen(tester, FakeLocalBridge());
    await tester.tap(key('local_bridge_connect_here_button'));
    expect(connectLinks.value?.serverUrl, 'ws://127.0.0.1:8765');
    expect(connectLinks.value?.token, 'fixture-api-key');
  });

  testWidgets('explains a manually started Bridge and hides restart', (
    tester,
  ) async {
    await pumpScreen(tester, FakeLocalBridge()..supervised = false);
    expect(key('local_bridge_restart_button'), findsNothing);
    expect(key('local_bridge_not_supervised_note'), findsOneWidget);
  });

  testWidgets('shows how to start the Bridge when none is running', (
    tester,
  ) async {
    await pumpScreen(tester, FakeLocalBridge()..running = false);
    expect(find.text('The Bridge is not running'), findsOneWidget);
    expect(find.text('npx --yes sozoro-bridge@1'), findsOneWidget);
    expect(key('local_bridge_retry_button'), findsOneWidget);
  });

  testWidgets('starts the Bridge with one button and can stop it', (
    tester,
  ) async {
    final bridge = FakeLocalBridge()..running = false;
    await pumpScreen(tester, bridge, launcher: FakeLauncher(bridge));
    expect(
      find.text('Press the button to start the Bridge on this Mac.'),
      findsOneWidget,
    );
    await tester.tap(key('local_bridge_start_button'));
    await tester.pumpAndSettle();
    expect(find.text('Running'), findsOneWidget);
    expect(key('local_bridge_managed_note'), findsOneWidget);
    // Starting the Bridge from the app expands the pairing QR right away.
    expect(key('local_bridge_qr_code'), findsOneWidget);

    await tester.tap(key('local_bridge_stop_button'));
    await tester.pumpAndSettle();
    await tester.tap(key('local_bridge_stop_confirm_button'));
    await tester.pumpAndSettle();
    expect(bridge.running, isFalse);
    expect(key('local_bridge_start_button'), findsOneWidget);
  });

  testWidgets('guides to essential macOS permissions after the first start', (
    tester,
  ) async {
    final bridge = FakeLocalBridge()..running = false;
    final launcher = FakeLauncher(bridge)
      ..permissions = const LauncherPermissions(
        fullDiskAccess: false,
        screenCapture: false,
      );
    await pumpScreen(tester, bridge, launcher: launcher);

    await tester.tap(key('local_bridge_start_button'));
    await tester.pumpAndSettle();
    expect(key('local_bridge_permissions_dialog'), findsOneWidget);
    Finder inDialog(String value) => find.descendant(
      of: key('local_bridge_permissions_dialog'),
      matching: key(value),
    );
    // First-run dialog shows only essential and recommended permissions.
    expect(
      inDialog('local_bridge_permission_status:loginItem:true'),
      findsOneWidget,
    );
    expect(
      inDialog('local_bridge_permission_status:fullDiskAccess:false'),
      findsOneWidget,
    );
    expect(inDialog('local_bridge_permission:screenCapture'), findsNothing);
    expect(inDialog('local_bridge_permission:localNetwork'), findsNothing);
    expect(inDialog('local_bridge_optional_permissions_toggle'), findsNothing);
    expect(key('local_bridge_permissions_dialog_later'), findsOneWidget);
    expect(key('local_bridge_permissions_dialog_done'), findsOneWidget);

    await tester.tap(key('local_bridge_permissions_dialog_later'));
    await tester.pumpAndSettle();
    expect(key('local_bridge_permissions_dialog'), findsNothing);
    // Still missing: the card stays on the screen, with optional items tucked
    // behind the toggle.
    expect(key('local_bridge_permissions_card'), findsOneWidget);
    expect(key('local_bridge_permission:screenCapture'), findsNothing);
    expect(key('local_bridge_permission:localNetwork'), findsNothing);
    expect(key('local_bridge_optional_permissions_toggle'), findsOneWidget);

    // Expanding optional permissions reveals Screen Recording & Local Network.
    await tester.tap(key('local_bridge_optional_permissions_toggle'));
    await tester.pumpAndSettle();
    expect(
      key('local_bridge_permission_status:localNetwork:null'),
      findsOneWidget,
    );
    await tester.tap(key('local_bridge_permission_open:screenCapture'));
    await tester.pumpAndSettle();
    // Asking first lists the app under Screen Recording.
    expect(launcher.actions.last, 'requestScreenCapture');
    expect(launcher.openedSettings, [BridgePermission.screenCapture]);

    // Granted in System Settings, then back to the app.
    launcher.permissions = const LauncherPermissions(
      fullDiskAccess: true,
      screenCapture: true,
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(
      key('local_bridge_permission_status:fullDiskAccess:true'),
      findsOneWidget,
    );
  });

  testWidgets('hides the permissions for a Bridge the app does not run', (
    tester,
  ) async {
    await pumpScreen(tester, FakeLocalBridge(), launcher: null);
    expect(key('local_bridge_permissions_card'), findsNothing);
  });

  testWidgets('opens Login Items when the agent was turned off there', (
    tester,
  ) async {
    final bridge = FakeLocalBridge()..running = false;
    final launcher = FakeLauncher(bridge)..approvalRequired = true;
    await pumpScreen(tester, bridge, launcher: launcher);

    await tester.tap(key('local_bridge_start_button'));
    await tester.pumpAndSettle();
    await tester.tap(key('local_bridge_open_login_items_button'));
    await tester.pumpAndSettle();
    expect(launcher.openedSettings, [BridgePermission.loginItem]);
  });

  testWidgets('shows how to install Node when the launcher misses it', (
    tester,
  ) async {
    final bridge = FakeLocalBridge()..running = false;
    final launcher = FakeLauncher(bridge)
      ..problemOnStart = LauncherStatus(
        state: 'node_missing',
        updatedAt: DateTime(2026),
      );
    final launchedUris = <Uri>[];
    await pumpScreen(
      tester,
      bridge,
      launcher: launcher,
      launchExternalUrl: (uri) async {
        launchedUris.add(uri);
        return true;
      },
    );
    await tester.tap(key('local_bridge_start_button'));
    await tester.pumpAndSettle();
    expect(key('local_bridge_start_problem'), findsOneWidget);
    expect(key('local_bridge_download_node_button'), findsOneWidget);
    expect(key('local_bridge_download_node_hint'), findsOneWidget);
    expect(find.text('brew install node'), findsOneWidget);
    expect(key('local_bridge_start_button'), findsNothing);

    await tester.tap(key('local_bridge_download_node_button'));
    await tester.pump();
    expect(launchedUris, [localBridgeNodeDownloadUri]);

    // The waiting agent can still be turned off from here.
    await tester.tap(key('local_bridge_unregister_button'));
    await tester.pumpAndSettle();
    expect(launcher.registration, LauncherRegistration.notRegistered);
    expect(key('local_bridge_unregister_button'), findsNothing);
  });

  testWidgets('offers official Node.js installer when Node is too old', (
    tester,
  ) async {
    final bridge = FakeLocalBridge()..running = false;
    final launcher = FakeLauncher(bridge)
      ..problemOnStart = LauncherStatus(
        state: 'node_too_old',
        nodeVersion: 'v18.20.0',
        updatedAt: DateTime(2026),
      );
    final launchedUris = <Uri>[];
    await pumpScreen(
      tester,
      bridge,
      launcher: launcher,
      launchExternalUrl: (uri) async {
        launchedUris.add(uri);
        return true;
      },
    );
    await tester.tap(key('local_bridge_start_button'));
    await tester.pumpAndSettle();
    expect(find.textContaining('v18.20.0'), findsOneWidget);
    expect(key('local_bridge_download_node_button'), findsOneWidget);
    expect(find.text('brew install node'), findsOneWidget);

    await tester.tap(key('local_bridge_download_node_button'));
    await tester.pump();
    expect(launchedUris, [Uri.parse('https://nodejs.org/')]);
  });

  testWidgets(
    'first-run flow shows ready banner, expanded QR and primary connect CTA',
    (tester) async {
      final bridge = FakeLocalBridge()..running = false;
      var closed = false;
      await pumpScreen(
        tester,
        bridge,
        launcher: FakeLauncher(bridge),
        firstRunFlow: true,
        onClose: () => closed = true,
      );

      await tester.tap(key('local_bridge_start_button'));
      await tester.pumpAndSettle();

      expect(key('local_bridge_first_run_ready_card'), findsOneWidget);
      expect(find.text('Your Mac Bridge is ready'), findsOneWidget);
      expect(key('local_bridge_qr_code'), findsOneWidget);
      expect(key('local_bridge_connect_here_button'), findsOneWidget);

      // Tapping the primary CTA connects on this Mac and closes the screen.
      await tester.tap(key('local_bridge_connect_here_button'));
      await tester.pump();
      expect(connectLinks.value?.serverUrl, 'ws://127.0.0.1:8765');
      expect(connectLinks.value?.token, 'fixture-api-key');
      expect(closed, isTrue);
    },
  );

  testWidgets(
    'auto-detects first-run when MachineManagerCubit has no saved machines',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = MachineManagerService(prefs, _FakeSecureStorage());
      final machineCubit = MachineManagerCubit(service, null);
      addTearDown(machineCubit.close);

      await pumpScreen(
        tester,
        FakeLocalBridge(),
        machineManagerCubit: machineCubit,
      );

      expect(key('local_bridge_first_run_ready_card'), findsOneWidget);
      expect(key('local_bridge_qr_code'), findsOneWidget);
      expect(key('local_bridge_connect_here_button'), findsOneWidget);
    },
  );

  testWidgets(
    'uses returning-user layout when MachineManagerCubit already has machines',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = MachineManagerService(prefs, _FakeSecureStorage());
      await service.addMachine(
        const Machine(
          id: 'mac-1',
          name: 'My Mac',
          host: '127.0.0.1',
          port: 8765,
        ),
      );
      final machineCubit = MachineManagerCubit(service, null);
      addTearDown(machineCubit.close);

      await pumpScreen(
        tester,
        FakeLocalBridge(),
        machineManagerCubit: machineCubit,
      );

      expect(key('local_bridge_first_run_ready_card'), findsNothing);
      expect(key('local_bridge_qr_code'), findsNothing);
      expect(key('local_bridge_connect_here_button'), findsOneWidget);
    },
  );

  testWidgets('asks for an update when the Bridge is too old', (tester) async {
    await pumpScreen(tester, FakeLocalBridge()..adminSupported = false);
    expect(find.text('The Bridge needs an update'), findsOneWidget);
  });

  testWidgets(
    'shows restart-to-update CTA and banner when Bridge is outdated',
    (tester) async {
      final bridge = FakeLocalBridge()
        ..version = olderThanRecommendedBridgeVersion
        ..versionAfterRestart = recommendedBridgeVersion;
      await pumpScreen(tester, bridge);

      expect(key('local_bridge_update_available_banner'), findsOneWidget);
      expect(
        find.text(
          'v$recommendedBridgeVersion is available. '
          'Restart to update to the latest version.',
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: key('local_bridge_restart_button'),
          matching: find.text('Restart to update'),
        ),
        findsOneWidget,
      );

      await tester.tap(key('local_bridge_restart_button'));
      await tester.pumpAndSettle();
      expect(find.text('Restart the Bridge to update?'), findsOneWidget);
      expect(
        find.text(
          'Updates from v$olderThanRecommendedBridgeVersion '
          'to v$recommendedBridgeVersion.\n'
          '2 running sessions will be interrupted.\n'
          'Connected devices reconnect automatically.',
        ),
        findsOneWidget,
      );

      await tester.tap(key('local_bridge_restart_confirm_button'));
      await tester.pumpAndSettle();
      expect(bridge.pid, 101);
      expect(key('local_bridge_update_available_banner'), findsNothing);
      expect(
        find.descendant(
          of: key('local_bridge_restart_button'),
          matching: find.text('Restart'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'explains manual restart when outdated Bridge is not supervised',
    (tester) async {
      final bridge = FakeLocalBridge()
        ..version = olderThanRecommendedBridgeVersion
        ..supervised = false;
      await pumpScreen(tester, bridge);

      expect(key('local_bridge_restart_button'), findsNothing);
      expect(key('local_bridge_update_available_banner'), findsOneWidget);
      expect(
        find.text(
          'v$recommendedBridgeVersion is available. '
          'Restart it manually to update.',
        ),
        findsOneWidget,
      );
    },
  );
}
