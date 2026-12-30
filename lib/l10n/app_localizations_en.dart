// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DarNegar';

  @override
  String get appSubtitle => 'Carpet Pattern & Color Analysis Studio';

  @override
  String get appTagline => 'From image to loom-ready carpet patterns';

  @override
  String get tabStudio => 'Pattern';

  @override
  String get tabSettings => 'Loom Setup';

  @override
  String get tabColorReport => 'Color Report';

  @override
  String get tabExport => 'Export';

  @override
  String get loadImage => 'Open Image';

  @override
  String get loadSample => 'Sample Gallery';

  @override
  String get exportFiles => 'Export for Device';

  @override
  String get language => 'Language';

  @override
  String get themeLight => 'Light Theme';

  @override
  String get themeDark => 'Dark Theme';

  @override
  String get emptyTitle => 'Prepare Your Carpet Pattern';

  @override
  String get emptySubtitle =>
      'Load any photograph or artwork to convert it into an indexed carpet weave map for machine looms, hand-knotted rugs, or CNC tufting devices.';

  @override
  String get dropOrPickImage => 'Select Image (PNG, JPG, BMP, WebP)';

  @override
  String get trySamplePattern => 'Browse 6 Prepared Samples';

  @override
  String get deviceMode => 'Target Carpet Device';

  @override
  String get deviceMachineLoom => 'Machine Loom';

  @override
  String get deviceHandKnotted => 'Tableau Rug / Hand-Knotted';

  @override
  String get deviceTuftingCnc => 'CNC / Tufting';

  @override
  String get deviceMachineDesc =>
      'Van de Wiele & Schönherr Jacquard looms (Shaneh × Tarakom)';

  @override
  String get deviceHandDesc =>
      'Traditional looms & digital pattern readers (Raj-based knots)';

  @override
  String get deviceTuftingDesc =>
      'Tufting guns & CNC rug machines (vector & grid layers)';

  @override
  String get carpetDimensions => 'Carpet Dimensions & Density';

  @override
  String get widthCm => 'Width (cm)';

  @override
  String get heightCm => 'Height (cm)';

  @override
  String get lockAspectRatio => 'Match image aspect ratio';

  @override
  String get reedShaneh => 'Reed Density (Shaneh)';

  @override
  String get pickTarakom => 'Pick Density (Tarakom)';

  @override
  String get rajCount => 'Knot Fineness (Raj / 7 cm)';

  @override
  String get tuftingDensity => 'Stitches per 10 cm';

  @override
  String get gridResolution => 'Weave Grid';

  @override
  String get yarnPalette => 'Yarn Palette & Quantization';

  @override
  String get colorCount => 'Number of Yarn Colors';

  @override
  String get ditheringMode => 'Color Transition (Dithering)';

  @override
  String get ditherNone => 'Sharp Solid (Recommended)';

  @override
  String get ditherFloydSteinberg => 'Floyd-Steinberg';

  @override
  String get ditherOrdered => 'Ordered Bayer';

  @override
  String get despeckleFilter => 'Loom Despeckle Cleanup';

  @override
  String get despeckleDesc =>
      'Removes isolated single-knot noise for cleaner weaving';

  @override
  String get snapPersianPalette => 'Traditional Persian Dye Palette';

  @override
  String get snapPersianPaletteDesc =>
      'Snaps colors to classic Persian carpet yarn dyes';

  @override
  String get applyChanges => 'Process Pattern';

  @override
  String get processingPattern => 'Analyzing colors & building weave grid...';

  @override
  String get resetDefaults => 'Reset';

  @override
  String get viewQuantized => 'Weave Map';

  @override
  String get viewCompare => 'Compare';

  @override
  String get viewOriginal => 'Original';

  @override
  String get showKnotGrid => 'Knot Grid';

  @override
  String get clearIsolation => 'Show All Colors';

  @override
  String isolatedColorBanner(String code) {
    return 'Isolating yarn $code';
  }

  @override
  String get knotInspector => 'Knot Inspector';

  @override
  String get rowLabel => 'Row';

  @override
  String get colLabel => 'Col';

  @override
  String get yarnCodeLabel => 'Yarn';

  @override
  String get reportTitle => 'Color Analysis Report';

  @override
  String get reportSummary => 'Executive Summary';

  @override
  String get totalKnots => 'Total Knots';

  @override
  String get physicalSize => 'Carpet Size';

  @override
  String get estYarnWeight => 'Est. Yarn Weight';

  @override
  String get estYarnLength => 'Est. Yarn Length';

  @override
  String get colorCountLabel => 'Active Yarns';

  @override
  String get complexityScore => 'Weave Complexity';

  @override
  String get colorHarmony => 'Color Harmony';

  @override
  String get harmonyMonochromatic => 'Monochromatic';

  @override
  String get harmonyAnalogous => 'Analogous';

  @override
  String get harmonyComplementary => 'Complementary';

  @override
  String get harmonyTriadic => 'Triadic';

  @override
  String get harmonyPolychromatic => 'Rich Polychromatic';

  @override
  String get temperatureBalance => 'Color Temperature Balance';

  @override
  String get warmColors => 'Warm';

  @override
  String get coolColors => 'Cool';

  @override
  String get neutralColors => 'Neutral';

  @override
  String get avgBrightness => 'Luminance';

  @override
  String get avgSaturation => 'Chroma / Saturation';

  @override
  String get contrastRatio => 'Contrast Index';

  @override
  String get yarnBreakdown => 'Yarn Color Breakdown';

  @override
  String get swatchCol => 'Yarn';

  @override
  String get colorNameCol => 'Closest Carpet Dye';

  @override
  String get codesCol => 'HEX / CMYK / LAB';

  @override
  String get knotsCol => 'Knots';

  @override
  String get shareCol => 'Share';

  @override
  String get yarnCol => 'Est. Yarn';

  @override
  String get clickToIsolate =>
      'Tap a yarn row to isolate its knots on the canvas, or edit its color.';

  @override
  String get editColorTitle => 'Adjust Yarn Color';

  @override
  String get applyColor => 'Apply Color';

  @override
  String get cancel => 'Cancel';

  @override
  String get gramsUnit => 'g';

  @override
  String get kgUnit => 'kg';

  @override
  String get metersUnit => 'm';

  @override
  String get cmUnit => 'cm';

  @override
  String get knotsUnit => 'knots';

  @override
  String get exportTitle => 'Export for Carpet Devices';

  @override
  String get exportSubtitle =>
      'Choose a device-ready pattern file or color analysis report to save.';

  @override
  String get exportMachineSection => 'Machine-Made Carpet Looms';

  @override
  String get exportHandSection => 'Hand-Knotted & Pattern Readers';

  @override
  String get exportTuftingSection => 'CNC & Tufting Machines';

  @override
  String get exportReportSection => 'Color Analysis Reports';

  @override
  String get expBmp8Title => '8-Bit Indexed BMP (Jacquard Ready)';

  @override
  String get expBmp8Desc =>
      'Uncompressed 1-pixel-per-knot Windows BMP with exact yarn palette header (Van de Wiele, Schönherr, NedGraphics, Booria).';

  @override
  String get expLoomCsvTitle => 'Loom Knot Matrix (CSV)';

  @override
  String get expLoomCsvDesc =>
      'Row-by-column yarn index matrix for custom loom controllers and PLC scripts.';

  @override
  String get expWeaveTxtTitle => 'Row-by-Row Weave Codes (RLE TXT)';

  @override
  String get expWeaveTxtDesc =>
      'Run-length encoded weaving instructions per row (e.g., C01×12, C04×3) for hand-knotted & digital readers.';

  @override
  String get expGridPngTitle => 'Printable Knot Grid Chart (PNG)';

  @override
  String get expGridPngDesc =>
      'High-resolution numbered weave chart with 10×10 major loom grid lines and yarn legend.';

  @override
  String get expTuftSvgTitle => 'Layered Vector Contours (SVG)';

  @override
  String get expTuftSvgDesc =>
      'Color-grouped SVG layers ready for CNC tufting and laser/projector guides.';

  @override
  String get expPdfReportTitle => 'Color & Yarn Analysis Report (PDF)';

  @override
  String get expPdfReportDesc =>
      'Full printable report with color swatches, HEX/CMYK/LAB values, dye matches, and yarn weight estimates.';

  @override
  String get expJsonReportTitle => 'Machine Specification & Analysis (JSON)';

  @override
  String get expJsonReportDesc =>
      'Structured JSON payload with palette telemetry, loom settings, and color statistics.';

  @override
  String get expCsvReportTitle => 'Yarn Bill of Materials (CSV)';

  @override
  String get expCsvReportDesc =>
      'Spreadsheet-ready yarn table with knot counts, percentages, and estimated weight & length.';

  @override
  String exportSuccess(String fileName) {
    return 'Saved successfully: $fileName';
  }

  @override
  String get exportCancelled => 'Export cancelled.';

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get close => 'Close';

  @override
  String get errorInvalidImage => 'Could not decode the selected image file.';

  @override
  String get readyStatus => 'Pattern ready';

  @override
  String get processingStatus => 'Processing...';

  @override
  String get aboutTitle => 'About';

  @override
  String get cropImage => 'Crop Image';

  @override
  String get applyCrop => 'Apply Crop';

  @override
  String get resetToOriginal => 'Reset to Original';

  @override
  String get cropFree => 'Free';

  @override
  String get knotPaintEditor => 'Knot Editor';

  @override
  String get eyedropper => 'Eyedropper';

  @override
  String get undoAction => 'Undo';

  @override
  String get redoAction => 'Redo';

  @override
  String get addCustomYarn => 'Add Yarn Color';

  @override
  String get paintHint =>
      'Tap or drag on knots to paint with the selected yarn color';

  @override
  String get outerGridLabel => '10×10 Frame';

  @override
  String get innerGridLabel => 'Inner Sub-Rows';

  @override
  String get lineThickness => 'Thickness';

  @override
  String get reportTabYarns => 'Yarn Telemetry';

  @override
  String get reportTabShades => 'Shade Families';

  @override
  String get shadeMainTitle => 'Main Colors (7 Shades)';

  @override
  String get shadeSecondaryTitle => 'Secondary & Skin Tones (3 Shades)';

  @override
  String get shadeSingleTitle => 'Single Colors';

  @override
  String get shadeNewTitle => 'Detected New Colors';

  @override
  String get shadeNoneFound => 'No colors detected in this category';

  @override
  String get shadeSummaryTitle => 'Shade Family Summary';

  @override
  String get expGridJpgTitle => 'Printable Knot Grid Chart (JPG)';

  @override
  String get expGridJpgDesc =>
      'Compact JPG chart with your custom 10×10 outer frame and inner sub-row grid lines.';

  @override
  String get unitPx => 'px';

  @override
  String get unitMm => 'mm';

  @override
  String get saveReport => 'Save';
}
