import 'package:material_ui/material_ui.dart';

import '../models/messages.dart';
import '../theme/app_theme.dart';
import 'session_card/settings_summary.dart';

class CodexEnvironmentSummary extends StatelessWidget {
  final String? model;
  final String? reasoningEffort;
  final String? serviceTier;
  final String? approvalPolicy;
  final String? approvalsReviewer;
  final String? sandboxMode;
  final bool showDefaultReasoning;
  final bool showApprovalMode;
  final bool compact;
  final bool iconOnlyMeta;
  final bool singleLine;
  final String? leadingLabel;

  const CodexEnvironmentSummary({
    super.key,
    this.model,
    this.reasoningEffort,
    this.serviceTier,
    this.approvalPolicy,
    this.approvalsReviewer,
    this.sandboxMode,
    this.showDefaultReasoning = false,
    this.showApprovalMode = true,
    this.compact = false,
    this.iconOnlyMeta = false,
    this.singleLine = false,
    this.leadingLabel,
  });

  static bool hasCompactContent({
    String? leadingLabel,
    String? model,
    String? serviceTier,
    String? approvalPolicy,
    String? approvalsReviewer,
    String? sandboxMode,
    bool showApprovalMode = true,
  }) {
    if (leadingLabel != null) return true;
    if (codexSpeedFromRaw(serviceTier) != CodexSpeed.standard) return true;
    if (model != null && model.isNotEmpty) return true;
    if (showApprovalMode) {
      final executionLabel = _executionLabel(
        approvalPolicy: approvalPolicy,
        approvalsReviewer: approvalsReviewer,
      );
      final isStandardExecution =
          approvalPolicy == 'on-request' &&
          !isCodexAutoReviewApprovalsReviewer(approvalsReviewer);
      if (executionLabel != null && !isStandardExecution) return true;
    }
    return sandboxMode == 'off' || sandboxMode == 'danger-full-access';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final speed = codexSpeedFromRaw(serviceTier);
    final appColors = theme.extension<AppColors>()!;
    final textStyle = theme.textTheme.bodySmall?.copyWith(
      fontSize: compact ? 11 : 12,
      color: appColors.subtleText,
      height: 1.2,
    );
    final executionLabel = showApprovalMode
        ? _executionLabel(
            approvalPolicy: approvalPolicy,
            approvalsReviewer: approvalsReviewer,
          )
        : null;
    final isStandardExecution =
        approvalPolicy == 'on-request' &&
        !isCodexAutoReviewApprovalsReviewer(approvalsReviewer);
    final isSandboxOff =
        sandboxMode == 'off' || sandboxMode == 'danger-full-access';
    final modelText = _displayModelSummary(
      iconOnlyMeta && model != null ? formatCompactModelName(model!) : model,
      reasoningEffort,
      showDefaultWhenUnset: showDefaultReasoning,
      abbreviateEffort: iconOnlyMeta,
    );

    final children = <Widget>[
      if (leadingLabel != null) Text(leadingLabel!, style: textStyle),
      if (speed != CodexSpeed.standard)
        Tooltip(
          message: '${speed.label} mode on',
          child: Icon(
            Icons.bolt,
            key: ValueKey(
              speed == CodexSpeed.fast
                  ? 'codex_fast_mode_indicator'
                  : 'codex_speed_mode_indicator',
            ),
            size: compact ? 13 : 16,
            color: theme.colorScheme.primary,
            semanticLabel: '${speed.label} mode on',
          ),
        ),
      if (speed != CodexSpeed.standard && speed != CodexSpeed.fast)
        Text(speed.label, style: textStyle),
      if (modelText != null)
        singleLine
            ? Flexible(
                child: Text(
                  modelText,
                  style: textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              )
            : Text(
                modelText,
                style: textStyle,
                overflow: TextOverflow.ellipsis,
              ),
      if (executionLabel != null && (!iconOnlyMeta || !isStandardExecution))
        _EnvironmentMeta(
          icon: _executionIcon(
            approvalPolicy: approvalPolicy,
            approvalsReviewer: approvalsReviewer,
          ),
          label: executionLabel,
          compact: compact,
          iconOnly: iconOnlyMeta,
          iconColor: approvalPolicy == 'never'
              ? appColors.statusApproval
              : null,
        ),
      if (!iconOnlyMeta || isSandboxOff)
        _EnvironmentMeta(
          icon: _sandboxIcon(sandboxMode),
          label: _sandboxLabel(sandboxMode),
          compact: compact,
          iconOnly: iconOnlyMeta,
          iconColor: isSandboxOff ? appColors.statusApproval : null,
        ),
    ];

    if (children.isEmpty) return const SizedBox.shrink();

    if (singleLine) {
      final gap = compact ? 5.0 : 8.0;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            children[i],
          ],
        ],
      );
    }

    return Wrap(
      spacing: compact ? 6 : 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}

