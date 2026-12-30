import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/carpet_config.dart';
import '../../models/carpet_pattern_result.dart';
import '../shade_family_analyzer.dart';

/// Exports detailed Color, Yarn, and Shade-Family Analysis Reports in
/// PDF, standalone RTL/LTR HTML, JSON, and Excel-ready CSV formats.
class ReportExporter {
  static Uint8List exportJsonReport(CarpetPatternResult result) {
    final base = Map<String, dynamic>.from(result.report.toJson());
    final shades = ShadeFamilyAnalyzer.analyze(result.report.colors);

    List<Map<String, dynamic>> encodeShades(List<ShadeFamilyEntry> entries) {
      return entries
          .map(
            (e) => {
              'familyFa': e.familyNameFa,
              'familyEn': e.familyNameEn,
              'shadeFa': e.shadeNameFa,
              'shadeEn': e.shadeNameEn,
              'hex':
                  '#${((e.argb >> 16) & 0xFF).toRadixString(16).padLeft(2, '0')}${((e.argb >> 8) & 0xFF).toRadixString(16).padLeft(2, '0')}${(e.argb & 0xFF).toRadixString(16).padLeft(2, '0')}'.toUpperCase(),
              'knotCount': e.knotCount,
              'percentage': double.parse(e.percentage.toStringAsFixed(2)),
            },
          )
          .toList();
    }

    base['shadeFamilies'] = {
      'totalDetectedShades': shades.totalDetectedShades,
      'main7Shade': encodeShades(shades.mainEntries),
      'secondary3ShadeAndSkin': encodeShades(shades.secondaryEntries),
      'singleColors': encodeShades(shades.singleEntries),
      'newColors': encodeShades(shades.newEntries),
    };

    const encoder = JsonEncoder.withIndent('  ');
    final jsonString = encoder.convert(base);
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

    // Append Shade Families section
    final shades = ShadeFamilyAnalyzer.analyze(result.report.colors);
    sb.writeln();
    sb.writeln('ShadeCategory,Family_FA,Family_EN,Shade_FA,Shade_EN,Hex,PhysicalKnots,SharePercent');
    void writeEntries(String cat, List<ShadeFamilyEntry> list) {
      for (final e in list) {
        final hex =
            '#${((e.argb >> 16) & 0xFF).toRadixString(16).padLeft(2, '0')}${((e.argb >> 8) & 0xFF).toRadixString(16).padLeft(2, '0')}${(e.argb & 0xFF).toRadixString(16).padLeft(2, '0')}'
                .toUpperCase();
        sb.writeln(
          '$cat,"${e.familyNameFa}","${e.familyNameEn}","${e.shadeNameFa}","${e.shadeNameEn}",$hex,${e.knotCount},${e.percentage.toStringAsFixed(2)}',
        );
      }
    }

    writeEntries('Main_7Shade', shades.mainEntries);
    writeEntries('Secondary_3Shade_And_Skin', shades.secondaryEntries);
    writeEntries('Single_Color', shades.singleEntries);
    writeEntries('New_Color', shades.newEntries);

    return Uint8List.fromList(utf8.encode(sb.toString()));
  }

