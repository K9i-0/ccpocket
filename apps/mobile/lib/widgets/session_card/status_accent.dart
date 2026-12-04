import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Shared corner radius for [RunningSessionCard] and its status accent layer.
const sessionCardBorderRadius = 14.0;

/// Matches the card content's left inset so the glow never tints the project label.
const _leftWashWidth = 12.0;

/// Lights the left edge of a running session card in its status color, with a
/// subtle inward glow that stops before the card's content inset.
///
/// Drawn over the card (including its hairline border) and clipped to the same
/// rounded corners so the lit edge tapers cleanly into the top and bottom
/// borders.
class SessionCardStatusAccentLayer extends StatefulWidget {
  final Color color;

  /// Pulses the edge, matching the status dot's breathing.
  final bool animate;

  /// Draws the edge at all. Seen Ready cards stay unlit so live ones stand out.
  final bool visible;

  const SessionCardStatusAccentLayer({
    super.key,
    required this.color,
    required this.animate,
    required this.visible,
  });

  @override
  State<SessionCardStatusAccentLayer> createState() =>
      _SessionCardStatusAccentLayerState();
}

class _SessionCardStatusAccentLayerState
    extends State<SessionCardStatusAccentLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final Animation<double> _strength = Tween(
    begin: 0.55,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    _syncPulse();
  }

  @override
  void didUpdateWidget(SessionCardStatusAccentLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    final shouldPulse = widget.animate && widget.visible;
    if (shouldPulse && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!shouldPulse && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 1.0;
    } else if (!shouldPulse) {
      _pulse.value = 1.0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) {
      return const SizedBox.shrink();
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(sessionCardBorderRadius),
        child: AnimatedBuilder(
          animation: _strength,
          builder: (context, _) {
            return CustomPaint(
              painter: _LeftEdgeAccentPainter(
                color: widget.color,
                strength: _strength.value,
                isDark: isDark,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Draws a slender luminous rim along the left edge: full width down the
/// straight side, tapering to nothing through each left corner so it ends
/// exactly where the corner meets the top and bottom edges.
class _LeftEdgeAccentPainter extends CustomPainter {
  final Color color;
  final double strength;
  final bool isDark;

  const _LeftEdgeAccentPainter({
    required this.color,
    required this.strength,
    required this.isDark,
  });

  static const _rimWidth = 1.9;
  static const _coreWidth = 0.85;

  /// Dark neutral colors on a light surface (e.g. unseen Ready using onSurface)
  /// look like shadows/smudges if blurred; keep them crisp and restrained.
  bool get _isLightNeutral => !isDark && color.computeLuminance() < 0.15;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final s = strength;
    final h = size.height;
    final cornerFrac = (sessionCardBorderRadius / h).clamp(0.05, 0.45);

    // Delicate non-linear inward wash stopping at 12px.
    final washRect = Rect.fromLTWH(0, 0, _leftWashWidth, h);
    canvas.drawRect(
      washRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          stops: const [0.0, 0.32, 0.70, 1.0],
          colors: [
            color.withValues(
              alpha: isDark
                  ? 0.14 * s
                  : (_isLightNeutral ? 0.03 * s : 0.06 * s),
            ),
            color.withValues(
              alpha: isDark
                  ? 0.045 * s
                  : (_isLightNeutral ? 0.008 * s : 0.018 * s),
            ),
            color.withValues(alpha: isDark ? 0.012 * s : 0.0),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(washRect),
    );

    final edgePath = _buildTaperedEdgePath(size, _rimWidth);

    // Ambient luminous halo (omitted for dark-on-light neutrals).
    if (!_isLightNeutral) {
      canvas.drawPath(
        edgePath,
        Paint()
          ..color = color.withValues(alpha: (isDark ? 0.52 : 0.15) * s)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, isDark ? 4.8 : 2.2),
      );
    }

    // Crisp rim line with subtle vertical fade into the corner tips.
    final peakAlpha = (_isLightNeutral ? 0.80 : 0.96) * s;
    final tipAlpha = (_isLightNeutral ? 0.30 : 0.45) * s;
    final verticalRect = Offset.zero & size;
    canvas.drawPath(
      edgePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, cornerFrac, 1.0 - cornerFrac, 1.0],
          colors: [
            color.withValues(alpha: tipAlpha),
            color.withValues(alpha: peakAlpha),
            color.withValues(alpha: peakAlpha),
            color.withValues(alpha: tipAlpha),
          ],
        ).createShader(verticalRect),
    );

    // Ultra-fine luminous core along the outer rim in dark mode.
    if (isDark) {
      final corePath = _buildTaperedEdgePath(size, _coreWidth);
      final coreColor = Color.lerp(color, Colors.white, 0.42)!;
      canvas.drawPath(
        corePath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, cornerFrac * 1.2, 1.0 - cornerFrac * 1.2, 1.0],
            colors: [
              coreColor.withValues(alpha: 0.0),
              coreColor.withValues(alpha: 0.72 * s),
              coreColor.withValues(alpha: 0.72 * s),
              coreColor.withValues(alpha: 0.0),
            ],
          ).createShader(verticalRect),
      );
    }
  }

  Path _buildTaperedEdgePath(Size size, double width) {
    final h = size.height;
    final r = math.min(sessionCardBorderRadius, h / 2);
    final w = math.min(width, math.max(0.5, r - 0.5));
    final outerTop = Rect.fromCircle(center: Offset(r, r), radius: r);
    final outerBottom = Rect.fromCircle(center: Offset(r, h - r), radius: r);
    // The inner edge is an ellipse narrower than the corner circle by [w]:
    // it sits [w] inside along the straight side and meets the corner at the
    // top and bottom edges, producing a smooth C1 taper to zero.
    final innerTop = Rect.fromCenter(
      center: Offset(r, r),
      width: 2 * (r - w),
      height: 2 * r,
    );
    final innerBottom = Rect.fromCenter(
      center: Offset(r, h - r),
      width: 2 * (r - w),
      height: 2 * r,
    );
    return Path()
      ..moveTo(r, 0)
      ..arcTo(outerTop, 1.5 * math.pi, -0.5 * math.pi, false)
      ..lineTo(0, h - r)
      ..arcTo(outerBottom, math.pi, -0.5 * math.pi, false)
      ..arcTo(innerBottom, 0.5 * math.pi, 0.5 * math.pi, false)
      ..lineTo(w, r)
      ..arcTo(innerTop, math.pi, 0.5 * math.pi, false)
      ..close();
  }

  @override
  bool shouldRepaint(_LeftEdgeAccentPainter old) =>
      old.color != color || old.strength != strength || old.isDark != isDark;
}
