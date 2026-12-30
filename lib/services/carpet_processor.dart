import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../models/carpet_color_info.dart';
import '../models/carpet_config.dart';
import '../models/carpet_pattern_result.dart';
import '../models/color_analysis_report.dart';
import 'color_science.dart';

class CarpetProcessRequest {
  const CarpetProcessRequest({
    required this.imageBytes,
    required this.sourceName,
    required this.config,
  });

  final Uint8List imageBytes;
  final String sourceName;
  final CarpetConfig config;
}

class CarpetProcessor {
  static const List<List<int>> _bayer4x4 = [
    [0, 8, 2, 10],
    [12, 4, 14, 6],
    [3, 11, 1, 9],
    [15, 7, 13, 5],
  ];

  /// Full image -> quantized carpet pattern + color analysis pipeline.
  /// Designed to be pure Dart so it can run inside `compute()` on native platforms.
  static CarpetPatternResult process(CarpetProcessRequest request) {
    final decoded = img.decodeImage(request.imageBytes);
    if (decoded == null) {
      throw const FormatException('Unable to decode image bytes.');
    }

    final sourceWidth = decoded.width;
    final sourceHeight = decoded.height;
    final config = request.config;
    final gridWidth = config.effectiveGridWidth;
    final gridHeight = config.effectiveGridHeight;

    // Resize source image to exact carpet weave grid dimensions
    final resized = img.copyResize(
      decoded,
      width: gridWidth,
      height: gridHeight,
      interpolation: img.Interpolation.average,
    );

    // Build original preview (matching aspect of grid, crisp up to 720px max side)
    final originalPreviewPng = _encodePreview(decoded, maxSide: 720);

    // Extract RGB arrays for fast processing
    final pixelCount = gridWidth * gridHeight;
    final rgbPixels = Uint8List(pixelCount * 3);
    var p = 0;
    for (var y = 0; y < gridHeight; y++) {
      for (var x = 0; x < gridWidth; x++) {
        final px = resized.getPixel(x, y);
        rgbPixels[p] = px.r.toInt().clamp(0, 255);
        rgbPixels[p + 1] = px.g.toInt().clamp(0, 255);
        rgbPixels[p + 2] = px.b.toInt().clamp(0, 255);
        p += 3;
      }
    }

    // 1. Extract K representative yarn colors using K-Means++ in CIE LAB space
    var paletteArgb = _extractPaletteKMeansLab(
      rgbPixels: rgbPixels,
      pixelCount: pixelCount,
      k: config.colorCount.clamp(2, 32),
    );

    // Optional snapping to authentic traditional Persian carpet dyes
    if (config.snapToPersianPalette) {
      paletteArgb = _snapPaletteToPersianDyes(paletteArgb);
    }

    // 2. Map every knot to its optimal yarn color with optional dithering
    var indices = _quantizeGrid(
      rgbPixels: rgbPixels,
      width: gridWidth,
      height: gridHeight,
      paletteArgb: paletteArgb,
      ditheringMode: config.ditheringMode,
    );

    // 3. Optional loom despeckle cleanup (removes isolated single-knot flecks)
    if (config.despeckleEnabled && gridWidth >= 3 && gridHeight >= 3) {
      indices = _despeckleGrid(indices, gridWidth, gridHeight);
    }

    // 4. Sort palette by descending knot dominance so C01 is the dominant background yarn
    final sorted = _sortPaletteByDominance(indices, paletteArgb);
    indices = sorted.indices;
    paletteArgb = sorted.paletteArgb;

    // 5. Render preview PNG and compile comprehensive Color Analysis Report
    final quantizedPreviewPng = renderQuantizedPreviewPng(
      indices: indices,
      paletteArgb: paletteArgb,
      gridWidth: gridWidth,
      gridHeight: gridHeight,
    );

    final report = buildColorAnalysisReport(
      sourceName: request.sourceName,
      sourceWidth: sourceWidth,
      sourceHeight: sourceHeight,
      config: config,
      gridWidth: gridWidth,
      gridHeight: gridHeight,
      indices: indices,
      paletteArgb: paletteArgb,
    );

    return CarpetPatternResult(
      gridWidth: gridWidth,
      gridHeight: gridHeight,
      indices: indices,
      paletteArgb: paletteArgb,
      quantizedPreviewPng: quantizedPreviewPng,
      originalPreviewPng: originalPreviewPng,
      report: report,
    );
  }

