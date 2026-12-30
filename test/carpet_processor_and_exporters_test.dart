import 'dart:convert';
import 'dart:typed_data';

import 'package:darnegar/models/carpet_config.dart';
import 'package:darnegar/services/carpet_processor.dart';
import 'package:darnegar/services/exporters/bmp_8bit_encoder.dart';
import 'package:darnegar/services/exporters/grid_png_encoder.dart';
import 'package:darnegar/services/exporters/report_exporter.dart';
import 'package:darnegar/services/exporters/svg_tufting_exporter.dart';
import 'package:darnegar/services/exporters/weave_map_exporter.dart';
import 'package:darnegar/services/sample_pattern_generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Uint8List samplePng;

  setUpAll(() {
    samplePng = SamplePatternGenerator.generatePersianMedallionPng(
      width: 120,
      height: 160,
    );
  });

  group('CarpetProcessor & Exporters', () {
    test('processes image into quantized carpet pattern and full color report', () {
      const config = CarpetConfig(
        deviceType: CarpetDeviceType.machineLoom,
        widthCm: 50,
        heightCm: 70,
        reedShaneh: 700,
        pickTarakom: 2100,
        colorCount: 8,
        maxWorkingGridSide: 120,
      );

      final result = CarpetProcessor.process(
        CarpetProcessRequest(
          imageBytes: samplePng,
          sourceName: 'sample.png',
          config: config,
        ),
      );

      expect(result.gridWidth, config.effectiveGridWidth);
      expect(result.gridHeight, config.effectiveGridHeight);
      expect(result.indices.length, result.gridWidth * result.gridHeight);
      expect(result.paletteArgb.length, lessThanOrEqualTo(8));
      expect(result.paletteArgb.length, greaterThanOrEqualTo(2));

      final report = result.report;
      final sumPct = report.colors.fold<double>(0, (s, c) => s + c.percentage);
      expect(sumPct, closeTo(100.0, 0.2));
      expect(
        report.warmPercentage + report.coolPercentage + report.neutralPercentage,
        closeTo(100.0, 0.2),
      );
      expect(report.totalEstimatedWeightGrams, greaterThan(0));
      expect(report.totalEstimatedLengthMeters, greaterThan(0));
    });

    test('encodes specification-compliant 8-bit indexed uncompressed BMP', () {
      const config = CarpetConfig(
        deviceType: CarpetDeviceType.machineLoom,
        widthCm: 30,
        heightCm: 40,
        reedShaneh: 500,
        pickTarakom: 1500,
        colorCount: 6,
        maxWorkingGridSide: 61, // Odd width tests 4-byte row padding!
      );

      final result = CarpetProcessor.process(
        CarpetProcessRequest(
          imageBytes: samplePng,
          sourceName: 'pad_test.png',
          config: config,
        ),
      );

      final bmp = Bmp8BitEncoder.encode(result);
      final bd = ByteData.sublistView(bmp);

      // 'BM' signature
      expect(bmp[0], 0x42);
      expect(bmp[1], 0x4D);
      // File size matches buffer length
      expect(bd.getUint32(2, Endian.little), bmp.length);
      // Pixel data offset = 14 + 40 + 1024 = 1078
      expect(bd.getUint32(10, Endian.little), 1078);
      // Width & Height
      expect(bd.getInt32(18, Endian.little), result.gridWidth);
      expect(bd.getInt32(22, Endian.little), result.gridHeight);
      // 8 bits per pixel, uncompressed BI_RGB (0)
      expect(bd.getUint16(28, Endian.little), 8);
      expect(bd.getUint32(30, Endian.little), 0);

      // Verify 4-byte padded image size
      final expectedStride = (result.gridWidth + 3) & ~3;
      expect(
        bd.getUint32(34, Endian.little),
        expectedStride * result.gridHeight,
      );
      expect(bmp.length, 1078 + expectedStride * result.gridHeight);
    });

    test('exports RLE weave TXT, Loom CSV, Grid PNG, Tufting SVG, and PDF/JSON/CSV reports', () async {
      const config = CarpetConfig(
        deviceType: CarpetDeviceType.handKnotted,
        widthCm: 35,
        heightCm: 45,
        rajCount: 40,
        colorCount: 6,
        maxWorkingGridSide: 64,
      );

      final result = CarpetProcessor.process(
        CarpetProcessRequest(
          imageBytes: samplePng,
          sourceName: 'hand_knot.png',
          config: config,
        ),
      );

      // RLE TXT
      final rleText = utf8.decode(WeaveMapExporter.exportHandKnottedRleTxt(result));
      expect(rleText, contains('DARNEGAR'));
      expect(rleText, contains('Raj 001:'));

      // Loom CSV
      final loomCsv = utf8.decode(WeaveMapExporter.exportLoomCsv(result));
      expect(loomCsv, contains('Row_Raj,K1'));

      // Grid PNG
      final gridPng = GridPngEncoder.encode(result);
      expect(gridPng.length, greaterThan(100));
      expect(gridPng[0], 0x89); // PNG magic signature
      expect(gridPng[1], 0x50); // 'P'

      // Tufting SVG
      final svg = utf8.decode(SvgTuftingExporter.encode(result));
      expect(svg, contains('<svg'));
      expect(svg, contains('id="yarn_C01"'));

      // JSON Report
      final jsonStr = utf8.decode(ReportExporter.exportJsonReport(result));
      final parsed = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(parsed['application'], contains('DarNegar'));
      expect((parsed['yarnColors'] as List).length, result.paletteArgb.length);

      // CSV Report
      final csvReport = utf8.decode(ReportExporter.exportCsvReport(result));
      expect(csvReport, contains('YarnCode,Hex,R,G,B,CMYK,CIE_LAB'));

      // PDF Report
      final pdfBytes = await ReportExporter.exportPdfReport(result);
      expect(pdfBytes.length, greaterThan(500));
      expect(utf8.decode(pdfBytes.sublist(0, 4)), '%PDF');
    });
  });
}
