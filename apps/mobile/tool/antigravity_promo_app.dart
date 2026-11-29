/// Standalone promo recording harness for CC Pocket's Antigravity (`agy acp`)
/// and Swarm UI. Renders the shipping CC Pocket Flutter widgets backed by
/// deterministic English mock scenarios (no live agent calls or personal data).
///
/// Build for web capture:
///   cd apps/mobile && flutter build web --release \
///     -t tool/antigravity_promo_app.dart \
///     -o ../../tools/antigravity_promo/web_build
///
/// Routes (via URL hash):
///   #/acp         — Mobile Antigravity `agy acp` session (streaming + approval)
///   #/swarm       — Mobile Antigravity `/swarm` UI (workers bar + SwarmPost cards)
///   #/desktop     — Desktop 3-pane workspace (Sessions + Antigravity Swarm + Git Diff)
///   #/home        — Mobile self-hosted session list (Antigravity + Codex + Claude)
/// Add `?theme=dark` or `?theme=light` to override theme mode.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ccpocket/features/claude_session/claude_session_screen.dart';
import 'package:ccpocket/features/git/git_screen.dart';
import 'package:ccpocket/features/git/state/git_status_cubit.dart';
import 'package:ccpocket/features/git/state/git_view_cache_service.dart';
import 'package:ccpocket/features/session_list/state/session_list_cubit.dart';
import 'package:ccpocket/features/session_list/state/session_list_state.dart';
import 'package:ccpocket/features/session_list/widgets/home_content.dart';
import 'package:ccpocket/features/session_list/widgets/session_list_app_bar.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/main.dart' show bootstrapCcpocket;
import 'package:ccpocket/mock/mock_scenarios.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/providers/bridge_cubits.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/services/mock_bridge_service.dart';
import 'package:ccpocket/theme/app_theme.dart';

const _controlPort = int.fromEnvironment(
  'PROMO_CONTROL_PORT',
  defaultValue: 18765,
);
const _defineRoute = String.fromEnvironment('PROMO_ROUTE', defaultValue: '');
const _defineTheme = String.fromEnvironment('PROMO_THEME', defaultValue: '');

final _promoState = _PromoControlState();
final _captureBoundaryKey = GlobalKey();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    BrowserContextMenu.disableContextMenu();
  }
  final bootstrap = await bootstrapCcpocket();
  final initial = _parseRoute();
  _promoState.configure(
    screen: initial.screen,
    themeMode: initial.themeMode,
    manualStart: initial.manualStart,
  );
  if (!kIsWeb) {
    unawaited(_startControlServer());
  }
  runApp(bootstrap.wrap(const _PromoApp()));
}

class _PromoControlState extends ChangeNotifier {
  String screen = 'acp';
  ThemeMode themeMode = ThemeMode.light;
  bool manualStart = true;
  int generation = 0;
  VoidCallback? onPlay;

  void configure({
    required String screen,
    required ThemeMode themeMode,
    required bool manualStart,
  }) {
    this.screen = screen;
    this.themeMode = themeMode;
    this.manualStart = manualStart;
    generation++;
    onPlay = null;
    notifyListeners();
  }

  void triggerPlay() {
    onPlay?.call();
  }
}

Future<void> _startControlServer() async {
  try {
    final server = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      _controlPort,
    );
    debugPrint('[promo] control server listening on 127.0.0.1:$_controlPort');
    await for (final req in server) {
      final path = req.uri.path;
      if (path == '/ping') {
        req.response
          ..statusCode = HttpStatus.ok
          ..write('ok');
      } else if (path == '/scene') {
        final route = (req.uri.queryParameters['route'] ?? 'acp').toLowerCase();
        final theme = (req.uri.queryParameters['theme'] ?? '').toLowerCase();
        final manual = req.uri.queryParameters['manual'] != '0';
        final screen = switch (route) {
          'swarm' => 'swarm',
          'desktop' => 'desktop',
          'home' => 'home',
          _ => 'acp',
        };
        final themeMode = switch (theme) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => (screen == 'acp' ? ThemeMode.light : ThemeMode.dark),
        };
        _promoState.configure(
          screen: screen,
          themeMode: themeMode,
          manualStart: manual,
        );
        req.response
          ..statusCode = HttpStatus.ok
          ..write('scene=$screen theme=$themeMode gen=${_promoState.generation}');
      } else if (path == '/play') {
        _promoState.triggerPlay();
        req.response
          ..statusCode = HttpStatus.ok
          ..write('playing');
      } else if (path == '/record') {
        final out = req.uri.queryParameters['out'] ?? '';
        final sec =
            double.tryParse(req.uri.queryParameters['sec'] ?? '18') ?? 18.0;
        final fps = int.tryParse(req.uri.queryParameters['fps'] ?? '30') ?? 30;
        final pixelRatio =
            double.tryParse(req.uri.queryParameters['dpr'] ?? '1.5') ?? 1.5;
        if (out.isEmpty) {
          req.response
            ..statusCode = HttpStatus.badRequest
            ..write('missing out');
        } else {
          try {
            final info = await _recordBoundaryToMp4(
              outPath: out,
              durationSec: sec,
              fps: fps,
              pixelRatio: pixelRatio,
            );
            req.response
              ..statusCode = HttpStatus.ok
              ..write(info);
          } catch (e, st) {
            debugPrint('[promo] record failed: $e\n$st');
            req.response
              ..statusCode = HttpStatus.internalServerError
              ..write('record failed: $e');
          }
        }
      } else {
        req.response
          ..statusCode = HttpStatus.notFound
          ..write('not found');
      }
      await req.response.close();
    }
  } catch (e) {
    debugPrint('[promo] control server error: $e');
  }
}

