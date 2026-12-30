import 'dart:typed_data';

import '../../models/carpet_pattern_result.dart';

/// Encodes a [CarpetPatternResult] as a true 8-bit indexed uncompressed Windows BMP
/// (BITMAPFILEHEADER + BITMAPINFOHEADER + 256-entry BGRA palette + 4-byte-padded bottom-up rows).
///
/// This exact format (1 pixel = 1 knot, indexed palette) is the industry standard accepted by
/// Van de Wiele, Schönherr, NedGraphics, Booria, and TexGen Jacquard carpet loom systems.
class Bmp8BitEncoder {
  static Uint8List encode(CarpetPatternResult result) {
    final width = result.gridWidth;
    final height = result.gridHeight;
    final palette = result.paletteArgb;
    final indices = result.indices;

    // Each scanline must be padded to a multiple of 4 bytes.
    final rowStride = (width + 3) & ~3;
    final pixelDataSize = rowStride * height;

    const fileHeaderSize = 14;
    const infoHeaderSize = 40;
    const paletteEntries = 256;
    const paletteSize = paletteEntries * 4;
    const pixelDataOffset = fileHeaderSize + infoHeaderSize + paletteSize; // 1078
    final fileSize = pixelDataOffset + pixelDataSize;

    final buffer = Uint8List(fileSize);
    final bd = ByteData.sublistView(buffer);

    // Physical pixels-per-meter based on carpet dimensions
    final cfg = result.report.config;
    final xPpm = cfg.widthCm > 0 ? (width / (cfg.widthCm / 100.0)).round() : 2835;
    final yPpm = cfg.heightCm > 0 ? (height / (cfg.heightCm / 100.0)).round() : 2835;

    // --- BITMAPFILEHEADER (14 bytes) ---
    buffer[0] = 0x42; // 'B'
    buffer[1] = 0x4D; // 'M'
    bd.setUint32(2, fileSize, Endian.little);
    bd.setUint16(6, 0, Endian.little);
    bd.setUint16(8, 0, Endian.little);
    bd.setUint32(10, pixelDataOffset, Endian.little);

    // --- BITMAPINFOHEADER (40 bytes) ---
    bd.setUint32(14, infoHeaderSize, Endian.little); // biSize
    bd.setInt32(18, width, Endian.little); // biWidth
    bd.setInt32(22, height, Endian.little); // biHeight (>0 = bottom-up)
    bd.setUint16(26, 1, Endian.little); // biPlanes
    bd.setUint16(28, 8, Endian.little); // biBitCount = 8-bit indexed
    bd.setUint32(30, 0, Endian.little); // biCompression = BI_RGB (uncompressed)
    bd.setUint32(34, pixelDataSize, Endian.little); // biSizeImage
    bd.setInt32(38, xPpm, Endian.little); // biXPelsPerMeter
    bd.setInt32(42, yPpm, Endian.little); // biYPelsPerMeter
    bd.setUint32(46, palette.length.clamp(1, 256), Endian.little); // biClrUsed
    bd.setUint32(50, palette.length.clamp(1, 256), Endian.little); // biClrImportant

    // --- RGBQUAD Color Table (256 * 4 bytes: B, G, R, 0) ---
    var offset = fileHeaderSize + infoHeaderSize;
    for (var i = 0; i < paletteEntries; i++) {
      if (i < palette.length) {
        final argb = palette[i];
        buffer[offset] = argb & 0xFF; // Blue
        buffer[offset + 1] = (argb >> 8) & 0xFF; // Green
        buffer[offset + 2] = (argb >> 16) & 0xFF; // Red
        buffer[offset + 3] = 0x00; // Reserved
      }
      offset += 4;
    }

    // --- Pixel Index Data (bottom-up scanlines: bottom row of carpet first!) ---
    for (var bmpRow = 0; bmpRow < height; bmpRow++) {
      final srcRow = height - 1 - bmpRow;
      final dstStart = pixelDataOffset + bmpRow * rowStride;
      final srcStart = srcRow * width;
      for (var x = 0; x < width; x++) {
        buffer[dstStart + x] = indices[srcStart + x];
      }
    }

    return buffer;
  }
}
