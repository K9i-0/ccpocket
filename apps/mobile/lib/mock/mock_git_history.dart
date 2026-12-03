import '../models/messages.dart';

const _subjects = [
  'fix(site): keep the hero badge dot beside its label',
  'docs(site): refresh site screenshots and social cards',
  'chore: bump version to 1.200.0+369',
  'style(mobile): align iOS image attachment sheet',
  'fix(mobile): shorten Claude model ids on session cards',
  'feat(bridge): list commit history',
  "Merge branch 'feature/history'",
];

String _hash(int index) =>
    (0x93b25142 + index * 0x1f3d5b79).toRadixString(16).padLeft(40, '0');

/// Answer of the mock Bridge to `git_log`: 120 commits, paged.
GitLogResultMessage mockGitLogResult({
  required String? requestId,
  required String projectPath,
  required int skip,
  required int limit,
}) {
  const total = 120;
  final now = DateTime.now();
  final end = (skip + limit).clamp(0, total);
  return GitLogResultMessage(
    requestId: requestId,
    projectPath: projectPath,
    skip: skip,
    hasMore: end < total,
    commits: [
      for (var i = skip; i < end; i++)
        GitLogCommit(
          hash: _hash(i),
          shortHash: _hash(i).substring(0, 8),
          parents: [_hash(i + 1), if (i % _subjects.length == 6) _hash(i + 2)],
          authorName: i.isEven ? 'K9i' : 'octocat',
          authoredAt: now.subtract(Duration(hours: 3 * i, minutes: 12)),
          refs: switch (i) {
            0 => const ['HEAD -> main', 'origin/main'],
            2 => const ['tag: v1.200.0'],
            _ => const [],
          },
          subject: _subjects[i % _subjects.length],
          body: i == 0
              ? 'The dot wrapped onto its own line below 360px.\n\n'
                    'Keep it inline with the label.'
              : '',
        ),
    ],
  );
}

const mockGitCommitDiff = '''diff --git a/site/hero.css b/site/hero.css
index 1111111..2222222 100644
--- a/site/hero.css
+++ b/site/hero.css
@@ -10,7 +10,8 @@
 .hero-badge {
   display: inline-flex;
-  flex-wrap: wrap;
+  flex-wrap: nowrap;
+  align-items: center;
   gap: 6px;
 }
''';
