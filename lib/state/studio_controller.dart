import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../core/utils/file_exporter.dart';
import '../models/carpet_config.dart';
import '../models/carpet_pattern_result.dart';
import '../services/carpet_processor.dart';
import '../services/exporters/bmp_8bit_encoder.dart';
import '../services/exporters/grid_png_encoder.dart';
import '../services/exporters/report_exporter.dart';
import '../services/exporters/svg_tufting_exporter.dart';
import '../services/exporters/weave_map_exporter.dart';
import '../services/sample_pattern_generator.dart';

enum CanvasViewMode {
  quantized,
  compare,
  original,
}

enum ExportFormatType {
  bmp8Bit,
  loomCsv,
  weaveRleTxt,
  gridPng,
  tuftingSvg,
  pdfReport,
  jsonReport,
  csvReport,
}

class InspectedKnot {
  const InspectedKnot({
    required this.rowFromBottom,
    required this.colFromLeft,
    required this.paletteIndex,
  });

  final int rowFromBottom;
  final int colFromLeft;
  final int paletteIndex;
}

class StudioController extends ChangeNotifier {
  Uint8List? _sourceBytes;
  String _sourceName = '';
  int _sourceWidth = 0;
  int _sourceHeight = 0;

  CarpetConfig _config = const CarpetConfig();
  CarpetPatternResult? _result;
  Uint8List? _isolatedPreviewPng;
  int? _isolatedPaletteIndex;

  CanvasViewMode _viewMode = CanvasViewMode.quantized;
  bool _showKnotGrid = false;
  double _compareSplit = 0.5;
  InspectedKnot? _inspectedKnot;

  bool _isProcessing = false;
  String? _errorMessage;

  Uint8List? get sourceBytes => _sourceBytes;
  String get sourceName => _sourceName;
  bool get hasImage => _sourceBytes != null;
  CarpetConfig get config => _config;
  CarpetPatternResult? get result => _result;
  int? get isolatedPaletteIndex => _isolatedPaletteIndex;
  CanvasViewMode get viewMode => _viewMode;
  bool get showKnotGrid => _showKnotGrid;
  double get compareSplit => _compareSplit;
  InspectedKnot? get inspectedKnot => _inspectedKnot;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;

  Uint8List? get activeQuantizedPreviewPng {
    if (_result == null) return null;
    if (_isolatedPaletteIndex != null && _isolatedPreviewPng != null) {
      return _isolatedPreviewPng;
    }
    return _result!.quantizedPreviewPng;
  }

