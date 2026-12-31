import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../core/utils/file_exporter.dart';
import '../core/utils/image_picker_helper.dart';
import '../models/carpet_config.dart';
import '../models/carpet_pattern_result.dart';
import '../models/grid_style_config.dart';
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
  gridJpg,
  tuftingSvg,
  pdfReport,
  htmlReport,
  jsonReport,
  csvReport,
}

class InspectedKnot {
  const InspectedKnot({
    required this.rowFromBottom,
    required this.colFromLeft,
    required this.rowFromTop,
    required this.colZeroBased,
    required this.paletteIndex,
  });

  final int rowFromBottom;
  final int colFromLeft;
  final int rowFromTop;
  final int colZeroBased;
  final int paletteIndex;
}

class StudioController extends ChangeNotifier {
  static const int _maxUndoHistory = 40;

  Uint8List? _originalUncroppedBytes;
  Uint8List? _sourceBytes;
  String _sourceName = '';
  int _sourceWidth = 0;
  int _sourceHeight = 0;
  bool _isCropped = false;

  CarpetConfig _config = const CarpetConfig();
  CarpetPatternResult? _result;
  Uint8List? _isolatedPreviewPng;
  int? _isolatedPaletteIndex;

  CanvasViewMode _viewMode = CanvasViewMode.quantized;
  bool _showKnotGrid = false;
  GridStyleConfig _gridStyle = const GridStyleConfig();
  DimensionUnit _dimensionUnit = DimensionUnit.cm;
  double _compareSplit = 0.5;
  InspectedKnot? _inspectedKnot;

  // Per-knot paint editor state
  bool _isKnotEditorMode = false;
  bool _isEyedropperActive = false;
  int _selectedBrushIndex = 0;
  final List<Uint8List> _undoStack = [];
  final List<Uint8List> _redoStack = [];
  bool _strokeInProgress = false;

  bool _isProcessing = false;
  String? _errorMessage;

  Uint8List? get sourceBytes => _sourceBytes;
  Uint8List? get originalUncroppedBytes => _originalUncroppedBytes;
  String get sourceName => _sourceName;
  int get sourceWidth => _sourceWidth;
  int get sourceHeight => _sourceHeight;
  bool get hasImage => _sourceBytes != null;
  bool get isCropped => _isCropped;
  CarpetConfig get config => _config;
  CarpetPatternResult? get result => _result;
  int? get isolatedPaletteIndex => _isolatedPaletteIndex;
  CanvasViewMode get viewMode => _viewMode;
  bool get showKnotGrid => _showKnotGrid;
  GridStyleConfig get gridStyle => _gridStyle;
  DimensionUnit get dimensionUnit => _dimensionUnit;
  double get compareSplit => _compareSplit;
  InspectedKnot? get inspectedKnot => _inspectedKnot;

  bool get isKnotEditorMode => _isKnotEditorMode;
  bool get isEyedropperActive => _isEyedropperActive;
  int get selectedBrushIndex => _selectedBrushIndex;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Uint8List? get activeQuantizedPreviewPng {
    if (_result == null) return null;
    if (_isolatedPaletteIndex != null && _isolatedPreviewPng != null) {
      return _isolatedPreviewPng;
    }
    return _result!.quantizedPreviewPng;
  }