Future<String> _recordBoundaryToMp4({
  required String outPath,
  required double durationSec,
  required int fps,
  required double pixelRatio,
}) async {
  final ctx = _captureBoundaryKey.currentContext;
  final ro = ctx?.findRenderObject();
  if (ro is! RenderRepaintBoundary) {
    throw StateError('Capture RepaintBoundary not mounted');
  }
  // Probe exact image dimensions from first frame
  final firstImg = await ro.toImage(pixelRatio: pixelRatio);
  final w = firstImg.width;
  final h = firstImg.height;
  firstImg.dispose();
  debugPrint('[promo] starting Metal boundary capture ${w}x$h @ ${fps}fps -> $outPath');

  final ffmpegBin = File('/opt/homebrew/bin/ffmpeg').existsSync()
      ? '/opt/homebrew/bin/ffmpeg'
      : 'ffmpeg';
  final proc = await Process.start(ffmpegBin, [
    '-y',
    '-f', 'rawvideo',
    '-pix_fmt', 'rgba',
    '-s', '${w}x$h',
    '-r', '$fps',
    '-i', 'pipe:0',
    '-vf', 'scale=trunc(iw/2)*2:trunc(ih/2)*2:flags=accurate_rnd+full_chroma_int',
    '-c:v', 'libx264',
    '-pix_fmt', 'yuv420p',
    '-crf', '14',
    '-preset', 'medium',
    '-movflags', '+faststart',
    outPath,
  ]);
  final stderrBuf = StringBuffer();
  proc.stderr.transform(utf8.decoder).listen(stderrBuf.write);

  final totalFrames = (durationSec * fps).round();
  final frameIntervalUs = (1000000 / fps).round();
  final sw = Stopwatch()..start();

  // Trigger choreography after 10 clean frames (~0.33s)
  var playTriggered = false;
  for (var i = 0; i < totalFrames; i++) {
    if (!playTriggered && i == 10) {
      playTriggered = true;
      _promoState.triggerPlay();
    }
    final targetUs = (i + 1) * frameIntervalUs;
    final img = await ro.toImage(pixelRatio: pixelRatio);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    img.dispose();
    if (bytes != null) {
      proc.stdin.add(bytes.buffer.asUint8List());
    }
    final remainUs = targetUs - sw.elapsedMicroseconds;
    if (remainUs > 1000) {
      await Future<void>.delayed(Duration(microseconds: remainUs));
    }
  }

  await proc.stdin.flush();
  await proc.stdin.close();
  final code = await proc.exitCode;
  if (code != 0) {
    throw StateError('ffmpeg exited with $code: $stderrBuf');
  }
  final elapsedSec = (sw.elapsedMilliseconds / 1000).toStringAsFixed(2);
  final summary = 'encoded ${w}x$h $totalFrames frames @ ${fps}fps in ${elapsedSec}s -> $outPath';
  debugPrint('[promo] $summary');
  return summary;
}

class _PromoPointer {
  static int _nextPointer = 100;

  static Offset? findTextCenter(String needle, {bool last = false}) {
    final root = WidgetsBinding.instance.rootElement;
    if (root == null) return null;
    final viewSize =
        WidgetsBinding.instance.platformDispatcher.views.first.physicalSize /
        WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
    final matches = <Offset>[];

    void visit(Element el) {
      final widget = el.widget;
      String? text;
      if (widget is Text) {
        text = widget.data ?? widget.textSpan?.toPlainText();
      } else if (widget is RichText) {
        text = widget.text.toPlainText();
      }
      if (text != null && text.contains(needle)) {
        final ro = el.renderObject;
        if (ro is RenderBox && ro.hasSize && ro.attached) {
          final center = ro.localToGlobal(ro.size.center(Offset.zero));
          if (center.dx >= 0 &&
              center.dy >= 0 &&
              center.dx <= viewSize.width &&
              center.dy <= viewSize.height) {
            matches.add(center);
          }
        }
      }
      el.visitChildren(visit);
    }

    visit(root);
    if (matches.isEmpty) return null;
    return last ? matches.last : matches.first;
  }

  static Future<bool> tapText(String needle, {bool last = false}) async {
    final center = findTextCenter(needle, last: last);
    if (center == null) {
      debugPrint('[promo] tapText("$needle") not found');
      return false;
    }
    debugPrint('[promo] tapText("$needle") at $center');
    await tapPoint(center);
    return true;
  }

  static Future<void> tapPoint(Offset point) async {
    final pointer = _nextPointer++;
    final binding = WidgetsBinding.instance;
    binding.handlePointerEvent(
      PointerDownEvent(pointer: pointer, position: point),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    binding.handlePointerEvent(
      PointerUpEvent(pointer: pointer, position: point),
    );
  }

  static Future<void> smoothDrag(
    Offset from,
    Offset to, {
    int durationMs = 1200,
  }) async {
    final pointer = _nextPointer++;
    final binding = WidgetsBinding.instance;
    final steps = (durationMs / 16).round().clamp(10, 240);
    var prev = from;
    binding.handlePointerEvent(
      PointerDownEvent(pointer: pointer, position: from),
    );
    for (var i = 1; i <= steps; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 16));
      final t = i / steps;
      final e = t < 0.5 ? 2 * t * t : 1 - ((2 - 2 * t) * (2 - 2 * t)) / 2;
      final cur = Offset.lerp(from, to, e)!;
      binding.handlePointerEvent(
        PointerMoveEvent(
          pointer: pointer,
          position: cur,
          delta: cur - prev,
        ),
      );
      prev = cur;
    }
    binding.handlePointerEvent(
      PointerUpEvent(pointer: pointer, position: to),
    );
  }

  static Future<void> smoothWheel(
    Offset at,
    double totalDy, {
    int durationMs = 1500,
  }) async {
    final binding = WidgetsBinding.instance;
    final steps = (durationMs / 16).round().clamp(10, 240);
    var prevE = 0.0;
    for (var i = 1; i <= steps; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 16));
      final t = i / steps;
      final e = t < 0.5 ? 2 * t * t : 1 - ((2 - 2 * t) * (2 - 2 * t)) / 2;
      final dy = totalDy * (e - prevE);
      prevE = e;
      binding.handlePointerEvent(
        PointerScrollEvent(
          position: at,
          scrollDelta: Offset(0, dy),
        ),
      );
    }
  }
}

