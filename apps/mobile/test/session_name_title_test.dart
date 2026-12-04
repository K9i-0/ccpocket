import 'dart:async';

import 'package:ccpocket/l10n/app_localizations.dart';
import 'package:ccpocket/l10n/app_localizations_delegates.dart';
import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/services/bridge_service.dart';
import 'package:ccpocket/theme/app_theme.dart';
import 'package:ccpocket/widgets/session_name_title.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _TitleBridgeService extends BridgeService {
  _TitleBridgeService({
    required this.initialProjects,
    this.initialSessions = const [],
  });

  final ProjectsMessage initialProjects;
  final List<SessionInfo> initialSessions;
  final projectsController = StreamController<ProjectsMessage>.broadcast();
  final sessionsController = StreamController<List<SessionInfo>>.broadcast();

  @override
  ProjectsMessage get projectsState => initialProjects;

  @override
  Stream<ProjectsMessage> get projectsStream => projectsController.stream;

  @override
  List<SessionInfo> get sessions => initialSessions;

  @override
  Stream<List<SessionInfo>> get sessionList => sessionsController.stream;

  @override
  void dispose() {
    projectsController.close();
    sessionsController.close();
    super.dispose();
  }
}

void main() {
  testWidgets('uses the current custom Project name before the session list', (
    tester,
  ) async {
    final bridge = _TitleBridgeService(
      initialProjects: const ProjectsMessage(
        projects: [
          WorkspaceProject(
            id: 'project-1',
            name: 'Flutter apps',
            rootPaths: ['/workspace/ccpocket', '/workspace/api'],
            createdAt: '',
            updatedAt: '',
          ),
        ],
      ),
    );
    addTearDown(bridge.dispose);

    await tester.pumpWidget(
      RepositoryProvider<BridgeService>.value(
        value: bridge,
        child: const MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: Scaffold(
            body: SessionNameTitle(
              sessionId: 'pending-1',
              provider: Provider.claude,
              projectPath: '/workspace/ccpocket',
              workspace: SessionWorkspaceInfo(
                kind: 'project',
                projectId: 'project-1',
                projectName: 'Old name',
                rootPaths: ['/workspace/ccpocket', '/workspace/api'],
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Flutter apps'), findsOneWidget);
    expect(find.text('ccpocket'), findsNothing);
  });

  testWidgets('keeps the Project name snapshot after catalog removal', (
    tester,
  ) async {
    final bridge = _TitleBridgeService(
      initialProjects: const ProjectsMessage(projects: []),
    );
    addTearDown(bridge.dispose);

    await tester.pumpWidget(
      RepositoryProvider<BridgeService>.value(
        value: bridge,
        child: const MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('en'),
          home: Scaffold(
            body: SessionNameTitle(
              sessionId: 'pending-1',
              provider: Provider.claude,
              projectPath: '/workspace/ccpocket',
              workspace: SessionWorkspaceInfo(
                kind: 'project',
                projectId: 'project-removed',
                projectName: 'Removed workspace',
                rootPaths: ['/workspace/ccpocket', '/workspace/api'],
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Removed workspace'), findsOneWidget);
    expect(find.text('ccpocket'), findsNothing);
  });

  group('project name under the session name', () {
    Future<void> pumpTitle(
      WidgetTester tester, {
      String? sessionName,
      double textScale = 1,
    }) async {
      final bridge = _TitleBridgeService(
        initialProjects: const ProjectsMessage(projects: []),
        initialSessions: [
          SessionInfo(
            id: 'session-1',
            provider: Provider.claude.value,
            projectPath: '/workspace/ccpocket',
            status: 'idle',
            createdAt: '',
            lastActivityAt: '',
            name: sessionName,
          ),
        ],
      );
      addTearDown(bridge.dispose);

      await tester.pumpWidget(
        RepositoryProvider<BridgeService>.value(
          value: bridge,
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            theme: AppTheme.darkTheme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: Scaffold(
              // The macOS toolbar is the shortest bar the title sits in.
              appBar: AppBar(
                toolbarHeight: 52,
                title: const SessionNameTitle(
                  sessionId: 'session-1',
                  provider: Provider.claude,
                  projectPath: '/workspace/ccpocket',
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('a named session shows its project on a second line', (
      tester,
    ) async {
      await pumpTitle(tester, sessionName: 'Fix login');

      final name = find.text('Fix login');
      final project = find.byKey(const ValueKey('session_title_project_name'));
      expect(tester.widget<Text>(project).data, 'ccpocket');
      expect(
        tester.getTopLeft(project).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(name).dy),
      );
      expect(
        tester.widget<Text>(project).style?.color,
        AppTheme.darkTheme.colorScheme.onSurfaceVariant,
      );
    });

    testWidgets('an unnamed session says so above its project, dimmed', (
      tester,
    ) async {
      await pumpTitle(tester);

      final name = find.byKey(const ValueKey('session_title_name'));
      final project = find.byKey(const ValueKey('session_title_project_name'));
      expect(tester.widget<Text>(name).data, 'No Name');
      expect(
        tester.widget<Text>(name).style?.color,
        AppTheme.darkTheme.extension<AppColors>()!.subtleText,
      );
      expect(tester.widget<Text>(project).data, 'ccpocket');
      expect(find.text('ccpocket'), findsOneWidget);
      expect(
        tester.getTopLeft(project).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(name).dy),
      );
    });

    testWidgets('two lines fit the toolbar with large text', (tester) async {
      await pumpTitle(tester, sessionName: 'Fix login', textScale: 2);

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(SessionNameTitle)).height,
        lessThanOrEqualTo(52),
      );
    });

    testWidgets('tapping either line opens the rename dialog', (tester) async {
      await pumpTitle(tester, sessionName: 'Fix login');

      await tester.tap(
        find.byKey(const ValueKey('session_title_project_name')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
    });
  });

  group('title is not tinted with the provider accent', () {
    Future<Color?> pumpTitle(
      WidgetTester tester, {
      required Provider titleProvider,
      required Brightness brightness,
      String? sessionName,
    }) async {
      final bridge = _TitleBridgeService(
        initialProjects: const ProjectsMessage(projects: []),
        initialSessions: [
          if (sessionName != null)
            SessionInfo(
              id: 'session-1',
              provider: titleProvider.value,
              projectPath: '/workspace/ccpocket',
              status: 'idle',
              createdAt: '',
              lastActivityAt: '',
              name: sessionName,
            ),
        ],
      );
      addTearDown(bridge.dispose);

      await tester.pumpWidget(
        RepositoryProvider<BridgeService>.value(
          value: bridge,
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            theme: brightness == Brightness.dark
                ? AppTheme.darkTheme
                : AppTheme.lightTheme,
            home: Scaffold(
              body: SessionNameTitle(
                sessionId: 'session-1',
                provider: titleProvider,
                projectPath: '/workspace/ccpocket',
              ),
            ),
          ),
        ),
      );

      final text = tester.widget<Text>(find.text(sessionName ?? 'ccpocket'));
      return text.style?.color;
    }

    for (final brightness in Brightness.values) {
      for (final provider in Provider.values) {
        testWidgets('${provider.name} title has no colour of its own '
            '(${brightness.name})', (tester) async {
          final color = await pumpTitle(
            tester,
            titleProvider: provider,
            brightness: brightness,
            sessionName: 'Fix login',
          );
          expect(color, isNull);
        });
      }
    }
  });
}
