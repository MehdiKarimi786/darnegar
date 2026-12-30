import '../models/carpet_color_info.dart';
import 'color_science.dart';

enum ShadeCategory {
  main7Shade,
  secondary3Shade,
  singleColor,
  newColor,
}

class ShadeFamilyEntry {
  const ShadeFamilyEntry({
    required this.category,
    required this.familyNameFa,
    required this.familyNameEn,
    required this.shadeNameFa,
    required this.shadeNameEn,
    required this.shadeOrder,
    required this.argb,
    required this.knotCount,
    required this.percentage,
  });

  final ShadeCategory category;
  final String familyNameFa;
  final String familyNameEn;
  final String shadeNameFa;
  final String shadeNameEn;
  final int shadeOrder;
  final int argb;
  final int knotCount;
  final double percentage;

  String localizedLabel(String langCode) {
    final isFaOrAr = langCode == 'fa' || langCode == 'ar';
    final family = isFaOrAr ? familyNameFa : familyNameEn;
    final shade = isFaOrAr ? shadeNameFa : shadeNameEn;
    if (shade.isEmpty) return family;
    return '$family - $shade';
  }
}

class ShadeFamilyReport {
  const ShadeFamilyReport({
    required this.mainEntries,
    required this.secondaryEntries,
    required this.singleEntries,
    required this.newEntries,
    required this.totalKnots,
  });

  final List<ShadeFamilyEntry> mainEntries;
  final List<ShadeFamilyEntry> secondaryEntries;
  final List<ShadeFamilyEntry> singleEntries;
  final List<ShadeFamilyEntry> newEntries;
  final int totalKnots;

  int get totalDetectedShades =>
      mainEntries.length +
      secondaryEntries.length +
      singleEntries.length +
      newEntries.length;
}

class _ShadeDef {
  const _ShadeDef({
    required this.category,
    required this.familyFa,
    required this.familyEn,
    required this.shadeFa,
    required this.shadeEn,
    required this.shadeOrder,
    required this.argb,
    required this.lab,
  });

  final ShadeCategory category;
  final String familyFa;
  final String familyEn;
  final String shadeFa;
  final String shadeEn;
  final int shadeOrder;
  final int argb;
  final LabColor lab;
}

/// Classifies carpet yarn colors into structured Persian shade families:
/// - Main Colors (7 shade tiers: خیلی روشن .. خیلی تیره)
/// - Secondary Colors (3 shade tiers, including 4 realistic portrait skin tone families for تابلوفرش)
/// - Single Colors (White, Black, Gold, Cream, Silver, Copper, etc.)
/// - Unmatched / New Colors (when Delta-E exceeds threshold)
class ShadeFamilyAnalyzer {
  static const List<String> _shades7Fa = [
    'خیلی روشن',
    'روشن',
    'متوسط روشن',
    'متوسط',
    'متوسط تیره',
    'تیره',
    'خیلی تیره',
  ];

  static const List<String> _shades7En = [
    'Very Light',
    'Light',
    'Medium Light',
    'Medium',
    'Medium Dark',
    'Dark',
    'Very Dark',
  ];

  static const List<String> _shades3Fa = ['روشن', 'متوسط', 'تیره'];
  static const List<String> _shades3En = ['Light', 'Medium', 'Dark'];

  static final List<_ShadeDef> _catalog = _buildCatalog();

