import 'package:material_ui/material_ui.dart';

class CmykColor {
  const CmykColor({
    required this.c,
    required this.m,
    required this.y,
    required this.k,
  });

  final int c;
  final int m;
  final int y;
  final int k;

  String get formatted => 'C$c M$m Y$y K$k';

  Map<String, int> toJson() => {'c': c, 'm': m, 'y': y, 'k': k};
}

class LabColor {
  const LabColor({
    required this.l,
    required this.a,
    required this.b,
  });

  final double l;
  final double a;
  final double b;

  String get formatted =>
      'L${l.toStringAsFixed(0)} a${a.toStringAsFixed(0)} b${b.toStringAsFixed(0)}';

  Map<String, double> toJson() => {
        'l': double.parse(l.toStringAsFixed(2)),
        'a': double.parse(a.toStringAsFixed(2)),
        'b': double.parse(b.toStringAsFixed(2)),
      };
}

class HslColorInfo {
  const HslColorInfo({
    required this.h,
    required this.s,
    required this.l,
  });

  /// Hue in degrees [0, 360)
  final double h;

  /// Saturation [0, 1]
  final double s;

  /// Lightness [0, 1]
  final double l;
}

class PersianDyeMatch {
  const PersianDyeMatch({
    required this.code,
    required this.persianName,
    required this.englishName,
    required this.referenceArgb,
    required this.deltaE,
  });

  final String code;
  final String persianName;
  final String englishName;
  final int referenceArgb;
  final double deltaE;

  String localizedName(String languageCode) {
    if (languageCode == 'fa' || languageCode == 'ar') {
      return persianName;
    }
    return '$englishName ($persianName)';
  }
}

enum ColorTemperature {
  warm,
  cool,
  neutral,
}

class CarpetColorInfo {
  const CarpetColorInfo({
    required this.paletteIndex,
    required this.yarnCode,
    required this.argb,
    required this.cmyk,
    required this.lab,
    required this.hsl,
    required this.temperature,
    required this.dyeMatch,
    required this.gridKnotCount,
    required this.physicalKnotCount,
    required this.percentage,
    required this.estimatedWeightGrams,
    required this.estimatedLengthMeters,
  });

  final int paletteIndex;
  final String yarnCode;
  final int argb;
  final CmykColor cmyk;
  final LabColor lab;
  final HslColorInfo hsl;
  final ColorTemperature temperature;
  final PersianDyeMatch dyeMatch;
  final int gridKnotCount;
  final int physicalKnotCount;
  final double percentage;
  final double estimatedWeightGrams;
  final double estimatedLengthMeters;

  Color get color => Color(argb);
  int get r => (argb >> 16) & 0xFF;
  int get g => (argb >> 8) & 0xFF;
  int get b => argb & 0xFF;

  String get hex =>
      '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}'
          .toUpperCase();

  Map<String, dynamic> toJson() => {
        'paletteIndex': paletteIndex,
        'yarnCode': yarnCode,
        'hex': hex,
        'rgb': {'r': r, 'g': g, 'b': b},
        'cmyk': cmyk.toJson(),
        'lab': lab.toJson(),
        'temperature': temperature.name,
        'closestPersianDye': {
          'code': dyeMatch.code,
          'persianName': dyeMatch.persianName,
          'englishName': dyeMatch.englishName,
          'deltaE': double.parse(dyeMatch.deltaE.toStringAsFixed(2)),
        },
        'gridKnotCount': gridKnotCount,
        'physicalKnotCount': physicalKnotCount,
        'percentage': double.parse(percentage.toStringAsFixed(2)),
        'estimatedWeightGrams':
            double.parse(estimatedWeightGrams.toStringAsFixed(1)),
        'estimatedLengthMeters':
            double.parse(estimatedLengthMeters.toStringAsFixed(1)),
      };
}
