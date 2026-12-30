import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Generates a rich procedural Persian Medallion ("Lachak o Toranj" — لچک و ترنج)
/// sample image in memory so users can explore DarNegar immediately.
class SamplePatternGenerator {
  static Uint8List generatePersianMedallionPng({
    int width = 360,
    int height = 520,
  }) {
    final image = img.Image(width: width, height: height);

    final navy = img.ColorRgba8(24, 42, 74, 255); // سرمه‌ای
    final crimson = img.ColorRgba8(162, 34, 38, 255); // لاکی
    final ivory = img.ColorRgba8(241, 231, 210, 255); // کرم
    final gold = img.ColorRgba8(210, 156, 46, 255); // زعفرانی
    final turquoise = img.ColorRgba8(38, 139, 156, 255); // فیروزه‌ای
    final jade = img.ColorRgba8(44, 102, 82, 255); // یشمی
    final rose = img.ColorRgba8(215, 134, 118, 255); // گلبهی
    final walnut = img.ColorRgba8(84, 52, 36, 255); // گردویی

    final cx = width / 2.0;
    final cy = height / 2.0;

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        // Symmetric coordinates relative to border & center
        final bx = math.min(x, width - 1 - x);
        final by = math.min(y, height - 1 - y);
        final borderDist = math.min(bx, by);

        img.Color pixel = crimson;

        // Outer guard & main Hashiyeh (حاشیه) border bands
        if (borderDist < 8) {
          pixel = walnut;
        } else if (borderDist < 16) {
          pixel = ((x ~/ 8 + y ~/ 8) % 2 == 0) ? gold : navy;
        } else if (borderDist < 42) {
          // Main navy border with repeating floral medallions
          pixel = navy;
          final localU = (x % 26) - 13.0;
          final localV = (y % 26) - 13.0;
          final d = math.sqrt(localU * localU + localV * localV);
          if (d < 4.5) {
            pixel = gold;
          } else if (d < 7.8) {
            pixel = (math.atan2(localV, localU).abs() < 1.2) ? ivory : turquoise;
          } else if (d < 9.5 && (localU.abs() < 3 || localV.abs() < 3)) {
            pixel = rose;
          }
        } else if (borderDist < 49) {
          pixel = ivory;
        } else if (borderDist < 54) {
          pixel = turquoise;
        } else {
          // Inner carpet field (متن فرش)
          final nx = (x - cx) / (width * 0.34);
          final ny = (y - cy) / (height * 0.36);

          // Diamond/ogee Toranj (ترنج) distance
          final r = math.sqrt(nx * nx + ny * ny);
          final angle = math.atan2(ny, nx);
          final petalWave = 0.08 * math.cos(8.0 * angle) + 0.04 * math.cos(16.0 * angle);
          final medallionR = r - petalWave;

          // Corner spandrels (لچک)
          final lx = (bx - 54.0) / 85.0;
          final ly = (by - 54.0) / 95.0;
          final cornerDist = math.sqrt(lx * lx + ly * ly);

          // Subtle arabesque vine (اسلیمی) grid in the crimson field
          final vineWave = math.sin(nx * 14.0) * math.cos(ny * 18.0);

          if (medallionR < 0.16) {
            pixel = gold;
          } else if (medallionR < 0.34) {
            final star = math.cos(8.0 * angle);
            pixel = star > 0.2 ? ivory : turquoise;
          } else if (medallionR < 0.62) {
            pixel = navy;
            final floral = math.sin(medallionR * 32.0) * math.cos(12.0 * angle);
            if (floral > 0.55) {
              pixel = gold;
            } else if (floral < -0.55) {
              pixel = rose;
            }
          } else if (medallionR < 0.68) {
            pixel = ivory;
          } else if (medallionR < 0.72) {
            pixel = gold;
          } else if (nx.abs() < 0.18 && ny.abs() > 0.68 && ny.abs() < 1.02) {
            // Top & bottom Sar-Toranj (سرترنج) pendants
            final px = nx / 0.16;
            final py = (ny.abs() - 0.85) / 0.16;
            final pd = math.sqrt(px * px + py * py);
            if (pd < 0.45) {
              pixel = gold;
            } else if (pd < 0.85) {
              pixel = navy;
            } else if (pd < 1.0) {
              pixel = ivory;
            }
          } else if (cornerDist < 0.82) {
            // Lachak corner motifs
            if (cornerDist < 0.35) {
              pixel = gold;
            } else if (cornerDist < 0.68) {
              pixel = (math.sin(lx * 14) * math.sin(ly * 14) > 0.3) ? ivory : turquoise;
            } else if (cornerDist < 0.76) {
              pixel = navy;
            } else {
              pixel = ivory;
            }
          } else {
            // Crimson field with delicate arabesque accents
            if (vineWave > 0.68) {
              pixel = gold;
            } else if (vineWave < -0.72) {
              pixel = jade;
            } else if (vineWave.abs() < 0.08 && ((x + y) % 12 == 0)) {
              pixel = rose;
            }
          }
        }

        image.setPixel(x, y, pixel);
      }
    }

    return Uint8List.fromList(img.encodePng(image));
  }
}