  Future<bool> pickImageFromDevice() async {
    try {
      final picked = await PlatformImagePicker.pickImage();
      if (picked == null || picked.bytes.isEmpty) return false;

      await loadImageBytes(bytes: picked.bytes, fileName: picked.name);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> loadSamplePattern([
    SamplePatternType type = SamplePatternType.persianMedallion,
  ]) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    final spec = SamplePatternGenerator.specFor(type);
    final sampleBytes = kIsWeb
        ? SamplePatternGenerator.generatePng(type)
        : await compute(_generateSampleIsolate, type);

    await loadImageBytes(
      bytes: sampleBytes,
      fileName: spec.fileName,
    );
  }

  static Uint8List _generateSampleIsolate(SamplePatternType type) {
    return SamplePatternGenerator.generatePng(type);
  }

  Future<void> loadImageBytes({
    required Uint8List bytes,
    required String fileName,
    bool preserveOriginalUncropped = false,
  }) async {
    _isProcessing = true;
    _errorMessage = null;
    _isolatedPaletteIndex = null;
    _isolatedPreviewPng = null;
    _inspectedKnot = null;
    _undoStack.clear();
    _redoStack.clear();
    notifyListeners();

    try {
      var effectiveBytes = bytes;
      var decoded = img.decodeImage(effectiveBytes);
      if (decoded == null) {
        final transcoded =
            await PlatformImagePicker.transcodeToPngFallback(bytes);
        if (transcoded != null && transcoded.isNotEmpty) {
          effectiveBytes = transcoded;
          decoded = img.decodeImage(effectiveBytes);
        }
      }
      if (decoded == null) {
        _errorMessage = 'invalid_image';
        _isProcessing = false;
        notifyListeners();
        return;
      }

      if (!preserveOriginalUncropped) {
        _originalUncroppedBytes = effectiveBytes;
        _isCropped = false;
      }
      _sourceBytes = effectiveBytes;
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

  /// Crops the current source image using normalized [0..1] coordinates and reprocesses.
  Future<void> cropCurrentImage(Rect normalizedRect) async {
    final baseBytes = _sourceBytes;
    if (baseBytes == null) return;

    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final decoded = img.decodeImage(baseBytes);
      if (decoded == null) {
        _isProcessing = false;
        notifyListeners();
        return;
      }

      final x = (normalizedRect.left.clamp(0.0, 0.98) * decoded.width).round();
      final y = (normalizedRect.top.clamp(0.0, 0.98) * decoded.height).round();
      final w = math.max(
        16,
        (normalizedRect.width.clamp(0.02, 1.0) * decoded.width).round(),
      );
      final h = math.max(
        16,
        (normalizedRect.height.clamp(0.02, 1.0) * decoded.height).round(),
      );
      final safeW = math.min(w, decoded.width - x);
      final safeH = math.min(h, decoded.height - y);

      final cropped = img.copyCrop(
        decoded,
        x: x,
        y: y,
        width: safeW,
        height: safeH,
      );
      final croppedBytes = Uint8List.fromList(img.encodePng(cropped));
      _isCropped = true;

      await loadImageBytes(
        bytes: croppedBytes,
        fileName: _sourceName,
        preserveOriginalUncropped: true,
      );
    } catch (e) {
      _errorMessage = e.toString();
      _isProcessing = false;
      notifyListeners();
    }
  }

  /// Restores the original uncropped source image and clears manual knot edits.
  Future<void> resetToOriginalImage() async {
    final original = _originalUncroppedBytes;
    if (original == null) return;
    _isCropped = false;
    await loadImageBytes(
      bytes: original,
      fileName: _sourceName,
      preserveOriginalUncropped: false,
    );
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
    _undoStack.clear();
    _redoStack.clear();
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
      if (_selectedBrushIndex >= processed.paletteArgb.length) {
        _selectedBrushIndex = 0;
      }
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
    if (mode != CanvasViewMode.quantized && _isKnotEditorMode) {
      _isKnotEditorMode = false;
    }
    notifyListeners();
  }

  void setShowKnotGrid(bool value) {
    if (_showKnotGrid == value) return;
    _showKnotGrid = value;
    notifyListeners();
  }

  void updateGridStyle(GridStyleConfig nextStyle) {
    _gridStyle = nextStyle;
    notifyListeners();
  }

  void setDimensionUnit(DimensionUnit unit) {
    if (_dimensionUnit == unit) return;
    _dimensionUnit = unit;
    notifyListeners();
  }

  void setCompareSplit(double value) {
    _compareSplit = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  // --- Per-Knot Paint Editor ---

  void setKnotEditorMode(bool enabled) {
    if (_isKnotEditorMode == enabled) return;
    _isKnotEditorMode = enabled;
    if (enabled) {
      _viewMode = CanvasViewMode.quantized;
      _showKnotGrid = true;
      _isolatedPaletteIndex = null;
      _isolatedPreviewPng = null;
    } else {
      _isEyedropperActive = false;
    }
    notifyListeners();
  }

  void setEyedropperActive(bool active) {
    if (_isEyedropperActive == active) return;
    _isEyedropperActive = active;
    notifyListeners();
  }

  void selectBrushPaletteIndex(int index) {
    final res = _result;
    if (res == null || index < 0 || index >= res.paletteArgb.length) return;
    _selectedBrushIndex = index;
    _isEyedropperActive = false;
    notifyListeners();
  }

  void addCustomYarnColor(int argb) {
    final res = _result;
    if (res == null) return;
    final existingIdx = res.paletteArgb.indexOf(argb);
    if (existingIdx != -1) {
      _selectedBrushIndex = existingIdx;
      _isEyedropperActive = false;
      notifyListeners();
      return;
    }
    if (res.paletteArgb.length >= 32) return;

    final updatedPalette = [...res.paletteArgb, argb];
    _result = CarpetProcessor.rebuildWithUpdatedPalette(
      current: res,
      updatedPaletteArgb: updatedPalette,
    );
    _selectedBrushIndex = updatedPalette.length - 1;
    _isEyedropperActive = false;
    notifyListeners();
  }

  void beginPaintStroke() {
    final res = _result;
    if (res == null || !_isKnotEditorMode || _isEyedropperActive) return;
    _pushUndoSnapshot(res.indices);
    _strokeInProgress = true;
  }

  void endPaintStroke() {
    if (!_strokeInProgress) return;
    _strokeInProgress = false;
    _refreshReportAfterKnotEdits();
  }

  void paintOrInspectAtNormalized(
    double nx,
    double ny, {
    bool isDrag = false,
  }) {
    final res = _result;
    if (res == null) return;

    final col = (nx * res.gridWidth).floor().clamp(0, res.gridWidth - 1);
    final rowTop = (ny * res.gridHeight).floor().clamp(0, res.gridHeight - 1);

    if (!_isKnotEditorMode) {
      final pIdx = res.indexAt(col, rowTop);
      _inspectedKnot = InspectedKnot(
        rowFromBottom: res.gridHeight - rowTop,
        colFromLeft: col + 1,
        rowFromTop: rowTop,
        colZeroBased: col,
        paletteIndex: pIdx,
      );
      notifyListeners();
      return;
    }

    if (_isEyedropperActive) {
      final pickedIdx = res.indexAt(col, rowTop);
      _selectedBrushIndex = pickedIdx;
      _isEyedropperActive = false;
      _inspectedKnot = InspectedKnot(
        rowFromBottom: res.gridHeight - rowTop,
        colFromLeft: col + 1,
        rowFromTop: rowTop,
        colZeroBased: col,
        paletteIndex: pickedIdx,
      );
      notifyListeners();
      return;
    }

    final offset = rowTop * res.gridWidth + col;
    if (res.indices[offset] == _selectedBrushIndex) {
      _inspectedKnot = InspectedKnot(
        rowFromBottom: res.gridHeight - rowTop,
        colFromLeft: col + 1,
        rowFromTop: rowTop,
        colZeroBased: col,
        paletteIndex: _selectedBrushIndex,
      );
      notifyListeners();
      return;
    }

    if (!_strokeInProgress) {
      _pushUndoSnapshot(res.indices);
    }

    final nextIndices = Uint8List.fromList(res.indices);
    nextIndices[offset] = _selectedBrushIndex;

    final previewPng = CarpetProcessor.renderQuantizedPreviewPng(
      indices: nextIndices,
      paletteArgb: res.paletteArgb,
      gridWidth: res.gridWidth,
      gridHeight: res.gridHeight,
    );

    final nextReport = isDrag
        ? res.report
        : CarpetProcessor.buildColorAnalysisReport(
            sourceName: res.report.sourceName,
            sourceWidth: res.report.sourceWidth,
            sourceHeight: res.report.sourceHeight,
            config: res.report.config,
            gridWidth: res.gridWidth,
            gridHeight: res.gridHeight,
            indices: nextIndices,
            paletteArgb: res.paletteArgb,
          );

    _result = CarpetPatternResult(
      gridWidth: res.gridWidth,
      gridHeight: res.gridHeight,
      indices: nextIndices,
      paletteArgb: res.paletteArgb,
      quantizedPreviewPng: previewPng,
      originalPreviewPng: res.originalPreviewPng,
      report: nextReport,
    );
    _inspectedKnot = InspectedKnot(
      rowFromBottom: res.gridHeight - rowTop,
      colFromLeft: col + 1,
      rowFromTop: rowTop,
      colZeroBased: col,
      paletteIndex: _selectedBrushIndex,
    );
    notifyListeners();
  }

  void _refreshReportAfterKnotEdits() {
    final res = _result;
    if (res == null) return;
    final nextReport = CarpetProcessor.buildColorAnalysisReport(
      sourceName: res.report.sourceName,
      sourceWidth: res.report.sourceWidth,
      sourceHeight: res.report.sourceHeight,
      config: res.report.config,
      gridWidth: res.gridWidth,
      gridHeight: res.gridHeight,
      indices: res.indices,
      paletteArgb: res.paletteArgb,
    );
    _result = CarpetPatternResult(
      gridWidth: res.gridWidth,
      gridHeight: res.gridHeight,
      indices: res.indices,
      paletteArgb: res.paletteArgb,
      quantizedPreviewPng: res.quantizedPreviewPng,
      originalPreviewPng: res.originalPreviewPng,
      report: nextReport,
    );
    notifyListeners();
  }

  void _pushUndoSnapshot(Uint8List indices) {
    _undoStack.add(Uint8List.fromList(indices));
    if (_undoStack.length > _maxUndoHistory) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void undoKnotEdit() {
    final res = _result;
    if (res == null || _undoStack.isEmpty) return;
    _redoStack.add(Uint8List.fromList(res.indices));
    final prevIndices = _undoStack.removeLast();
    _applyEditedIndices(prevIndices);
  }

  void redoKnotEdit() {
    final res = _result;
    if (res == null || _redoStack.isEmpty) return;
    _undoStack.add(Uint8List.fromList(res.indices));
    final nextIndices = _redoStack.removeLast();
    _applyEditedIndices(nextIndices);
  }

  void _applyEditedIndices(Uint8List nextIndices) {
    final res = _result;
    if (res == null) return;
    final previewPng = CarpetProcessor.renderQuantizedPreviewPng(
      indices: nextIndices,
      paletteArgb: res.paletteArgb,
      gridWidth: res.gridWidth,
      gridHeight: res.gridHeight,
    );
    final nextReport = CarpetProcessor.buildColorAnalysisReport(
      sourceName: res.report.sourceName,
      sourceWidth: res.report.sourceWidth,
      sourceHeight: res.report.sourceHeight,
      config: res.report.config,
      gridWidth: res.gridWidth,
      gridHeight: res.gridHeight,
      indices: nextIndices,
      paletteArgb: res.paletteArgb,
    );
    _result = CarpetPatternResult(
      gridWidth: res.gridWidth,
      gridHeight: res.gridHeight,
      indices: nextIndices,
      paletteArgb: res.paletteArgb,
      quantizedPreviewPng: previewPng,
      originalPreviewPng: res.originalPreviewPng,
      report: nextReport,
    );
    notifyListeners();
  }

  void inspectKnotAtNormalized(double nx, double ny) {
    paintOrInspectAtNormalized(nx, ny);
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

  Future<ExportOutcome> exportFile(
    ExportFormatType format, {
    String languageCode = 'fa',
  }) async {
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
        bytes = GridPngEncoder.encode(res, style: _gridStyle);
        fileName = '${stem}_knot_grid.png';
        mimeType = 'image/png';
      case ExportFormatType.gridJpg:
        bytes = GridPngEncoder.encodeJpg(res, style: _gridStyle);
        fileName = '${stem}_knot_grid.jpg';
        mimeType = 'image/jpeg';
      case ExportFormatType.tuftingSvg:
        bytes = SvgTuftingExporter.encode(res);
        fileName = '${stem}_tufting_layers.svg';
        mimeType = 'image/svg+xml';
      case ExportFormatType.pdfReport:
        bytes = await ReportExporter.exportPdfReport(res);
        fileName = '${stem}_color_report.pdf';
        mimeType = 'application/pdf';
      case ExportFormatType.htmlReport:
        bytes = ReportExporter.exportHtmlReport(
          res,
          languageCode: languageCode,
        );
        fileName = '${stem}_color_report.html';
        mimeType = 'text/html';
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
