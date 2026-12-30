import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/carpet_config.dart';
import '../../models/carpet_pattern_result.dart';

/// Exports detailed Color & Yarn Analysis Reports in PDF, JSON, and CSV formats.
class ReportExporter {
  static Uint8List exportJsonReport(CarpetPatternResult result) {
    const encoder = JsonEncoder.withIndent('  ');
    final jsonString = encoder.convert(result.report.toJson());
    return Uint8List.fromList(utf8.encode(jsonString));
  }

  static Uint8List exportCsvReport(CarpetPatternResult result) {
    final sb = StringBuffer();
    sb.write('\uFEFF'); // UTF-8 BOM for Excel
    sb.writeln(
      'YarnCode,Hex,R,G,B,CMYK,CIE_LAB,Temperature,ClosestDye_EN,ClosestDye_FA,DeltaE,'
      'GridKnots,PhysicalKnots,SharePercent,EstWeightGrams,EstLengthMeters',
    );
    for (final c in result.report.colors) {
      sb.writeln(
        '${c.yarnCode},${c.hex},${c.r},${c.g},${c.b},"${c.cmyk.formatted}",'
        '"${c.lab.formatted}",${c.temperature.name},"${c.dyeMatch.englishName}",'
        '"${c.dyeMatch.persianName}",${c.dyeMatch.deltaE.toStringAsFixed(2)},'
        '${c.gridKnotCount},${c.physicalKnotCount},${c.percentage.toStringAsFixed(2)},'
        '${c.estimatedWeightGrams.toStringAsFixed(1)},${c.estimatedLengthMeters.toStringAsFixed(1)}',
      );
    }
    return Uint8List.fromList(utf8.encode(sb.toString()));
  }

