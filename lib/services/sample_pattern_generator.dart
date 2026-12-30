import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

enum SamplePatternType {
  persianMedallion,
  floralVase,
  mountainSunset,
  gardenKheshti,
  tribalGabbeh,
  portraitTableau,
}

class SamplePatternSpec {
  const SamplePatternSpec({
    required this.type,
    required this.fileName,
    required this.titleFa,
    required this.titleEn,
    required this.subtitleFa,
    required this.subtitleEn,
    required this.accentColors,
    this.width = 360,
    this.height = 500,
  });

  final SamplePatternType type;
  final String fileName;
  final String titleFa;
  final String titleEn;
  final String subtitleFa;
  final String subtitleEn;
  final List<int> accentColors;
  final int width;
  final int height;

  String localizedTitle(String langCode) =>
      (langCode == 'fa' || langCode == 'ar') ? titleFa : titleEn;

  String localizedSubtitle(String langCode) =>
      (langCode == 'fa' || langCode == 'ar') ? subtitleFa : subtitleEn;
}

/// Generates 6 procedural Persian carpet & tableau-rug sample artworks in memory
/// so users can immediately test quantization, knot editing, cropping, and color reports.
class SamplePatternGenerator {
  static const List<SamplePatternSpec> catalog = [
    SamplePatternSpec(
      type: SamplePatternType.persianMedallion,
      fileName: 'persian_medallion_lachak_toranj.png',
      titleFa: 'لچک و ترنج کلاسیک',
      titleEn: 'Persian Medallion (Lachak o Toranj)',
      subtitleFa: 'طرح اصیل فرش لاکی، سرمه‌ای، زعفرانی و فیروزه‌ای',
      subtitleEn: 'Classic crimson field with navy medallion & saffron borders',
      accentColors: [0xFFA22226, 0xFF182A4A, 0xFFD29C2E, 0xFF268B9C, 0xFFF1E7D2],
      width: 360,
      height: 520,
    ),
    SamplePatternSpec(
      type: SamplePatternType.floralVase,
      fileName: 'tableau_floral_vase.png',
      titleFa: 'تابلوفرش گلدان گل',
      titleEn: 'Floral Vase Tableau Rug',
      subtitleFa: 'گلدان فیروزه‌ای با رزهای لاکی و قاب محرابی کرم',
      subtitleEn: 'Ornate turquoise vase with crimson roses in arched alcove',
      accentColors: [0xFF268B9C, 0xFFB8293D, 0xFF2E6F4E, 0xFFEADBC2, 0xFFD49A3A],
      width: 360,
      height: 480,
    ),
    SamplePatternSpec(
      type: SamplePatternType.mountainSunset,
      fileName: 'tableau_mountain_sunset.png',
      titleFa: 'تابلوفرش غروب کوهستان',
      titleEn: 'Mountain Sunset Landscape Tableau',
      subtitleFa: 'منظره غروب طلایی، کوه‌های لاجوردی و انعکاس دریاچه',
      subtitleEn: 'Golden sunset sky, indigo peaks, pines & turquoise lake',
      accentColors: [0xFFE86F2C, 0xFFF2B644, 0xFF293B6B, 0xFF1E6E78, 0xFF254D32],
      width: 480,
      height: 340,
    ),
    SamplePatternSpec(
      type: SamplePatternType.gardenKheshti,
      fileName: 'persian_garden_kheshti.png',
      titleFa: 'فرش خشتی باغ ایرانی',
      titleEn: 'Persian Garden (Kheshti Panels)',
      subtitleFa: 'قاب‌های خشتی منظم با درخت سرو، حوض فیروزه‌ای و گل',
      subtitleEn: 'Compartmentalized garden tiles with cypress trees & floral motifs',
      accentColors: [0xFF1E5945, 0xFF268B9C, 0xFF9E262B, 0xFFE9DEC8, 0xFFC8922D],
      width: 360,
      height: 480,
    ),
    SamplePatternSpec(
      type: SamplePatternType.tribalGabbeh,
      fileName: 'tribal_gabbeh_qashqai.png',
      titleFa: 'گبه هندسی عشایری',
      titleEn: 'Tribal Gabbeh Geometric',
      subtitleFa: 'لوزی‌های پلکانی قشقایی با رنگ‌های گرم روناسی و زعفرانی',
      subtitleEn: 'Bold Qashqai stepped diamonds in terracotta, saffron & indigo',
      accentColors: [0xFFB84735, 0xFFD99B26, 0xFF1F365C, 0xFFF3E6CE, 0xFF5D3F2A],
      width: 360,
      height: 480,
    ),
    SamplePatternSpec(
      type: SamplePatternType.portraitTableau,
      fileName: 'tableau_warm_portrait.png',
      titleFa: 'تابلوفرش پرتره (طیف‌های پوست)',
      titleEn: 'Artistic Portrait Tableau (Skin Tones)',
      subtitleFa: 'ترکیب‌بندی با طیف‌های گرم پوست برای تست آنالیز طیف رنگ',
      subtitleEn: 'Warm portrait palette ideal for testing skin-tone shade analysis',
      accentColors: [0xFFFAE5D8, 0xFFE0B089, 0xFFBC9868, 0xFF836749, 0xFF8E1F2F],
      width: 360,
      height: 460,
    ),
  ];

