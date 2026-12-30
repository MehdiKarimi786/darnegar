import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../models/carpet_pattern_result.dart';
import '../../models/grid_style_config.dart';

/// Generates high-resolution printable knot-grid charts (PNG or JPG) with customizable
/// 10x10 major frame lines, 1x1 inner sub-row/sub-column lines, and a yarn swatch legend strip.
class GridPngEncoder {
  static img.Image _buildGridCanvas(
    CarpetPatternResult result,
    GridStyleConfig style,
  ) {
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

    final innerAlpha = (style.innerThickness * 140).round().clamp(55, 235);
    final innerColor = img.ColorRgba8(
      (style.innerColorArgb >> 16) & 0xFF,
      (style.innerColorArgb >> 8) & 0xFF,
      style.innerColorArgb & 0xFF,
      innerAlpha,
    );
    final outerColor = img.ColorRgba8(
      (style.outerColorArgb >> 16) & 0xFF,
      (style.outerColorArgb >> 8) & 0xFF,
      style.outerColorArgb & 0xFF,
      245,
    );

    final innerPx = math.max(1, style.innerThickness.round()).clamp(1, 3);
    final outerPx = math.max(1, style.outerThickness.round()).clamp(1, 5);

    // 1. Draw inner 1x1 sub-row / sub-column lines
    if (style.showInnerLines && cellSize >= 4) {
      for (var x = 1; x < gw; x++) {
        if (x % 10 == 0) continue;
        final px = margin + x * cellSize;
        img.fillRect(
          canvas,
          x1: px,
          y1: margin,
          x2: px + innerPx - 1,
          y2: margin + chartH,
          color: innerColor,
        );
      }
      for (var y = 1; y < gh; y++) {
        final rajFromBottom = gh - y;
        if (rajFromBottom % 10 == 0) continue;
        final py = margin + y * cellSize;
        img.fillRect(
          canvas,
          x1: margin,
          y1: py,
          x2: margin + chartW,
          y2: py + innerPx - 1,
          color: innerColor,
        );
      }
    }

    // 2. Draw outer 10x10 major frame lines
    final halfOuter = outerPx ~/ 2;
    for (var x = 0; x <= gw; x++) {
      if (x % 10 != 0 && x != gw) continue;
      final px = margin + x * cellSize;
      img.fillRect(
        canvas,
        x1: math.max(0, px - halfOuter),
        y1: margin,
        x2: math.min(totalW - 1, px - halfOuter + outerPx - 1),
        y2: margin + chartH,
        color: outerColor,
      );
    }

    for (var y = 0; y <= gh; y++) {
      final rajFromBottom = gh - y;
      if (rajFromBottom % 10 != 0 && y != 0 && y != gh) continue;
      final py = margin + y * cellSize;
      img.fillRect(
        canvas,
        x1: margin,
        y1: math.max(0, py - halfOuter),
        x2: margin + chartW,
        y2: math.min(totalH - 1, py - halfOuter + outerPx - 1),
        color: outerColor,
      );
    }

    // 3. Draw bottom yarn swatch strip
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

    return canvas;
  }

  static Uint8List encode(
    CarpetPatternResult result, {
    GridStyleConfig style = const GridStyleConfig(),
  }) {
    final canvas = _buildGridCanvas(result, style);
    return Uint8List.fromList(img.encodePng(canvas));
  }

  static Uint8List encodeJpg(
    CarpetPatternResult result, {
    GridStyleConfig style = const GridStyleConfig(),
    int quality = 92,
  }) {
    final canvas = _buildGridCanvas(result, style);
    return Uint8List.fromList(img.encodeJpg(canvas, quality: quality));
  }
}
