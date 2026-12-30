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
  final savedUri = await FilePicker.saveFile(
    dialogTitle: dialogTitle ?? fileName,
    fileName: fileName,
    bytes: bytes,
    mimeType: mimeType,
  );
  if (savedUri == null) {
    return const ExportOutcome(saved: false);
  }
  final location = savedUri.scheme == 'file'
      ? savedUri.toFilePath()
      : savedUri.toString();
  return ExportOutcome(saved: true, savedLocation: location);
}

Future<String> getFallbackExportsDir() async {
  final dir = await getApplicationDocumentsDirectory();
  return dir.path;
}