class _PromoRouteConfig {
  final String screen;
  final ThemeMode themeMode;
  final bool manualStart;

  const _PromoRouteConfig({
    required this.screen,
    required this.themeMode,
    required this.manualStart,
  });
}

_PromoRouteConfig _parseRoute() {
  final raw = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
  final uri = Uri.tryParse(raw.startsWith('/') ? raw : '/$raw');
  final path = _defineRoute.isNotEmpty
      ? _defineRoute.toLowerCase()
      : (uri?.path ?? '/acp').replaceAll('/', '').toLowerCase();
  final themeParam = _defineTheme.isNotEmpty
      ? _defineTheme.toLowerCase()
      : uri?.queryParameters['theme']?.toLowerCase();
  final manualParam = uri?.queryParameters['manual']?.toLowerCase();
  final screen = switch (path) {
    'swarm' => 'swarm',
    'desktop' => 'desktop',
    'home' => 'home',
    _ => 'acp',
  };
  final themeMode = switch (themeParam) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => (screen == 'acp' ? ThemeMode.light : ThemeMode.dark),
  };
  return _PromoRouteConfig(
    screen: screen,
    themeMode: themeMode,
    manualStart: !kIsWeb || manualParam == '1' || manualParam == 'true',
  );
}

class _PromoApp extends StatelessWidget {
  const _PromoApp();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _promoState,
      builder: (context, _) {
        final screen = _promoState.screen;
        final key = ValueKey('${screen}_${_promoState.generation}');
        return MaterialApp(
          title: 'CC Pocket — Antigravity',
          debugShowCheckedModeBanner: false,
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: const [Locale('en')],
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _promoState.themeMode,
          home: switch (screen) {
            'swarm' => _MobileSwarmPromoScreen(
              key: key,
              manualStart: _promoState.manualStart,
            ),
            'desktop' => _DesktopWorkspacePromoScreen(key: key),
            'home' => _MobileHomePromoScreen(key: key),
            _ => _MobileAcpPromoScreen(
              key: key,
              manualStart: _promoState.manualStart,
            ),
          },
        );
      },
    );
  }
}

class _PromoBridgeService extends MockBridgeService {
  final void Function(String toolUseId)? onApprove;

  _PromoBridgeService({this.onApprove});

  @override
  void send(ClientMessage message) {
    final json = jsonDecode(message.toJson()) as Map<String, dynamic>;
    final type = json['type'] as String?;
    if (type == 'approve') {
      final toolUseId = json['id'] as String? ?? '';
      onApprove?.call(toolUseId);
    }
    super.send(message);
  }
}

// =============================================================================
// Shared Antigravity fixtures (English, Flutter-developer focused)
// =============================================================================

const _promoProjectPath = '/Users/dev/flutter_shop';

const _promoAntigravitySettings = AntigravitySettings(
  model: 'gemini-3.8-flash-high',
  baseModel: 'gemini-3.8-flash',
  thoughtLevel: 'high',
  thoughtLevels: ['minimal', 'low', 'medium', 'high'],
  permissionMode: PermissionMode.defaultMode,
  permissionModes: [
    PermissionMode.defaultMode,
    PermissionMode.acceptEdits,
    PermissionMode.plan,
  ],
  authMode: 'login',
  agentVersion: '1.5.16',
  modelOptions: [
    AntigravityModelOption(
      id: 'gemini-3.8-flash',
      name: 'Gemini 3.8 Flash',
      thoughtLevels: ['minimal', 'low', 'medium', 'high'],
    ),
    AntigravityModelOption(
      id: 'gemini-3.1-pro',
      name: 'Gemini 3.1 Pro',
      thoughtLevels: ['low', 'medium', 'high'],
    ),
  ],
);

SystemMessage _antigravityInit(String sessionId) => SystemMessage(
  subtype: 'init',
  sessionId: sessionId,
  provider: 'antigravity',
  model: 'gemini-3.8-flash-high',
  projectPath: _promoProjectPath,
  permissionMode: 'default',
  antigravity: _promoAntigravitySettings,
  slashCommands: const ['swarm', 'plan', 'compact', 'goal'],
);

const _promoDiff = r'''diff --git a/lib/services/ws_client.dart b/lib/services/ws_client.dart
index 4a1b9c2..9e8f1d4 100644
--- a/lib/services/ws_client.dart
+++ b/lib/services/ws_client.dart
@@ -42,8 +42,16 @@ class WsClient {
   Future<void> _scheduleReconnect() async {
-    await Future<void>.delayed(const Duration(seconds: 3));
-    await connect();
+    final backoffMs = min(30000, 500 * (1 << _retryAttempt));
+    final jitterMs = _random.nextInt(300);
+    _retryAttempt++;
+    await Future<void>.delayed(Duration(milliseconds: backoffMs + jitterMs));
+    if (_disposed) return;
+    await connect();
   }
 }
diff --git a/lib/features/checkout/checkout_sheet.dart b/lib/features/checkout/checkout_sheet.dart
index 1c3d5e7..7b2a9f1 100644
--- a/lib/features/checkout/checkout_sheet.dart
+++ b/lib/features/checkout/checkout_sheet.dart
@@ -18,9 +18,15 @@ class CheckoutSheet extends StatelessWidget {
   @override
   Widget build(BuildContext context) {
     final cs = Theme.of(context).colorScheme;
-    return Padding(
-      padding: const EdgeInsets.all(16),
-      child: OrderSummaryCard(items: items),
+    return SafeArea(
+      child: Padding(
+        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
+        child: Column(
+          mainAxisSize: MainAxisSize.min,
+          children: [OrderSummaryCard(items: items, surface: cs.surfaceContainerHigh)],
+        ),
+      ),
     );
   }
 }
''';