  /// Exports a standalone printable HTML report with full Persian/RTL & multilingual
  /// UTF-8 rendering, embedded pattern preview, KPIs, yarn BOM table, and Shade Families.
  static Uint8List exportHtmlReport(
    CarpetPatternResult result, {
    String languageCode = 'fa',
  }) {
    final report = result.report;
    final cfg = report.config;
    final shades = ShadeFamilyAnalyzer.analyze(report.colors);
    final isRtl = languageCode == 'fa' || languageCode == 'ar';
    final dir = isRtl ? 'rtl' : 'ltr';
    final previewB64 = base64Encode(result.quantizedPreviewPng);

    String esc(String s) => const HtmlEscape().convert(s);
    String fmtWeight(double g) =>
        g >= 1000 ? '${(g / 1000).toStringAsFixed(2)} kg' : '${g.toStringAsFixed(0)} g';
    String hexOf(int argb) =>
        '#${((argb >> 16) & 0xFF).toRadixString(16).padLeft(2, '0')}${((argb >> 8) & 0xFF).toRadixString(16).padLeft(2, '0')}${(argb & 0xFF).toRadixString(16).padLeft(2, '0')}'
            .toUpperCase();

    final title = isRtl
        ? 'گزارش جامع تحلیل رنگ و نخ — دارنگار'
        : 'DarNegar — Carpet Color & Yarn Analysis Report';

    String buildShadeRows(List<ShadeFamilyEntry> entries) {
      if (entries.isEmpty) {
        return '<div class="empty">${isRtl ? 'هیچ رنگی در این گروه شناسایی نشد' : 'No colors detected in this category'}</div>';
      }
      final b = StringBuffer();
      for (final e in entries) {
        final hex = hexOf(e.argb);
        b.writeln('''
          <div class="shade-row">
            <span class="swatch" style="background:$hex"></span>
            <span class="shade-name">${esc(e.localizedLabel(languageCode))}</span>
            <span class="shade-meta">${e.percentage.toStringAsFixed(1)}% (${e.knotCount})</span>
          </div>
        ''');
      }
      return b.toString();
    }

    final yarnRows = StringBuffer();
    for (final c in report.colors) {
      yarnRows.writeln('''
        <tr>
          <td><span class="swatch" style="background:${c.hex}"></span></td>
          <td><strong>${c.yarnCode}</strong></td>
          <td>${esc(c.dyeMatch.localizedName(languageCode))}</td>
          <td dir="ltr">${c.hex}<br><small>${c.r}, ${c.g}, ${c.b}</small></td>
          <td dir="ltr"><small>${c.cmyk.formatted}<br>${c.lab.formatted}</small></td>
          <td>${c.physicalKnotCount}</td>
          <td><strong>${c.percentage.toStringAsFixed(1)}%</strong></td>
          <td>${fmtWeight(c.estimatedWeightGrams)}<br><small>${c.estimatedLengthMeters.toStringAsFixed(0)} m</small></td>
        </tr>
      ''');
    }

    final html = '''<!DOCTYPE html>
<html lang="$languageCode" dir="$dir">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>${esc(title)}</title>
  <style>
    body { font-family: 'Vazirmatn', 'Segoe UI', Tahoma, sans-serif; background: #f8f5ef; color: #1b2430; margin: 0; padding: 24px; }
    .page { max-width: 980px; margin: 0 auto; background: #fff; border-radius: 14px; padding: 28px; box-shadow: 0 4px 20px rgba(0,0,0,0.08); }
    .header { background: linear-gradient(135deg, #1b365d, #9e2a2b); color: #fff; padding: 20px 24px; border-radius: 10px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; }
    .header h1 { margin: 0; font-size: 20px; }
    .header p { margin: 4px 0 0; opacity: 0.88; font-size: 13px; }
    .top-grid { display: grid; grid-template-columns: 200px 1fr; gap: 20px; margin-top: 20px; align-items: start; }
    @media (max-width: 680px) { .top-grid { grid-template-columns: 1fr; } }
    .preview-box { background: #f4efe6; border: 1px solid #dfd7c8; border-radius: 10px; padding: 10px; text-align: center; }
    .preview-box img { max-width: 100%; max-height: 240px; image-rendering: pixelated; border: 1px solid #ccc; }
    .kpis { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 10px; }
    .kpi { background: #faf8f4; border: 1px solid #e6dfd2; border-radius: 8px; padding: 10px 12px; }
    .kpi-label { font-size: 11px; color: #5c6573; }
    .kpi-val { font-size: 15px; font-weight: 800; color: #1b365d; margin-top: 3px; }
    h2 { margin: 26px 0 10px; font-size: 16px; color: #1b365d; border-bottom: 2px solid #e6dfd2; padding-bottom: 6px; }
    table { width: 100%; border-collapse: collapse; font-size: 12.5px; }
    th { background: #1b365d; color: #fff; padding: 8px 6px; text-align: start; }
    td { border-bottom: 1px solid #ebe6dc; padding: 7px 6px; vertical-align: middle; }
    tr:nth-child(even) td { background: #fcfbf9; }
    .swatch { display: inline-block; width: 22px; height: 22px; border-radius: 5px; border: 1px solid rgba(0,0,0,0.28); vertical-align: middle; }
    .shade-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 12px; }
    .shade-card { background: #faf8f4; border: 1px solid #e6dfd2; border-radius: 10px; padding: 12px; }
    .shade-card h3 { margin: 0 0 8px; font-size: 13px; color: #9e2a2b; }
    .shade-row { display: flex; align-items: center; gap: 8px; padding: 4px 0; border-bottom: 1px dashed #e5dfd3; font-size: 12px; }
    .shade-name { flex: 1; font-weight: 600; }
    .shade-meta { color: #5c6573; font-size: 11px; }
    .empty { font-size: 12px; color: #7a828e; font-style: italic; }
    .footer { margin-top: 24px; text-align: center; font-size: 11.5px; color: #6e7785; }
    @media print { body { background: #fff; padding: 0; } .page { box-shadow: none; padding: 0; } }
  </style>
</head>
<body>
  <div class="page">
    <div class="header">
      <div>
        <h1>${esc(title)}</h1>
        <p>${esc(report.sourceName)} &bull; ${cfg.deviceType.name} &bull; ${report.generatedAt.toIso8601String().substring(0, 10)}</p>
      </div>
      <div><strong>${report.gridWidth} &times; ${report.gridHeight}</strong> (${report.activeColorCount} yarns)</div>
    </div>

    <div class="top-grid">
      <div class="preview-box">
        <img src="data:image/png;base64,$previewB64" alt="Carpet Pattern" />
      </div>
      <div class="kpis">
        <div class="kpi"><div class="kpi-label">${isRtl ? 'ابعاد فیزیکی فرش' : 'Physical Size'}</div><div class="kpi-val">${cfg.widthCm.toStringAsFixed(1)} &times; ${cfg.heightCm.toStringAsFixed(1)} cm</div></div>
        <div class="kpi"><div class="kpi-label">${isRtl ? 'تعداد کل گره‌ها' : 'Total Physical Knots'}</div><div class="kpi-val">${report.totalPhysicalKnots}</div></div>
        <div class="kpi"><div class="kpi-label">${isRtl ? 'وزن تقریبی نخ' : 'Est. Yarn Weight'}</div><div class="kpi-val">${fmtWeight(report.totalEstimatedWeightGrams)}</div></div>
        <div class="kpi"><div class="kpi-label">${isRtl ? 'متراژ تقریبی نخ' : 'Est. Yarn Length'}</div><div class="kpi-val">${report.totalEstimatedLengthMeters.toStringAsFixed(0)} m</div></div>
        <div class="kpi"><div class="kpi-label">${isRtl ? 'تعادل دمای رنگ' : 'Warm / Cool / Neutral'}</div><div class="kpi-val">${report.warmPercentage.toStringAsFixed(0)}% / ${report.coolPercentage.toStringAsFixed(0)}% / ${report.neutralPercentage.toStringAsFixed(0)}%</div></div>
        <div class="kpi"><div class="kpi-label">${isRtl ? 'هارمونی و پیچیدگی' : 'Harmony & Complexity'}</div><div class="kpi-val">${report.harmonyType.name} (${report.weaveComplexityScore.toStringAsFixed(0)}/100)</div></div>
      </div>
    </div>

    <h2>${isRtl ? 'جدول تفکیک رنگ نخ‌ها' : 'Yarn Color Palette Breakdown'}</h2>
    <table>
      <thead>
        <tr>
          <th></th>
          <th>${isRtl ? 'کد نخ' : 'Code'}</th>
          <th>${isRtl ? 'نزدیک‌ترین رنگ فرشی' : 'Closest Carpet Dye'}</th>
          <th>HEX / RGB</th>
          <th>CMYK / LAB</th>
          <th>${isRtl ? 'گره' : 'Knots'}</th>
          <th>${isRtl ? 'درصد' : 'Share'}</th>
          <th>${isRtl ? 'مصرف نخ' : 'Est. Yarn'}</th>
        </tr>
      </thead>
      <tbody>
        $yarnRows
      </tbody>
    </table>

    <h2>${isRtl ? 'گروه‌بندی طیف‌های رنگ (شامل رنگ‌های پوست)' : 'Shade Families Breakdown (incl. Skin Tones)'}</h2>
    <div class="shade-grid">
      <div class="shade-card"><h3>${isRtl ? 'رنگ‌های اصلی (۷ طیف)' : 'Main Colors (7 Shades)'} (${shades.mainEntries.length})</h3>${buildShadeRows(shades.mainEntries)}</div>
      <div class="shade-card"><h3>${isRtl ? 'رنگ‌های ثانویه و پوست (۳ طیف)' : 'Secondary & Skin Tones (3 Shades)'} (${shades.secondaryEntries.length})</h3>${buildShadeRows(shades.secondaryEntries)}</div>
      <div class="shade-card"><h3>${isRtl ? 'رنگ‌های تکی' : 'Single Colors'} (${shades.singleEntries.length})</h3>${buildShadeRows(shades.singleEntries)}</div>
      <div class="shade-card"><h3>${isRtl ? 'رنگ‌های جدید' : 'Detected New Colors'} (${shades.newEntries.length})</h3>${buildShadeRows(shades.newEntries)}</div>
    </div>

    <div class="footer">Generated by دارنگار (DarNegar Carpet Studio)</div>
  </div>
</body>
</html>
''';
    return Uint8List.fromList(utf8.encode(html));
  }

