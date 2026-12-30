import 'dart:math' as math;

enum CarpetDeviceType {
  machineLoom,
  handKnotted,
  tuftingCnc,
}

enum DitheringMode {
  none,
  floydSteinberg,
  orderedBayer,
}

class CarpetConfig {
  const CarpetConfig({
    this.deviceType = CarpetDeviceType.handKnotted,
    this.widthCm = 60,
    this.heightCm = 90,
    this.lockAspectRatio = true,
    this.reedShaneh = 700,
    this.pickTarakom = 2550,
    this.rajCount = 50,
    this.tuftingStitchesPer10Cm = 35,
    this.colorCount = 16,
    this.ditheringMode = DitheringMode.none,
    this.despeckleEnabled = true,
    this.snapToPersianPalette = false,
    this.maxWorkingGridSide = 480,
  });

  final CarpetDeviceType deviceType;
  final double widthCm;
  final double heightCm;
  final bool lockAspectRatio;

  /// Machine-made carpet reed density (knots per meter of width): 500, 700, 1000, 1200, 1500.
  final int reedShaneh;

  /// Machine-made carpet pick density (Tarakom: 1000..4500; knots per meter lengthwise = tarakom / 3).
  final int pickTarakom;

  /// Hand-knotted fineness (Raj: knots per 7 cm). Common values: 30, 40, 50, 60, 70.
  final int rajCount;

  /// CNC / Tufting stitches per 10 cm.
  final int tuftingStitchesPer10Cm;

  /// Number of yarn colors in the indexed palette (4..32).
  final int colorCount;

  final DitheringMode ditheringMode;
  final bool despeckleEnabled;
  final bool snapToPersianPalette;

  /// Upper cap for interactive processing grid side to stay fast on mobile/web.
  /// Physical knot totals are always computed from real carpet density.
  final int maxWorkingGridSide;

  /// Exact physical horizontal knot count based on carpet width and device density.
  int get physicalGridWidth {
    switch (deviceType) {
      case CarpetDeviceType.machineLoom:
        return math.max(16, (widthCm / 100.0 * reedShaneh).round());
      case CarpetDeviceType.handKnotted:
        return math.max(16, (widthCm / 7.0 * rajCount).round());
      case CarpetDeviceType.tuftingCnc:
        return math.max(16, (widthCm / 10.0 * tuftingStitchesPer10Cm).round());
    }
  }

  /// Exact physical vertical knot/row count based on carpet height and device density.
  int get physicalGridHeight {
    switch (deviceType) {
      case CarpetDeviceType.machineLoom:
        final knotsPerMeterLength = pickTarakom / 3.0;
        return math.max(16, (heightCm / 100.0 * knotsPerMeterLength).round());
      case CarpetDeviceType.handKnotted:
        return math.max(16, (heightCm / 7.0 * rajCount).round());
      case CarpetDeviceType.tuftingCnc:
        return math.max(16, (heightCm / 10.0 * tuftingStitchesPer10Cm).round());
    }
  }

  /// Effective grid width used for image quantization & device file export.
  int get effectiveGridWidth {
    final pw = physicalGridWidth;
    final ph = physicalGridHeight;
    final maxSide = math.max(pw, ph);
    if (maxSide <= maxWorkingGridSide) return pw;
    final scale = maxWorkingGridSide / maxSide;
    return math.max(16, (pw * scale).round());
  }

  /// Effective grid height used for image quantization & device file export.
  int get effectiveGridHeight {
    final pw = physicalGridWidth;
    final ph = physicalGridHeight;
    final maxSide = math.max(pw, ph);
    if (maxSide <= maxWorkingGridSide) return ph;
    final scale = maxWorkingGridSide / maxSide;
    return math.max(16, (ph * scale).round());
  }

  /// Estimated yarn weight in grams per physical knot (depends on carpet type & fineness).
  double get estimatedGramsPerKnot {
    switch (deviceType) {
      case CarpetDeviceType.machineLoom:
        // Typical machine-made acrylic/wool carpet ~2.8-3.8 kg/m²
        final knotsPerSqM = reedShaneh * (pickTarakom / 3.0);
        return (3300.0 / math.max(1.0, knotsPerSqM));
      case CarpetDeviceType.handKnotted:
        // Hand-knotted wool/silk rug ~3.6-4.4 kg/m²
        final knotsPerMeter = rajCount / 0.07;
        final knotsPerSqM = knotsPerMeter * knotsPerMeter;
        return (4000.0 / math.max(1.0, knotsPerSqM));
      case CarpetDeviceType.tuftingCnc:
        // Tufted rug pile ~4.2 kg/m²
        final stitchesPerMeter = tuftingStitchesPer10Cm * 10.0;
        final knotsPerSqM = stitchesPerMeter * stitchesPerMeter;
        return (4200.0 / math.max(1.0, knotsPerSqM));
    }
  }

  /// Estimated yarn length in meters per physical knot (typically 1.8cm to 3.5cm per knot).
  double get estimatedMetersPerKnot {
    switch (deviceType) {
      case CarpetDeviceType.machineLoom:
        return 0.022;
      case CarpetDeviceType.handKnotted:
        return 0.028;
      case CarpetDeviceType.tuftingCnc:
        return 0.034;
    }
  }

  double get areaSqMeters => (widthCm * heightCm) / 10000.0;

  CarpetConfig copyWith({
    CarpetDeviceType? deviceType,
    double? widthCm,
    double? heightCm,
    bool? lockAspectRatio,
    int? reedShaneh,
    int? pickTarakom,
    int? rajCount,
    int? tuftingStitchesPer10Cm,
    int? colorCount,
    DitheringMode? ditheringMode,
    bool? despeckleEnabled,
    bool? snapToPersianPalette,
    int? maxWorkingGridSide,
  }) {
    return CarpetConfig(
      deviceType: deviceType ?? this.deviceType,
      widthCm: widthCm ?? this.widthCm,
      heightCm: heightCm ?? this.heightCm,
      lockAspectRatio: lockAspectRatio ?? this.lockAspectRatio,
      reedShaneh: reedShaneh ?? this.reedShaneh,
      pickTarakom: pickTarakom ?? this.pickTarakom,
      rajCount: rajCount ?? this.rajCount,
      tuftingStitchesPer10Cm:
          tuftingStitchesPer10Cm ?? this.tuftingStitchesPer10Cm,
      colorCount: colorCount ?? this.colorCount,
      ditheringMode: ditheringMode ?? this.ditheringMode,
      despeckleEnabled: despeckleEnabled ?? this.despeckleEnabled,
      snapToPersianPalette: snapToPersianPalette ?? this.snapToPersianPalette,
      maxWorkingGridSide: maxWorkingGridSide ?? this.maxWorkingGridSide,
    );
  }

  Map<String, dynamic> toJson() => {
        'deviceType': deviceType.name,
        'widthCm': widthCm,
        'heightCm': heightCm,
        'reedShaneh': reedShaneh,
        'pickTarakom': pickTarakom,
        'rajCount': rajCount,
        'tuftingStitchesPer10Cm': tuftingStitchesPer10Cm,
        'physicalGridWidth': physicalGridWidth,
        'physicalGridHeight': physicalGridHeight,
        'exportGridWidth': effectiveGridWidth,
        'exportGridHeight': effectiveGridHeight,
        'colorCount': colorCount,
        'ditheringMode': ditheringMode.name,
        'despeckleEnabled': despeckleEnabled,
        'snapToPersianPalette': snapToPersianPalette,
      };
}
