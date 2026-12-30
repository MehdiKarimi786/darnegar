import 'dart:math' as math;

import '../models/carpet_color_info.dart';
import '../models/color_analysis_report.dart';

class PersianDyeSpec {
  const PersianDyeSpec({
    required this.code,
    required this.persianName,
    required this.englishName,
    required this.argb,
  });

  final String code;
  final String persianName;
  final String englishName;
  final int argb;
}

class ColorScience {
  static const List<PersianDyeSpec> persianCarpetDyes = [
    PersianDyeSpec(
      code: 'PD-01',
      persianName: 'لاکی اصیل',
      englishName: 'Madder Crimson',
      argb: 0xFF9E1F24,
    ),
    PersianDyeSpec(
      code: 'PD-02',
      persianName: 'زرشکی',
      englishName: 'Barberry Red',
      argb: 0xFF7B1522,
    ),
    PersianDyeSpec(
      code: 'PD-03',
      persianName: 'عنابی',
      englishName: 'Jujube Burgundy',
      argb: 0xFF5A1622,
    ),
    PersianDyeSpec(
      code: 'PD-04',
      persianName: 'روناسی',
      englishName: 'Terracotta Madder',
      argb: 0xFFB84735,
    ),
    PersianDyeSpec(
      code: 'PD-05',
      persianName: 'گلبهی',
      englishName: 'Rose Peach',
      argb: 0xFFD98B7A,
    ),
    PersianDyeSpec(
      code: 'PD-06',
      persianName: 'سرمه‌ای',
      englishName: 'Deep Indigo',
      argb: 0xFF172540,
    ),
    PersianDyeSpec(
      code: 'PD-07',
      persianName: 'لاجوردی',
      englishName: 'Lapis Lazuli',
      argb: 0xFF23457A,
    ),
    PersianDyeSpec(
      code: 'PD-08',
      persianName: 'آبی درباری',
      englishName: 'Royal Cobalt',
      argb: 0xFF3A679C,
    ),
    PersianDyeSpec(
      code: 'PD-09',
      persianName: 'فیروزه‌ای نیشابور',
      englishName: 'Persian Turquoise',
      argb: 0xFF268B9C,
    ),
    PersianDyeSpec(
      code: 'PD-10',
      persianName: 'آبی آسمانی',
      englishName: 'Sky Cerulean',
      argb: 0xFF78B0C2,
    ),
    PersianDyeSpec(
      code: 'PD-11',
      persianName: 'کرم پشم طبیعی',
      englishName: 'Natural Ivory Wool',
      argb: 0xFFEFE4CE,
    ),
    PersianDyeSpec(
      code: 'PD-12',
      persianName: 'سفید شیری',
      englishName: 'Milk White',
      argb: 0xFFF8F4EA,
    ),
    PersianDyeSpec(
      code: 'PD-13',
      persianName: 'بادامی',
      englishName: 'Almond Cream',
      argb: 0xFFDCC7A6,
    ),
    PersianDyeSpec(
      code: 'PD-14',
      persianName: 'نخودی',
      englishName: 'Chickpea Sand',
      argb: 0xFFC7A876,
    ),
    PersianDyeSpec(
      code: 'PD-15',
      persianName: 'زعفرانی',
      englishName: 'Saffron Gold',
      argb: 0xFFD29B2B,
    ),
    PersianDyeSpec(
      code: 'PD-16',
      persianName: 'مسی',
      englishName: 'Burnished Copper',
      argb: 0xFFAD6232,
    ),
    PersianDyeSpec(
      code: 'PD-17',
      persianName: 'شتری',
      englishName: 'Camel Tan',
      argb: 0xFFA47A53,
    ),
    PersianDyeSpec(
      code: 'PD-18',
      persianName: 'گردویی',
      englishName: 'Walnut Brown',
      argb: 0xFF5D3F2A,
    ),
    PersianDyeSpec(
      code: 'PD-19',
      persianName: 'یشمی',
      englishName: 'Jade Green',
      argb: 0xFF285D4B,
    ),
    PersianDyeSpec(
      code: 'PD-20',
      persianName: 'زیتونی',
      englishName: 'Olive Leaf',
      argb: 0xFF667340,
    ),
    PersianDyeSpec(
      code: 'PD-21',
      persianName: 'پسته‌ای',
      englishName: 'Pistachio Green',
      argb: 0xFF98A96E,
    ),
    PersianDyeSpec(
      code: 'PD-22',
      persianName: 'ارغوانی',
      englishName: 'Royal Plum',
      argb: 0xFF632B52,
    ),
    PersianDyeSpec(
      code: 'PD-23',
      persianName: 'نقره‌ای دودی',
      englishName: 'Silver Ash',
      argb: 0xFF8C8D8F,
    ),
    PersianDyeSpec(
      code: 'PD-24',
      persianName: 'مشکی پرکلاغی',
      englishName: 'Charcoal Black',
      argb: 0xFF1E1E22,
    ),
  ];

