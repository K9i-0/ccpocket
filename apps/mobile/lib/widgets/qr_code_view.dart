import 'package:flutter/widgets.dart';
import 'package:qr/qr.dart';

/// A QR code drawn with [CustomPaint].
///
/// The symbol is surrounded by a quiet zone of [quietZoneModules] modules in
/// [backgroundColor], so it stays readable on any surface.
class QrCodeView extends StatelessWidget {
  const QrCodeView({
    super.key,
    required this.data,
    required this.size,
    this.foregroundColor = const Color(0xFF000000),
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.quietZoneModules = 2,
  });

  final String data;

  /// Side length in logical pixels, quiet zone included.
  final double size;
  final Color foregroundColor;
  final Color backgroundColor;
  final int quietZoneModules;

  /// Encodes [data], or returns null when it does not fit in a QR code.
  static QrImage? encode(String data) {
    try {
      return QrImage(
        QrCode(
          payload: QrPayload.fromString(data),
          errorCorrectLevel: QrErrorCorrectLevel.low,
        ),
      );
    } on InputTooLongException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = encode(data);
    return SizedBox.square(
      dimension: size,
      child: image == null
          ? ColoredBox(color: backgroundColor)
          : CustomPaint(
              painter: _QrPainter(
                image: image,
                data: data,
                foregroundColor: foregroundColor,
                backgroundColor: backgroundColor,
                quietZoneModules: quietZoneModules,
                devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
              ),
            ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter({
    required this.image,
    required this.data,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.quietZoneModules,
    required this.devicePixelRatio,
  });

  final QrImage image;
  final String data;
  final Color foregroundColor;
  final Color backgroundColor;
  final int quietZoneModules;
  final double devicePixelRatio;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = backgroundColor);

    final cells = image.moduleCount + quietZoneModules * 2;
    final side = size.shortestSide;
    // Snap the module size to whole device pixels so neighbouring modules
    // share an edge exactly and no seams appear between them.
    final snapped =
        (side * devicePixelRatio / cells).floor() / devicePixelRatio;
    final module = snapped > 0 ? snapped : side / cells;
    final origin = Offset(
      (size.width - module * image.moduleCount) / 2,
      (size.height - module * image.moduleCount) / 2,
    );

    final path = Path();
    for (var row = 0; row < image.moduleCount; row++) {
      for (var col = 0; col < image.moduleCount; col++) {
        if (!image.isDark(row, col)) continue;
        path.addRect(
          Rect.fromLTWH(
            origin.dx + col * module,
            origin.dy + row * module,
            module,
            module,
          ),
        );
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = foregroundColor
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) =>
      oldDelegate.data != data ||
      oldDelegate.foregroundColor != foregroundColor ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.quietZoneModules != quietZoneModules ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}
