import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Shows [builder]'s content in a palette: a translucent panel floating over
/// the upper part of the pane, like Spotlight. For desktop, where a keyboard
/// drives the content; phones and tablets use bottom sheets instead.
///
/// The palette is pushed on the nearest navigator, so `Navigator.pop` from the
/// content closes it. Escape and a click outside close it too.
Future<T?> showDesktopPalette<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxWidth = 640,
}) {
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: false,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    // Barely dimmed: the conversation stays visible around the palette.
    barrierColor: Colors.black.withValues(alpha: 0.12),
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (dialogContext, _, _) =>
        DesktopPaletteFrame(maxWidth: maxWidth, child: builder(dialogContext)),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
          alignment: Alignment.topCenter,
          child: child,
        ),
      );
    },
  );
}

/// The floating glass panel of [showDesktopPalette]: as tall as its content,
/// up to a share of the pane, and placed in the upper part of it.
class DesktopPaletteFrame extends StatelessWidget {
  const DesktopPaletteFrame({
    super.key,
    required this.child,
    this.maxWidth = 640,
  });

  final Widget child;
  final double maxWidth;

  static const _radius = 16.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final height = MediaQuery.sizeOf(context).height;

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(24, height * 0.14, 24, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              maxHeight: height * 0.62,
            ),
            child: DecoratedBox(
              key: const ValueKey('desktop_palette'),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.22),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_radius),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: cs.surface.withValues(alpha: isDark ? 0.62 : 0.72),
                      borderRadius: BorderRadius.circular(_radius),
                      border: Border.all(
                        color: cs.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
