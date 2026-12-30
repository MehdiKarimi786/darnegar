import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../models/carpet_pattern_result.dart';

/// Generates a high-resolution printable knot-grid chart PNG with 10x10 major loom grid lines
/// and a yarn swatch legend strip at the bottom.
class GridPngEncoder {
  static Uint8List encode(CarpetPatternResult result) {
    final gw = result.gridWidth;
    final gh = result.gridHeight;
    final maxDim = math.max(gw, gh);

    // Choose knot cell pixel size so output stays crisp yet memory-safe
    final cellSize = maxDim <= 120
        ? 10
        : maxDim <= 240
            ? 6
            : maxDim <= 360
                ? 4
                : 3;

    const margin = 20;
    const legendHeight = 56;
    final chartW = gw * cellSize;
    final chartH = gh * cellSize;
    final totalW = chartW + margin * 2;
    final totalH = chartH + margin * 2 + legendHeight;

    final canvas = img.Image(width: totalW, height: totalH);
    img.fill(canvas, color: img.ColorRgba8(248, 245, 239, 255));

    // Draw knot cells
    for (var y = 0; y < gh; y++) {
      final rowOff = y * gw;
      final py0 = margin + y * cellSize;
      for (var x = 0; x < gw; x++) {
        final argb = result.paletteArgb[result.indices[rowOff + x]];
        final c = img.ColorRgba8(
          (argb >> 16) & 0xFF,
          (argb >> 8) & 0xFF,
          argb & 0xFF,
          255,
        );
        final px0 = margin + x * cellSize;
        img.fillRect(
          canvas,
          x1: px0,
          y1: py0,
          x2: px0 + cellSize - 1,
          y2: py0 + cellSize - 1,
          color: c,
        );
      }
    }

    // Draw minor knot grid lines (if cellSize >= 5) and major 10x10 loom lines
    final minorLine = img.ColorRgba8(0, 0, 0, 45);
    final majorLine = img.ColorRgba8(20, 20, 24, 175);

    for (var x = 0; x <= gw; x++) {
      final px = margin + x * cellSize;
      final isMajor = x % 10 == 0 || x == gw;
      if (!isMajor && cellSize < 5) continue;
      img.drawLine(
        canvas,
        x1: px,
        y1: margin,
        x2: px,
        y2: margin + chartH,
        color: isMajor ? majorLine : minorLine,
      );
    }

    for (var y = 0; y <= gh; y++) {
      // Count 10-row intervals from bottom (weaving direction)
      final rajFromBottom = gh - y;
      final isMajor = rajFromBottom % 10 == 0 || y == 0 || y == gh;
      if (!isMajor && cellSize < 5) continue;
      final py = margin + y * cellSize;
      img.drawLine(
        canvas,
        x1: margin,
        y1: py,
        x2: margin + chartW,
        y2: py,
        color: isMajor ? majorLine : minorLine,
      );
    }

    // Draw bottom yarn swatch strip
    final colors = result.report.colors;
    if (colors.isNotEmpty) {
      final stripY = margin + chartH + 14;
      final swatchW = math.max(12, math.min(44, (chartW ~/ colors.length) - 4));
      var curX = margin;
      for (final info in colors) {
        if (curX + swatchW > totalW - margin) break;
        img.fillRect(
          canvas,
          x1: curX,
          y1: stripY,
          x2: curX + swatchW,
          y2: stripY + 26,
          color: img.ColorRgba8(info.r, info.g, info.b, 255),
        );
        img.drawRect(
          canvas,
          x1: curX,
          y1: stripY,
          x2: curX + swatchW,
          y2: stripY + 26,
          color: img.ColorRgba8(40, 40, 40, 255),
        );
        curX += swatchW + 4;
      }
    }

    return Uint8List.fromList(img.encodePng(canvas));
  }
}
