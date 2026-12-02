import 'package:material_ui/material_ui.dart';

import '../../models/messages.dart';
import '../../theme/app_theme.dart';

/// Build a compact settings summary for Claude session cards.
String buildSessionSettingsSummary({
  required bool isCodex,
  String? model,
  String? effort,
  bool fastMode = false,
  bool ultracode = false,
  String? permissionMode,
  String? executionMode,
  bool planMode = false,
  int? contextPercent,
}) {
  if (isCodex) return model ?? '';
  final effortLabel = claudeEffortByValue(effort)?.label;
  final modelParts = <String>[
    if (model != null && model.isNotEmpty) model,
    ?effortLabel,
    if (fastMode) 'Fast',
    if (ultracode) 'Ultracode',
  ];
  if (modelParts.isNotEmpty) model = modelParts.join(' · ');
  final parts = <String>[
    if (permissionMode == PermissionMode.auto.value)
      'auto'
    else if (executionMode == 'fullAccess' ||
        permissionMode == PermissionMode.bypassPermissions.value)
      'full-access'
    else if (executionMode == 'acceptEdits')
      'accept-edits'
    else
      'default',
    if (planMode) 'plan-on',
    // Share of the context window in use (Antigravity reports it).
    if (contextPercent != null) 'ctx $contextPercent%',
  ];
  if (model != null && model.isNotEmpty) {
    return '$model  ${parts.join("  ")}';
  }
  return parts.join('  ');
}

/// Compact single-line footer summary for Claude / Antigravity session cards.
///
/// Renders non-default modes as compact icons (with tooltips/semantics) and
/// omits the default permission mode so the footer stays scannable on one line.
class SessionSettingsCompactSummary extends StatelessWidget {
  final String? model;
  final String? effort;
  final bool fastMode;
  final bool ultracode;
  final String? permissionMode;
  final String? executionMode;
  final bool planMode;
  final int? contextPercent;

  const SessionSettingsCompactSummary({
    super.key,
    this.model,
    this.effort,
    this.fastMode = false,
    this.ultracode = false,
    this.permissionMode,
    this.executionMode,
    this.planMode = false,
    this.contextPercent,
  });

  static bool hasVisibleContent({
    String? model,
    String? effort,
    bool fastMode = false,
    bool ultracode = false,
    String? permissionMode,
    String? executionMode,
    bool planMode = false,
    int? contextPercent,
  }) {
    if (model != null && model.isNotEmpty) return true;
    if (claudeEffortByValue(effort) != null) return true;
    if (fastMode || ultracode || planMode || contextPercent != null) {
      return true;
    }
    return permissionMode == PermissionMode.auto.value ||
        executionMode == 'fullAccess' ||
        permissionMode == PermissionMode.bypassPermissions.value ||
        executionMode == 'acceptEdits';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final appColors = theme.extension<AppColors>()!;

    final effortLabel = claudeEffortByValue(effort)?.label;
    final modelParts = <String>[
      if (model != null && model!.isNotEmpty) model!,
      ?effortLabel,
    ];
    final modelLabel = modelParts.join(' · ');

    final isAuto = permissionMode == PermissionMode.auto.value;
    final isFullAccess =
        !isAuto &&
        (executionMode == 'fullAccess' ||
            permissionMode == PermissionMode.bypassPermissions.value);
    final isAcceptEdits =
        !isAuto && !isFullAccess && executionMode == 'acceptEdits';

    final items = <Widget>[
      if (modelLabel.isNotEmpty)
        Flexible(
          child: Text(
            modelLabel,
            style: TextStyle(fontSize: 11, color: appColors.subtleText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      if (fastMode)
        _CompactMetaIcon(
          key: const ValueKey('session_card_fast_mode_icon'),
          icon: Icons.bolt,
          label: 'Fast',
          color: colorScheme.primary,
        ),
      if (ultracode)
        _CompactMetaIcon(
          key: const ValueKey('session_card_ultracode_icon'),
          icon: Icons.auto_awesome,
          label: 'Ultracode',
          color: colorScheme.primary,
        ),
      if (isAuto)
        _CompactMetaIcon(
          key: const ValueKey('session_card_mode_auto_icon'),
          icon: Icons.auto_mode,
          label: 'Auto',
          color: appColors.subtleText,
        ),
      if (isFullAccess)
        _CompactMetaIcon(
          key: const ValueKey('session_card_mode_full_access_icon'),
          icon: Icons.lock_open_outlined,
          label: 'Full access',
          color: appColors.statusApproval,
        ),
      if (isAcceptEdits)
        _CompactMetaIcon(
          key: const ValueKey('session_card_mode_accept_edits_icon'),
          icon: Icons.edit_outlined,
          label: 'Accept edits',
          color: appColors.subtleText,
        ),
      if (planMode)
        _CompactMetaIcon(
          key: const ValueKey('session_card_mode_plan_icon'),
          icon: Icons.map_outlined,
          label: 'Plan mode',
          color: appColors.statusPlan,
        ),
      if (contextPercent != null)
        Tooltip(
          message: 'Context $contextPercent%',
          child: Text(
            '$contextPercent%',
            key: const ValueKey('session_card_context_percent'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: contextPercent! >= 60
                  ? FontWeight.w600
                  : FontWeight.normal,
              color: contextPercent! >= 80
                  ? colorScheme.error
                  : contextPercent! >= 60
                  ? appColors.statusApproval
                  : appColors.subtleText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          items[i],
        ],
      ],
    );
  }
}

class _CompactMetaIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _CompactMetaIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        child: Icon(icon, size: 12.5, color: color),
      ),
    );
  }
}