const _promoFiles = [
  'pubspec.yaml',
  'lib/main.dart',
  'lib/services/ws_client.dart',
  'lib/features/checkout/checkout_sheet.dart',
  'lib/features/checkout/payment_intent_service.dart',
  'test/ws_client_test.dart',
  'test/checkout_sheet_test.dart',
];

List<SessionInfo> _promoRunningSessions() => [
  SessionInfo(
    id: 'promo-swarm',
    provider: 'antigravity',
    projectPath: _promoProjectPath,
    status: 'running',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 4))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 10))
        .toIso8601String(),
    gitBranch: 'feat/checkout-v2',
    name: 'Checkout Swarm Refactor',
    lastMessage: 'Swarm · 3 workers active — widget tests passing (42/42)',
    antigravitySettings: _promoAntigravitySettings,
  ),
  SessionInfo(
    id: 'promo-acp',
    provider: 'antigravity',
    projectPath: _promoProjectPath,
    status: 'waiting_approval',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 11))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(seconds: 35))
        .toIso8601String(),
    gitBranch: 'feat/offline-sync',
    name: 'WS Retry Backoff',
    lastMessage: 'Approve flutter test test/ws_client_test.dart',
    antigravitySettings: _promoAntigravitySettings,
  ),
  SessionInfo(
    id: 'promo-codex',
    provider: 'codex',
    projectPath: '/Users/dev/api_gateway',
    status: 'idle',
    createdAt: DateTime.now()
        .subtract(const Duration(minutes: 28))
        .toIso8601String(),
    lastActivityAt: DateTime.now()
        .subtract(const Duration(minutes: 5))
        .toIso8601String(),
    gitBranch: 'fix/rate-limit',
    name: 'Rate-Limit Guard',
    lastMessage: 'Added sliding-window middleware and 12 unit tests.',
  ),
];

List<RecentSession> _promoRecentSessions() => [
  RecentSession(
    sessionId: 'recent-ag-1',
    provider: 'antigravity',
    name: 'Material 3 Dark Tokens',
    summary: 'Aligned surface tokens across iOS, Android, and macOS builds',
    firstPrompt: 'Audit dark theme surface contrast across mobile and desktop',
    created: DateTime.now()
        .subtract(const Duration(hours: 2))
        .toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(minutes: 34))
        .toIso8601String(),
    gitBranch: 'style/m3-tokens',
    projectPath: _promoProjectPath,
    isSidechain: false,
  ),
  RecentSession(
    sessionId: 'recent-cl-1',
    provider: 'claude',
    name: 'Offline Queue Recovery',
    summary: 'Persisted pending chat inputs across flaky cellular switches',
    firstPrompt: 'Ensure queued prompts resend cleanly after reconnect',
    created: DateTime.now()
        .subtract(const Duration(hours: 5))
        .toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(hours: 3))
        .toIso8601String(),
    gitBranch: 'feat/offline-queue',
    projectPath: _promoProjectPath,
    isSidechain: false,
  ),
  RecentSession(
    sessionId: 'recent-cx-1',
    provider: 'codex',
    name: 'Release Workflow CI',
    summary: 'Automated macOS notarization and Homebrew cask updates',
    firstPrompt: 'Add macOS build & notarization step to GitHub Actions',
    created: DateTime.now()
        .subtract(const Duration(days: 1))
        .toIso8601String(),
    modified: DateTime.now()
        .subtract(const Duration(hours: 18))
        .toIso8601String(),
    gitBranch: 'ci/macos-release',
    projectPath: '/Users/dev/api_gateway',
    isSidechain: false,
  ),
];

List<BackgroundTaskInfo> _swarmWorkers({bool qaRunning = true}) => [
  const BackgroundTaskInfo(
    taskId: 'swarm-ui',
    taskType: 'antigravity_agent',
    subagentType: 'swarm',
    description: 'Swarm: ui-builder',
    summary: 'CheckoutSheet & dark tokens',
    lastToolName: 'Edit',
    swarmIndex: 0,
  ),
  const BackgroundTaskInfo(
    taskId: 'swarm-api',
    taskType: 'antigravity_agent',
    subagentType: 'swarm',
    description: 'Swarm: api-worker',
    summary: 'Idempotency keys & retries',
    lastToolName: 'Bash',
    swarmIndex: 1,
  ),
  if (qaRunning)
    const BackgroundTaskInfo(
      taskId: 'swarm-qa',
      taskType: 'antigravity_agent',
      subagentType: 'swarm',
      description: 'Swarm: qa-verifier',
      summary: 'Running 42 Flutter tests',
      lastToolName: 'Bash',
      swarmIndex: 2,
    ),
];

ServerMessage _swarmPostMessage({
  required String id,
  required int seq,
  required String agent,
  int? agentIndex,
  int? targetIndex,
  required String time,
  required String text,
}) => AssistantServerMessage(
  message: AssistantMessage(
    id: id,
    role: 'assistant',
    model: 'gemini-3.8-flash-high',
    content: [
      ToolUseContent(
        id: 'tu-$id',
        name: 'SwarmPost',
        input: {
          'seq': seq,
          'agent': agent,
          'agentIndex': ?agentIndex,
          'targetIndex': ?targetIndex,
          'time': time,
          'text': text,
        },
      ),
    ],
  ),
);

