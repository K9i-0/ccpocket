import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../models/logo_style.dart';
import '../../../widgets/sozoro_logo.dart';
import 'settings_tiles.dart';

String logoStyleLabel(AppLocalizations l, LogoStyle style) => switch (style) {
  LogoStyle.standard => l.logoStyleStandard,
  LogoStyle.themeColor => l.logoStyleThemeColor,
  LogoStyle.mono => l.logoStyleMono,
};

/// Picks how the logo in the list headers is drawn. Each option previews the
/// logo on the current theme's background.
class LogoStyleTile extends StatelessWidget {
  const LogoStyleTile({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final LogoStyle value;
  final ValueChanged<LogoStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SettingsLeadingIcon(Icons.bubble_chart_outlined),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.logoStyleTitle),
                    const SizedBox(height: 4),
                    Text(
                      l.logoStyleDescription,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (index, style) in LogoStyle.values.indexed) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(
                  child: _LogoStyleOption(
                    key: ValueKey('logo_style_option_${style.id}'),
                    style: style,
                    label: logoStyleLabel(l, style),
                    selected: style == value,
                    onTap: () => onChanged(style),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LogoStyleOption extends StatelessWidget {
  const _LogoStyleOption({
    super.key,
    required this.style,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final LogoStyle style;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final accent = SettingsAccent.of(context);
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? accent
                        : cs.outlineVariant.withValues(alpha: 0.7),
                    width: selected ? 2 : 1,
                  ),
                ),
                child: SozoroLogo(size: 36, style: style),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selected) ...[
                    Icon(Icons.check_circle_rounded, size: 16, color: accent),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: selected ? accent : cs.onSurfaceVariant,
                        fontWeight: selected ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