  static final List<LabColor> _persianDyeLabs = persianCarpetDyes
      .map((d) => rgbToLab((d.argb >> 16) & 0xFF, (d.argb >> 8) & 0xFF, d.argb & 0xFF))
      .toList(growable: false);

  static double _srgbToLinear(double c) {
    return c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  static double _labF(double t) {
    const delta = 6.0 / 29.0;
    const delta3 = delta * delta * delta;
    if (t > delta3) {
      return math.pow(t, 1.0 / 3.0).toDouble();
    }
    return t / (3.0 * delta * delta) + 4.0 / 29.0;
  }

  static LabColor rgbToLab(int r, int g, int b) {
    final lr = _srgbToLinear(r / 255.0);
    final lg = _srgbToLinear(g / 255.0);
    final lb = _srgbToLinear(b / 255.0);

    // sRGB to XYZ (D65 reference white)
    final x = (lr * 0.4124564 + lg * 0.3575761 + lb * 0.1804375) / 0.95047;
    final y = (lr * 0.2126729 + lg * 0.7151522 + lb * 0.0721750) / 1.00000;
    final z = (lr * 0.0193339 + lg * 0.1191920 + lb * 0.9503041) / 1.08883;

    final fx = _labF(x);
    final fy = _labF(y);
    final fz = _labF(z);

    return LabColor(
      l: (116.0 * fy - 16.0).clamp(0.0, 100.0),
      a: 500.0 * (fx - fy),
      b: 200.0 * (fy - fz),
    );
  }

  static double deltaE76(LabColor c1, LabColor c2) {
    final dl = c1.l - c2.l;
    final da = c1.a - c2.a;
    final db = c1.b - c2.b;
    return math.sqrt(dl * dl + da * da + db * db);
  }

  static double deltaESquared(LabColor c1, LabColor c2) {
    final dl = c1.l - c2.l;
    final da = c1.a - c2.a;
    final db = c1.b - c2.b;
    return dl * dl + da * da + db * db;
  }

  static CmykColor rgbToCmyk(int r, int g, int b) {
    final rf = r / 255.0;
    final gf = g / 255.0;
    final bf = b / 255.0;
    final k = 1.0 - math.max(rf, math.max(gf, bf));
    if (k >= 0.9999) {
      return const CmykColor(c: 0, m: 0, y: 0, k: 100);
    }
    final denom = 1.0 - k;
    final c = ((1.0 - rf - k) / denom * 100.0).round().clamp(0, 100);
    final m = ((1.0 - gf - k) / denom * 100.0).round().clamp(0, 100);
    final y = ((1.0 - bf - k) / denom * 100.0).round().clamp(0, 100);
    return CmykColor(c: c, m: m, y: y, k: (k * 100.0).round().clamp(0, 100));
  }

  static HslColorInfo rgbToHsl(int r, int g, int b) {
    final rf = r / 255.0;
    final gf = g / 255.0;
    final bf = b / 255.0;
    final maxC = math.max(rf, math.max(gf, bf));
    final minC = math.min(rf, math.min(gf, bf));
    final l = (maxC + minC) / 2.0;
    final d = maxC - minC;

    if (d < 1e-6) {
      return HslColorInfo(h: 0, s: 0, l: l);
    }

    final s = l > 0.5 ? d / (2.0 - maxC - minC) : d / (maxC + minC);
    double h;
    if (maxC == rf) {
      h = ((gf - bf) / d) + (gf < bf ? 6.0 : 0.0);
    } else if (maxC == gf) {
      h = ((bf - rf) / d) + 2.0;
    } else {
      h = ((rf - gf) / d) + 4.0;
    }
    h *= 60.0;
    return HslColorInfo(h: h % 360.0, s: s.clamp(0.0, 1.0), l: l.clamp(0.0, 1.0));
  }

  static ColorTemperature classifyTemperature(HslColorInfo hsl) {
    if (hsl.s < 0.14 || hsl.l < 0.10 || hsl.l > 0.90) {
      return ColorTemperature.neutral;
    }
    // Warm hues: red -> orange -> yellow -> warm yellow-green (330..360 or 0..75)
    if (hsl.h >= 330.0 || hsl.h <= 75.0) {
      return ColorTemperature.warm;
    }
    // Cool hues: green -> cyan -> blue -> violet (120..295)
    if (hsl.h >= 120.0 && hsl.h <= 295.0) {
      return ColorTemperature.cool;
    }
    // Transition zones (yellow-green 75..120 or magenta 295..330)
    return hsl.h < 120.0 ? ColorTemperature.cool : ColorTemperature.warm;
  }

  static PersianDyeMatch findClosestPersianDye(int r, int g, int b) {
    final lab = rgbToLab(r, g, b);
    var bestIdx = 0;
    var bestDist = double.infinity;

    for (var i = 0; i < persianCarpetDyes.length; i++) {
      final d = deltaE76(lab, _persianDyeLabs[i]);
      if (d < bestDist) {
        bestDist = d;
        bestIdx = i;
      }
    }

    final dye = persianCarpetDyes[bestIdx];
    return PersianDyeMatch(
      code: dye.code,
      persianName: dye.persianName,
      englishName: dye.englishName,
      referenceArgb: dye.argb,
      deltaE: bestDist,
    );
  }

  static int argbFromRgb(int r, int g, int b) {
    return 0xFF000000 | ((r & 0xFF) << 16) | ((g & 0xFF) << 8) | (b & 0xFF);
  }

  static ColorHarmonyType classifyHarmony(List<CarpetColorInfo> colors) {
    // Filter to significant chromatic colors (>= 2% share and saturation >= 0.16)
    final chromatic = colors
        .where((c) => c.percentage >= 2.0 && c.hsl.s >= 0.16 && c.hsl.l > 0.08 && c.hsl.l < 0.92)
        .toList();

    if (chromatic.length <= 1) {
      return ColorHarmonyType.monochromatic;
    }

    // Compute pairwise circular hue differences
    double maxHueDiff = 0;
    bool hasComplementaryPair = false;
    int distinctHueBuckets = 0;
    final buckets = <int>{};

    for (final c in chromatic) {
      buckets.add((c.hsl.h / 30.0).floor() % 12);
    }
    distinctHueBuckets = buckets.length;

    for (var i = 0; i < chromatic.length; i++) {
      for (var j = i + 1; j < chromatic.length; j++) {
        final raw = (chromatic[i].hsl.h - chromatic[j].hsl.h).abs();
        final diff = math.min(raw, 360.0 - raw);
        if (diff > maxHueDiff) maxHueDiff = diff;
        if (diff >= 145.0 && diff <= 180.0) {
          hasComplementaryPair = true;
        }
      }
    }

    if (maxHueDiff <= 28.0) {
      return ColorHarmonyType.monochromatic;
    }
    if (maxHueDiff <= 75.0) {
      return ColorHarmonyType.analogous;
    }
    if (distinctHueBuckets <= 3 && hasComplementaryPair) {
      return ColorHarmonyType.complementary;
    }
    if (distinctHueBuckets == 3 && maxHueDiff >= 95.0) {
      return ColorHarmonyType.triadic;
    }
    return ColorHarmonyType.polychromatic;
  }
}
