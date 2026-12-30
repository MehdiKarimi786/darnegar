import 'dart:typed_data';

import 'file_exporter_io.dart' if (dart.library.js_interop) 'file_exporter_web.dart'
    as impl;

class ExportOutcome {
  const ExportOutcome({
    required this.saved,
    this.savedLocation,
  });

  final bool saved;
  final String? savedLocation;
}

class PlatformFileExporter {
  static Future<ExportOutcome> saveBytes({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? dialogTitle,
  }) {
    return impl.saveBytesPlatform(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
      dialogTitle: dialogTitle,
    );
  }
}
