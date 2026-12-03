import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/messages.dart';
import '../../services/bridge_service.dart';
import '../../widgets/workspace_pane_chrome.dart';
import '../session_list/workspace_shell_screen.dart';
import 'git_screen.dart';
import 'state/git_history_cubit.dart';
import 'state/git_history_state.dart';
import 'widgets/diff_empty_state.dart';
import 'widgets/git_commit_header.dart';
import 'widgets/git_commit_tile.dart';
import 'widgets/git_history_error_view.dart';

/// Opens the commit history of [projectPath] on top of the current screen.
///
/// Inside the workspace's tool pane this pushes onto the pane's own
/// navigator, so the history stays in that pane.
Future<void> showGitHistory(BuildContext context, String projectPath) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => GitHistoryScreen(projectPath: projectPath),
    ),
  );
}

WorkspacePaneChrome _paneChrome(BuildContext context) {
  final shell = WorkspaceShellScreen.maybeOf(context);
  return resolveWorkspacePaneChrome(
    platform: Theme.of(context).platform,
    isAdaptiveWorkspace: shell != null && !shell.isSinglePane,
    isLeftPaneVisible: shell?.isLeftPaneVisible ?? false,
    slot: WorkspacePaneSlot.right,
  );
}

/// App bar of the history screens, laid out for the pane it sits in.
class _GitHistoryAppBar extends StatelessWidget implements PreferredSizeWidget {
  final WorkspacePaneChrome chrome;
  final String title;
  final List<Widget> actions;

  const _GitHistoryAppBar({
    required this.chrome,
    required this.title,
    this.actions = const [],
  });

  @override
  Size get preferredSize => Size.fromHeight(chrome.toolbarHeight);

  @override
  Widget build(BuildContext context) {
    final leading = IconButton(
      key: const ValueKey('git_history_back_button'),
      onPressed: () => Navigator.of(context).maybePop(),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      style: chrome.useMacOSAdaptiveChrome ? chrome.compactButtonStyle() : null,
      icon: const Icon(Icons.arrow_back),
    );
    return AppBar(
      toolbarHeight: chrome.toolbarHeight,
      automaticallyImplyLeading: false,
      leading: chrome.wrapLeading(leading),
      leadingWidth: chrome.resolveLeadingWidth(
        hasLeading: true,
        baseWidth: chrome.useMacOSAdaptiveChrome
            ? kWorkspaceMacOSToolbarLeadingSlotWidth
            : kToolbarHeight,
      ),
      titleSpacing: chrome.resolveTitleSpacing(hasLeading: true),
      title: chrome.wrapTitle(Text(title, overflow: TextOverflow.ellipsis)),
      actions: chrome.padActions(actions),
    );
  }
}

/// Commits reachable from HEAD, newest first. A commit opens its diff.
class GitHistoryScreen extends StatelessWidget {
  final String projectPath;

  const GitHistoryScreen({super.key, required this.projectPath});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final chrome = _paneChrome(context);
    return BlocProvider(
      create: (context) => GitHistoryCubit(
        bridge: context.read<BridgeService>(),
        projectPath: projectPath,
      ),
      child: BlocBuilder<GitHistoryCubit, GitHistoryState>(
        builder: (context, state) {
          final cubit = context.read<GitHistoryCubit>();
          return Scaffold(
            appBar: chrome.wrapAppBar(
              _GitHistoryAppBar(
                chrome: chrome,
                title: l.gitHistoryTitle,
                actions: [
                  IconButton(
                    key: const ValueKey('git_history_refresh_button'),
                    onPressed: state.loading ? null : cubit.refresh,
                    tooltip: l.refresh,
                    style: chrome.useMacOSAdaptiveChrome
                        ? chrome.compactButtonStyle()
                        : null,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
            body: _GitHistoryBody(
              state: state,
              projectPath: projectPath,
              onRefresh: cubit.refresh,
              onLoadMore: cubit.loadMore,
            ),
          );
        },
      ),
    );
  }
}

class _GitHistoryBody extends StatelessWidget {
  final GitHistoryState state;
  final String projectPath;
  final VoidCallback onRefresh;
  final VoidCallback onLoadMore;

  const _GitHistoryBody({
    required this.state,
    required this.projectPath,
    required this.onRefresh,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    final failure = state.failure;
    if (!state.loaded) {
      if (failure != null) {
        return GitHistoryErrorView(failure: failure, onRetry: onRefresh);
      }
      return const Center(child: CircularProgressIndicator());
    }
    if (state.commits.isEmpty) {
      return const DiffEmptyState(hasCommits: false);
    }
    final hasFooter = state.hasMore || failure != null;
    return Column(
      children: [
        if (state.loading) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: ListView.separated(
            key: const ValueKey('git_history_list'),
            itemCount: state.commits.length + (hasFooter ? 1 : 0),
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index >= state.commits.length) {
                return _GitHistoryFooter(
                  failure: failure,
                  onRetry: state.hasMore ? onLoadMore : onRefresh,
                  onVisible: onLoadMore,
                );
              }
              final commit = state.commits[index];
              return GitCommitTile(
                commit: commit,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GitCommitScreen(
                      projectPath: projectPath,
                      commit: commit,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Last row of the list: loads the next page when it scrolls into view, or
/// offers a retry after a failure.
class _GitHistoryFooter extends StatefulWidget {
  final GitHistoryFailure? failure;
  final VoidCallback onRetry;
  final VoidCallback onVisible;

  const _GitHistoryFooter({
    required this.failure,
    required this.onRetry,
    required this.onVisible,
  });

  @override
  State<_GitHistoryFooter> createState() => _GitHistoryFooterState();
}

class _GitHistoryFooterState extends State<_GitHistoryFooter> {
  @override
  void initState() {
    super.initState();
    if (widget.failure != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onVisible();
    });
  }

  @override
  Widget build(BuildContext context) {
    final failure = widget.failure;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: failure == null
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : TextButton.icon(
                key: const ValueKey('git_history_load_more_retry_button'),
                onPressed: widget.onRetry,
                icon: const Icon(Icons.refresh, size: 16),
                label: Text('${l.gitHistoryErrorTitle} · ${l.retry}'),
              ),
      ),
    );
  }
}

/// The diff of one commit, under its message.
class GitCommitScreen extends StatelessWidget {
  final String projectPath;
  final GitLogCommit commit;

  const GitCommitScreen({
    super.key,
    required this.projectPath,
    required this.commit,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GitCommitDiffCubit(
        bridge: context.read<BridgeService>(),
        projectPath: projectPath,
        commit: commit.hash,
      ),
      child: BlocBuilder<GitCommitDiffCubit, GitCommitDiffState>(
        builder: (context, state) {
          final diff = state.diff;
          if (diff != null) {
            return GitScreen(
              key: ValueKey('git_commit_diff_${commit.hash}'),
              initialDiff: diff,
              title: commit.shortHash,
              header: GitCommitHeader(commit: commit),
            );
          }
          final chrome = _paneChrome(context);
          final failure = state.failure;
          return Scaffold(
            appBar: chrome.wrapAppBar(
              _GitHistoryAppBar(chrome: chrome, title: commit.shortHash),
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GitCommitHeader(commit: commit),
                Expanded(
                  child: failure == null
                      ? const Center(child: CircularProgressIndicator())
                      : GitHistoryErrorView(
                          failure: failure,
                          onRetry: context.read<GitCommitDiffCubit>().load,
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