  static List<_ShadeDef> _buildCatalog() {
    final list = <_ShadeDef>[];

    void addFamily(
      ShadeCategory category,
      String fa,
      String en,
      List<int> argbs,
    ) {
      final is7 = argbs.length == 7;
      for (var i = 0; i < argbs.length; i++) {
        final argb = argbs[i];
        final lab = ColorScience.rgbToLab(
          (argb >> 16) & 0xFF,
          (argb >> 8) & 0xFF,
          argb & 0xFF,
        );
        list.add(
          _ShadeDef(
            category: category,
            familyFa: fa,
            familyEn: en,
            shadeFa: is7 ? _shades7Fa[i] : _shades3Fa[i],
            shadeEn: is7 ? _shades7En[i] : _shades3En[i],
            shadeOrder: i,
            argb: argb,
            lab: lab,
          ),
        );
      }
    }

    void addSingle(String fa, String en, int argb) {
      final lab = ColorScience.rgbToLab(
        (argb >> 16) & 0xFF,
        (argb >> 8) & 0xFF,
        argb & 0xFF,
      );
      list.add(
        _ShadeDef(
          category: ShadeCategory.singleColor,
          familyFa: fa,
          familyEn: en,
          shadeFa: '',
          shadeEn: '',
          shadeOrder: 0,
          argb: argb,
          lab: lab,
        ),
      );
    }

    // 1. Main Colors (7 shade tiers)
    addFamily(ShadeCategory.main7Shade, 'آبی', 'Blue', [
      0xFFE3F2FD, 0xFFBBDEFB, 0xFF90CAF9, 0xFF64B5F6, 0xFF42A5F5, 0xFF2196F3, 0xFF1976D2,
    ]);
    addFamily(ShadeCategory.main7Shade, 'زرد', 'Yellow', [
      0xFFFFFDE7, 0xFFFFF9C4, 0xFFFFF59D, 0xFFFFF176, 0xFFFFEE58, 0xFFFFEB3B, 0xFFFBC02D,
    ]);
    addFamily(ShadeCategory.main7Shade, 'قرمز', 'Red', [
      0xFFFFEBEE, 0xFFFFCDD2, 0xFFEF9A9A, 0xFFE57373, 0xFFEF5350, 0xFFF44336, 0xFFD32F2F,
    ]);
    addFamily(ShadeCategory.main7Shade, 'نارنجی', 'Orange', [
      0xFFFFF3E0, 0xFFFFE0B2, 0xFFFFCC80, 0xFFFFB74D, 0xFFFFA726, 0xFFFF9800, 0xFFF57C00,
    ]);
    addFamily(ShadeCategory.main7Shade, 'بنفش', 'Purple', [
      0xFFF3E5F5, 0xFFE1BEE7, 0xFFCE93D8, 0xFFBA68C8, 0xFFAB47BC, 0xFF9C27B0, 0xFF7B1FA2,
    ]);
    addFamily(ShadeCategory.main7Shade, 'سبز', 'Green', [
      0xFFE8F5E8, 0xFFC8E6C9, 0xFFA5D6A7, 0xFF81C784, 0xFF66BB6A, 0xFF4CAF50, 0xFF388E3C,
    ]);

    // 2. Secondary Colors (3 shade tiers, including 4 realistic skin tones for portrait tableau rugs)
    addFamily(ShadeCategory.secondary3Shade, 'صورتی', 'Pink', [0xFFFCE4EC, 0xFFF8BBD0, 0xFFF06292]);
    addFamily(ShadeCategory.secondary3Shade, 'زرشکی', 'Barberry Crimson', [0xFFF8BBD0, 0xFFEC407A, 0xFFC2185B]);
    addFamily(ShadeCategory.secondary3Shade, 'قهوه‌ای', 'Brown', [0xFFEFEBE9, 0xFFBCAAA4, 0xFF795548]);
    addFamily(ShadeCategory.secondary3Shade, 'خاکستری', 'Gray', [0xFFFAFAFA, 0xFFE0E0E0, 0xFF9E9E9E]);
    addFamily(ShadeCategory.secondary3Shade, 'شرابی', 'Burgundy', [0xFFFCE4EC, 0xFFE91E63, 0xFF880E4F]);
    addFamily(ShadeCategory.secondary3Shade, 'فسفری', 'Lime Green', [0xFFF1F8E9, 0xFFDCEDC8, 0xFF7CB342]);
    addFamily(ShadeCategory.secondary3Shade, 'سرمه‌ای', 'Navy', [0xFFE3F2FD, 0xFF64B5F6, 0xFF0D47A1]);
    addFamily(ShadeCategory.secondary3Shade, 'یشمی', 'Jade', [0xFFE8F5E8, 0xFF66BB6A, 0xFF1B5E20]);
    addFamily(ShadeCategory.secondary3Shade, 'فیروزه‌ای', 'Turquoise', [0xFFE0F2F1, 0xFF4DB6AC, 0xFF00695C]);
    addFamily(ShadeCategory.secondary3Shade, 'لاجوردی', 'Lapis Blue', [0xFFE3F2FD, 0xFF2196F3, 0xFF0D47A1]);
    addFamily(ShadeCategory.secondary3Shade, 'زیتونی', 'Olive', [0xFFF9FBE7, 0xFFCDDC39, 0xFF827717]);
    addFamily(ShadeCategory.secondary3Shade, 'ماهاگونی', 'Mahogany', [0xFFEFEBE9, 0xFFA1887F, 0xFF4E342E]);
    addFamily(ShadeCategory.secondary3Shade, 'بادمجانی', 'Eggplant', [0xFFF3E5F5, 0xFF9C27B0, 0xFF4A148C]);
    // Portrait skin tone tiers (essential for تابلوفرش چهره)
    addFamily(ShadeCategory.secondary3Shade, 'پوست روشن', 'Fair Skin', [0xFFFDF4F3, 0xFFFAE5D8, 0xFFE0B089]);
    addFamily(ShadeCategory.secondary3Shade, 'پوست گندمی', 'Wheat Skin', [0xFFF8F0E3, 0xFFE8D0B0, 0xFFBC9868]);
    addFamily(ShadeCategory.secondary3Shade, 'پوست سبزه', 'Olive Skin', [0xFFF2EDE4, 0xFFDBC9AC, 0xFFA98D5B]);
    addFamily(ShadeCategory.secondary3Shade, 'پوست تیره', 'Deep Skin', [0xFFE8DFD6, 0xFFC5AF95, 0xFF836749]);

    // 3. Single Colors
    addSingle('سفید', 'White', 0xFFFFFFFF);
    addSingle('مشکی', 'Black', 0xFF000000);
    addSingle('نقره‌ای', 'Silver', 0xFFC0C0C0);
    addSingle('مسی', 'Copper', 0xFFB87333);
    addSingle('آجری', 'Brick', 0xFFC46242);
    addSingle('خاکی', 'Khaki', 0xFFC3B091);
    addSingle('نئون آبی', 'Neon Blue', 0xFF1F51FF);
    addSingle('نئون سبز', 'Neon Green', 0xFF39FF14);
    addSingle('نئون صورتی', 'Neon Pink', 0xFFFF44CC);
    addSingle('مرواریدی', 'Pearl', 0xFFF0F0FF);
    addSingle('صدفی', 'Seashell', 0xFFFFF5EE);
    addSingle('پلاتینه', 'Platinum', 0xFFE5E4E2);
    addSingle('برنزی', 'Bronze', 0xFFCD7F32);
    addSingle('آبی آسمانی', 'Sky Blue', 0xFF87CEEB);
    addSingle('نیلی', 'Indigo', 0xFF4B0082);
    addSingle('بژ', 'Beige', 0xFFF5F5DC);
    addSingle('کرم', 'Cream', 0xFFFFFDD0);
    addSingle('طلایی', 'Gold', 0xFFFFD700);
    addSingle('پسته‌ای', 'Pistachio', 0xFF93C572);
    addSingle('استخوانی', 'Ivory Bone', 0xFFE3DCC9);

    return list;
  }

