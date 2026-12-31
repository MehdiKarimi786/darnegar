import 'dart:typed_data';

import 'image_picker_helper_io.dart'
    if (dart.library.js_interop) 'image_picker_helper_web.dart'
    as impl;

class PickedImageData {
  const PickedImageData({
    required this.bytes,
    required this.name,
  });

  final Uint8List bytes;
  final String name;
}

class PlatformImagePicker {
  static Future<PickedImageData?> pickImage() {
    return impl.pickImagePlatform();
  }

  /// Optional platform-native fallback that converts browser-supported formats
  /// (e.g. HEIC/AVIF/WebP variants) to PNG bytes when pure-Dart decoding fails.
  static Future<Uint8List?> transcodeToPngFallback(Uint8List bytes) {
    return impl.transcodeToPngFallbackPlatform(bytes);
  }
}
