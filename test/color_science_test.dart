import 'package:darnegar/models/carpet_color_info.dart';
import 'package:darnegar/models/color_analysis_report.dart';
import 'package:darnegar/services/color_science.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ColorScience', () {
    test('converts white and black to CIE LAB accurately', () {
      final white = ColorScience.rgbToLab(255, 255, 255);
      final black = ColorScience.rgbToLab(0, 0, 0);

      expect(white.l, closeTo(100.0, 0.5));
      expect(white.a.abs(), lessThan(0.5));
      expect(white.b.abs(), lessThan(0.5));

      expect(black.l, closeTo(0.0, 0.5));
    });

    test('converts RGB to CMYK accurately', () {
      final pureRed = ColorScience.rgbToCmyk(255, 0, 0);
      expect(pureRed.c, 0);
      expect(pureRed.m, 100);
      expect(pureRed.y, 100);
      expect(pureRed.k, 0);

      final black = ColorScience.rgbToCmyk(0, 0, 0);
      expect(black.k, 100);
    });

    test('matches traditional Persian carpet dyes accurately', () {
      final crimson = ColorScience.findClosestPersianDye(158, 31, 36);
      expect(crimson.code, 'PD-01');
      expect(crimson.persianName, 'لاکی اصیل');
      expect(crimson.deltaE, lessThan(1.0));

      final turquoise = ColorScience.findClosestPersianDye(38, 139, 156);
      expect(turquoise.code, 'PD-09');
      expect(turquoise.persianName, 'فیروزه‌ای نیشابور');
    });

    test('classifies warm, cool, and neutral color temperatures', () {
      final warm = ColorScience.classifyTemperature(
        ColorScience.rgbToHsl(200, 40, 30),
      );
      final cool = ColorScience.classifyTemperature(
        ColorScience.rgbToHsl(30, 80, 180),
      );
      final neutral = ColorScience.classifyTemperature(
        ColorScience.rgbToHsl(220, 220, 218),
      );

      expect(warm, ColorTemperature.warm);
      expect(cool, ColorTemperature.cool);
      expect(neutral, ColorTemperature.neutral);
    });

    test('classifies complementary color harmony', () {
      CarpetColorInfo makeInfo(int idx, int r, int g, int b, double pct) {
        return CarpetColorInfo(
          paletteIndex: idx,
          yarnCode: 'C0${idx + 1}',
          argb: ColorScience.argbFromRgb(r, g, b),
          cmyk: ColorScience.rgbToCmyk(r, g, b),
          lab: ColorScience.rgbToLab(r, g, b),
          hsl: ColorScience.rgbToHsl(r, g, b),
          temperature: ColorScience.classifyTemperature(
            ColorScience.rgbToHsl(r, g, b),
          ),
          dyeMatch: ColorScience.findClosestPersianDye(r, g, b),
          gridKnotCount: 100,
          physicalKnotCount: 1000,
          percentage: pct,
          estimatedWeightGrams: 50,
          estimatedLengthMeters: 20,
        );
      }

      final harmony = ColorScience.classifyHarmony([
        makeInfo(0, 190, 30, 30, 50), // Red (~0 deg)
        makeInfo(1, 30, 185, 190, 50), // Cyan (~182 deg)
      ]);
      expect(harmony, ColorHarmonyType.complementary);
    });
  });
}