  /// Fast rebuild when a designer tweaks a single yarn color in the palette.
  static CarpetPatternResult rebuildWithUpdatedPalette({
    required CarpetPatternResult current,
    required List<int> updatedPaletteArgb,
  }) {
    final quantizedPreviewPng = renderQuantizedPreviewPng(
      indices: current.indices,
      paletteArgb: updatedPaletteArgb,
      gridWidth: current.gridWidth,
      gridHeight: current.gridHeight,
    );

    final report = buildColorAnalysisReport(
      sourceName: current.report.sourceName,
      sourceWidth: current.report.sourceWidth,
      sourceHeight: current.report.sourceHeight,
      config: current.report.config,
      gridWidth: current.gridWidth,
      gridHeight: current.gridHeight,
      indices: current.indices,
      paletteArgb: updatedPaletteArgb,
    );

    return CarpetPatternResult(
      gridWidth: current.gridWidth,
      gridHeight: current.gridHeight,
      indices: current.indices,
      paletteArgb: updatedPaletteArgb,
      quantizedPreviewPng: quantizedPreviewPng,
      originalPreviewPng: current.originalPreviewPng,
      report: report,
    );
  }

  static Uint8List renderQuantizedPreviewPng({
    required Uint8List indices,
    required List<int> paletteArgb,
    required int gridWidth,
    required int gridHeight,
    int? isolatedPaletteIndex,
  }) {
    final out = img.Image(width: gridWidth, height: gridHeight);
    var idx = 0;
    for (var y = 0; y < gridHeight; y++) {
      for (var x = 0; x < gridWidth; x++) {
        final pIdx = indices[idx++];
        final argb = paletteArgb[pIdx];
        final r = (argb >> 16) & 0xFF;
        final g = (argb >> 8) & 0xFF;
        final b = argb & 0xFF;
        if (isolatedPaletteIndex != null && pIdx != isolatedPaletteIndex) {
          // Desaturate and fade non-selected yarn knots for clear color isolation
          final gray = ((r * 0.299 + g * 0.587 + b * 0.114) * 0.35 + 150)
              .round()
              .clamp(0, 255);
          out.setPixelRgba(x, y, gray, gray, gray, 255);
        } else {
          out.setPixelRgba(x, y, r, g, b, 255);
        }
      }
    }
    return Uint8List.fromList(img.encodePng(out));
  }

  static Uint8List _encodePreview(img.Image source, {required int maxSide}) {
    img.Image preview = source;
    final longest = math.max(source.width, source.height);
    if (longest > maxSide) {
      final scale = maxSide / longest;
      preview = img.copyResize(
        source,
        width: math.max(1, (source.width * scale).round()),
        height: math.max(1, (source.height * scale).round()),
        interpolation: img.Interpolation.linear,
      );
    }
    return Uint8List.fromList(img.encodePng(preview));
  }

