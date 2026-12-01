import 'package:ccpocket/models/messages.dart';
import 'package:ccpocket/utils/session_mentions.dart';
import 'package:flutter_test/flutter_test.dart';

SessionInfo _session(
  String id, {
  String provider = 'claude',
  String projectPath = '/work/app',
  String? name,
  String lastMessage = '',
  List<String>? roots,
}) {
  return SessionInfo.fromJson({
    'id': id,
    'provider': provider,
    'projectPath': projectPath,
    'status': 'idle',
    'createdAt': '2026-12-01T00:00:00.000Z',
    'lastActivityAt': '2026-12-01T00:00:00.000Z',
    'gitBranch': 'main',
    'lastMessage': lastMessage,
    'name': ?name,
    if (roots != null) 'workspace': {'kind': 'project', 'rootPaths': roots},
  });
}

List<String> _commands(List<SessionInfo> sessions, {String current = 'me'}) =>
    sessionMentionCandidates(
      sessions: sessions,
      currentSessionId: current,
      allDescription: 'everyone',
    ).map((c) => c.command).toList();

void main() {
  test('offers the other sessions of the same project, and all', () {
    final candidates = sessionMentionCandidates(
      sessions: [
        _session('me'),
        _session(
          'aa11',
          provider: 'codex',
          name: 'Render',
          lastMessage: 'Saved\nout.png',
        ),
        _session('bb22', provider: 'antigravity'),
        _session('cc33', projectPath: '/work/other', name: 'Elsewhere'),
      ],
      currentSessionId: 'me',
      allDescription: 'everyone',
    );
    expect(candidates.map((c) => c.command), [
      '@all',
      '@Render',
      // Unnamed sessions use the name the Bridge gives them.
      '@antigravity-bb22',
    ]);
    expect(candidates[0].description, 'everyone');
    expect(candidates[1].description, 'Codex · Saved out.png');
    expect(candidates[2].description, 'Antigravity');
  });

  test('treats sessions sharing a workspace root as one project', () {
    expect(
      _commands([
        _session('me', projectPath: '/work/app', roots: ['/work/app', '/lib']),
        _session('aa11', projectPath: '/lib', name: 'Library'),
        _session('bb22', projectPath: '/docs', name: 'Docs'),
      ]),
      ['@all', '@Library'],
    );
  });

  test('adds the id when two sessions share a name', () {
    expect(
      _commands([
        _session('me'),
        _session('aa11', name: 'Ideas'),
        _session('bb22', name: 'ideas'),
        _session('cc33', name: 'Render'),
      ]),
      ['@all', '@Ideas (aa11)', '@ideas (bb22)', '@Render'],
    );
  });

  test('offers nothing alone or for an unknown session', () {
    expect(_commands([_session('me')]), isEmpty);
    expect(_commands([_session('aa11')], current: 'pending'), isEmpty);
  });

  test('filters by the text typed after @', () {
    final candidates = sessionMentionCandidates(
      sessions: [
        _session('me'),
        _session('aa11', name: '動画ネタA'),
        _session('bb22', name: 'Render'),
      ],
      currentSessionId: 'me',
      allDescription: 'everyone',
    );
    expect(filterSessionMentions(candidates, ''), candidates);
    expect(filterSessionMentions(candidates, 'ネタ').map((c) => c.command), [
      '@動画ネタA',
    ]);
    expect(filterSessionMentions(candidates, 'REN').map((c) => c.command), [
      '@Render',
    ]);
    expect(filterSessionMentions(candidates, 'zzz'), isEmpty);
  });
}
