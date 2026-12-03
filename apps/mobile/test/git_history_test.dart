import 'dart:async';
import 'dart:convert';

import 'package:ccpocket/features/git/git_screen.dart';
import 'package:ccpocket/features/git/state/git_history_cubit.dart';
import 'package:ccpocket/features/git/state/git_history_state.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/services/mock_bridge_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

GitLogCommit _commit(int n) => GitLogCommit(
  hash: n.toRadixString(16).padLeft(40, '0'),
  shortHash: n.toRadixString(16).padLeft(7, '0'),
  subject: 'commit $n',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Bridge bridge;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    bridge = _Bridge();
  });
  tearDown(() => bridge.dispose());

  GitLogResultMessage page(
    List<int> commits, {
    int skip = 0,
    bool hasMore = false,
    String? requestId,
    String projectPath = _project,
    String? error,
    String? errorCode,
  }) => GitLogResultMessage(
    requestId: requestId ?? bridge.lastRequestId,
    projectPath: projectPath,
    skip: skip,
    commits: [for (final n in commits) _commit(n)],
    hasMore: hasMore,
    error: error,
    errorCode: errorCode,
  );

  group('git history messages', () {
    test('git_log_result maps commits', () {
      final message = ServerMessage.fromJson({
        'type': 'git_log_result',
        'requestId': 'git-log-1',
        'projectPath': _project,
        'skip': 50,
        'hasMore': true,
        'commits': [
          {
            'hash': 'a' * 40,
            'shortHash': 'aaaaaaa',
            'parents': ['b' * 40, 'c' * 40],
            'authorName': 'K9i',
            'authoredAt': '2026-12-04T10:00:00+09:00',
            'refs': ['HEAD -> main', 'tag: v1'],
            'subject': 'feat: history',
            'body': 'details',
          },
          {'hash': 'd' * 40},
        ],
      }) as GitLogResultMessage;

      expect(message.skip, 50);
      expect(message.hasMore, isTrue);
      final commit = message.commits.first;
      expect(commit.isMerge, isTrue);
      expect(commit.refs, ['HEAD -> main', 'tag: v1']);
      expect(commit.subject, 'feat: history');
      expect(commit.body, 'details');
      expect(commit.authoredAt?.toUtc(), DateTime.utc(2026, 12, 4, 1));
      // Missing optional fields fall back instead of dropping the commit.
      expect(message.commits.last.shortHash, 'ddddddd');
      expect(message.commits.last.authoredAt, isNull);
      expect(message.commits.last.isMerge, isFalse);
    });

    test('git_commit_diff_result maps diff and error', () {
      final ok = ServerMessage.fromJson({
        'type': 'git_commit_diff_result',
        'requestId': 'r1',
        'projectPath': _project,
        'commit': 'abc1234',
        'diff': 'diff --git a/x b/x',
      }) as GitCommitDiffResultMessage;
      expect(ok.diff, 'diff --git a/x b/x');
      expect(ok.error, isNull);

      final failed = ServerMessage.fromJson({
        'type': 'git_commit_diff_result',
        'requestId': 'r1',
        'projectPath': _project,
        'commit': 'abc1234',
        'diff': '',
        'error': 'too large',
        'errorCode': 'diff_too_large',
      }) as GitCommitDiffResultMessage;
      expect(failed.errorCode, 'diff_too_large');
    });

    test('request ids stay clear of the git-commit family', () {
      // BridgeService routes correlated errors by requestId prefix; a
      // 'git-commit-…' id would be reported as a failed commit.
      final service = _Bridge();
      addTearDown(service.dispose);
      service
        ..requestGitLog(projectPath: _project)
        ..requestGitCommitDiff(projectPath: _project, commit: 'abc1234');
      for (final message in service.sent) {
        expect(message['requestId'], startsWith('git-history-'));
      }
    });

    test('requests carry a requestId and optional paging', () {
      final first = jsonDecode(
        ClientMessage.gitLog(projectPath: _project, requestId: 'r1').toJson(),
      );
      expect(first, {
        'type': 'git_log',
        'projectPath': _project,
        'requestId': 'r1',
      });
      final paged = jsonDecode(
        ClientMessage.gitLog(
          projectPath: _project,
          requestId: 'r2',
          limit: 50,
          skip: 100,
        ).toJson(),
      );
      expect(paged['limit'], 50);
      expect(paged['skip'], 100);
    });
  });

  group('GitHistoryCubit', () {
    late GitHistoryCubit cubit;

    setUp(() {
      cubit = GitHistoryCubit(
        bridge: bridge,
        projectPath: _project,
        pageSize: 2,
      );
    });
    tearDown(() => cubit.close());

    test('loads the first page on creation', () {
      expect(bridge.sent.single, containsPair('type', 'git_log'));
      expect(bridge.sent.single, containsPair('limit', 2));
      expect(bridge.sent.single.containsKey('skip'), isFalse);
      expect(cubit.state.loading, isTrue);

      bridge.responses.add(page([3, 2], hasMore: true));

      expect(cubit.state.loading, isFalse);
      expect(cubit.state.loaded, isTrue);
      expect(cubit.state.commits.map((c) => c.subject), [
        'commit 3',
        'commit 2',
      ]);
      expect(cubit.state.hasMore, isTrue);
    });

    test('loadMore appends the next page and skips known commits', () {
      bridge.responses.add(page([3, 2], hasMore: true));

      cubit.loadMore();
      expect(bridge.sent.last, containsPair('skip', 2));
      expect(cubit.state.loadingMore, isTrue);
      // A second call while one is pending sends nothing.
      cubit.loadMore();
      expect(bridge.sent, hasLength(2));

      // A new commit shifted the offsets: commit 2 arrives again.
      bridge.responses.add(page([2, 1], skip: 2));

      expect(cubit.state.commits.map((c) => c.subject), [
        'commit 3',
        'commit 2',
        'commit 1',
      ]);
      expect(cubit.state.hasMore, isFalse);
      expect(cubit.state.loadingMore, isFalse);

      cubit.loadMore();
      expect(bridge.sent, hasLength(2));
    });

    test('ignores answers for another project or an older request', () {
      final stale = bridge.lastRequestId;
      cubit.refresh();

      bridge.responses
        ..add(page([9], requestId: stale))
        ..add(page([9], projectPath: '/work/other'))
        ..add(
          GitLogResultMessage(projectPath: _project, commits: [_commit(9)]),
        );
      expect(cubit.state.loaded, isFalse);

      bridge.responses.add(page([1]));
      expect(cubit.state.commits.single.subject, 'commit 1');
    });

    test('refresh replaces the list and a pending loadMore', () {
      bridge.responses.add(page([3, 2], hasMore: true));
      cubit.loadMore();
      final moreId = bridge.lastRequestId;

      cubit.refresh();
      bridge.responses.add(page([2, 1], skip: 2, requestId: moreId));
      expect(cubit.state.commits, hasLength(2));

      bridge.responses.add(page([5, 4], hasMore: true));
      expect(cubit.state.commits.map((c) => c.subject), [
        'commit 5',
        'commit 4',
      ]);
      expect(cubit.state.loadingMore, isFalse);
    });

    test('an older Bridge reports unsupported', () {
      bridge.responses.add(
        const ErrorMessage(
          message: 'git_commit_diff',
          errorCode: 'unsupported_message',
        ),
      );
      expect(cubit.state.failure, isNull);

      bridge.responses.add(
        const ErrorMessage(
          message: 'git_log',
          errorCode: 'unsupported_message',
        ),
      );
      expect(cubit.state.failure?.kind, GitHistoryFailureKind.unsupported);
      expect(cubit.state.loading, isFalse);
    });

    test('an error result keeps the loaded commits', () {
      bridge.responses.add(page([3, 2], hasMore: true));
      cubit.loadMore();
      bridge.responses.add(page([], skip: 2, error: 'boom'));

      expect(cubit.state.commits, hasLength(2));
      expect(cubit.state.failure?.kind, GitHistoryFailureKind.failed);
      expect(cubit.state.failure?.message, 'boom');
      expect(cubit.state.loadingMore, isFalse);
    });

    test('maps the not-a-repository error code', () {
      bridge.responses.add(
        page([], error: 'not a repo', errorCode: 'git_not_available'),
      );
      expect(cubit.state.failure?.kind, GitHistoryFailureKind.notGit);
    });

    test('a correlated generic error fails the request', () {
      bridge.responses
        ..add(const ErrorMessage(message: 'other', requestId: 'git-status-3'))
        ..add(ErrorMessage(message: 'boom', requestId: bridge.lastRequestId));
      expect(cubit.state.failure?.message, 'boom');
    });

    test('losing the connection fails the pending request', () {
      bridge.connected = false;
      bridge.connection.add(BridgeConnectionState.disconnected);
      expect(cubit.state.failure?.kind, GitHistoryFailureKind.disconnected);
      expect(cubit.state.loading, isFalse);
    });

    test('fails at once when not connected', () {
      bridge.connected = false;
      cubit.refresh();
      expect(cubit.state.failure?.kind, GitHistoryFailureKind.disconnected);
    });

    test('times out without an answer', () async {
      final quick = GitHistoryCubit(
        bridge: bridge,
        projectPath: _project,
        timeout: const Duration(milliseconds: 10),
      );
      addTearDown(quick.close);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(quick.state.failure?.kind, GitHistoryFailureKind.timeout);
    });
  });

  group('GitCommitDiffCubit', () {
    late GitCommitDiffCubit cubit;

    setUp(() {
      cubit = GitCommitDiffCubit(
        bridge: bridge,
        projectPath: _project,
        commit: 'abc1234',
      );
    });
    tearDown(() => cubit.close());

    test('requests the commit and applies its diff', () {
      expect(bridge.sent.single, containsPair('type', 'git_commit_diff'));
      expect(bridge.sent.single, containsPair('commit', 'abc1234'));
      expect(cubit.state.loading, isTrue);

      bridge.responses.add(
        GitCommitDiffResultMessage(
          requestId: bridge.lastRequestId,
          projectPath: _project,
          commit: 'abc1234',
          diff: 'diff --git a/x b/x',
        ),
      );

      expect(cubit.state.loading, isFalse);
      expect(cubit.state.diff, 'diff --git a/x b/x');
    });

    test('reports a too-large diff and an unsupported Bridge', () {
      bridge.responses.add(
        GitCommitDiffResultMessage(
          requestId: bridge.lastRequestId,
          projectPath: _project,
          commit: 'abc1234',
          error: 'too large',
          errorCode: 'diff_too_large',
        ),
      );
      expect(cubit.state.failure?.kind, GitHistoryFailureKind.tooLarge);
      expect(cubit.state.diff, isNull);

      cubit.load();
      expect(cubit.state.loading, isTrue);
      bridge.responses.add(
        const ErrorMessage(
          message: 'git_commit_diff',
          errorCode: 'unsupported_message',
        ),
      );
      expect(cubit.state.failure?.kind, GitHistoryFailureKind.unsupported);
    });
  });

  group('history screens', () {
    Widget wrap(BridgeService bridge) =>
        RepositoryProvider<BridgeService>.value(
          value: bridge,
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            theme: AppTheme.darkTheme,
            home: const GitScreen(projectPath: '/tmp/project'),
          ),
        );

    testWidgets('opens the history, then a commit and its diff', (
      tester,
    ) async {
      final mock = MockBridgeService()..mockDiff = '';
      addTearDown(mock.dispose);
      await tester.pumpWidget(wrap(mock));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('git_history_button')));
      await tester.pumpAndSettle();

      expect(find.text('History'), findsOneWidget);
      expect(find.byKey(const ValueKey('git_history_list')), findsOneWidget);
      expect(find.text('HEAD -> main'), findsNothing);
      expect(find.text('main'), findsOneWidget);
      expect(find.text('origin/main'), findsOneWidget);

      await tester.tap(
        find.text('fix(site): keep the hero badge dot beside its label').first,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('git_commit_header')), findsOneWidget);
      expect(find.textContaining('Keep it inline'), findsOneWidget);
      expect(find.textContaining('hero.css'), findsWidgets);
      // A commit is read-only: no staging header, no commit bar.
      expect(find.byKey(const ValueKey('git_project_header')), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('git_history_list')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('git_history_back_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('git_project_header')), findsOneWidget);
    });

    testWidgets('loads older commits when the list is scrolled to its end', (
      tester,
    ) async {
      final mock = MockBridgeService()..mockDiff = '';
      addTearDown(mock.dispose);
      await tester.pumpWidget(wrap(mock));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('git_history_button')));
      await tester.pumpAndSettle();

      final list = find.byKey(const ValueKey('git_history_list'));
      final before = tester.widget<ListView>(list).semanticChildCount;
      await tester.drag(list, const Offset(0, -20000));
      await tester.pumpAndSettle();
      final after = tester.widget<ListView>(list).semanticChildCount;

      expect(after, greaterThan(before!));
    });

    testWidgets('asks to update an older Bridge', (tester) async {
      final old = _Bridge();
      addTearDown(old.dispose);
      await tester.pumpWidget(wrap(old));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('git_history_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      old.responses.add(
        const ErrorMessage(
          message: 'git_log',
          errorCode: 'unsupported_message',
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('git_history_error_unsupported')),
        findsOneWidget,
      );
      expect(find.text('Bridge update required'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('git_history_retry_button')),
        findsNothing,
      );
    });
  });
}