  static List<int> _extractPaletteKMeansLab({
    required Uint8List rgbPixels,
    required int pixelCount,
    required int k,
  }) {
    // Sample pixels deterministically (up to 12,000 samples)
    final step = math.max(1, (pixelCount / 12000).floor());
    final sampleRgb = <int>[];
    final sampleLabs = <LabColor>[];

    for (var i = 0; i < pixelCount; i += step) {
      final base = i * 3;
      final r = rgbPixels[base];
      final g = rgbPixels[base + 1];
      final b = rgbPixels[base + 2];
      sampleRgb.add(ColorScience.argbFromRgb(r, g, b));
      sampleLabs.add(ColorScience.rgbToLab(r, g, b));
    }

    final n = sampleLabs.length;
    if (n == 0) {
      return [0xFF1B365D];
    }

    final actualK = math.min(k, n);
    final rng = math.Random(42);

    // K-Means++ initialization in CIE LAB space
    final centroidsL = Float64List(actualK);
    final centroidsA = Float64List(actualK);
    final centroidsB = Float64List(actualK);

    final firstIdx = rng.nextInt(n);
    centroidsL[0] = sampleLabs[firstIdx].l;
    centroidsA[0] = sampleLabs[firstIdx].a;
    centroidsB[0] = sampleLabs[firstIdx].b;

    final minDistSq = Float64List(n);
    for (var i = 0; i < n; i++) {
      final dl = sampleLabs[i].l - centroidsL[0];
      final da = sampleLabs[i].a - centroidsA[0];
      final db = sampleLabs[i].b - centroidsB[0];
      minDistSq[i] = dl * dl + da * da + db * db;
    }

    for (var c = 1; c < actualK; c++) {
      var totalWeight = 0.0;
      for (var i = 0; i < n; i++) {
        totalWeight += minDistSq[i];
      }
      var chosen = rng.nextInt(n);
      if (totalWeight > 1e-6) {
        var threshold = rng.nextDouble() * totalWeight;
        for (var i = 0; i < n; i++) {
          threshold -= minDistSq[i];
          if (threshold <= 0) {
            chosen = i;
            break;
          }
        }
      }
      centroidsL[c] = sampleLabs[chosen].l;
      centroidsA[c] = sampleLabs[chosen].a;
      centroidsB[c] = sampleLabs[chosen].b;

      for (var i = 0; i < n; i++) {
        final dl = sampleLabs[i].l - centroidsL[c];
        final da = sampleLabs[i].a - centroidsA[c];
        final db = sampleLabs[i].b - centroidsB[c];
        final d2 = dl * dl + da * da + db * db;
        if (d2 < minDistSq[i]) minDistSq[i] = d2;
      }
    }

    // K-Means iterations
    final assignments = Int32List(n);
    final sumL = Float64List(actualK);
    final sumA = Float64List(actualK);
    final sumB = Float64List(actualK);
    final sumR = Float64List(actualK);
    final sumG = Float64List(actualK);
    final sumBl = Float64List(actualK);
    final counts = Int32List(actualK);

    const maxIterations = 14;
    for (var iter = 0; iter < maxIterations; iter++) {
      sumL.fillRange(0, actualK, 0);
      sumA.fillRange(0, actualK, 0);
      sumB.fillRange(0, actualK, 0);
      sumR.fillRange(0, actualK, 0);
      sumG.fillRange(0, actualK, 0);
      sumBl.fillRange(0, actualK, 0);
      counts.fillRange(0, actualK, 0);

      var changed = 0;
      for (var i = 0; i < n; i++) {
        final lab = sampleLabs[i];
        var bestC = 0;
        var bestD = double.infinity;
        for (var c = 0; c < actualK; c++) {
          final dl = lab.l - centroidsL[c];
          final da = lab.a - centroidsA[c];
          final db = lab.b - centroidsB[c];
          final d2 = dl * dl + da * da + db * db;
          if (d2 < bestD) {
            bestD = d2;
            bestC = c;
          }
        }
        if (assignments[i] != bestC) {
          assignments[i] = bestC;
          changed++;
        }
        counts[bestC]++;
        sumL[bestC] += lab.l;
        sumA[bestC] += lab.a;
        sumB[bestC] += lab.b;
        final argb = sampleRgb[i];
        sumR[bestC] += (argb >> 16) & 0xFF;
        sumG[bestC] += (argb >> 8) & 0xFF;
        sumBl[bestC] += argb & 0xFF;
      }

      for (var c = 0; c < actualK; c++) {
        if (counts[c] > 0) {
          centroidsL[c] = sumL[c] / counts[c];
          centroidsA[c] = sumA[c] / counts[c];
          centroidsB[c] = sumB[c] / counts[c];
        }
      }

      if (changed == 0) break;
    }

    // Build deduplicated ARGB palette from cluster RGB means
    final result = <int>[];
    final seen = <int>{};
    for (var c = 0; c < actualK; c++) {
      if (counts[c] == 0) continue;
      final r = (sumR[c] / counts[c]).round().clamp(0, 255);
      final g = (sumG[c] / counts[c]).round().clamp(0, 255);
      final b = (sumBl[c] / counts[c]).round().clamp(0, 255);
      final argb = ColorScience.argbFromRgb(r, g, b);
      if (seen.add(argb)) {
        result.add(argb);
      }
    }

    if (result.isEmpty) {
      result.add(sampleRgb.first);
    }
    return result;
  }

