import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'image_picker_helper.dart';

Future<PickedImageData?> pickImagePlatform() async {
  final file = await FilePicker.pickFile(
    type: FileType.image,
  );
  if (file == null) return null;

  final bytes = await file.readAsBytes();
  if (bytes.isEmpty) return null;

  return PickedImageData(
    bytes: bytes,
    name: file.name,
  );
}

Future<Uint8List?> transcodeToPngFallbackPlatform(Uint8List bytes) async {
  return null;
}
