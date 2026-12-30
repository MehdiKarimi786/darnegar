import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('el'),
    Locale('en'),
    Locale('fa'),
    Locale('fr'),
    Locale('it'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'DarNegar'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Carpet Pattern & Color Analysis Studio'**
  String get appSubtitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'From image to loom-ready carpet patterns'**
  String get appTagline;

  /// No description provided for @tabStudio.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get tabStudio;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Loom Setup'**
  String get tabSettings;

  /// No description provided for @tabColorReport.
  ///
  /// In en, this message translates to:
  /// **'Color Report'**
  String get tabColorReport;

  /// No description provided for @tabExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get tabExport;

  /// No description provided for @loadImage.
  ///
  /// In en, this message translates to:
  /// **'Open Image'**
  String get loadImage;

  /// No description provided for @loadSample.
  ///
  /// In en, this message translates to:
  /// **'Sample Gallery'**
  String get loadSample;

  /// No description provided for @exportFiles.
  ///
  /// In en, this message translates to:
  /// **'Export for Device'**
  String get exportFiles;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get themeDark;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare Your Carpet Pattern'**
  String get emptyTitle;

  /// No description provided for @emptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Load any photograph or artwork to convert it into an indexed carpet weave map for machine looms, hand-knotted rugs, or CNC tufting devices.'**
  String get emptySubtitle;

  /// No description provided for @dropOrPickImage.
  ///
  /// In en, this message translates to:
  /// **'Select Image (PNG, JPG, BMP, WebP)'**
  String get dropOrPickImage;

  /// No description provided for @trySamplePattern.
  ///
  /// In en, this message translates to:
  /// **'Browse 6 Prepared Samples'**
  String get trySamplePattern;

  /// No description provided for @deviceMode.
  ///
  /// In en, this message translates to:
  /// **'Target Carpet Device'**
  String get deviceMode;

  /// No description provided for @deviceMachineLoom.
  ///
  /// In en, this message translates to:
  /// **'Machine Loom'**
  String get deviceMachineLoom;

  /// No description provided for @deviceHandKnotted.
  ///
  /// In en, this message translates to:
  /// **'Tableau Rug / Hand-Knotted'**
  String get deviceHandKnotted;

  /// No description provided for @deviceTuftingCnc.
  ///
  /// In en, this message translates to:
  /// **'CNC / Tufting'**
  String get deviceTuftingCnc;

  /// No description provided for @deviceMachineDesc.
  ///
  /// In en, this message translates to:
  /// **'Van de Wiele & Schönherr Jacquard looms (Shaneh × Tarakom)'**
  String get deviceMachineDesc;

  /// No description provided for @deviceHandDesc.
  ///
  /// In en, this message translates to:
  /// **'Traditional looms & digital pattern readers (Raj-based knots)'**
  String get deviceHandDesc;

  /// No description provided for @deviceTuftingDesc.
  ///
  /// In en, this message translates to:
  /// **'Tufting guns & CNC rug machines (vector & grid layers)'**
  String get deviceTuftingDesc;

  /// No description provided for @carpetDimensions.
  ///
  /// In en, this message translates to:
  /// **'Carpet Dimensions & Density'**
  String get carpetDimensions;

  /// No description provided for @widthCm.
  ///
  /// In en, this message translates to:
  /// **'Width (cm)'**
  String get widthCm;

  /// No description provided for @heightCm.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get heightCm;

  /// No description provided for @lockAspectRatio.
  ///
  /// In en, this message translates to:
  /// **'Match image aspect ratio'**
  String get lockAspectRatio;

  /// No description provided for @reedShaneh.
  ///
  /// In en, this message translates to:
  /// **'Reed Density (Shaneh)'**
  String get reedShaneh;

  /// No description provided for @pickTarakom.
  ///
  /// In en, this message translates to:
  /// **'Pick Density (Tarakom)'**
  String get pickTarakom;

  /// No description provided for @rajCount.
  ///
  /// In en, this message translates to:
  /// **'Knot Fineness (Raj / 7 cm)'**
  String get rajCount;

  /// No description provided for @tuftingDensity.
  ///
  /// In en, this message translates to:
  /// **'Stitches per 10 cm'**
  String get tuftingDensity;

  /// No description provided for @gridResolution.
  ///
  /// In en, this message translates to:
  /// **'Weave Grid'**
  String get gridResolution;

  /// No description provided for @yarnPalette.
  ///
  /// In en, this message translates to:
  /// **'Yarn Palette & Quantization'**
  String get yarnPalette;

  /// No description provided for @colorCount.
  ///
  /// In en, this message translates to:
  /// **'Number of Yarn Colors'**
  String get colorCount;

  /// No description provided for @ditheringMode.
  ///
  /// In en, this message translates to:
  /// **'Color Transition (Dithering)'**
  String get ditheringMode;

  /// No description provided for @ditherNone.
  ///
  /// In en, this message translates to:
  /// **'Sharp Solid (Recommended)'**
  String get ditherNone;

  /// No description provided for @ditherFloydSteinberg.
  ///
  /// In en, this message translates to:
  /// **'Floyd-Steinberg'**
  String get ditherFloydSteinberg;

  /// No description provided for @ditherOrdered.
  ///
  /// In en, this message translates to:
  /// **'Ordered Bayer'**
  String get ditherOrdered;

  /// No description provided for @despeckleFilter.
  ///
  /// In en, this message translates to:
  /// **'Loom Despeckle Cleanup'**
  String get despeckleFilter;

  /// No description provided for @despeckleDesc.
  ///
  /// In en, this message translates to:
  /// **'Removes isolated single-knot noise for cleaner weaving'**
  String get despeckleDesc;

  /// No description provided for @snapPersianPalette.
  ///
  /// In en, this message translates to:
  /// **'Traditional Persian Dye Palette'**
  String get snapPersianPalette;

  /// No description provided for @snapPersianPaletteDesc.
  ///
  /// In en, this message translates to:
  /// **'Snaps colors to classic Persian carpet yarn dyes'**
  String get snapPersianPaletteDesc;

  /// No description provided for @applyChanges.
  ///
  /// In en, this message translates to:
  /// **'Process Pattern'**
  String get applyChanges;

  /// No description provided for @processingPattern.
  ///
  /// In en, this message translates to:
  /// **'Analyzing colors & building weave grid...'**
  String get processingPattern;

  /// No description provided for @resetDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetDefaults;

  /// No description provided for @viewQuantized.
  ///
  /// In en, this message translates to:
  /// **'Weave Map'**
  String get viewQuantized;

  /// No description provided for @viewCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get viewCompare;

  /// No description provided for @viewOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get viewOriginal;

  /// No description provided for @showKnotGrid.
  ///
  /// In en, this message translates to:
  /// **'Knot Grid'**
  String get showKnotGrid;

  /// No description provided for @clearIsolation.
  ///
  /// In en, this message translates to:
  /// **'Show All Colors'**
  String get clearIsolation;

  /// No description provided for @isolatedColorBanner.
  ///
  /// In en, this message translates to:
  /// **'Isolating yarn {code}'**
  String isolatedColorBanner(String code);

  /// No description provided for @knotInspector.
  ///
  /// In en, this message translates to:
  /// **'Knot Inspector'**
  String get knotInspector;

  /// No description provided for @rowLabel.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get rowLabel;

  /// No description provided for @colLabel.
  ///
  /// In en, this message translates to:
  /// **'Col'**
  String get colLabel;

  /// No description provided for @yarnCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Yarn'**
  String get yarnCodeLabel;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Color Analysis Report'**
  String get reportTitle;

  /// No description provided for @reportSummary.
  ///
  /// In en, this message translates to:
  /// **'Executive Summary'**
  String get reportSummary;

  /// No description provided for @totalKnots.
  ///
  /// In en, this message translates to:
  /// **'Total Knots'**
  String get totalKnots;

  /// No description provided for @physicalSize.
  ///
  /// In en, this message translates to:
  /// **'Carpet Size'**
  String get physicalSize;

  /// No description provided for @estYarnWeight.
  ///
  /// In en, this message translates to:
  /// **'Est. Yarn Weight'**
  String get estYarnWeight;

  /// No description provided for @estYarnLength.
  ///
  /// In en, this message translates to:
  /// **'Est. Yarn Length'**
  String get estYarnLength;

  /// No description provided for @colorCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Yarns'**
  String get colorCountLabel;

  /// No description provided for @complexityScore.
  ///
  /// In en, this message translates to:
  /// **'Weave Complexity'**
  String get complexityScore;

  /// No description provided for @colorHarmony.
  ///
  /// In en, this message translates to:
  /// **'Color Harmony'**
  String get colorHarmony;

  /// No description provided for @harmonyMonochromatic.
  ///
  /// In en, this message translates to:
  /// **'Monochromatic'**
  String get harmonyMonochromatic;

  /// No description provided for @harmonyAnalogous.
  ///
  /// In en, this message translates to:
  /// **'Analogous'**
  String get harmonyAnalogous;

  /// No description provided for @harmonyComplementary.
  ///
  /// In en, this message translates to:
  /// **'Complementary'**
  String get harmonyComplementary;

  /// No description provided for @harmonyTriadic.
  ///
  /// In en, this message translates to:
  /// **'Triadic'**
  String get harmonyTriadic;

  /// No description provided for @harmonyPolychromatic.
  ///
  /// In en, this message translates to:
  /// **'Rich Polychromatic'**
  String get harmonyPolychromatic;

  /// No description provided for @temperatureBalance.
  ///
  /// In en, this message translates to:
  /// **'Color Temperature Balance'**
  String get temperatureBalance;

  /// No description provided for @warmColors.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get warmColors;

  /// No description provided for @coolColors.
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get coolColors;

  /// No description provided for @neutralColors.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get neutralColors;

  /// No description provided for @avgBrightness.
  ///
  /// In en, this message translates to:
  /// **'Luminance'**
  String get avgBrightness;

  /// No description provided for @avgSaturation.
  ///
  /// In en, this message translates to:
  /// **'Chroma / Saturation'**
  String get avgSaturation;

  /// No description provided for @contrastRatio.
  ///
  /// In en, this message translates to:
  /// **'Contrast Index'**
  String get contrastRatio;

  /// No description provided for @yarnBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Yarn Color Breakdown'**
  String get yarnBreakdown;

  /// No description provided for @swatchCol.
  ///
  /// In en, this message translates to:
  /// **'Yarn'**
  String get swatchCol;

  /// No description provided for @colorNameCol.
  ///
  /// In en, this message translates to:
  /// **'Closest Carpet Dye'**
  String get colorNameCol;

  /// No description provided for @codesCol.
  ///
  /// In en, this message translates to:
  /// **'HEX / CMYK / LAB'**
  String get codesCol;

  /// No description provided for @knotsCol.
  ///
  /// In en, this message translates to:
  /// **'Knots'**
  String get knotsCol;

  /// No description provided for @shareCol.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareCol;

  /// No description provided for @yarnCol.
  ///
  /// In en, this message translates to:
  /// **'Est. Yarn'**
  String get yarnCol;

  /// No description provided for @clickToIsolate.
  ///
  /// In en, this message translates to:
  /// **'Tap a yarn row to isolate its knots on the canvas, or edit its color.'**
  String get clickToIsolate;

  /// No description provided for @editColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust Yarn Color'**
  String get editColorTitle;

  /// No description provided for @applyColor.
  ///
  /// In en, this message translates to:
  /// **'Apply Color'**
  String get applyColor;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @gramsUnit.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get gramsUnit;

  /// No description provided for @kgUnit.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kgUnit;

  /// No description provided for @metersUnit.
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get metersUnit;

  /// No description provided for @cmUnit.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get cmUnit;

  /// No description provided for @knotsUnit.
  ///
  /// In en, this message translates to:
  /// **'knots'**
  String get knotsUnit;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export for Carpet Devices'**
  String get exportTitle;

  /// No description provided for @exportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a device-ready pattern file or color analysis report to save.'**
  String get exportSubtitle;

  /// No description provided for @exportMachineSection.
  ///
  /// In en, this message translates to:
  /// **'Machine-Made Carpet Looms'**
  String get exportMachineSection;

  /// No description provided for @exportHandSection.
  ///
  /// In en, this message translates to:
  /// **'Hand-Knotted & Pattern Readers'**
  String get exportHandSection;

  /// No description provided for @exportTuftingSection.
  ///
  /// In en, this message translates to:
  /// **'CNC & Tufting Machines'**
  String get exportTuftingSection;

  /// No description provided for @exportReportSection.
  ///
  /// In en, this message translates to:
  /// **'Color Analysis Reports'**
  String get exportReportSection;

  /// No description provided for @expBmp8Title.
  ///
  /// In en, this message translates to:
  /// **'8-Bit Indexed BMP (Jacquard Ready)'**
  String get expBmp8Title;

  /// No description provided for @expBmp8Desc.
  ///
  /// In en, this message translates to:
  /// **'Uncompressed 1-pixel-per-knot Windows BMP with exact yarn palette header (Van de Wiele, Schönherr, NedGraphics, Booria).'**
  String get expBmp8Desc;

  /// No description provided for @expLoomCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Loom Knot Matrix (CSV)'**
  String get expLoomCsvTitle;

  /// No description provided for @expLoomCsvDesc.
  ///
  /// In en, this message translates to:
  /// **'Row-by-column yarn index matrix for custom loom controllers and PLC scripts.'**
  String get expLoomCsvDesc;

  /// No description provided for @expWeaveTxtTitle.
  ///
  /// In en, this message translates to:
  /// **'Row-by-Row Weave Codes (RLE TXT)'**
  String get expWeaveTxtTitle;

  /// No description provided for @expWeaveTxtDesc.
  ///
  /// In en, this message translates to:
  /// **'Run-length encoded weaving instructions per row (e.g., C01×12, C04×3) for hand-knotted & digital readers.'**
  String get expWeaveTxtDesc;

  /// No description provided for @expGridPngTitle.
  ///
  /// In en, this message translates to:
  /// **'Printable Knot Grid Chart (PNG)'**
  String get expGridPngTitle;

  /// No description provided for @expGridPngDesc.
  ///
  /// In en, this message translates to:
  /// **'High-resolution numbered weave chart with 10×10 major loom grid lines and yarn legend.'**
  String get expGridPngDesc;

  /// No description provided for @expTuftSvgTitle.
  ///
  /// In en, this message translates to:
  /// **'Layered Vector Contours (SVG)'**
  String get expTuftSvgTitle;

  /// No description provided for @expTuftSvgDesc.
  ///
  /// In en, this message translates to:
  /// **'Color-grouped SVG layers ready for CNC tufting and laser/projector guides.'**
  String get expTuftSvgDesc;

  /// No description provided for @expPdfReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Color & Yarn Analysis Report (PDF)'**
  String get expPdfReportTitle;

  /// No description provided for @expPdfReportDesc.
  ///
  /// In en, this message translates to:
  /// **'Full printable report with color swatches, HEX/CMYK/LAB values, dye matches, and yarn weight estimates.'**
  String get expPdfReportDesc;

  /// No description provided for @expJsonReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Machine Specification & Analysis (JSON)'**
  String get expJsonReportTitle;

  /// No description provided for @expJsonReportDesc.
  ///
  /// In en, this message translates to:
  /// **'Structured JSON payload with palette telemetry, loom settings, and color statistics.'**
  String get expJsonReportDesc;

  /// No description provided for @expCsvReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Yarn Bill of Materials (CSV)'**
  String get expCsvReportTitle;

  /// No description provided for @expCsvReportDesc.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheet-ready yarn table with knot counts, percentages, and estimated weight & length.'**
  String get expCsvReportDesc;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully: {fileName}'**
  String exportSuccess(String fileName);

  /// No description provided for @exportCancelled.
  ///
  /// In en, this message translates to:
  /// **'Export cancelled.'**
  String get exportCancelled;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @errorInvalidImage.
  ///
  /// In en, this message translates to:
  /// **'Could not decode the selected image file.'**
  String get errorInvalidImage;

  /// No description provided for @readyStatus.
  ///
  /// In en, this message translates to:
  /// **'Pattern ready'**
  String get readyStatus;

  /// No description provided for @processingStatus.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processingStatus;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @cropImage.
  ///
  /// In en, this message translates to:
  /// **'Crop Image'**
  String get cropImage;

  /// No description provided for @applyCrop.
  ///
  /// In en, this message translates to:
  /// **'Apply Crop'**
  String get applyCrop;

  /// No description provided for @resetToOriginal.
  ///
  /// In en, this message translates to:
  /// **'Reset to Original'**
  String get resetToOriginal;

  /// No description provided for @cropFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get cropFree;

  /// No description provided for @knotPaintEditor.
  ///
  /// In en, this message translates to:
  /// **'Knot Editor'**
  String get knotPaintEditor;

  /// No description provided for @eyedropper.
  ///
  /// In en, this message translates to:
  /// **'Eyedropper'**
  String get eyedropper;

  /// No description provided for @undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// No description provided for @redoAction.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redoAction;

  /// No description provided for @addCustomYarn.
  ///
  /// In en, this message translates to:
  /// **'Add Yarn Color'**
  String get addCustomYarn;

  /// No description provided for @paintHint.
  ///
  /// In en, this message translates to:
  /// **'Tap or drag on knots to paint with the selected yarn color'**
  String get paintHint;

  /// No description provided for @outerGridLabel.
  ///
  /// In en, this message translates to:
  /// **'10×10 Frame'**
  String get outerGridLabel;

  /// No description provided for @innerGridLabel.
  ///
  /// In en, this message translates to:
  /// **'Inner Sub-Rows'**
  String get innerGridLabel;

  /// No description provided for @lineThickness.
  ///
  /// In en, this message translates to:
  /// **'Thickness'**
  String get lineThickness;

  /// No description provided for @reportTabYarns.
  ///
  /// In en, this message translates to:
  /// **'Yarn Telemetry'**
  String get reportTabYarns;

  /// No description provided for @reportTabShades.
  ///
  /// In en, this message translates to:
  /// **'Shade Families'**
  String get reportTabShades;

  /// No description provided for @shadeMainTitle.
  ///
  /// In en, this message translates to:
  /// **'Main Colors (7 Shades)'**
  String get shadeMainTitle;

  /// No description provided for @shadeSecondaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Secondary & Skin Tones (3 Shades)'**
  String get shadeSecondaryTitle;

  /// No description provided for @shadeSingleTitle.
  ///
  /// In en, this message translates to:
  /// **'Single Colors'**
  String get shadeSingleTitle;

  /// No description provided for @shadeNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Detected New Colors'**
  String get shadeNewTitle;

  /// No description provided for @shadeNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No colors detected in this category'**
  String get shadeNoneFound;

  /// No description provided for @shadeSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Shade Family Summary'**
  String get shadeSummaryTitle;

  /// No description provided for @expGridJpgTitle.
  ///
  /// In en, this message translates to:
  /// **'Printable Knot Grid Chart (JPG)'**
  String get expGridJpgTitle;

  /// No description provided for @expGridJpgDesc.
  ///
  /// In en, this message translates to:
  /// **'Compact JPG chart with your custom 10×10 outer frame and inner sub-row grid lines.'**
  String get expGridJpgDesc;

  /// No description provided for @unitPx.
  ///
  /// In en, this message translates to:
  /// **'px'**
  String get unitPx;

  /// No description provided for @unitMm.
  ///
  /// In en, this message translates to:
  /// **'mm'**
  String get unitMm;

  /// No description provided for @saveReport.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveReport;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'el',
    'en',
    'fa',
    'fr',
    'it',
    'ru',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
