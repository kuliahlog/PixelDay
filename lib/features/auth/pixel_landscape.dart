import 'package:material_ui/material_ui.dart';

/// A stepped skyline framing the welcome illustration and the top of the form.
class PixelLandscape extends CustomPainter {
  const PixelLandscape();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xffc8c4ff), Color(0xffeee4ff), Color(0xffffe4c9)],
          stops: [0, .58, .91],
        ).createShader(Offset.zero & size),
    );

    // Draw the scenery in whole pixels, anchored to the sides on wide screens.
    final paint = Paint()..isAntiAlias = false;
    final unit = (w / 96).clamp(3.0, 5.0);
    void block(double x, double y, double width, double height, int color) {
      canvas.drawRect(
        Rect.fromLTWH(x * unit, y * unit, width * unit, height * unit),
        paint..color = Color(color),
      );
    }

    void cloud(double x, double y) {
      block(x + 1, y + 1, 18, 2, 0xffd7d0f8);
      block(x, y, 20, 2, 0xfffffbff);
      block(x + 2, y - 2, 15, 3, 0xfffffbff);
      block(x + 6, y - 5, 7, 4, 0xfffffbff);
      block(x + 8, y - 6, 3, 1, 0xfffffbff);
      block(x + 14, y - 3, 2, 1, 0xfffffbff);
      block(x + 3, y + 1, 9, 1, 0xffeee8ff);
    }

    void sparkle(double x, double y, int color) {
      block(x - 1, y, 3, 1, color);
      block(x, y - 1, 1, 3, color);
    }

    final width = w / unit;
    final height = h / unit;
    cloud(-4, height * .39);
    cloud(width - 16, height * .31);
    sparkle(width * .26, height * .22, 0xffffffff);
    sparkle(width * .73, height * .37, 0xff9585d4);
    sparkle(width * .18, height * .5, 0xffffffff);
    sparkle(width * .67, height * .17, 0xfffff5b8);
    block(width * .81, height * .47, 1, 1, 0xffffffff);
    block(width * .31, height * .34, 1, 1, 0xffa89ce7);

    // Each value gives the height of one four-pixel column above the horizon.
    void hill(List<int> heights, int fill, int edge) {
      for (var i = 0; i < heights.length; i++) {
        final y = height - heights[i];
        block(i * 4, y, 4, heights[i].toDouble(), fill);
        block(i * 4, y, 4, 1, edge);
      }
    }

    for (final right in [false, true]) {
      canvas.save();
      if (right) {
        canvas.translate(w, 0);
        canvas.scale(-1, 1);
      }
      hill(
        right ? [18, 19, 21, 18, 16, 13, 11] : [21, 20, 17, 16, 14, 11],
        0xffc4b7ef,
        0xffb6a7e4,
      );
      hill(
        right ? [15, 14, 11, 10] : [13, 15, 13, 11, 10],
        0xffa0d8c0,
        0xff74b6aa,
      );
      block(1, height - 8, 1, 3, 0xff619e92);
      block(0, height - 7, 1, 1, 0xff619e92);
      sparkle(1, height - 9, 0xfffff5db);
      block(1, height - 9, 1, 1, 0xffffae78);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PixelLandscape oldDelegate) => false;
}
