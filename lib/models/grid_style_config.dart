import 'package:material_ui/material_ui.dart';

enum DimensionUnit {
  cm,
  mm,
  px,
}

/// Customizable 10x10 major frame & 1x1 inner sub-row/sub-column grid styling,
/// reflected both on the live canvas overlay and in exported PNG/JPG grid charts.
class GridStyleConfig {
  const GridStyleConfig({
    this.outerColorArgb = 0xFF000000,
    this.outerThickness = 1.4,
    this.showInnerLines = true,
    this.innerColorArgb = 0xFF000000,
    this.innerThickness = 0.5,
  });

  final int outerColorArgb;
  final double outerThickness;
  final bool showInnerLines;
  final int innerColorArgb;
  final double innerThickness;

  Color get outerColor => Color(outerColorArgb);
  Color get innerColor => Color(innerColorArgb);

  static const List<int> outerColorPresets = [
    0xFF000000, // Black
    0xFFE53935, // Red
    0xFF1E88E5, // Blue
    0xFFFFFFFF, // White
  ];

  static const List<int> innerColorPresets = [
    0xFF000000, // Black
    0xFFFFFFFF, // White
    0xFF757575, // Neutral Gray
  ];

  GridStyleConfig copyWith({
    int? outerColorArgb,
    double? outerThickness,
    bool? showInnerLines,
    int? innerColorArgb,
    double? innerThickness,
  }) {
    return GridStyleConfig(
      outerColorArgb: outerColorArgb ?? this.outerColorArgb,
      outerThickness: outerThickness ?? this.outerThickness,
      showInnerLines: showInnerLines ?? this.showInnerLines,
      innerColorArgb: innerColorArgb ?? this.innerColorArgb,
      innerThickness: innerThickness ?? this.innerThickness,
    );
  }
}
