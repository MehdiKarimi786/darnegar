import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'file_exporter.dart';

Future<ExportOutcome> saveBytesPlatform({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
  String? dialogTitle,
}) async {
  // On Android/iOS FilePicker.saveFile writes bytes directly when provided.
  // On Windows/macOS/Linux it returns the destination file path.
  if (Platform.isAndroid || Platform.isIOS) {
    final result = await FilePicker.platform.saveFile(
      dialogTitle: dialogTitle ?? fileName,
      fileName: fileName,
      bytes: bytes,
    );
    if (result == null) {
      // Fallback to application documents directory if picker cancelled/unsupported
      return const ExportOutcome(saved: false);
    }
    return ExportOutcome(saved: true, savedLocation: result);
  }

  final outputPath = await FilePicker.platform.saveFile(
    dialogTitle: dialogTitle ?? fileName,
    fileName: fileName,
  );
  if (outputPath == null || outputPath.isEmpty) {
    return const ExportOutcome(saved: false);
  }

  final file = File(outputPath);
  await file.writeAsBytes(bytes, flush: true);
  return ExportOutcome(saved: true, savedLocation: file.path);
}

Future<String> getFallbackExportsDir() async {
  final dir = await getApplicationDocumentsDirectory();
  return dir.path;
}
