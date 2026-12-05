import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Remaining percentage at or below which a usage window is a warning.
const double usageWarningRemainingPercent = 30;

/// Remaining percentage at or below which a usage window is critical.
const double usageCriticalRemainingPercent = 10;

/// How close a usage window is to its limit.
enum UsageLevel { normal, warning, critical }

/// Level of a window from its used percentage (0-100).
UsageLevel usageLevelFor(double usedPercent) {
  final remaining = 100 - usedPercent.clamp(0, 100).toDouble();
  if (remaining <= usageCriticalRemainingPercent) return UsageLevel.critical;
  if (remaining <= usageWarningRemainingPercent) return UsageLevel.warning;
  return UsageLevel.normal;
}

/// Color of a usage bar, shared by the session list summary and the settings
/// card: green, then orange and red as the remaining amount runs low.
Color usageLevelColor(BuildContext context, UsageLevel level) {
  final theme = Theme.of(context);
  return switch (level) {
    UsageLevel.critical => theme.colorScheme.error,
    UsageLevel.warning => Colors.orange,
    UsageLevel.normal =>
      theme.extension<AppColors>()?.statusOnline ?? theme.colorScheme.primary,
  };
}
