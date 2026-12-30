import 'dart:typed_data';

import 'color_analysis_report.dart';

class CarpetPatternResult {
  const CarpetPatternResult({
    required this.gridWidth,
    required this.gridHeight,
    required this.indices,
    required this.paletteArgb,
    required this.quantizedPreviewPng,
    required this.originalPreviewPng,
    required this.report,
  });

  final int gridWidth;
  final int gridHeight;

  /// Row-major (top-to-bottom, left-to-right) palette index per knot [0..paletteArgb.length-1].
  final Uint8List indices;

  /// ARGB 32-bit colors corresponding to palette indices.
  final List<int> paletteArgb;

  /// Crisp nearest-neighbor preview PNG bytes of the quantized carpet pattern.
  final Uint8List quantizedPreviewPng;

  /// Resized preview PNG bytes of the original image for smooth side-by-side comparison.
  final Uint8List originalPreviewPng;

  final ColorAnalysisReport report;

  int indexAt(int col, int row) {
    final safeCol = col.clamp(0, gridWidth - 1);
    final safeRow = row.clamp(0, gridHeight - 1);
    return indices[safeRow * gridWidth + safeCol];
  }
}
