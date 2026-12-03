import 'dart:async';
import 'dart:convert';

import 'package:ccpocket/features/file_editor/file_editor_screen.dart';
import 'package:ccpocket/features/file_editor/state/file_editor_cubit.dart';
import 'package:ccpocket/features/file_editor/state/file_editor_state.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/services/mock_bridge_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what the app sends and lets a test answer by hand.
class _Bridge extends BridgeService {
  final responses = StreamController<ServerMessage>.broadcast(sync: true);
  final connection = StreamController<BridgeConnectionState>.broadcast(
    sync: true,
  );
  final sent = <Map<String, dynamic>>[];
  bool connected = true;

  @override
  Stream<ServerMessage> get messages => responses.stream;

  @override
  Stream<BridgeConnectionState> get connectionStatus => connection.stream;

  @override
  bool get isConnected => connected;

  @override
  void send(ClientMessage message) =>
      sent.add(jsonDecode(message.toJson()) as Map<String, dynamic>);

  String get lastRequestId => sent.last['requestId'] as String;

  @override
  void dispose() {
    responses.close();
    connection.close();
    super.dispose();
  }
}

const _project = '/work/app';
const _file = 'CLAUDE.md';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Bridge bridge;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    bridge = _Bridge();
  });
  tearDown(() => bridge.dispose());

  FileEditorCubit cubit({Duration? timeout}) {
    final cubit = FileEditorCubit(
      bridge: bridge,
      projectPath: _project,
      filePath: _file,
      timeout: timeout ?? FileEditorCubit.requestTimeout,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  void answerLoad(String content, {String sha256 = 'sha-1'}) {
    bridge.responses.add(
      FileEditContentMessage(
        requestId: bridge.lastRequestId,
        projectPath: _project,
        filePath: _file,
        content: content,
        sha256: sha256,
      ),
    );
  }

  void answerSave({String? sha256, String? currentSha256, String? errorCode}) {
    bridge.responses.add(
      WriteFileResultMessage(
        requestId: bridge.lastRequestId,
        projectPath: _project,
        filePath: _file,
        sha256: sha256,
        currentSha256: currentSha256,
        error: errorCode == null ? null : 'refused',
        errorCode: errorCode,
      ),
    );
  }

  group('file editor messages', () {
    test('server messages map their fields', () {
      final loaded = ServerMessage.fromJson({
        'type': 'file_edit_content',
        'requestId': 'r1',
        'projectPath': _project,
        'filePath': _file,
        'content': '# Rules\n',
        'sha256': 'abc',
        'sizeBytes': 8,
      }) as FileEditContentMessage;
      expect(loaded.content, '# Rules\n');
      expect(loaded.sha256, 'abc');
      expect(loaded.sizeBytes, 8);

      final refused = ServerMessage.fromJson({
        'type': 'write_file_result',
        'requestId': 'r2',
        'projectPath': _project,
        'filePath': _file,
        'currentSha256': 'def',
        'error': 'changed',
        'errorCode': 'file_write_conflict',
      }) as WriteFileResultMessage;
      expect(refused.sha256, isNull);
      expect(refused.currentSha256, 'def');
      expect(refused.errorCode, 'file_write_conflict');
    });

    test('requests use ids no other request family claims', () {
      final service = BridgeService();
      addTearDown(service.dispose);
      for (final id in [
        service.createProjectRequestId('edit-read'),
        service.createProjectRequestId('edit-write'),
      ]) {
        expect(id.startsWith('file-'), isFalse);
        expect(id.startsWith('git-'), isFalse);
      }
    });

    test('usesCrlfLineEnds only for files that are CRLF throughout', () {
      expect(usesCrlfLineEnds('a\r\nb\r\n'), isTrue);
      expect(usesCrlfLineEnds('a\nb\n'), isFalse);
      expect(usesCrlfLineEnds('a\r\nb\n'), isFalse);
      expect(usesCrlfLineEnds('a\rb\r\n'), isFalse);
      expect(usesCrlfLineEnds('no line end'), isFalse);
    });
  });

  group('FileEditorCubit', () {
    test('loads, then saves against the loaded hash', () {
      final c = cubit();
      expect(bridge.sent.single, {
        'type': 'read_file_for_edit',
        'projectPath': _project,
        'filePath': _file,
        'requestId': bridge.lastRequestId,
      });
      expect(c.state.loading, isTrue);

      answerLoad('# Rules\n');
      expect(c.state.loading, isFalse);
      expect(c.state.baseText, '# Rules\n');
      expect(c.state.loadCount, 1);

      c.save('# New\n');
      expect(c.state.saving, isTrue);
      expect(bridge.sent.last, {
        'type': 'write_file',
        'projectPath': _project,
        'filePath': _file,
        'content': '# New\n',
        'baseSha256': 'sha-1',
        'requestId': bridge.lastRequestId,
      });

      answerSave(sha256: 'sha-2');
      expect(c.state.saving, isFalse);
      expect(c.state.baseText, '# New\n');
      expect(c.state.baseSha256, 'sha-2');
      expect(c.state.saveCount, 1);
    });

    test('edits CRLF files with LF and restores CRLF on save', () {
      final c = cubit();
      answerLoad('a\r\nb\r\n');
      expect(c.state.crlf, isTrue);
      expect(c.state.baseText, 'a\nb\n');

      // A pasted CRLF must not become CR CR LF.
      c.save('a\nb\r\nc\n');
      expect(bridge.sent.last['content'], 'a\r\nb\r\nc\r\n');
      answerSave(sha256: 'sha-2');
      expect(c.state.baseText, 'a\nb\r\nc\n');
    });

    test('a conflict keeps the base and overwrites against the new hash', () {
      final c = cubit();
      answerLoad('# Rules\n');
      c.save('# Mine\n');
      answerSave(currentSha256: 'sha-agent', errorCode: 'file_write_conflict');

      expect(c.state.saving, isFalse);
      expect(c.state.conflictSha256, 'sha-agent');
      expect(c.state.baseSha256, 'sha-1');
      expect(c.state.saveFailure, isNull);
      expect(c.state.saveCount, 0);

      c.overwrite('# Mine\n');
      expect(bridge.sent.last['baseSha256'], 'sha-agent');
      expect(c.state.conflictSha256, isNull);
      answerSave(sha256: 'sha-3');
      expect(c.state.baseSha256, 'sha-3');
      expect(c.state.baseText, '# Mine\n');
    });

    test('reloading after a conflict replaces the base', () {
      final c = cubit();
      answerLoad('# Rules\n');
      c.save('# Mine\n');
      answerSave(currentSha256: 'sha-agent', errorCode: 'file_write_conflict');

      c.load();
      expect(c.state.conflictSha256, isNull);
      answerLoad('# Agent\n', sha256: 'sha-agent');
      expect(c.state.baseText, '# Agent\n');
      expect(c.state.baseSha256, 'sha-agent');
      expect(c.state.loadCount, 2);
    });

    test('maps load refusals', () {
      for (final (code, kind) in [
        ('file_edit_not_allowed', FileEditorFailureKind.notAllowed),
        ('file_edit_too_large', FileEditorFailureKind.tooLarge),
        ('file_edit_not_text', FileEditorFailureKind.notText),
        ('file_edit_not_found', FileEditorFailureKind.failed),
      ]) {
        final c = cubit();
        bridge.responses.add(
          FileEditContentMessage(
            requestId: bridge.lastRequestId,
            projectPath: _project,
            filePath: _file,
            error: 'no',
            errorCode: code,
          ),
        );
        expect(c.state.loadFailure?.kind, kind);
        expect(c.state.canEdit, isFalse);
      }
    });

    test('ignores answers for another request or project', () {
      final c = cubit();
      bridge.responses.add(
        const FileEditContentMessage(
          requestId: 'edit-read-other',
          projectPath: _project,
          filePath: _file,
          content: 'x',
          sha256: 's',
        ),
      );
      bridge.responses.add(
        FileEditContentMessage(
          requestId: bridge.lastRequestId,
          projectPath: '/work/other',
          filePath: _file,
          content: 'x',
          sha256: 's',
        ),
      );
      expect(c.state.loading, isTrue);
    });

    test('an older Bridge fails the load as unsupported', () {
      final c = cubit();
      bridge.responses.add(
        const ErrorMessage(
          message: 'read_file_for_edit',
          errorCode: 'unsupported_message',
        ),
      );
      expect(c.state.loadFailure?.kind, FileEditorFailureKind.unsupported);
    });

    test('a failed save keeps the text base and reports the failure', () {
      final c = cubit();
      answerLoad('# Rules\n');
      c.save('# New\n');
      answerSave(errorCode: 'file_write_failed');
      expect(c.state.saving, isFalse);
      expect(c.state.saveFailure?.kind, FileEditorFailureKind.failed);
      expect(c.state.baseText, '# Rules\n');
    });

    test('a lost connection fails the pending save', () {
      final c = cubit();
      answerLoad('# Rules\n');
      c.save('# New\n');
      bridge.connection.add(BridgeConnectionState.disconnected);
      expect(c.state.saving, isFalse);
      expect(c.state.saveFailure?.kind, FileEditorFailureKind.disconnected);
    });

    test('times out a load that is never answered', () async {
      final c = cubit(timeout: const Duration(milliseconds: 10));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(c.state.loadFailure?.kind, FileEditorFailureKind.timeout);
    });

    test('does not queue or persist a save while offline', () {
      final service = BridgeService();
      addTearDown(service.dispose);
      service.requestWriteFile(
        projectPath: _project,
        filePath: _file,
        content: 'secret',
        baseSha256: 'sha-1',
      );
      service.requestFileForEdit(projectPath: _project, filePath: _file);
      expect(service.debugQueuedMessageTypes, isEmpty);
      expect(service.offlinePendingActions, isEmpty);
    });
  });

  group('file editor screen', () {
    Widget host(BridgeService service, {Size size = const Size(400, 800)}) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                key: const ValueKey('open'),
                onPressed: () async {
                  final saved = await showFileEditor(
                    context,
                    bridge: service,
                    projectPath: _project,
                    filePath: _file,
                    language: 'markdown',
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('saved=$saved')));
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
    }

    Future<void> open(WidgetTester tester, BridgeService service) async {
      await tester.pumpWidget(host(service));
      await tester.tap(find.byKey(const ValueKey('open')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    FilledButton saveButton(WidgetTester tester) => tester.widget<FilledButton>(
      find.byKey(const ValueKey('file_editor_save_button')),
    );

    final field = find.byKey(const ValueKey('file_editor_field'));

    testWidgets('edits, saves and reports the save to the caller', (
      tester,
    ) async {
      await open(tester, bridge);
      answerLoad('# Rules\n');
      await tester.pump();

      expect(tester.widget<TextField>(field).controller!.text, '# Rules\n');
      expect(saveButton(tester).onPressed, isNull);

      await tester.enterText(field, '# New\n');
      await tester.pump();
      expect(saveButton(tester).onPressed, isNotNull);

      await tester.tap(find.byKey(const ValueKey('file_editor_save_button')));
      await tester.pump();
      expect(bridge.sent.last['content'], '# New\n');
      answerSave(sha256: 'sha-2');
      await tester.pump();
      expect(saveButton(tester).onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey('file_editor_close_button')));
      await tester.pumpAndSettle();
      expect(find.text('saved=true'), findsOneWidget);
    });

    testWidgets('Cmd+S and Ctrl+S save', (tester) async {
      await open(tester, bridge);
      answerLoad('a\n');
      await tester.pump();
      await tester.enterText(field, 'b\n');
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.pump();
      expect(bridge.sent.last['type'], 'write_file');
      expect(bridge.sent.last['content'], 'b\n');
      answerSave(sha256: 'sha-2');
      await tester.pump();

      await tester.enterText(field, 'c\n');
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(bridge.sent.last['content'], 'c\n');
      expect(bridge.sent.last['baseSha256'], 'sha-2');
      answerSave(sha256: 'sha-3');
      await tester.pump();
    });

    testWidgets('asks before closing with unsaved edits', (tester) async {
      await open(tester, bridge);
      answerLoad('a\n');
      await tester.pump();
      await tester.enterText(field, 'b\n');
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('file_editor_close_button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('file_editor_discard_dialog')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('file_editor_keep_editing_button')),
      );
      await tester.pumpAndSettle();
      expect(field, findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('file_editor_close_button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('file_editor_discard_button')),
      );
      await tester.pumpAndSettle();
      expect(field, findsNothing);
      expect(find.text('saved=false'), findsOneWidget);
    });

    testWidgets('reports a save whose answer never came', (tester) async {
      await open(tester, bridge);
      answerLoad('a\n');
      await tester.pump();
      await tester.enterText(field, 'b\n');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('file_editor_save_button')));
      await tester.pump();
      bridge.connection.add(BridgeConnectionState.disconnected);
      await tester.pump();
      expect(
        find.byKey(const ValueKey('file_editor_save_error')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('file_editor_close_button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('file_editor_discard_button')),
      );
      await tester.pumpAndSettle();
      // The Bridge may have written it; the caller reloads to find out.
      expect(find.text('saved=true'), findsOneWidget);
    });

    testWidgets('a conflict offers reload, which replaces the text', (
      tester,
    ) async {
      await open(tester, bridge);
      answerLoad('a\n');
      await tester.pump();
      await tester.enterText(field, 'mine\n');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('file_editor_save_button')));
      await tester.pump();
      answerSave(currentSha256: 'sha-agent', errorCode: 'file_write_conflict');
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('file_editor_conflict_dialog')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('file_editor_conflict_reload_button')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(bridge.sent.last['type'], 'read_file_for_edit');
      answerLoad('agent\n', sha256: 'sha-agent');
      await tester.pump();
      expect(tester.widget<TextField>(field).controller!.text, 'agent\n');
    });

    testWidgets('a conflict can be overwritten with the typed text', (
      tester,
    ) async {
      await open(tester, bridge);
      answerLoad('a\n');
      await tester.pump();
      await tester.enterText(field, 'mine\n');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('file_editor_save_button')));
      await tester.pump();
      answerSave(currentSha256: 'sha-agent', errorCode: 'file_write_conflict');
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('file_editor_conflict_overwrite_button')),
      );
      await tester.pumpAndSettle();
      expect(bridge.sent.last['type'], 'write_file');
      expect(bridge.sent.last['content'], 'mine\n');
      expect(bridge.sent.last['baseSha256'], 'sha-agent');
      answerSave(sha256: 'sha-3');
      await tester.pump();
    });

    testWidgets('asks to update an older Bridge', (tester) async {
      await open(tester, bridge);
      bridge.responses.add(
        const ErrorMessage(
          message: 'read_file_for_edit',
          errorCode: 'unsupported_message',
        ),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('file_editor_error_unsupported')),
        findsOneWidget,
      );
      expect(field, findsNothing);
    });

    testWidgets('opens as a dialog in a wide window', (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final mock = MockBridgeService();
      addTearDown(mock.dispose);
      await open(tester, mock);
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(field, findsOneWidget);
      await tester.enterText(field, 'edited\n');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('file_editor_save_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('file_editor_close_button')));
      await tester.pumpAndSettle();
      expect(find.text('saved=true'), findsOneWidget);
    });
  });
}
