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

/// Abbreviate an effort / thinking level for compact session cards.
///
/// Examples: `high` -> `H`, `xhigh` / `X High` -> `XH`, `medium` -> `M`,
/// `low` -> `L`, `minimal` -> `Min`, `max` -> `Max`.
String? formatCompactEffortLabel(String? raw) {
  final value = raw?.trim();
  if (value == null || value.isEmpty) return null;
  final normalized = value.toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
  return switch (normalized) {
    'minimal' => 'Min',
    'low' => 'L',
    'medium' => 'M',
    'high' => 'H',
    'xhigh' || 'extrahigh' => 'XH',
    'max' => 'Max',
    _ => value,
  };
}

/// Shorten a raw model id or display name for compact session card footers.
///
/// Examples:
/// - `claude-opus-5-5` -> `Opus 5.5`
/// - `claude-opus-4-6` -> `Opus 4.6`
/// - `claude-sonnet-4-20250514` -> `Sonnet 4`
/// - `claude-3-5-sonnet-20241022` -> `Sonnet 3.5`
/// - `Gemini 4 Neon · High` -> `4 Neon · H`
/// - `gpt-5.3-codex` -> `GPT-5.3`
/// - `gpt-5.4` -> `GPT-5.4`
String formatCompactModelName(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';

  // Antigravity display names: drop the leading "Gemini " prefix and
  // abbreviate trailing thinking levels ("· High" -> "· H").
  final geminiDisplay = RegExp(r'^gemini\s+', caseSensitive: false);
  if (geminiDisplay.hasMatch(trimmed)) {
    final withoutPrefix = trimmed.replaceFirst(geminiDisplay, '');
    final dotIndex = withoutPrefix.lastIndexOf('·');
    if (dotIndex > 0) {
      final base = withoutPrefix.substring(0, dotIndex).trim();
      final level = withoutPrefix.substring(dotIndex + 1).trim();
      final shortLevel = formatCompactEffortLabel(level);
      if (shortLevel != null && shortLevel.isNotEmpty) {
        return '$base · $shortLevel';
      }
    }
    return withoutPrefix;
  }

  // Claude API ids:
  //   claude-opus-4-6 / claude-opus-5-5 / claude-sonnet-4-20250514 /
  //   claude-opus-4-6[1m]
  final claudeModern = RegExp(
    r'^claude-(opus|sonnet|haiku)-(\d+)(?:-(\d{1,2}))?(?:-\d{8})?(?:\[(\w+)\])?$',
    caseSensitive: false,
  ).firstMatch(trimmed);
  if (claudeModern != null) {
    final family = _capitalizeWord(claudeModern.group(1)!);
    final major = claudeModern.group(2)!;
    final minor = claudeModern.group(3);
    final ctxTag = claudeModern.group(4)?.toUpperCase();
    final version = minor != null ? '$major.$minor' : major;
    return ctxTag != null ? '$family $version $ctxTag' : '$family $version';
  }

  // Legacy Claude 3.x ids: claude-3-5-sonnet-20241022
  final claudeLegacy = RegExp(
    r'^claude-(\d+)(?:-(\d{1,2}))?-(opus|sonnet|haiku)(?:-\d{8})?$',
    caseSensitive: false,
  ).firstMatch(trimmed);
  if (claudeLegacy != null) {
    final major = claudeLegacy.group(1)!;
    final minor = claudeLegacy.group(2);
    final family = _capitalizeWord(claudeLegacy.group(3)!);
    final version = minor != null ? '$major.$minor' : major;
    return '$family $version';
  }

  // Short Claude aliases: opus / sonnet / haiku
  final claudeAlias = RegExp(
    r'^(opus|sonnet|haiku)$',
    caseSensitive: false,
  ).firstMatch(trimmed);
  if (claudeAlias != null) {
    return _capitalizeWord(claudeAlias.group(1)!);
  }

  // Codex / OpenAI GPT ids:
  //   gpt-5.4 -> GPT-5.4
  //   gpt-5.3-codex -> GPT-5.3
  //   gpt-5.3-codex-spark -> 5.3 Spark
  //   gpt-5.4-mini -> 5.4 Mini
  final gptCodex = RegExp(
    r'^gpt-(\d+(?:\.\d+)?)(?:-codex)?(?:-(.+))?$',
    caseSensitive: false,
  ).firstMatch(trimmed);
  if (gptCodex != null) {
    final version = gptCodex.group(1)!;
    final suffix = gptCodex.group(2);
    if (suffix == null || suffix.isEmpty) {
      return 'GPT-$version';
    }
    final formattedSuffix = suffix
        .split('-')
        .where((part) => part.isNotEmpty)
        .map(_capitalizeWord)
        .join(' ');
    return '$version $formattedSuffix';
  }

  return trimmed;
}

String _capitalizeWord(String word) => word.isEmpty
    ? word
    : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';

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

  const SessionSettingsCompactSummary({
    super.key,
    this.model,
    this.effort,
    this.fastMode = false,
    this.ultracode = false,
    this.permissionMode,
    this.executionMode,
    this.planMode = false,
  });

  static bool hasVisibleContent({
    String? model,
    String? effort,
    bool fastMode = false,
    bool ultracode = false,
    String? permissionMode,
    String? executionMode,
    bool planMode = false,
  }) {
    if (model != null && model.isNotEmpty) return true;
    if (claudeEffortByValue(effort) != null) return true;
    if (fastMode || ultracode) {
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

    final compactModel = model != null && model!.isNotEmpty
        ? formatCompactModelName(model!)
        : null;
    final effortLabel = formatCompactEffortLabel(
      claudeEffortByValue(effort)?.value,
    );
    final modelParts = <String>[
      if (compactModel != null && compactModel.isNotEmpty) compactModel,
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
          child: Tooltip(
            message: model ?? modelLabel,
            child: Text(
              modelLabel,
              style: TextStyle(fontSize: 11, color: appColors.subtleText),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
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