  static List<int> _snapPaletteToPersianDyes(List<int> paletteArgb) {
    final snapped = <int>[];
    final used = <int>{};
    for (final argb in paletteArgb) {
      final r = (argb >> 16) & 0xFF;
      final g = (argb >> 8) & 0xFF;
      final b = argb & 0xFF;
      final match = ColorScience.findClosestPersianDye(r, g, b);
      if (used.add(match.referenceArgb)) {
        snapped.add(match.referenceArgb);
      }
    }
    return snapped.isEmpty ? paletteArgb : snapped;
  }

  static Uint8List _quantizeGrid({
    required Uint8List rgbPixels,
    required int width,
    required int height,
    required List<int> paletteArgb,
    required DitheringMode ditheringMode,
  }) {
    final count = width * height;
    final indices = Uint8List(count);
    final paletteCount = paletteArgb.length;

    final palR = Int32List(paletteCount);
    final palG = Int32List(paletteCount);
    final palB = Int32List(paletteCount);
    final palLab = List<LabColor>.generate(paletteCount, (i) {
      final argb = paletteArgb[i];
      palR[i] = (argb >> 16) & 0xFF;
      palG[i] = (argb >> 8) & 0xFF;
      palB[i] = argb & 0xFF;
      return ColorScience.rgbToLab(palR[i], palG[i], palB[i]);
    });

    int nearestLabIndex(int r, int g, int b) {
      final lab = ColorScience.rgbToLab(r, g, b);
      var best = 0;
      var bestD = double.infinity;
      for (var i = 0; i < paletteCount; i++) {
        final d = ColorScience.deltaESquared(lab, palLab[i]);
        if (d < bestD) {
          bestD = d;
          best = i;
        }
      }
      return best;
    }

    if (ditheringMode == DitheringMode.none) {
      // Cache exact RGB -> palette index for speed
      final cache = <int, int>{};
      for (var i = 0; i < count; i++) {
        final base = i * 3;
        final r = rgbPixels[base];
        final g = rgbPixels[base + 1];
        final b = rgbPixels[base + 2];
        final key = (r << 16) | (g << 8) | b;
        indices[i] = cache.putIfAbsent(key, () => nearestLabIndex(r, g, b));
      }
      return indices;
    }

    if (ditheringMode == DitheringMode.orderedBayer) {
      const strength = 24.0;
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          final i = y * width + x;
          final base = i * 3;
          final bias = ((_bayer4x4[y & 3][x & 3] / 16.0) - 0.5) * strength;
          final r = (rgbPixels[base] + bias).round().clamp(0, 255);
          final g = (rgbPixels[base + 1] + bias).round().clamp(0, 255);
          final b = (rgbPixels[base + 2] + bias).round().clamp(0, 255);
          indices[i] = nearestLabIndex(r, g, b);
        }
      }
      return indices;
    }

    // Floyd-Steinberg error diffusion in RGB with LAB matching
    final bufR = Float64List(count);
    final bufG = Float64List(count);
    final bufB = Float64List(count);
    for (var i = 0; i < count; i++) {
      final base = i * 3;
      bufR[i] = rgbPixels[base].toDouble();
      bufG[i] = rgbPixels[base + 1].toDouble();
      bufB[i] = rgbPixels[base + 2].toDouble();
    }

    void diffuse(int nx, int ny, double er, double eg, double eb, double w) {
      if (nx < 0 || nx >= width || ny < 0 || ny >= height) return;
      final ni = ny * width + nx;
      bufR[ni] = (bufR[ni] + er * w).clamp(0.0, 255.0);
      bufG[ni] = (bufG[ni] + eg * w).clamp(0.0, 255.0);
      bufB[ni] = (bufB[ni] + eb * w).clamp(0.0, 255.0);
    }

    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = y * width + x;
        final oldR = bufR[i].round().clamp(0, 255);
        final oldG = bufG[i].round().clamp(0, 255);
        final oldB = bufB[i].round().clamp(0, 255);

        final best = nearestLabIndex(oldR, oldG, oldB);
        indices[i] = best;

        final er = oldR - palR[best].toDouble();
        final eg = oldG - palG[best].toDouble();
        final eb = oldB - palB[best].toDouble();

        diffuse(x + 1, y, er, eg, eb, 7.0 / 16.0);
        diffuse(x - 1, y + 1, er, eg, eb, 3.0 / 16.0);
        diffuse(x, y + 1, er, eg, eb, 5.0 / 16.0);
        diffuse(x + 1, y + 1, er, eg, eb, 1.0 / 16.0);
      }
    }
    return indices;
  }

  /// Removes single isolated knots surrounded by >= 6 neighbors of another color.
  static Uint8List _despeckleGrid(Uint8List indices, int width, int height) {
    final cleaned = Uint8List.fromList(indices);
    final neighborCounts = <int, int>{};

    for (var y = 1; y < height - 1; y++) {
      for (var x = 1; x < width - 1; x++) {
        final centerIdx = y * width + x;
        final center = indices[centerIdx];
        neighborCounts.clear();
        var sameNeighbors = 0;
        var dominantColor = center;
        var dominantCount = 0;

        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            if (dx == 0 && dy == 0) continue;
            final nVal = indices[(y + dy) * width + (x + dx)];
            if (nVal == center) {
              sameNeighbors++;
            } else {
              final next = (neighborCounts[nVal] ?? 0) + 1;
              neighborCounts[nVal] = next;
              if (next > dominantCount) {
                dominantCount = next;
                dominantColor = nVal;
              }
            }
          }
        }

        if (sameNeighbors == 0 && dominantCount >= 5) {
          cleaned[centerIdx] = dominantColor;
        }
      }
    }
    return cleaned;
  }

  static ({Uint8List indices, List<int> paletteArgb}) _sortPaletteByDominance(
    Uint8List indices,
    List<int> paletteArgb,
  ) {
    final counts = Int32List(paletteArgb.length);
    for (final v in indices) {
      counts[v]++;
    }

    final order = List<int>.generate(paletteArgb.length, (i) => i)
      ..sort((a, b) => counts[b].compareTo(counts[a]));

    // Keep only used colors (or at least 1)
    final activeOrder = order.where((i) => counts[i] > 0).toList();
    if (activeOrder.isEmpty) activeOrder.add(0);

    final remap = Int32List(paletteArgb.length);
    final newPalette = <int>[];
    for (var newIdx = 0; newIdx < activeOrder.length; newIdx++) {
      final oldIdx = activeOrder[newIdx];
      remap[oldIdx] = newIdx;
      newPalette.add(paletteArgb[oldIdx]);
    }

    final newIndices = Uint8List(indices.length);
    for (var i = 0; i < indices.length; i++) {
      newIndices[i] = remap[indices[i]];
    }
    return (indices: newIndices, paletteArgb: newPalette);
  }

  static ColorAnalysisReport buildColorAnalysisReport({
    required String sourceName,
    required int sourceWidth,
    required int sourceHeight,
    required CarpetConfig config,
    required int gridWidth,
    required int gridHeight,
    required Uint8List indices,
    required List<int> paletteArgb,
  }) {
    final totalGridKnots = gridWidth * gridHeight;
    final totalPhysicalKnots =
        config.physicalGridWidth * config.physicalGridHeight;
    final scaleFactor = totalPhysicalKnots / math.max(1, totalGridKnots);

    final counts = Int32List(paletteArgb.length);
    for (final idx in indices) {
      counts[idx]++;
    }

    final gramsPerKnot = config.estimatedGramsPerKnot;
    final metersPerKnot = config.estimatedMetersPerKnot;

    final colorInfos = <CarpetColorInfo>[];
    var warmPct = 0.0;
    var coolPct = 0.0;
    var neutralPct = 0.0;
    var weightedLuminance = 0.0;
    var weightedSaturation = 0.0;
    var minL = 100.0;
    var maxL = 0.0;
    var totalWeightG = 0.0;
    var totalLengthM = 0.0;

    for (var i = 0; i < paletteArgb.length; i++) {
      final argb = paletteArgb[i];
      final r = (argb >> 16) & 0xFF;
      final g = (argb >> 8) & 0xFF;
      final b = argb & 0xFF;

      final cmyk = ColorScience.rgbToCmyk(r, g, b);
      final lab = ColorScience.rgbToLab(r, g, b);
      final hsl = ColorScience.rgbToHsl(r, g, b);
      final temp = ColorScience.classifyTemperature(hsl);
      final dyeMatch = ColorScience.findClosestPersianDye(r, g, b);

      final gridKnots = counts[i];
      final pct = (gridKnots / math.max(1, totalGridKnots)) * 100.0;
      final physicalKnots = (gridKnots * scaleFactor).round();
      final weightG = physicalKnots * gramsPerKnot;
      final lengthM = physicalKnots * metersPerKnot;

      totalWeightG += weightG;
      totalLengthM += lengthM;

      switch (temp) {
        case ColorTemperature.warm:
          warmPct += pct;
        case ColorTemperature.cool:
          coolPct += pct;
        case ColorTemperature.neutral:
          neutralPct += pct;
      }

      final fraction = pct / 100.0;
      weightedLuminance += lab.l * fraction;
      weightedSaturation += (hsl.s * 100.0) * fraction;
      if (gridKnots > 0) {
        if (lab.l < minL) minL = lab.l;
        if (lab.l > maxL) maxL = lab.l;
      }

      colorInfos.add(
        CarpetColorInfo(
          paletteIndex: i,
          yarnCode: 'C${(i + 1).toString().padLeft(2, '0')}',
          argb: argb,
          cmyk: cmyk,
          lab: lab,
          hsl: hsl,
          temperature: temp,
          dyeMatch: dyeMatch,
          gridKnotCount: gridKnots,
          physicalKnotCount: physicalKnots,
          percentage: pct,
          estimatedWeightGrams: weightG,
          estimatedLengthMeters: lengthM,
        ),
      );
    }

    // Compute weave complexity score (% of adjacent color transitions)
    var transitions = 0;
    var comparisons = 0;
    for (var y = 0; y < gridHeight; y++) {
      final rowOffset = y * gridWidth;
      for (var x = 0; x < gridWidth; x++) {
        final cur = indices[rowOffset + x];
        if (x + 1 < gridWidth) {
          comparisons++;
          if (indices[rowOffset + x + 1] != cur) transitions++;
        }
        if (y + 1 < gridHeight) {
          comparisons++;
          if (indices[rowOffset + gridWidth + x] != cur) transitions++;
        }
      }
    }
    final complexity = comparisons > 0
        ? ((transitions / comparisons) * 100.0).clamp(0.0, 100.0)
        : 0.0;

    final contrastIndex =
        maxL >= minL ? (maxL - minL).clamp(0.0, 100.0) : 0.0;
    final harmony = ColorScience.classifyHarmony(colorInfos);

    return ColorAnalysisReport(
      generatedAt: DateTime.now(),
      sourceName: sourceName,
      sourceWidth: sourceWidth,
      sourceHeight: sourceHeight,
      config: config,
      gridWidth: gridWidth,
      gridHeight: gridHeight,
      totalGridKnots: totalGridKnots,
      totalPhysicalKnots: totalPhysicalKnots,
      colors: colorInfos,
      warmPercentage: warmPct,
      coolPercentage: coolPct,
      neutralPercentage: neutralPct,
      averageBrightness: weightedLuminance.clamp(0.0, 100.0),
      averageSaturation: weightedSaturation.clamp(0.0, 100.0),
      contrastIndex: contrastIndex,
      weaveComplexityScore: complexity,
      harmonyType: harmony,
      totalEstimatedWeightGrams: totalWeightG,
      totalEstimatedLengthMeters: totalLengthM,
    );
  }
}
