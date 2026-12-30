import 'dart:convert';
import 'dart:typed_data';

import '../../models/carpet_pattern_result.dart';

/// Exports loom knot matrices (CSV) and traditional hand-knotted / digital pattern-reader
/// row-by-row Run-Length Encoded (RLE) weave codes (TXT).
class WeaveMapExporter {
  /// Exports a raw row-by-column yarn-code CSV matrix for custom looms & PLC controllers.
  /// Rows are ordered from bottom (Raj 1) to top (Raj N) matching physical carpet weaving.
  static Uint8List exportLoomCsv(CarpetPatternResult result) {
    final sb = StringBuffer();
    // UTF-8 BOM for clean Excel compatibility
    sb.write('\uFEFF');
    final gw = result.gridWidth;
    final gh = result.gridHeight;
    final report = result.report;

    sb.writeln('# DarNegar (دارنگار) Loom Knot Matrix');
    sb.writeln('# Source: ${report.sourceName}');
    sb.writeln('# Device: ${report.config.deviceType.name}');
    sb.writeln('# Grid: $gw cols x $gh rows (bottom-to-top weaving order)');
    sb.writeln('# Palette: ${report.colors.map((c) => '${c.yarnCode}=${c.hex}').join('; ')}');

    // Header row
    sb.write('Row_Raj');
    for (var x = 1; x <= gw; x++) {
      sb.write(',K$x');
    }
    sb.writeln();

    // Bottom-to-top weaving rows
    for (var raj = 1; raj <= gh; raj++) {
      final srcRow = gh - raj;
      final rowOff = srcRow * gw;
      sb.write(raj);
      for (var x = 0; x < gw; x++) {
        final idx = result.indices[rowOff + x];
        sb.write(',C${(idx + 1).toString().padLeft(2, '0')}');
      }
      sb.writeln();
    }

    return Uint8List.fromList(utf8.encode(sb.toString()));
  }

  /// Exports human- and digital-reader-friendly Run-Length Encoded (RLE) weaving instructions.
  /// Format per row: `Raj 001: C01×14, C03×2, C02×8` (ordered bottom-to-top).
  static Uint8List exportHandKnottedRleTxt(CarpetPatternResult result) {
    final sb = StringBuffer();
    final gw = result.gridWidth;
    final gh = result.gridHeight;
    final report = result.report;
    final cfg = report.config;

    sb.writeln('================================================================');
    sb.writeln('  DARNEGAR (دارنگار) — CARPET WEAVING CODE SHEET (RLE)');
    sb.writeln('================================================================');
    sb.writeln('Source Image : ${report.sourceName}');
    sb.writeln('Device Mode  : ${cfg.deviceType.name}');
    sb.writeln('Carpet Size  : ${cfg.widthCm.toStringAsFixed(1)} x ${cfg.heightCm.toStringAsFixed(1)} cm');
    sb.writeln('Export Grid  : $gw knots (width) x $gh rows (height)');
    sb.writeln('Physical Grid: ${cfg.physicalGridWidth} x ${cfg.physicalGridHeight} knots');
    sb.writeln('Active Yarns : ${report.activeColorCount}');
    sb.writeln('');
    sb.writeln('--- YARN LEGEND ---');
    for (final c in report.colors) {
      sb.writeln(
        '${c.yarnCode} | ${c.hex} | ${c.dyeMatch.englishName} (${c.dyeMatch.persianName}) | '
        '${c.percentage.toStringAsFixed(1)}% | ${c.physicalKnotCount} knots | '
        '~${c.estimatedWeightGrams.toStringAsFixed(0)} g',
      );
    }
    sb.writeln('');
    sb.writeln('--- ROW-BY-ROW WEAVE INSTRUCTIONS (BOTTOM RAJ 1 -> TOP RAJ $gh) ---');

    final rowDigits = gh.toString().length.clamp(3, 6);
    for (var raj = 1; raj <= gh; raj++) {
      final srcRow = gh - raj;
      final rowOff = srcRow * gw;
      final runs = <String>[];

      var currentIdx = result.indices[rowOff];
      var runLength = 1;
      for (var x = 1; x < gw; x++) {
        final nextIdx = result.indices[rowOff + x];
        if (nextIdx == currentIdx) {
          runLength++;
        } else {
          runs.add('C${(currentIdx + 1).toString().padLeft(2, '0')}x$runLength');
          currentIdx = nextIdx;
          runLength = 1;
        }
      }
      runs.add('C${(currentIdx + 1).toString().padLeft(2, '0')}x$runLength');

      final rajStr = raj.toString().padLeft(rowDigits, '0');
      sb.writeln('Raj $rajStr: ${runs.join(', ')}');
    }

    return Uint8List.fromList(utf8.encode(sb.toString()));
  }
}