// =============================================================================
// 1. Mobile ACP Session (#/acp) — streaming + file edit + tool approval
// =============================================================================

class _MobileAcpPromoScreen extends StatefulWidget {
  final bool manualStart;

  const _MobileAcpPromoScreen({super.key, this.manualStart = false});

  @override
  State<_MobileAcpPromoScreen> createState() => _MobileAcpPromoScreenState();
}

class _MobileAcpPromoScreenState extends State<_MobileAcpPromoScreen> {
  static const _sid = 'promo-acp';
  late final _PromoBridgeService _bridge;
  bool _started = false;
  bool _approved = false;

  @override
  void initState() {
    super.initState();
    _bridge = _PromoBridgeService(onApprove: _handleApprove)
      ..mockDiff = _promoDiff;
    HardwareKeyboard.instance.addHandler(_onKeyEvent);
    _promoState.onPlay = _playStreamAndApproval;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bridge.loadHistory([
        _antigravityInit(_sid),
        const UserInputMessage(
          text:
              'Add exponential backoff with jitter to WsClient and run the reconnect tests.',
        ),
        const StatusMessage(status: ProcessStatus.running),
      ]);
      if (!widget.manualStart) {
        _playStreamAndApproval();
      }
    });
  }

  bool _onKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.space &&
        !_started) {
      _playStreamAndApproval();
      return true;
    }
    return false;
  }

  void _playStreamAndApproval() {
    if (_started) return;
    _started = true;
    unawaited(_choreographAcpInteractions());
    final scenario = MockScenario(
      name: 'Antigravity ACP',
      icon: Icons.bolt,
      description: 'Official agy acp session demo',
      section: MockScenarioSection.chat,
      provider: MockScenarioProvider.claude,
      // Note: MockBridgeService.playScenario treats each step.delay as absolute.
      steps: [
        const MockStep(
          delay: Duration(milliseconds: 120),
          message: ThinkingDeltaMessage(
            text:
                'Inspecting lib/services/ws_client.dart via agy acp and checking reconnect state.',
          ),
        ),
        const MockStep(
          delay: Duration(milliseconds: 700),
          message: StreamDeltaMessage(
            text:
                "I'll update `lib/services/ws_client.dart` with capped exponential backoff ",
          ),
        ),
        const MockStep(
          delay: Duration(milliseconds: 1150),
          message: StreamDeltaMessage(
            text: 'and jitter, then run the Flutter reconnect tests ',
          ),
        ),
        const MockStep(
          delay: Duration(milliseconds: 1600),
          message: StreamDeltaMessage(
            text: 'to verify clean recovery after disconnect.',
          ),
        ),
        const MockStep(
          delay: Duration(milliseconds: 2150),
          message: AssistantServerMessage(
            message: AssistantMessage(
              id: 'acp-msg-1',
              role: 'assistant',
              model: 'gemini-3.8-flash-high',
              content: [
                TextContent(
                  text:
                      "I'll update `lib/services/ws_client.dart` with capped exponential backoff "
                      'and jitter, then run the Flutter reconnect tests '
                      'to verify clean recovery after disconnect.',
                ),
                ToolUseContent(
                  id: 'tu-edit-ws',
                  name: 'Edit',
                  input: {
                    'file_path': 'lib/services/ws_client.dart',
                    'old_string':
                        'await Future<void>.delayed(const Duration(seconds: 3));\nawait connect();',
                    'new_string':
                        'final backoffMs = min(30000, 500 * (1 << _retryAttempt));\n'
                        'final jitterMs = _random.nextInt(300);\n'
                        '_retryAttempt++;\n'
                        'await Future<void>.delayed(Duration(milliseconds: backoffMs + jitterMs));\n'
                        'if (_disposed) return;\n'
                        'await connect();',
                  },
                ),
              ],
            ),
          ),
        ),
        const MockStep(
          delay: Duration(milliseconds: 2650),
          message: ToolResultMessage(
            toolUseId: 'tu-edit-ws',
            toolName: 'Edit',
            content: 'Updated lib/services/ws_client.dart (+6, -2 lines)',
          ),
        ),
        const MockStep(
          delay: Duration(milliseconds: 3200),
          message: PermissionRequestMessage(
            toolUseId: 'perm-flutter-test',
            toolName: 'Bash',
            input: {'command': 'flutter test test/ws_client_test.dart'},
          ),
        ),
      ],
    );
    _bridge.playScenario(scenario);
  }

  Future<void> _choreographAcpInteractions() async {
    await Future<void>.delayed(const Duration(milliseconds: 4850));
    if (!mounted) return;
    final tapped = await _PromoPointer.tapText('Allow Once');
    if (!tapped && mounted) {
      _handleApprove('perm-flutter-test');
    }
    await Future<void>.delayed(const Duration(milliseconds: 3000));
    if (!mounted) return;
    await _PromoPointer.smoothWheel(
      const Offset(200, 440),
      -260,
      durationMs: 1100,
    );
    await Future<void>.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;
    await _PromoPointer.smoothWheel(
      const Offset(200, 440),
      260,
      durationMs: 1100,
    );
  }

  void _handleApprove(String toolUseId) {
    if (_approved) return;
    _approved = true;
    final afterApproval = MockScenario(
      name: 'Antigravity ACP Post-Approval',
      icon: Icons.check_circle,
      description: 'Test result after Allow Once',
      section: MockScenarioSection.chat,
      provider: MockScenarioProvider.claude,
      steps: const [
        MockStep(
          delay: Duration(milliseconds: 380),
          message: ToolResultMessage(
            toolUseId: 'perm-flutter-test',
            toolName: 'Bash',
            content: '00:02 +14: All tests passed!',
          ),
        ),
        MockStep(
          delay: Duration(milliseconds: 850),
          message: AssistantServerMessage(
            message: AssistantMessage(
              id: 'acp-msg-2',
              role: 'assistant',
              model: 'gemini-3.8-flash-high',
              content: [
                TextContent(
                  text:
                      'Done — **14/14 tests passed**.\n\n'
                      '- Backoff caps at `30s` with `0–300ms` jitter\n'
                      '- Guards against reconnects after `dispose()`\n'
                      '- Session stays synced over official `agy acp`',
                ),
              ],
            ),
          ),
        ),
        MockStep(
          delay: Duration(milliseconds: 1150),
          message: StatusMessage(status: ProcessStatus.idle),
        ),
      ],
    );
    _bridge.playScenario(afterApproval);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKeyEvent);
    _bridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _MockScope(
      bridge: _bridge,
      child: const ClaudeSessionScreen(
        sessionId: _sid,
        provider: Provider.antigravity,
        projectPath: _promoProjectPath,
        gitBranch: 'feat/offline-sync',
        hideSessionBackButton: true,
      ),
    );
  }
}

