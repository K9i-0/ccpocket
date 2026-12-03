import 'dart:ui' as ui;

import 'package:ccpocket/widgets/qr_code_view.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _data = 'ccpocket://connect?url=ws%3A%2F%2F192.168.1.20%3A8765&token=abc';

void main() {
  group('QrCodeView', () {
    testWidgets('paints every module at its row and column', (tester) async {
      const size = 220.0;
      const quietZone = 2;
      final key = GlobalKey();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: RepaintBoundary(
              key: key,
              child: const QrCodeView(data: _data, size: size),
            ),
          ),
        ),
      );

      final qr = QrCodeView.encode(_data)!;
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final pixelRatio = tester.view.devicePixelRatio;
      final (image, bytes) = (await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: pixelRatio);
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        return (image, bytes!);
      }))!;

      final cells = qr.moduleCount + quietZone * 2;
      final module = (size * pixelRatio / cells).floor() / pixelRatio;
      final origin = (size - module * qr.moduleCount) / 2;

      bool isDarkAt(double x, double y) {
        final px = (x * pixelRatio).floor();
        final py = (y * pixelRatio).floor();
        return bytes.getUint8((py * image.width + px) * 4) < 128;
      }

      for (var row = 0; row < qr.moduleCount; row++) {
        for (var col = 0; col < qr.moduleCount; col++) {
          expect(
            isDarkAt(
              origin + (col + 0.5) * module,
              origin + (row + 0.5) * module,
            ),
            qr.isDark(row, col),
            reason: 'module at row $row, col $col',
          );
        }
      }

      // The quiet zone around the symbol stays light.
      expect(isDarkAt(origin / 2, origin / 2), isFalse);
      expect(isDarkAt(size - origin / 2, size - origin / 2), isFalse);
    });

    testWidgets('shows a blank square when the data does not fit', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: QrCodeView(data: 'x' * 5000, size: 100)),
        ),
      );

      expect(QrCodeView.encode('x' * 5000), isNull);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(QrCodeView)), const Size(100, 100));
    });
  });
}
