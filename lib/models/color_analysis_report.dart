import 'carpet_color_info.dart';
import 'carpet_config.dart';

enum ColorHarmonyType {
  monochromatic,
  analogous,
  complementary,
  triadic,
  polychromatic,
}

class ColorAnalysisReport {
  const ColorAnalysisReport({
    required this.generatedAt,
    required this.sourceName,
    required this.sourceWidth,
    required this.sourceHeight,
    required this.config,
    required this.gridWidth,
    required this.gridHeight,
    required this.totalGridKnots,
    required this.totalPhysicalKnots,
    required this.colors,
    required this.warmPercentage,
    required this.coolPercentage,
    required this.neutralPercentage,
    required this.averageBrightness,
    required this.averageSaturation,
    required this.contrastIndex,
    required this.weaveComplexityScore,
    required this.harmonyType,
    required this.totalEstimatedWeightGrams,
    required this.totalEstimatedLengthMeters,
  });

  final DateTime generatedAt;
  final String sourceName;
  final int sourceWidth;
  final int sourceHeight;
  final CarpetConfig config;
  final int gridWidth;
  final int gridHeight;
  final int totalGridKnots;
  final int totalPhysicalKnots;
  final List<CarpetColorInfo> colors;

  final double warmPercentage;
  final double coolPercentage;
  final double neutralPercentage;

  /// Average perceptual luminance [0..100]
  final double averageBrightness;

  /// Average saturation [0..100]
  final double averageSaturation;

  /// Luminance contrast spread between darkest and brightest active yarns [0..100]
  final double contrastIndex;

  /// Percentage of adjacent knot color transitions [0..100] — reflects weaving difficulty
  final double weaveComplexityScore;

  final ColorHarmonyType harmonyType;
  final double totalEstimatedWeightGrams;
  final double totalEstimatedLengthMeters;

  int get activeColorCount => colors.where((c) => c.gridKnotCount > 0).length;

  Map<String, dynamic> toJson() => {
        'application': 'DarNegar (دارنگار)',
        'generatedAt': generatedAt.toIso8601String(),
        'source': {
          'name': sourceName,
          'widthPx': sourceWidth,
          'heightPx': sourceHeight,
        },
        'carpetConfiguration': config.toJson(),
        'summary': {
          'exportGridWidth': gridWidth,
          'exportGridHeight': gridHeight,
          'totalGridKnots': totalGridKnots,
          'totalPhysicalKnots': totalPhysicalKnots,
          'activeColorCount': activeColorCount,
          'harmonyType': harmonyType.name,
          'warmPercentage': double.parse(warmPercentage.toStringAsFixed(2)),
          'coolPercentage': double.parse(coolPercentage.toStringAsFixed(2)),
          'neutralPercentage':
              double.parse(neutralPercentage.toStringAsFixed(2)),
          'averageBrightness':
              double.parse(averageBrightness.toStringAsFixed(2)),
          'averageSaturation':
              double.parse(averageSaturation.toStringAsFixed(2)),
          'contrastIndex': double.parse(contrastIndex.toStringAsFixed(2)),
          'weaveComplexityScore':
              double.parse(weaveComplexityScore.toStringAsFixed(2)),
          'totalEstimatedWeightGrams':
              double.parse(totalEstimatedWeightGrams.toStringAsFixed(1)),
          'totalEstimatedLengthMeters':
              double.parse(totalEstimatedLengthMeters.toStringAsFixed(1)),
        },
        'yarnColors': colors.map((c) => c.toJson()).toList(),
      };
}