// =============================================================================
// 2. Mobile Swarm UI (#/swarm) — Swarm workers bar + colored SwarmPost cards
// =============================================================================

class _MobileSwarmPromoScreen extends StatefulWidget {
  final bool manualStart;

  const _MobileSwarmPromoScreen({super.key, this.manualStart = false});

  @override
  State<_MobileSwarmPromoScreen> createState() =>
      _MobileSwarmPromoScreenState();
}

class _MobileSwarmPromoScreenState extends State<_MobileSwarmPromoScreen> {
  static const _sid = 'promo-swarm';
  late final MockBridgeService _bridge;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _bridge = MockBridgeService()..mockDiff = _promoDiff;
    HardwareKeyboard.instance.addHandler(_onKeyEvent);
    _promoState.onPlay = _play;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bridge.loadHistory([
        _antigravityInit(_sid),
        const UserInputMessage(
          text:
              '/swarm Refactor checkout UI, wire idempotent Stripe intents, and verify all widget tests.',
        ),
        const StatusMessage(status: ProcessStatus.running),
      ]);
      if (!widget.manualStart) {
        _play();
      }
    });
  }

  bool _onKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.space &&
        !_started) {
      _play();
      return true;
    }
    return false;
  }

  void _play() {
    if (_started) return;
    _started = true;
    unawaited(_choreographSwarmInteractions());
    final scenario = MockScenario(
      name: 'Antigravity Swarm',
      icon: Icons.hub,
      description: 'Dedicated multi-agent Swarm UI demo',
      section: MockScenarioSection.chat,
      provider: MockScenarioProvider.claude,
      // Strictly cumulative absolute delays for chronological Swarm playback.
      steps: [
        MockStep(
          delay: const Duration(milliseconds: 250),
          message: BackgroundTasksMessage(
            sessionId: _sid,
            tasks: _swarmWorkers(qaRunning: true),
          ),
        ),
        MockStep(
          delay: const Duration(milliseconds: 700),
          message: _swarmPostMessage(
            id: 'sw-1',
            seq: 1,
            agent: 'coordinator',
            targetIndex: 0,
            time: '09:41',
            text:
                '@ui-builder Rebuild `CheckoutSheet` with adaptive SafeArea padding and Material 3 dark surface tokens.',
          ),
        ),
        MockStep(
          delay: const Duration(milliseconds: 1450),
          message: _swarmPostMessage(
            id: 'sw-2',
            seq: 2,
            agent: 'coordinator',
            targetIndex: 1,
            time: '09:41',
            text:
                '@api-worker Add idempotency keys and retry guards to `PaymentIntentService`.',
          ),
        ),
        MockStep(
          delay: const Duration(milliseconds: 2400),
          message: _swarmPostMessage(
            id: 'sw-3',
            seq: 3,
            agent: 'ui-builder',
            agentIndex: 0,
            text:
                '@coordinator `CheckoutSheet` & `OrderSummaryCard` updated in `lib/features/checkout/checkout_sheet.dart`. Analyzer is clean — ready for @qa-verifier.',
            time: '09:41',
          ),
        ),
        MockStep(
          delay: const Duration(milliseconds: 3400),
          message: _swarmPostMessage(
            id: 'sw-4',
            seq: 4,
            agent: 'api-worker',
            agentIndex: 1,
            time: '09:41',
            text:
                '@coordinator Wired idempotency header + exponential backoff. All 18 service unit tests pass.',
          ),
        ),
        MockStep(
          delay: const Duration(milliseconds: 4450),
          message: _swarmPostMessage(
            id: 'sw-5',
            seq: 5,
            agent: 'qa-verifier',
            agentIndex: 2,
            time: '09:41',
            text:
                '@all Verified full `flutter test` suite & light/dark golden snapshots — **42/42 passed** with zero regressions.',
          ),
        ),
        const MockStep(
          delay: Duration(milliseconds: 5300),
          message: AssistantServerMessage(
            message: AssistantMessage(
              id: 'sw-summary',
              role: 'assistant',
              model: 'gemini-3.8-flash-high',
              content: [
                TextContent(
                  text:
                      'Swarm finished across 3 parallel workers. Ready for Git diff review.',
                ),
              ],
            ),
          ),
        ),
        const MockStep(
          delay: Duration(milliseconds: 5600),
          message: StatusMessage(status: ProcessStatus.idle),
        ),
      ],
    );
    _bridge.playScenario(scenario);
  }

  Future<void> _choreographSwarmInteractions() async {
    await Future<void>.delayed(const Duration(milliseconds: 6450));
    if (!mounted) return;
    // Expand #3 ui-builder card
    await _PromoPointer.tapText('OrderSummaryCard');
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    // Collapse #3 ui-builder card
    await _PromoPointer.tapText('OrderSummaryCard');
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    // Open bottom Swarm (3) live workers sheet
    await _PromoPointer.tapText('Swarm (3)');
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    if (!mounted) return;
    // Dismiss bottom sheet by tapping dimmed backdrop at top-left empty space
    await _PromoPointer.tapPoint(const Offset(36, 140));
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    await _PromoPointer.smoothWheel(
      const Offset(200, 440),
      -180,
      durationMs: 1000,
    );
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKeyEvent);
    _bridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _MockScope(
      bridge: _bridge,
      child: const ClaudeSessionScreen(
        sessionId: _sid,
        provider: Provider.antigravity,
        projectPath: _promoProjectPath,
        gitBranch: 'feat/checkout-v2',
        hideSessionBackButton: true,
      ),
    );
  }
}