class _EnvironmentMeta extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool compact;
  final bool iconOnly;
  final Color? iconColor;

  const _EnvironmentMeta({
    required this.icon,
    required this.label,
    required this.compact,
    this.iconOnly = false,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = theme.extension<AppColors>()!;
    final color = iconColor ?? appColors.subtleText;
    final textStyle = theme.textTheme.bodySmall?.copyWith(
      fontSize: compact ? 11 : 12,
      color: appColors.subtleText,
      height: 1.2,
    );

    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        child: iconOnly
            ? Icon(icon, size: compact ? 13 : 14, color: color)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: compact ? 12 : 14, color: color),
                  const SizedBox(width: 3),
                  Text(
                    label,
                    style: textStyle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
      ),
    );
  }
}

String? _displayModelSummary(
  String? model,
  String? raw, {
  required bool showDefaultWhenUnset,
  bool abbreviateEffort = false,
}) {
  if (model == null || model.isEmpty) return null;
  if (raw == null || raw.isEmpty) {
    return showDefaultWhenUnset ? '$model Default' : model;
  }
  ReasoningEffort? effort;
  for (final value in ReasoningEffort.values) {
    if (value.value == raw) {
      effort = value;
      break;
    }
  }
  final effortLabel = abbreviateEffort
      ? (formatCompactEffortLabel(effort?.value ?? raw) ?? raw)
      : (effort == null ? raw : effort.label);
  return '$model $effortLabel';
}

IconData _executionIcon({String? approvalPolicy, String? approvalsReviewer}) {
  if (approvalPolicy == 'on-request' &&
      isCodexAutoReviewApprovalsReviewer(approvalsReviewer)) {
    return Icons.auto_mode_outlined;
  }
  return switch (approvalPolicy) {
    'never' => Icons.flash_on,
    'on-failure' => Icons.tune,
    'untrusted' => Icons.verified_user_outlined,
    'on-request' || null || '' => Icons.tune,
    _ => Icons.tune,
  };
}

String? _executionLabel({String? approvalPolicy, String? approvalsReviewer}) {
  if (approvalPolicy == 'on-request' &&
      isCodexAutoReviewApprovalsReviewer(approvalsReviewer)) {
    return 'Auto Review';
  }
  return switch (approvalPolicy) {
    'untrusted' => 'Untrusted',
    'on-request' => 'On Request',
    'on-failure' => 'On Request',
    'never' => 'Never Ask',
    null || '' => null,
    final other => other,
  };
}

IconData _sandboxIcon(String? sandboxMode) {
  return switch (sandboxMode) {
    'off' || 'danger-full-access' => Icons.warning_amber,
    _ => Icons.shield_outlined,
  };
}

String _sandboxLabel(String? sandboxMode) {
  return switch (sandboxMode) {
    'off' || 'danger-full-access' => 'Sandbox Off',
    'on' || 'workspace-write' || 'read-only' || null || '' => 'Sandbox',
    final other => other,
  };
}