  static Future<Uint8List> exportPdfReport(CarpetPatternResult result) async {
    final report = result.report;
    final cfg = report.config;
    final shades = ShadeFamilyAnalyzer.analyze(report.colors);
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
          return 'Tableau / Hand-Knotted | ${cfg.rajCount} Raj (knots / 7 cm)';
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

    final allShadeRows = <(String, ShadeFamilyEntry)>[
      for (final e in shades.mainEntries) ('Main (7-Shade)', e),
      for (final e in shades.secondaryEntries) ('Secondary / Skin (3-Shade)', e),
      for (final e in shades.singleEntries) ('Single Color', e),
      for (final e in shades.newEntries) ('New Color', e),
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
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

          if (allShadeRows.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Text(
              'Shade Families Breakdown (Main 7-Shade, Secondary & Skin Tones, Single)',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: headerColor,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: {
                0: const pw.FixedColumnWidth(26),
                1: const pw.FlexColumnWidth(1.6),
                2: const pw.FlexColumnWidth(2.0),
                3: const pw.FixedColumnWidth(46),
                4: const pw.FixedColumnWidth(62),
              },
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: headerColor),
                  children: [
                    _th(''),
                    _th('Category'),
                    _th('Shade Family'),
                    _th('Share'),
                    _th('Knots'),
                  ],
                ),
                for (final row in allShadeRows)
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Container(
                          width: 14,
                          height: 14,
                          decoration: pw.BoxDecoration(
                            color: PdfColor.fromInt(row.$2.argb),
                            border: pw.Border.all(color: PdfColors.grey600, width: 0.5),
                            borderRadius: pw.BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      _td(row.$1),
                      _td(row.$2.localizedLabel('en'), bold: true),
                      _td('${row.$2.percentage.toStringAsFixed(1)}%'),
                      _td('${row.$2.knotCount}'),
                    ],
                  ),
              ],
            ),
          ],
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