// =============================================================================
// 3. Desktop 3-Pane Workspace (#/desktop) — Sessions + Antigravity Swarm + Git Diff
// =============================================================================

class _DesktopWorkspacePromoScreen extends StatefulWidget {
  const _DesktopWorkspacePromoScreen({super.key});

  @override
  State<_DesktopWorkspacePromoScreen> createState() =>
      _DesktopWorkspacePromoScreenState();
}

class _DesktopWorkspacePromoScreenState
    extends State<_DesktopWorkspacePromoScreen> {
  static const _sid = 'promo-swarm';
  late final MockBridgeService _bridge;
  late final SessionListCubit _sessionListCubit;
  late final GitStatusCubit _gitStatusCubit;
  late final GitViewCacheService _gitViewCache;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _bridge = MockBridgeService()..mockDiff = _promoDiff;
    _gitStatusCubit = GitStatusCubit(bridge: _bridge);
    _gitViewCache = GitViewCacheService(
      bridge: _bridge,
      gitStatusCubit: _gitStatusCubit,
    );
    _sessionListCubit = SessionListCubit(bridge: _bridge);
    _promoState.onPlay = _play;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bridge.loadHistory([
        _antigravityInit(_sid),
        const UserInputMessage(
          text:
              '/swarm Refactor checkout UI, wire idempotent Stripe intents, and verify all widget tests.',
        ),
        BackgroundTasksMessage(
          sessionId: _sid,
          tasks: _swarmWorkers(qaRunning: true),
        ),
        _swarmPostMessage(
          id: 'd-sw-1',
          seq: 1,
          agent: 'coordinator',
          targetIndex: 0,
          time: '09:41',
          text:
              '@ui-builder Rebuild `CheckoutSheet` with adaptive SafeArea padding and Material 3 dark surface tokens.',
        ),
        _swarmPostMessage(
          id: 'd-sw-2',
          seq: 2,
          agent: 'coordinator',
          targetIndex: 1,
          time: '09:41',
          text:
              '@api-worker Add idempotency keys and retry guards to `PaymentIntentService`.',
        ),
        _swarmPostMessage(
          id: 'd-sw-3',
          seq: 3,
          agent: 'ui-builder',
          agentIndex: 0,
          time: '09:41',
          text:
              '@coordinator `CheckoutSheet` & `OrderSummaryCard` updated cleanly. Ready for @qa-verifier.',
        ),
        _swarmPostMessage(
          id: 'd-sw-4',
          seq: 4,
          agent: 'api-worker',
          agentIndex: 1,
          time: '09:41',
          text:
              '@coordinator Wired idempotency header + exponential backoff. 18/18 service tests pass.',
        ),
        _swarmPostMessage(
          id: 'd-sw-5',
          seq: 5,
          agent: 'qa-verifier',
          agentIndex: 2,
          time: '09:41',
          text:
              '@all Verified full `flutter test` suite across light/dark themes — **42/42 passed**.',
        ),
      ]);
    });
  }

  void _play() {
    if (_started) return;
    _started = true;
    unawaited(_choreographDesktop());
  }

  Future<void> _choreographDesktop() async {
    final isLightHero = _promoState.themeMode == ThemeMode.light;
    final gitTarget =
        _PromoPointer.findTextCenter('ws_client.dart') ??
        const Offset(1040, 420);
    if (isLightHero) {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      await _PromoPointer.smoothWheel(gitTarget, 320, durationMs: 2200);
      return;
    }

    // Full dark 3-pane desktop choreography (~18s)
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    // Expand #3 ui-builder SwarmPostCard in center pane
    await _PromoPointer.tapText('OrderSummaryCard');
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    // Smooth native macOS wheel scroll through Git Diff (ws_client.dart -> checkout_sheet.dart)
    await _PromoPointer.smoothWheel(gitTarget, 440, durationMs: 2400);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    await _PromoPointer.smoothWheel(gitTarget, 320, durationMs: 1800);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    await _PromoPointer.smoothWheel(gitTarget, -340, durationMs: 1600);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    // Gentle scroll of left Session List pane
    await _PromoPointer.smoothWheel(
      const Offset(150, 420),
      220,
      durationMs: 1300,
    );
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    await _PromoPointer.smoothWheel(
      const Offset(150, 420),
      -220,
      durationMs: 1300,
    );
  }

  @override
  void dispose() {
    _gitViewCache.dispose();
    _gitStatusCubit.close();
    _sessionListCubit.close();
    _bridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final running = _promoRunningSessions();
    final recent = _promoRecentSessions();
    final projects = {
      ...running.map((s) => s.projectPath),
      ...recent.map((s) => s.projectPath),
    };

    return _MockScope(
      bridge: _bridge,
      runningSessions: running,
      extraProviders: [
        BlocProvider.value(value: _sessionListCubit),
        BlocProvider.value(value: _gitStatusCubit),
      ],
      extraRepositories: [
        RepositoryProvider<GitViewCacheService>.value(value: _gitViewCache),
      ],
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 1280,
          maxWidth: 1280,
          minHeight: 760,
          maxHeight: 760,
          child: RepaintBoundary(
            key: _captureBoundaryKey,
            child: SizedBox(
              width: 1280,
              height: 760,
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                child: Row(
                  children: [
                    SizedBox(
                      width: 300,
                      child: _PromoSessionListPane(
                        runningSessions: running,
                        recentSessions: recent,
                        projectPaths: projects,
                      ),
                    ),
                    Container(
                      width: 1,
                      color: Theme.of(
                        context,
                      ).dividerColor.withValues(alpha: 0.18),
                    ),
                    const Expanded(
                      child: ClaudeSessionScreen(
                        sessionId: _sid,
                        provider: Provider.antigravity,
                        projectPath: _promoProjectPath,
                        gitBranch: 'feat/checkout-v2',
                        hideSessionBackButton: true,
                      ),
                    ),
                    Container(
                      width: 1,
                      color: Theme.of(
                        context,
                      ).dividerColor.withValues(alpha: 0.18),
                    ),
                    const SizedBox(
                      width: 380,
                      child: GitScreen(
                        projectPath: _promoProjectPath,
                        embedded: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 4. Mobile Self-Hosted Home (#/home) — Antigravity / Codex / Claude sessions
// =============================================================================

class _MobileHomePromoScreen extends StatefulWidget {
  const _MobileHomePromoScreen({super.key});

  @override
  State<_MobileHomePromoScreen> createState() => _MobileHomePromoScreenState();
}

class _MobileHomePromoScreenState extends State<_MobileHomePromoScreen> {
  late final MockBridgeService _bridge;
  late final SessionListCubit _sessionListCubit;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _bridge = MockBridgeService();
    _sessionListCubit = SessionListCubit(bridge: _bridge);
    _promoState.onPlay = _play;
  }

  void _play() {
    if (_started) return;
    _started = true;
    unawaited(_choreographHome());
  }

  Future<void> _choreographHome() async {
    await Future<void>.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;
    await _PromoPointer.smoothDrag(
      const Offset(200, 620),
      const Offset(200, 260),
      durationMs: 1400,
    );
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    await _PromoPointer.smoothDrag(
      const Offset(200, 280),
      const Offset(200, 660),
      durationMs: 1400,
    );
  }

  @override
  void dispose() {
    _sessionListCubit.close();
    _bridge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final running = _promoRunningSessions();
    final recent = _promoRecentSessions();
    final projects = {
      ...running.map((s) => s.projectPath),
      ...recent.map((s) => s.projectPath),
    };

    return _MockScope(
      bridge: _bridge,
      runningSessions: running,
      extraProviders: [BlocProvider.value(value: _sessionListCubit)],
      child: _PromoSessionListPane(
        runningSessions: running,
        recentSessions: recent,
        projectPaths: projects,
      ),
    );
  }
}

class _PromoSessionListPane extends StatelessWidget {
  final List<SessionInfo> runningSessions;
  final List<RecentSession> recentSessions;
  final Set<String> projectPaths;

  const _PromoSessionListPane({
    required this.runningSessions,
    required this.recentSessions,
    required this.projectPaths,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SessionListPaneHeader(
              onTitleTap: () {},
              onOpenSettings: () {},
              onDisconnect: () {},
              bridgeLabel: 'macbook-pro.tailnet:8765',
              showActions: false,
            ),
            Expanded(
              child: HomeContent(
                connectionState: BridgeConnectionState.connected,
                sessions: runningSessions,
                recentSessions: recentSessions,
                accumulatedProjectPaths: projectPaths,
                searchQuery: '',
                isLoadingMore: false,
                isInitialLoading: false,
                hasMoreSessions: false,
                currentProjectFilter: null,
                onNewSession: () {},
                onTapRunning: (
                  _, {
                  projectPath,
                  workspace,
                  gitBranch,
                  worktreePath,
                  provider,
                  permissionMode,
                  sandboxMode,
                  approvalPolicy,
                  approvalsReviewer,
                }) {},
                onStopSession: (_) {},
                onResumeSession: (_) {},
                onLongPressRecentSession: (_, _) {},
                onArchiveSession: (_) {},
                onLongPressRunningSession: (_, _) {},
                onSelectProject: (_) {},
                onLoadMore: () {},
                providerFilter: ProviderFilter.all,
                namedOnly: false,
                onToggleProvider: () {},
                onToggleNamed: () {},
                showInlineStopButtonOverride: true,
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('New'),
      ),
    );
  }
}

class _MockScope extends StatelessWidget {
  final MockBridgeService bridge;
  final List<SessionInfo> runningSessions;
  final List<BlocProvider> extraProviders;
  final List<RepositoryProvider> extraRepositories;
  final Widget child;

  const _MockScope({
    required this.bridge,
    this.runningSessions = const [],
    this.extraProviders = const [],
    this.extraRepositories = const [],
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final content = MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ConnectionCubit(
            BridgeConnectionState.connected,
            bridge.connectionStatus,
          ),
        ),
        BlocProvider(
          create: (_) =>
              ActiveSessionsCubit(runningSessions, bridge.sessionList),
        ),
        BlocProvider(
          create: (_) => FileListCubit(_promoFiles, bridge.fileList),
        ),
        ...extraProviders,
      ],
      child: child,
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<BridgeService>.value(value: bridge),
        ...extraRepositories,
      ],
      child: content,
    );
  }
}