  Future<bool> pickImageFromDevice() async {
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.image,
        withData: true,
      );
      if (picked == null || picked.files.isEmpty) return false;
      final file = picked.files.first;
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) return false;

      await loadImageBytes(bytes: bytes, fileName: file.name);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> loadSamplePattern() async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    final sampleBytes = kIsWeb
        ? SamplePatternGenerator.generatePersianMedallionPng()
        : await compute(_generateSampleIsolate, null);

    await loadImageBytes(
      bytes: sampleBytes,
      fileName: 'persian_medallion_sample.png',
    );
  }

  static Uint8List _generateSampleIsolate(void _) {
    return SamplePatternGenerator.generatePersianMedallionPng();
  }

  Future<void> loadImageBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    _isProcessing = true;
    _errorMessage = null;
    _isolatedPaletteIndex = null;
    _isolatedPreviewPng = null;
    _inspectedKnot = null;
    notifyListeners();

    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        _errorMessage = 'invalid_image';
        _isProcessing = false;
        notifyListeners();
        return;
      }

      _sourceBytes = bytes;
      _sourceName = fileName;
      _sourceWidth = decoded.width;
      _sourceHeight = decoded.height;

      if (_config.lockAspectRatio && _sourceWidth > 0 && _sourceHeight > 0) {
        final aspect = _sourceHeight / _sourceWidth;
        final newHeight = (_config.widthCm * aspect).clamp(15.0, 600.0);
        _config = _config.copyWith(
          heightCm: double.parse(newHeight.toStringAsFixed(1)),
        );
      }

      await processCurrentImage();
    } catch (e) {
      _errorMessage = e.toString();
      _isProcessing = false;
      notifyListeners();
    }
  }

  void updateConfig(CarpetConfig nextConfig, {bool autoProcess = false}) {
    var adjusted = nextConfig;
    if (adjusted.lockAspectRatio && _sourceWidth > 0 && _sourceHeight > 0) {
      final aspect = _sourceHeight / _sourceWidth;
      if ((adjusted.widthCm - _config.widthCm).abs() > 0.01) {
        final h = (adjusted.widthCm * aspect).clamp(15.0, 600.0);
        adjusted = adjusted.copyWith(
          heightCm: double.parse(h.toStringAsFixed(1)),
        );
      } else if ((adjusted.heightCm - _config.heightCm).abs() > 0.01) {
        final w = (adjusted.heightCm / aspect).clamp(15.0, 600.0);
        adjusted = adjusted.copyWith(
          widthCm: double.parse(w.toStringAsFixed(1)),
        );
      }
    }
    _config = adjusted;
    notifyListeners();
    if (autoProcess && _sourceBytes != null) {
      processCurrentImage();
    }
  }

  void resetConfig() {
    _config = const CarpetConfig();
    if (_sourceWidth > 0 && _sourceHeight > 0) {
      final aspect = _sourceHeight / _sourceWidth;
      final h = (_config.widthCm * aspect).clamp(15.0, 600.0);
      _config = _config.copyWith(heightCm: double.parse(h.toStringAsFixed(1)));
    }
    notifyListeners();
    if (_sourceBytes != null) {
      processCurrentImage();
    }
  }

  Future<void> processCurrentImage() async {
    final bytes = _sourceBytes;
    if (bytes == null) return;

    _isProcessing = true;
    _errorMessage = null;
    _isolatedPaletteIndex = null;
    _isolatedPreviewPng = null;
    _inspectedKnot = null;
    notifyListeners();

    try {
      final req = CarpetProcessRequest(
        imageBytes: bytes,
        sourceName: _sourceName,
        config: _config,
      );
      final processed = kIsWeb
          ? CarpetProcessor.process(req)
          : await compute(CarpetProcessor.process, req);

      _result = processed;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void setViewMode(CanvasViewMode mode) {
    if (_viewMode == mode) return;
    _viewMode = mode;
    notifyListeners();
  }

  void setShowKnotGrid(bool value) {
    if (_showKnotGrid == value) return;
    _showKnotGrid = value;
    notifyListeners();
  }

  void setCompareSplit(double value) {
    _compareSplit = value.clamp(0.05, 0.95);
    notifyListeners();
  }

  void inspectKnotAtNormalized(double nx, double ny) {
    final res = _result;
    if (res == null) return;
    final col = (nx * res.gridWidth).floor().clamp(0, res.gridWidth - 1);
    final rowTop = (ny * res.gridHeight).floor().clamp(0, res.gridHeight - 1);
    final pIdx = res.indexAt(col, rowTop);
    _inspectedKnot = InspectedKnot(
      rowFromBottom: res.gridHeight - rowTop,
      colFromLeft: col + 1,
      paletteIndex: pIdx,
    );
    notifyListeners();
  }

  void toggleIsolateColor(int paletteIndex) {
    final res = _result;
    if (res == null) return;
    if (_isolatedPaletteIndex == paletteIndex) {
      clearIsolation();
      return;
    }
    _isolatedPaletteIndex = paletteIndex;
    _isolatedPreviewPng = CarpetProcessor.renderQuantizedPreviewPng(
      indices: res.indices,
      paletteArgb: res.paletteArgb,
      gridWidth: res.gridWidth,
      gridHeight: res.gridHeight,
      isolatedPaletteIndex: paletteIndex,
    );
    notifyListeners();
  }

  void clearIsolation() {
    if (_isolatedPaletteIndex == null) return;
    _isolatedPaletteIndex = null;
    _isolatedPreviewPng = null;
    notifyListeners();
  }

  void updateYarnColor(int paletteIndex, int newArgb) {
    final res = _result;
    if (res == null ||
        paletteIndex < 0 ||
        paletteIndex >= res.paletteArgb.length) {
      return;
    }
    final nextPalette = List<int>.from(res.paletteArgb);
    nextPalette[paletteIndex] = newArgb;
    _result = CarpetProcessor.rebuildWithUpdatedPalette(
      current: res,
      updatedPaletteArgb: nextPalette,
    );
    if (_isolatedPaletteIndex != null) {
      _isolatedPreviewPng = CarpetProcessor.renderQuantizedPreviewPng(
        indices: _result!.indices,
        paletteArgb: _result!.paletteArgb,
        gridWidth: _result!.gridWidth,
        gridHeight: _result!.gridHeight,
        isolatedPaletteIndex: _isolatedPaletteIndex,
      );
    }
    notifyListeners();
  }

  String _baseFileStem() {
    final cleaned = _sourceName
        .replaceAll(RegExp(r'\.[^.]+$'), '')
        .replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    return cleaned.isEmpty ? 'darnegar_carpet' : 'darnegar_$cleaned';
  }

  Future<ExportOutcome> exportFile(ExportFormatType format) async {
    final res = _result;
    if (res == null) {
      return const ExportOutcome(saved: false);
    }

    final stem = _baseFileStem();
    late Uint8List bytes;
    late String fileName;
    late String mimeType;

    switch (format) {
      case ExportFormatType.bmp8Bit:
        bytes = Bmp8BitEncoder.encode(res);
        fileName = '${stem}_jacquard_8bit.bmp';
        mimeType = 'image/bmp';
      case ExportFormatType.loomCsv:
        bytes = WeaveMapExporter.exportLoomCsv(res);
        fileName = '${stem}_loom_matrix.csv';
        mimeType = 'text/csv';
      case ExportFormatType.weaveRleTxt:
        bytes = WeaveMapExporter.exportHandKnottedRleTxt(res);
        fileName = '${stem}_weave_codes_rle.txt';
        mimeType = 'text/plain';
      case ExportFormatType.gridPng:
        bytes = GridPngEncoder.encode(res);
        fileName = '${stem}_knot_grid.png';
        mimeType = 'image/png';
      case ExportFormatType.tuftingSvg:
        bytes = SvgTuftingExporter.encode(res);
        fileName = '${stem}_tufting_layers.svg';
        mimeType = 'image/svg+xml';
      case ExportFormatType.pdfReport:
        bytes = await ReportExporter.exportPdfReport(res);
        fileName = '${stem}_color_report.pdf';
        mimeType = 'application/pdf';
      case ExportFormatType.jsonReport:
        bytes = ReportExporter.exportJsonReport(res);
        fileName = '${stem}_analysis.json';
        mimeType = 'application/json';
      case ExportFormatType.csvReport:
        bytes = ReportExporter.exportCsvReport(res);
        fileName = '${stem}_yarn_bom.csv';
        mimeType = 'text/csv';
    }

    return PlatformFileExporter.saveBytes(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }
}