  static ShadeFamilyReport analyze(
    List<CarpetColorInfo> colors, {
    double maxDeltaEForKnownShade = 28.0,
  }) {
    final buckets = <String, _MutableBucket>{};
    var totalKnots = 0;

    for (final c in colors) {
      if (c.physicalKnotCount <= 0) continue;
      totalKnots += c.physicalKnotCount;

      _ShadeDef best = _catalog.first;
      var bestDist = double.infinity;

      for (final def in _catalog) {
        final d = ColorScience.deltaE76(c.lab, def.lab);
        if (d < bestDist) {
          bestDist = d;
          best = def;
        }
      }

      if (bestDist <= maxDeltaEForKnownShade) {
        final key = '${best.category.name}|${best.familyFa}|${best.shadeFa}';
        buckets.putIfAbsent(
          key,
          () => _MutableBucket(
            category: best.category,
            familyFa: best.familyFa,
            familyEn: best.familyEn,
            shadeFa: best.shadeFa,
            shadeEn: best.shadeEn,
            shadeOrder: best.shadeOrder,
            argb: best.argb,
          ),
        );
        buckets[key]!.knots += c.physicalKnotCount;
      } else {
        // Classify as New Color in Light / Medium / Dark tier
        final tier = c.lab.l > 70
            ? 0
            : c.lab.l < 35
                ? 2
                : 1;
        final key = 'new|$tier|${c.hex}';
        buckets.putIfAbsent(
          key,
          () => _MutableBucket(
            category: ShadeCategory.newColor,
            familyFa: 'رنگ جدید',
            familyEn: 'New Color',
            shadeFa: _shades3Fa[tier],
            shadeEn: _shades3En[tier],
            shadeOrder: tier,
            argb: c.argb,
          ),
        );
        buckets[key]!.knots += c.physicalKnotCount;
      }
    }

    final denom = totalKnots > 0 ? totalKnots : 1;
    List<ShadeFamilyEntry> buildCategory(ShadeCategory cat) {
      final list = buckets.values
          .where((b) => b.category == cat)
          .map(
            (b) => ShadeFamilyEntry(
              category: b.category,
              familyNameFa: b.familyFa,
              familyNameEn: b.familyEn,
              shadeNameFa: b.shadeFa,
              shadeNameEn: b.shadeEn,
              shadeOrder: b.shadeOrder,
              argb: b.argb,
              knotCount: b.knots,
              percentage: (b.knots / denom) * 100.0,
            ),
          )
          .toList()
        ..sort((a, b) {
          final familyCmp = a.familyNameFa.compareTo(b.familyNameFa);
          if (familyCmp != 0) return familyCmp;
          return a.shadeOrder.compareTo(b.shadeOrder);
        });
      return list;
    }

    return ShadeFamilyReport(
      mainEntries: buildCategory(ShadeCategory.main7Shade),
      secondaryEntries: buildCategory(ShadeCategory.secondary3Shade),
      singleEntries: buildCategory(ShadeCategory.singleColor),
      newEntries: buildCategory(ShadeCategory.newColor),
      totalKnots: totalKnots,
    );
  }
}

class _MutableBucket {
  _MutableBucket({
    required this.category,
    required this.familyFa,
    required this.familyEn,
    required this.shadeFa,
    required this.shadeEn,
    required this.shadeOrder,
    required this.argb,
  });

  final ShadeCategory category;
  final String familyFa;
  final String familyEn;
  final String shadeFa;
  final String shadeEn;
  final int shadeOrder;
  final int argb;
  int knots = 0;
}
