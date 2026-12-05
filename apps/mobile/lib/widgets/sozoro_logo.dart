import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/logo_style.dart';

/// The Sozoro mark (three double rings, "stepping stones") drawn in code so
/// it follows the theme. Geometry matches `scripts/app-icon/make_svg.py`.
class SozoroLogo extends StatelessWidget {
  const SozoroLogo({
    super.key,
    this.size = 28,
    this.style = LogoStyle.standard,
  });

  final double size;
  final LogoStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final look = switch (style) {
      LogoStyle.standard =>
        dark ? SozoroLogoLook.glow : SozoroLogoLook.themeColor,
      LogoStyle.themeColor => SozoroLogoLook.themeColor,
      LogoStyle.mono => SozoroLogoLook.mono,
    };
    return Semantics(
      label: AppLocalizations.of(context).appTitle,
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: SozoroLogoPainter(
          look: look,
          dark: dark,
          monoColor: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// The resolved drawing of the logo once the theme is known.
enum SozoroLogoLook { glow, themeColor, mono }

class SozoroLogoPainter extends CustomPainter {
  const SozoroLogoPainter({
    required this.look,
    required this.dark,
    required this.monoColor,
  });

  final SozoroLogoLook look;
  final bool dark;
  final Color monoColor;

  // Brand colors of the icon, and the darker pair that reads on a light
  // background (the light theme's Ember and Teal).
  static const _ember = Color(0xFFFF7A45);
  static const _green = Color(0xFF2EE496);
  static const _emberCore = Color(0xFFFFC4A0);
  static const _greenCore = Color(0xFFB0FFD8);
  static const _emberOnLight = Color(0xFFD4450A);
  static const _tealOnLight = Color(0xFF0D9488);

  // Geometry in the 1024 unit space of the icon source.
  static const _centers = [
    Offset(292, 738),
    Offset(512, 512),
    Offset(732, 286),
  ];
  static const _radii = [128.0, 84.0];
  static const _gradientFrom = Offset(384, 640);
  static const _gradientTo = Offset(640, 384);
  // The square that tightly holds the rings.
  static const _boxOrigin = 146.0;
  static const _boxSize = 732.0;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _boxSize;
    canvas.save();
    canvas.translate(
      (size.width - size.shortestSide) / 2,
      (size.height - size.shortestSide) / 2,
    );
    canvas.scale(scale);
    canvas.translate(-_boxOrigin, -_boxOrigin);

    switch (look) {
      case SozoroLogoLook.glow:
        _drawRings(canvas, _ember, _green, width: 44, opacity: 0.7, blur: 22);
        _drawRings(canvas, _ember, _green, width: 24, opacity: 0.95, blur: 6);
        _drawRings(canvas, _ember, _green, width: 18);
        _drawRings(canvas, _emberCore, _greenCore, width: 7);
      case SozoroLogoLook.themeColor:
        _drawRings(
          canvas,
          dark ? _ember : _emberOnLight,
          dark ? _green : _tealOnLight,
          width: 30,
        );
      case SozoroLogoLook.mono:
        _drawRings(canvas, monoColor, monoColor, width: 30);
    }
    canvas.restore();
  }

  void _drawRings(
    Canvas canvas,
    Color first,
    Color last, {
    required double width,
    double opacity = 1,
    double blur = 0,
  }) {
    final a = first.withValues(alpha: first.a * opacity);
    final b = last.withValues(alpha: last.a * opacity);
    Paint paint() => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..isAntiAlias = true
      ..maskFilter = blur > 0 ? MaskFilter.blur(BlurStyle.normal, blur) : null;
    final paints = [
      paint()..color = a,
      paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
          colors: [a, b],
          stops: const [0.38, 0.62],
        ).createShader(Rect.fromPoints(_gradientFrom, _gradientTo)),
      paint()..color = b,
    ];
    for (var i = 0; i < _centers.length; i++) {
      for (final radius in _radii) {
        canvas.drawCircle(_centers[i], radius, paints[i]);
      }
    }
  }

  @override
  bool shouldRepaint(SozoroLogoPainter oldDelegate) =>
      oldDelegate.look != look ||
      oldDelegate.dark != dark ||
      oldDelegate.monoColor != monoColor;
}