  static Future<Uint8List> exportPdfReport(CarpetPatternResult result) async {
    final report = result.report;
    final cfg = report.config;
    final doc = pw.Document(
      title: 'DarNegar Color Analysis Report - ${report.sourceName}',
      author: 'DarNegar Carpet Studio',
    );

    final previewImg = pw.MemoryImage(result.quantizedPreviewPng);
    final headerColor = PdfColor.fromHex('#1B365D');
    final accentColor = PdfColor.fromHex('#9E2A2B');
    final mutedBg = PdfColor.fromHex('#F6F4EF');

    String densitySummary() {
      switch (cfg.deviceType) {
        case CarpetDeviceType.machineLoom:
          return 'Machine Loom | ${cfg.reedShaneh} Shaneh x ${cfg.pickTarakom} Tarakom';
        case CarpetDeviceType.handKnotted:
          return 'Hand-Knotted | ${cfg.rajCount} Raj (knots / 7 cm)';
        case CarpetDeviceType.tuftingCnc:
          return 'CNC / Tufting | ${cfg.tuftingStitchesPer10Cm} stitches / 10 cm';
      }
    }

    String formatWeight(double grams) {
      if (grams >= 1000) {
        return '${(grams / 1000).toStringAsFixed(2)} kg';
      }
      return '${grams.toStringAsFixed(0)} g';
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          // Top Banner
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: headerColor,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'DARNEGAR - CARPET COLOR & YARN REPORT',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 15,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Source: ${report.sourceName}  |  ${densitySummary()}',
                      style: const pw.TextStyle(
                        color: PdfColors.grey200,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  report.generatedAt.toIso8601String().substring(0, 10),
                  style: const pw.TextStyle(
                    color: PdfColors.grey300,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Preview + Executive Metrics Row
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: 150,
                height: 170,
                padding: const pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                  color: mutedBg,
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Image(previewImg, fit: pw.BoxFit.contain),
              ),
              pw.SizedBox(width: 14),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Executive Production & Color Telemetry',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                        color: headerColor,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Table(
                      border: pw.TableBorder.all(
                        color: PdfColors.grey300,
                        width: 0.5,
                      ),
                      children: [
                        _kvRow(
                          'Carpet Physical Size',
                          '${cfg.widthCm.toStringAsFixed(1)} x ${cfg.heightCm.toStringAsFixed(1)} cm (${cfg.areaSqMeters.toStringAsFixed(2)} m2)',
                        ),
                        _kvRow(
                          'Physical / Export Grid',
                          '${cfg.physicalGridWidth} x ${cfg.physicalGridHeight} (Export: ${report.gridWidth} x ${report.gridHeight})',
                        ),
                        _kvRow(
                          'Total Physical Knots',
                          '${report.totalPhysicalKnots}',
                        ),
                        _kvRow(
                          'Active Yarn Colors',
                          '${report.activeColorCount} colors  |  Harmony: ${report.harmonyType.name.toUpperCase()}',
                        ),
                        _kvRow(
                          'Est. Total Yarn',
                          '${formatWeight(report.totalEstimatedWeightGrams)}  /  ${report.totalEstimatedLengthMeters.toStringAsFixed(0)} m',
                        ),
                        _kvRow(
                          'Temperature Balance',
                          'Warm ${report.warmPercentage.toStringAsFixed(1)}%  |  Cool ${report.coolPercentage.toStringAsFixed(1)}%  |  Neutral ${report.neutralPercentage.toStringAsFixed(1)}%',
                        ),
                        _kvRow(
                          'Luminance / Saturation',
                          'L* ${report.averageBrightness.toStringAsFixed(1)}  |  Sat ${report.averageSaturation.toStringAsFixed(1)}%  |  Contrast ${report.contrastIndex.toStringAsFixed(1)}',
                        ),
                        _kvRow(
                          'Weave Complexity Index',
                          '${report.weaveComplexityScore.toStringAsFixed(1)} / 100',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 18),

          // Yarn Palette Breakdown Heading
          pw.Text(
            'Yarn Color Palette Breakdown',
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: accentColor,
            ),
          ),
          pw.SizedBox(height: 8),

          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: {
              0: const pw.FixedColumnWidth(26),
              1: const pw.FixedColumnWidth(36),
              2: const pw.FlexColumnWidth(2.1),
              3: const pw.FlexColumnWidth(1.5),
              4: const pw.FlexColumnWidth(1.7),
              5: const pw.FixedColumnWidth(42),
              6: const pw.FixedColumnWidth(54),
              7: const pw.FixedColumnWidth(52),
            },
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: headerColor),
                children: [
                  _th(''),
                  _th('Code'),
                  _th('Closest Carpet Dye'),
                  _th('HEX / RGB'),
                  _th('CMYK / LAB'),
                  _th('Share'),
                  _th('Knots'),
                  _th('Est. Yarn'),
                ],
              ),
              for (final c in report.colors)
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: pw.Container(
                        width: 16,
                        height: 16,
                        decoration: pw.BoxDecoration(
                          color: PdfColor.fromInt(c.argb),
                          border: pw.Border.all(color: PdfColors.grey600, width: 0.5),
                          borderRadius: pw.BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    _td(c.yarnCode, bold: true),
                    _td('${c.dyeMatch.englishName} (${c.dyeMatch.code})'),
                    _td('${c.hex}\n${c.r},${c.g},${c.b}'),
                    _td('${c.cmyk.formatted}\n${c.lab.formatted}'),
                    _td('${c.percentage.toStringAsFixed(1)}%'),
                    _td('${c.physicalKnotCount}'),
                    _td('${formatWeight(c.estimatedWeightGrams)}\n${c.estimatedLengthMeters.toStringAsFixed(0)}m'),
                  ],
                ),
            ],
          ),
        ],
      ),
    );

    return Uint8List.fromList(await doc.save());
  }

  static pw.TableRow _kvRow(String label, String value) {
    return pw.TableRow(
      children: [
        pw.Container(
          color: PdfColor.fromHex('#F5F4F0'),
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: pw.Text(
            label,
            style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: pw.Text(value, style: const pw.TextStyle(fontSize: 8.5)),
        ),
      ],
    );
  }

  static pw.Widget _th(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          color: PdfColors.white,
          fontSize: 8,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  static pw.Widget _td(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 7.5,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