  static SamplePatternSpec specFor(SamplePatternType type) {
    return catalog.firstWhere((s) => s.type == type);
  }

  static Uint8List generatePng(
    SamplePatternType type, {
    int? width,
    int? height,
  }) {
    final spec = specFor(type);
    final w = width ?? spec.width;
    final h = height ?? spec.height;
    switch (type) {
      case SamplePatternType.persianMedallion:
        return generatePersianMedallionPng(width: w, height: h);
      case SamplePatternType.floralVase:
        return _generateFloralVasePng(width: w, height: h);
      case SamplePatternType.mountainSunset:
        return _generateMountainSunsetPng(width: w, height: h);
      case SamplePatternType.gardenKheshti:
        return _generateGardenKheshtiPng(width: w, height: h);
      case SamplePatternType.tribalGabbeh:
        return _generateTribalGabbehPng(width: w, height: h);
      case SamplePatternType.portraitTableau:
        return _generatePortraitTableauPng(width: w, height: h);
    }
  }

  static Uint8List generatePersianMedallionPng({
    int width = 360,
    int height = 520,
  }) {
    final image = img.Image(width: width, height: height);

    final navy = img.ColorRgba8(24, 42, 74, 255);
    final crimson = img.ColorRgba8(162, 34, 38, 255);
    final ivory = img.ColorRgba8(241, 231, 210, 255);
    final gold = img.ColorRgba8(210, 156, 46, 255);
    final turquoise = img.ColorRgba8(38, 139, 156, 255);
    final jade = img.ColorRgba8(44, 102, 82, 255);
    final rose = img.ColorRgba8(215, 134, 118, 255);
    final walnut = img.ColorRgba8(84, 52, 36, 255);

    final cx = width / 2.0;
    final cy = height / 2.0;
    final scale = math.min(width, height) / 360.0;

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final bx = math.min(x, width - 1 - x) / scale;
        final by = math.min(y, height - 1 - y) / scale;
        final borderDist = math.min(bx, by);

        img.Color pixel = crimson;

        if (borderDist < 8) {
          pixel = walnut;
        } else if (borderDist < 16) {
          pixel = (((x / scale) ~/ 8 + (y / scale) ~/ 8) % 2 == 0) ? gold : navy;
        } else if (borderDist < 42) {
          pixel = navy;
          final localU = ((x / scale) % 26) - 13.0;
          final localV = ((y / scale) % 26) - 13.0;
          final d = math.sqrt(localU * localU + localV * localV);
          if (d < 4.5) {
            pixel = gold;
          } else if (d < 7.8) {
            pixel = (math.atan2(localV, localU).abs() < 1.2) ? ivory : turquoise;
          } else if (d < 9.5 && (localU.abs() < 3 || localV.abs() < 3)) {
            pixel = rose;
          }
        } else if (borderDist < 49) {
          pixel = ivory;
        } else if (borderDist < 54) {
          pixel = turquoise;
        } else {
          final nx = (x - cx) / (width * 0.34);
          final ny = (y - cy) / (height * 0.36);

          final r = math.sqrt(nx * nx + ny * ny);
          final angle = math.atan2(ny, nx);
          final petalWave =
              0.08 * math.cos(8.0 * angle) + 0.04 * math.cos(16.0 * angle);
          final medallionR = r - petalWave;

          final lx = (bx - 54.0) / 85.0;
          final ly = (by - 54.0) / 95.0;
          final cornerDist = math.sqrt(lx * lx + ly * ly);
          final vineWave = math.sin(nx * 14.0) * math.cos(ny * 18.0);

          if (medallionR < 0.16) {
            pixel = gold;
          } else if (medallionR < 0.34) {
            final star = math.cos(8.0 * angle);
            pixel = star > 0.2 ? ivory : turquoise;
          } else if (medallionR < 0.62) {
            pixel = navy;
            final floral =
                math.sin(medallionR * 32.0) * math.cos(12.0 * angle);
            if (floral > 0.55) {
              pixel = gold;
            } else if (floral < -0.55) {
              pixel = rose;
            }
          } else if (medallionR < 0.68) {
            pixel = ivory;
          } else if (medallionR < 0.72) {
            pixel = gold;
          } else if (nx.abs() < 0.18 && ny.abs() > 0.68 && ny.abs() < 1.02) {
            final px = nx / 0.16;
            final py = (ny.abs() - 0.85) / 0.16;
            final pd = math.sqrt(px * px + py * py);
            if (pd < 0.45) {
              pixel = gold;
            } else if (pd < 0.85) {
              pixel = navy;
            } else if (pd < 1.0) {
              pixel = ivory;
            }
          } else if (cornerDist < 0.82) {
            if (cornerDist < 0.35) {
              pixel = gold;
            } else if (cornerDist < 0.68) {
              pixel = (math.sin(lx * 14) * math.sin(ly * 14) > 0.3)
                  ? ivory
                  : turquoise;
            } else if (cornerDist < 0.76) {
              pixel = navy;
            } else {
              pixel = ivory;
            }
          } else {
            if (vineWave > 0.68) {
              pixel = gold;
            } else if (vineWave < -0.72) {
              pixel = jade;
            } else if (vineWave.abs() < 0.08 && ((x + y) % 12 == 0)) {
              pixel = rose;
            }
          }
        }
        image.setPixel(x, y, pixel);
      }
    }
    return Uint8List.fromList(img.encodePng(image));
  }

  static Uint8List _generateFloralVasePng({
    required int width,
    required int height,
  }) {
    final image = img.Image(width: width, height: height);
    final cream = img.ColorRgba8(242, 232, 212, 255);
    final warmSand = img.ColorRgba8(216, 195, 162, 255);
    final navy = img.ColorRgba8(25, 45, 78, 255);
    final turquoise = img.ColorRgba8(36, 138, 152, 255);
    final lightTurq = img.ColorRgba8(102, 186, 194, 255);
    final gold = img.ColorRgba8(214, 158, 52, 255);
    final walnut = img.ColorRgba8(92, 58, 38, 255);
    final deepLeaf = img.ColorRgba8(38, 96, 66, 255);
    final midLeaf = img.ColorRgba8(84, 146, 88, 255);
    final crimsonRose = img.ColorRgba8(184, 34, 52, 255);
    final pinkPetal = img.ColorRgba8(232, 126, 142, 255);
    final creamPetal = img.ColorRgba8(250, 240, 224, 255);

    for (var y = 0; y < height; y++) {
      final ny = y / height; // 0 top .. 1 bottom
      for (var x = 0; x < width; x++) {
        final nx = x / width; // 0 left .. 1 right
        final dx = nx - 0.5;

        // Decorative mihrab frame
        final edge = math.min(math.min(nx, 1 - nx), math.min(ny, 1 - ny));
        img.Color c = cream;
        if (edge < 0.04) {
          c = walnut;
        } else if (edge < 0.075) {
          c = navy;
        } else if (edge < 0.09) {
          c = gold;
        } else {
          // Pointed Persian arch header
          final archY = 0.14 + 0.18 * math.pow((dx.abs() / 0.42).clamp(0.0, 1.0), 1.4);
          if (ny < archY) {
            c = navy;
            if ((math.sin(nx * 44) * math.cos(ny * 44)) > 0.6) {
              c = gold;
            }
          } else if (ny > 0.80) {
            // Marble table ledge
            c = warmSand;
            if ((ny - 0.80).abs() < 0.015) c = walnut;
          } else {
            // Subtle warm wallpaper glow
            c = (dx.abs() > 0.34) ? warmSand : cream;
          }

          // Ornate Persian Vase (ny in 0.54..0.82)
          if (ny >= 0.53 && ny <= 0.83) {
            final vy = (ny - 0.53) / 0.30; // 0 neck .. 1 base
            final halfW = 0.06 +
                0.13 * math.sin(vy * math.pi * 0.85) +
                (vy < 0.15 ? 0.03 * (1 - vy / 0.15) : 0) +
                (vy > 0.88 ? 0.04 : 0);
            if (dx.abs() <= halfW) {
              final shade = (dx / math.max(0.01, halfW));
              if (shade < -0.35) {
                c = lightTurq;
              } else if (shade > 0.45) {
                c = navy;
              } else {
                c = turquoise;
              }
              if ((vy > 0.35 && vy < 0.44) || (vy > 0.72 && vy < 0.78)) {
                c = ((dx * 40).round() % 2 == 0) ? gold : creamPetal;
              }
            }
          }

          // Stems & Foliage (ny in 0.24..0.55)
          if (ny >= 0.24 && ny <= 0.55 && dx.abs() < 0.32) {
            final leafWave =
                math.sin((nx * 18) + math.cos(ny * 14)) * math.sin(ny * 16);
            final distBouquet = math.sqrt(dx * dx * 2.1 + math.pow(ny - 0.40, 2) * 3.8);
            if (distBouquet < 0.32 && leafWave > 0.12) {
              c = leafWave > 0.5 ? midLeaf : deepLeaf;
            }
          }

          // Blossom cluster (5 roses + gold accents)
          const blooms = [
            (0.50, 0.32, 0.085, 0),
            (0.36, 0.38, 0.070, 1),
            (0.64, 0.37, 0.072, 1),
            (0.42, 0.47, 0.068, 2),
            (0.59, 0.47, 0.066, 0),
            (0.50, 0.22, 0.055, 2),
          ];
          for (final b in blooms) {
            final bx = nx - b.$1;
            final by = (ny - b.$2) * (height / width);
            final d = math.sqrt(bx * bx + by * by);
            final ang = math.atan2(by, bx);
            final r = b.$3 * (1 + 0.14 * math.cos(5 * ang));
            if (d < r) {
              if (d < r * 0.28) {
                c = gold;
              } else if (d < r * 0.65) {
                c = b.$4 == 0
                    ? crimsonRose
                    : b.$4 == 1
                        ? pinkPetal
                        : creamPetal;
              } else {
                c = b.$4 == 0
                    ? pinkPetal
                    : b.$4 == 1
                        ? crimsonRose
                        : gold;
              }
            }
          }
        }
        image.setPixel(x, y, c);
      }
    }
    return Uint8List.fromList(img.encodePng(image));
  }

  static Uint8List _generateMountainSunsetPng({
    required int width,
    required int height,
  }) {
    final image = img.Image(width: width, height: height);

    for (var y = 0; y < height; y++) {
      final ny = y / height;
      for (var x = 0; x < width; x++) {
        final nx = x / width;

        // Sky gradient (deep violet -> crimson -> orange -> saffron gold)
        int r, g, b;
        if (ny < 0.54) {
          final t = ny / 0.54;
          r = (48 + 200 * t).round().clamp(0, 255);
          g = (42 + 135 * math.pow(t, 1.3)).round().clamp(0, 255);
          b = (102 - 42 * t + 30 * math.sin(t * math.pi)).round().clamp(0, 255);

          // Glowing sun disc
          final sx = (nx - 0.52) * (width / height);
          final sy = ny - 0.40;
          final sunD = math.sqrt(sx * sx + sy * sy);
          if (sunD < 0.11) {
            r = 252;
            g = 236;
            b = 170;
          } else if (sunD < 0.18) {
            r = 248;
            g = 192;
            b = 92;
          }
        } else {
          // Lake water reflection
          final t = (ny - 0.54) / 0.46;
          final ripple = math.sin(ny * 120 + math.sin(nx * 24) * 2) * 0.5 + 0.5;
          final sunTrack = math.exp(-math.pow((nx - 0.52) / (0.12 + t * 0.14), 2));
          r = (26 + 215 * sunTrack * (0.6 + 0.4 * ripple)).round().clamp(0, 255);
          g = (96 + 115 * sunTrack * (0.6 + 0.4 * ripple) - 25 * t).round().clamp(0, 255);
          b = (124 - 28 * t + 16 * ripple).round().clamp(0, 255);
        }

        // Far mountain range (indigo-purple)
        final farRidge = 0.42 -
            0.16 * math.exp(-math.pow((nx - 0.25) / 0.18, 2)) -
            0.19 * math.exp(-math.pow((nx - 0.74) / 0.20, 2)) -
            0.06 * math.sin(nx * 19);
        if (ny >= farRidge && ny < 0.56) {
          final snow = (ny - farRidge) < 0.032 && ny < 0.34;
          if (snow) {
            r = 242;
            g = 224;
            b = 204;
          } else {
            r = 56;
            g = 62;
            b = 112;
          }
        }

        // Near mountain range (deep navy-teal)
        final nearRidge = 0.50 -
            0.13 * math.exp(-math.pow((nx - 0.14) / 0.16, 2)) -
            0.14 * math.exp(-math.pow((nx - 0.86) / 0.17, 2)) -
            0.04 * math.cos(nx * 26);
        if (ny >= nearRidge && ny < 0.62) {
          r = 28;
          g = 52;
          b = 76;
        }

        // Foreground pine silhouettes on left & right banks
        final bankY = 0.86 - 0.16 * math.pow((nx - 0.5).abs() * 2, 1.8);
        final pineNoise = 0.04 * (math.sin(nx * 95).abs());
        if (ny >= bankY - pineNoise) {
          r = 24;
          g = 58;
          b = 42;
        }

        image.setPixelRgba(x, y, r, g, b, 255);
      }
    }
    return Uint8List.fromList(img.encodePng(image));
  }

  static Uint8List _generateGardenKheshtiPng({
    required int width,
    required int height,
  }) {
    final image = img.Image(width: width, height: height);
    final cream = img.ColorRgba8(238, 226, 204, 255);
    final crimson = img.ColorRgba8(158, 36, 40, 255);
    final navy = img.ColorRgba8(24, 46, 78, 255);
    final jade = img.ColorRgba8(34, 98, 72, 255);
    final turquoise = img.ColorRgba8(40, 142, 156, 255);
    final gold = img.ColorRgba8(208, 152, 46, 255);
    final walnut = img.ColorRgba8(82, 52, 34, 255);

    const cols = 3;
    const rows = 4;

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final bx = math.min(x, width - 1 - x);
        final by = math.min(y, height - 1 - y);
        final border = math.min(bx, by);
        if (border < 16) {
          image.setPixel(x, y, border < 6 ? walnut : gold);
          continue;
        }

        final innerW = width - 32;
        final innerH = height - 32;
        final ix = x - 16;
        final iy = y - 16;

        final cellW = innerW / cols;
        final cellH = innerH / rows;
        final cIdx = (ix / cellW).floor().clamp(0, cols - 1);
        final rIdx = (iy / cellH).floor().clamp(0, rows - 1);

        final u = (ix - cIdx * cellW) / cellW; // 0..1
        final v = (iy - rIdx * cellH) / cellH; // 0..1
        final edge = math.min(math.min(u, 1 - u), math.min(v, 1 - v));

        img.Color c;
        if (edge < 0.05) {
          c = walnut;
        } else if (edge < 0.09) {
          c = gold;
        } else {
          final tileKind = (cIdx + rIdx) % 3;
          final du = u - 0.5;
          final dv = v - 0.5;
          final dist = math.sqrt(du * du + dv * dv);

          if (tileKind == 0) {
            // Cypress tree tile (سرو)
            c = cream;
            final treeHalfW = 0.24 * (1 - ((0.82 - v).clamp(0.0, 0.7) / 0.7));
            if (v > 0.14 && v < 0.78 && du.abs() < treeHalfW) {
              c = ((du * 25).round() % 2 == 0) ? jade : turquoise;
            } else if (v >= 0.78 && v < 0.88 && du.abs() < 0.05) {
              c = walnut;
            }
          } else if (tileKind == 1) {
            // Floral rosette tile
            c = crimson;
            final ang = math.atan2(dv, du);
            final petal = 0.28 + 0.06 * math.cos(8 * ang);
            if (dist < 0.10) {
              c = gold;
            } else if (dist < petal) {
              c = (math.cos(4 * ang) > 0) ? cream : turquoise;
            }
          } else {
            // Turquoise fountain pool tile
            c = navy;
            if (du.abs() + dv.abs() < 0.34) {
              c = turquoise;
              if (dist < 0.12) c = gold;
            } else if (du.abs() + dv.abs() < 0.39) {
              c = cream;
            }
          }
        }
        image.setPixel(x, y, c);
      }
    }
    return Uint8List.fromList(img.encodePng(image));
  }

  static Uint8List _generateTribalGabbehPng({
    required int width,
    required int height,
  }) {
    final image = img.Image(width: width, height: height);
    final terracotta = img.ColorRgba8(182, 70, 50, 255);
    final saffron = img.ColorRgba8(218, 158, 42, 255);
    final indigo = img.ColorRgba8(28, 52, 92, 255);
    final ivory = img.ColorRgba8(242, 230, 206, 255);
    final walnut = img.ColorRgba8(90, 58, 40, 255);
    final turquoise = img.ColorRgba8(48, 140, 148, 255);

    for (var y = 0; y < height; y++) {
      final ny = y / height;
      for (var x = 0; x < width; x++) {
        final nx = x / width;
        final dx = (nx - 0.5).abs();
        final edge = math.min(math.min(nx, 1 - nx), math.min(ny, 1 - ny));

        img.Color c = terracotta;
        if (edge < 0.04) {
          c = walnut;
        } else if (edge < 0.09) {
          // Sawtooth tribal border
          final tooth = ((nx * 24 + ny * 32).floor() % 2 == 0);
          c = tooth ? ivory : indigo;
        } else {
          // Three stacked stepped Qashqai diamonds
          final bandY = ((ny - 0.10) / 0.80 * 3.0);
          final localY = (bandY - bandY.floor() - 0.5).abs();
          // Quantize coordinates for authentic stepped tribal edges
          final qx = (dx * 14).floor() / 14.0;
          final qy = (localY * 10).floor() / 10.0;
          final diamond = qx * 1.45 + qy * 0.95;

          if (diamond < 0.14) {
            c = saffron;
          } else if (diamond < 0.28) {
            c = turquoise;
          } else if (diamond < 0.42) {
            c = indigo;
          } else if (diamond < 0.50) {
            c = ivory;
          } else {
            // Warm horizontal abrash wool stripes in field
            final stripe = ((ny * 22).floor() % 4 == 0);
            c = stripe ? saffron : terracotta;
          }
        }
        image.setPixel(x, y, c);
      }
    }
    return Uint8List.fromList(img.encodePng(image));
  }

  static Uint8List _generatePortraitTableauPng({
    required int width,
    required int height,
  }) {
    final image = img.Image(width: width, height: height);
    final frameWalnut = img.ColorRgba8(74, 46, 30, 255);
    final frameGold = img.ColorRgba8(208, 158, 56, 255);
    final bgEmerald = img.ColorRgba8(28, 76, 68, 255);
    final bgDark = img.ColorRgba8(20, 42, 48, 255);
    final crimsonShawl = img.ColorRgba8(152, 30, 44, 255);
    final burgundyFold = img.ColorRgba8(96, 18, 32, 255);

    // 4 realistic skin tone shading levels matching ShadeFamilyAnalyzer
    final skinHighlight = img.ColorRgba8(250, 229, 216, 255); // پوست روشن
    final skinMid = img.ColorRgba8(224, 176, 137, 255); // پوست گندمی
    final skinShadow = img.ColorRgba8(188, 152, 104, 255); // پوست سبزه
    final skinDeep = img.ColorRgba8(131, 103, 73, 255); // پوست تیره
    final hairDark = img.ColorRgba8(42, 28, 24, 255);
    final lipRose = img.ColorRgba8(192, 82, 86, 255);

    for (var y = 0; y < height; y++) {
      final ny = y / height;
      for (var x = 0; x < width; x++) {
        final nx = x / width;
        final edge = math.min(math.min(nx, 1 - nx), math.min(ny, 1 - ny));
        if (edge < 0.045) {
          image.setPixel(x, y, frameWalnut);
          continue;
        }
        if (edge < 0.068) {
          image.setPixel(x, y, frameGold);
          continue;
        }

        final dx = nx - 0.5;
        final bgDist = math.sqrt(dx * dx + math.pow(ny - 0.45, 2));
        img.Color c = bgDist < 0.36 ? bgEmerald : bgDark;

        // Draped crimson Persian shawl / shoulders
        final shoulderY = 0.66 + 0.45 * dx * dx;
        if (ny >= shoulderY) {
          c = (math.sin(nx * 24 + ny * 10) > 0.2) ? crimsonShawl : burgundyFold;
          if ((ny - shoulderY) < 0.03) c = frameGold;
        }

        // Hair / headscarf arch behind face
        final headDx = (nx - 0.5) / 0.25;
        final headDy = (ny - 0.42) / 0.26;
        if (headDx * headDx + headDy * headDy < 1.18 && ny < 0.69) {
          c = hairDark;
        }

        // Neck (warm shadow skin tones)
        if (ny >= 0.56 && ny <= 0.70 && dx.abs() < 0.085) {
          c = dx < -0.02 ? skinMid : (dx > 0.03 ? skinDeep : skinShadow);
        }

        // Face oval with gentle 3D directional lighting (left highlight -> right shadow)
        final fx = (nx - 0.5) / 0.175;
        final fy = (ny - 0.42) / 0.19;
        final fDist = fx * fx + fy * fy;
        if (fDist <= 1.0) {
          // Soft directional light from top-left
          final light = -fx * 0.55 - fy * 0.35 + (1 - fDist) * 0.35;
          if (light > 0.32) {
            c = skinHighlight;
          } else if (light > 0.02) {
            c = skinMid;
          } else if (light > -0.28) {
            c = skinShadow;
          } else {
            c = skinDeep;
          }

          // Stylized serene eyes, brows, and lips
          final leftEye =
              math.pow((nx - 0.435) / 0.032, 2) + math.pow((ny - 0.39) / 0.013, 2);
          final rightEye =
              math.pow((nx - 0.565) / 0.032, 2) + math.pow((ny - 0.39) / 0.013, 2);
          if (leftEye < 1.0 || rightEye < 1.0) {
            c = hairDark;
          }
          // Arched eyebrows
          if ((ny - (0.355 + 0.018 * math.pow((nx - 0.435) / 0.04, 2))).abs() < 0.008 &&
              (nx - 0.435).abs() < 0.042) {
            c = hairDark;
          }
          if ((ny - (0.355 + 0.018 * math.pow((nx - 0.565) / 0.04, 2))).abs() < 0.008 &&
              (nx - 0.565).abs() < 0.042) {
            c = hairDark;
          }
          // Lips
          final mouth =
              math.pow((nx - 0.50) / 0.045, 2) + math.pow((ny - 0.51) / 0.016, 2);
          if (mouth < 1.0) {
            c = lipRose;
          }
        }

        image.setPixel(x, y, c);
      }
    }
    return Uint8List.fromList(img.encodePng(image));
  }
}