// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Modern Greek (`el`).
class AppLocalizationsEl extends AppLocalizations {
  AppLocalizationsEl([String locale = 'el']) : super(locale);

  @override
  String get appTitle => 'DarNegar';

  @override
  String get appSubtitle => 'Στούντιο Σχεδίων Χαλιών & Ανάλυσης Χρωμάτων';

  @override
  String get appTagline => 'Από την εικόνα σε σχέδιο έτοιμο για τον αργαλειό';

  @override
  String get tabStudio => 'Σχέδιο';

  @override
  String get tabSettings => 'Αργαλειός';

  @override
  String get tabColorReport => 'Αναφορά Χρωμάτων';

  @override
  String get tabExport => 'Εξαγωγή';

  @override
  String get loadImage => 'Άνοιγμα Εικόνας';

  @override
  String get loadSample => 'Περσικό Δείγμα';

  @override
  String get exportFiles => 'Εξαγωγή για Μηχανή';

  @override
  String get language => 'Γλώσσα';

  @override
  String get themeLight => 'Φωτεινό Θέμα';

  @override
  String get themeDark => 'Σκούρο Θέμα';

  @override
  String get emptyTitle => 'Ετοιμάστε το Σχέδιο του Χαλιού σας';

  @override
  String get emptySubtitle =>
      'Ανεβάστε οποιαδήποτε φωτογραφία ή σχέδιο για να το μετατρέψετε σε χάρτη κόμπων για μηχανικούς αργαλειούς, χειροποίητα χαλιά ή μηχανές CNC tufting.';

  @override
  String get dropOrPickImage => 'Επιλογή Εικόνας (PNG, JPG, BMP, WebP)';

  @override
  String get trySamplePattern => 'Φόρτωση Περσικού Δείγματος';

  @override
  String get deviceMode => 'Μηχανή Κατασκευής Χαλιών';

  @override
  String get deviceMachineLoom => 'Μηχανικός Αργαλειός';

  @override
  String get deviceHandKnotted => 'Χειροποίητο Χαλί';

  @override
  String get deviceTuftingCnc => 'CNC / Tufting';

  @override
  String get deviceMachineDesc =>
      'Αργαλειοί Jacquard Van de Wiele & Schönherr (Shaneh × Tarakom)';

  @override
  String get deviceHandDesc =>
      'Παραδοσιακοί αργαλειοί & ψηφιακοί αναγνώστες σχεδίων (πυκνότητα Raj)';

  @override
  String get deviceTuftingDesc =>
      'Μηχανές tufting & CNC (διανυσματικά επίπεδα & πλέγμα)';

  @override
  String get carpetDimensions => 'Διαστάσεις & Πυκνότητα Χαλιού';

  @override
  String get widthCm => 'Πλάτος (εκ.)';

  @override
  String get heightCm => 'Μήκος (εκ.)';

  @override
  String get lockAspectRatio => 'Διατήρηση αναλογιών εικόνας';

  @override
  String get reedShaneh => 'Πυκνότητα Χτενιού (Shaneh)';

  @override
  String get pickTarakom => 'Πυκνότητα Υφαδιού (Tarakom)';

  @override
  String get rajCount => 'Πυκνότητα Κόμπων (Raj / 7 εκ.)';

  @override
  String get tuftingDensity => 'Βελονιές ανά 10 εκ.';

  @override
  String get gridResolution => 'Πλέγμα Κόμπων';

  @override
  String get yarnPalette => 'Παλέτα Νημάτων & Κβαντισμός';

  @override
  String get colorCount => 'Αριθμός Χρωμάτων Νήματος';

  @override
  String get ditheringMode => 'Μετάβαση Χρωμάτων (Dithering)';

  @override
  String get ditherNone => 'Καθαρά Συμπαγή (Προτεινόμενο)';

  @override
  String get ditherFloydSteinberg => 'Floyd-Steinberg';

  @override
  String get ditherOrdered => 'Διατεταγμένο Bayer';

  @override
  String get despeckleFilter => 'Καθαρισμός Μεμονωμένων Κόμπων';

  @override
  String get despeckleDesc =>
      'Αφαιρεί μεμονωμένα σημεία θορύβου για καθαρότερη ύφανση';

  @override
  String get snapPersianPalette => 'Παραδοσιακή Περσική Παλέτα Βαφών';

  @override
  String get snapPersianPaletteDesc =>
      'Προσαρμόζει τα χρώματα σε κλασικές βαφές περσικών χαλιών';

  @override
  String get applyChanges => 'Επεξεργασία Σχεδίου';

  @override
  String get processingPattern =>
      'Ανάλυση χρωμάτων & δημιουργία πλέγματος κόμπων...';

  @override
  String get resetDefaults => 'Επαναφορά';

  @override
  String get viewQuantized => 'Χάρτης Ύφανσης';

  @override
  String get viewCompare => 'Σύγκριση';

  @override
  String get viewOriginal => 'Πρωτότυπο';

  @override
  String get showKnotGrid => 'Πλέγμα Κόμπων';

  @override
  String get clearIsolation => 'Εμφάνιση Όλων';

  @override
  String isolatedColorBanner(String code) {
    return 'Απομόνωση νήματος $code';
  }

  @override
  String get knotInspector => 'Επιθεωρητής Κόμπων';

  @override
  String get rowLabel => 'Σειρά';

  @override
  String get colLabel => 'Στήλη';

  @override
  String get yarnCodeLabel => 'Νήμα';

  @override
  String get reportTitle => 'Αναφορά Ανάλυσης Χρωμάτων';

  @override
  String get reportSummary => 'Συνοπτική Αναφορά';

  @override
  String get totalKnots => 'Σύνολο Κόμπων';

  @override
  String get physicalSize => 'Διαστάσεις Χαλιού';

  @override
  String get estYarnWeight => 'Εκτ. Βάρος Νήματος';

  @override
  String get estYarnLength => 'Εκτ. Μήκος Νήματος';

  @override
  String get colorCountLabel => 'Ενεργά Νήματα';

  @override
  String get complexityScore => 'Πολυπλοκότητα Ύφανσης';

  @override
  String get colorHarmony => 'Χρωματική Αρμονία';

  @override
  String get harmonyMonochromatic => 'Μονοχρωματική';

  @override
  String get harmonyAnalogous => 'Ανάλογη';

  @override
  String get harmonyComplementary => 'Συμπληρωματική';

  @override
  String get harmonyTriadic => 'Τριαδική';

  @override
  String get harmonyPolychromatic => 'Πολυχρωματική';

  @override
  String get temperatureBalance => 'Ισορροπία Θερμοκρασίας Χρωμάτων';

  @override
  String get warmColors => 'Θερμά';

  @override
  String get coolColors => 'Ψυχρά';

  @override
  String get neutralColors => 'Ουδέτερα';

  @override
  String get avgBrightness => 'Φωτεινότητα';

  @override
  String get avgSaturation => 'Κορεσμός';

  @override
  String get contrastRatio => 'Δείκτης Αντίθεσης';

  @override
  String get yarnBreakdown => 'Ανάλυση Χρωμάτων Νήματος';

  @override
  String get swatchCol => 'Νήμα';

  @override
  String get colorNameCol => 'Πλησιέστερη Βαφή Χαλιού';

  @override
  String get codesCol => 'HEX / CMYK / LAB';

  @override
  String get knotsCol => 'Κόμποι';

  @override
  String get shareCol => 'Ποσοστό';

  @override
  String get yarnCol => 'Εκτ. Νήμα';

  @override
  String get clickToIsolate =>
      'Πατήστε μια σειρά για να απομονώσετε τους κόμπους της ή να αλλάξετε το χρώμα νήματος.';

  @override
  String get editColorTitle => 'Επεξεργασία Χρώματος Νήματος';

  @override
  String get applyColor => 'Εφαρμογή';

  @override
  String get cancel => 'Ακύρωση';

  @override
  String get gramsUnit => 'γρ.';

  @override
  String get kgUnit => 'κ.';

  @override
  String get metersUnit => 'μ.';

  @override
  String get cmUnit => 'εκ.';

  @override
  String get knotsUnit => 'κόμποι';

  @override
  String get exportTitle => 'Εξαγωγή για Μηχανές Χαλιών';

  @override
  String get exportSubtitle =>
      'Επιλέξτε αρχείο σχεδίου για τη μηχανή ή αναφορά ανάλυσης χρωμάτων.';

  @override
  String get exportMachineSection => 'Μηχανικοί Αργαλειοί Χαλιών';

  @override
  String get exportHandSection => 'Χειροποίητα & Αναγνώστες Σχεδίων';

  @override
  String get exportTuftingSection => 'Μηχανές CNC & Tufting';

  @override
  String get exportReportSection => 'Αναφορές Ανάλυσης Χρωμάτων';

  @override
  String get expBmp8Title => '8-Bit Indexed BMP (Έτοιμο για Jacquard)';

  @override
  String get expBmp8Desc =>
      'Ασυμπίεστο Windows BMP (1 pixel = 1 κόμπος) με ακριβή παλέτα (Van de Wiele, Schönherr, NedGraphics).';

  @override
  String get expLoomCsvTitle => 'Πίνακας Κόμπων Αργαλειού (CSV)';

  @override
  String get expLoomCsvDesc =>
      'Μήτρα γραμμών×στηλών δεικτών νήματος για προσαρμοσμένους ελεγκτές και PLC.';

  @override
  String get expWeaveTxtTitle => 'Κωδικοί Ύφανσης ανά Σειρά (RLE TXT)';

  @override
  String get expWeaveTxtDesc =>
      'Συμπιεσμένες οδηγίες ανά σειρά (π.χ. C01×12, C04×3) για χειροποίητη ύφανση.';

  @override
  String get expGridPngTitle => 'Εκτυπώσιμος Χάρτης Πλέγματος (PNG)';

  @override
  String get expGridPngDesc =>
      'Αριθμημένο σχέδιο υψηλής ανάλυσης με πλέγμα 10×10 και υπόμνημα νημάτων.';

  @override
  String get expTuftSvgTitle => 'Διανυσματικά Επίπεδα (SVG)';

  @override
  String get expTuftSvgDesc =>
      'Ομαδοποιημένα επίπεδα SVG ανά χρώμα για CNC tufting και προβολείς.';

  @override
  String get expPdfReportTitle => 'Αναφορά Ανάλυσης Χρωμάτων & Νημάτων (PDF)';

  @override
  String get expPdfReportDesc =>
      'Πλήρης εκτυπώσιμη αναφορά με δείγματα χρωμάτων, HEX/CMYK/LAB και εκτίμηση βάρους νήματος.';

  @override
  String get expJsonReportTitle => 'Τεχνικές Προδιαγραφές & Ανάλυση (JSON)';

  @override
  String get expJsonReportDesc =>
      'Δομημένο αρχείο JSON με ρυθμίσεις αργαλειού, παλέτα και στατιστικά χρωμάτων.';

  @override
  String get expCsvReportTitle => 'Λίστα Υλικών Νημάτων (CSV)';

  @override
  String get expCsvReportDesc =>
      'Πίνακας υπολογιστικού φύλλου με κόμπους, ποσοστά, βάρος και μήκος νήματος.';

  @override
  String exportSuccess(String fileName) {
    return 'Αποθηκεύτηκε επιτυχώς: $fileName';
  }

  @override
  String get exportCancelled => 'Η εξαγωγή ακυρώθηκε.';

  @override
  String exportFailed(String error) {
    return 'Αποτυχία εξαγωγής: $error';
  }

  @override
  String get close => 'Κλείσιμο';

  @override
  String get errorInvalidImage =>
      'Αδυναμία αποκωδικοποίησης της επιλεγμένης εικόνας.';

  @override
  String get readyStatus => 'Το σχέδιο είναι έτοιμο';

  @override
  String get processingStatus => 'Επεξεργασία...';

  @override
  String get aboutTitle => 'Σχετικά';

  @override
  String get cropImage => 'Περικοπή';

  @override
  String get applyCrop => 'Εφαρμογή';

  @override
  String get resetToOriginal => 'Επαναφορά Πρωτοτύπου';

  @override
  String get cropFree => 'Ελεύθερο';

  @override
  String get knotPaintEditor => 'Επεξεργαστής Κόμπων';

  @override
  String get eyedropper => 'Σταγονόμετρο';

  @override
  String get undoAction => 'Αναίρεση';

  @override
  String get redoAction => 'Επανάληψη';

  @override
  String get addCustomYarn => 'Προσθήκη Νήματος';

  @override
  String get paintHint =>
      'Πατήστε ή σύρετε στους κόμπους για να βάψετε με το επιλεγμένο νήμα';

  @override
  String get outerGridLabel => 'Πλαίσιο 10×10';

  @override
  String get innerGridLabel => 'Εσωτερικές Γραμμές';

  @override
  String get lineThickness => 'Πάχος';

  @override
  String get reportTabYarns => 'Νήματα';

  @override
  String get reportTabShades => 'Οικογένειες Τόνων';

  @override
  String get shadeMainTitle => 'Κύρια Χρώματα (7 Τόνοι)';

  @override
  String get shadeSecondaryTitle => 'Δευτερεύοντα & Τόνοι Δέρματος (3 Τόνοι)';

  @override
  String get shadeSingleTitle => 'Μεμονωμένα Χρώματα';

  @override
  String get shadeNewTitle => 'Νέα Εντοπισμένα Χρώματα';

  @override
  String get shadeNoneFound => 'Δεν εντοπίστηκαν χρώματα σε αυτή την κατηγορία';

  @override
  String get shadeSummaryTitle => 'Σύνοψη Οικογενειών Τόνων';

  @override
  String get expGridJpgTitle => 'Εκτυπώσιμος Χάρτης Πλέγματος (JPG)';

  @override
  String get expGridJpgDesc =>
      'Συμπαγής εικόνα JPG με προσαρμοσμένες γραμμές πλαισίου 10×10 και εσωτερικών σειρών.';

  @override
  String get unitPx => 'px';

  @override
  String get unitMm => 'χιλ.';

  @override
  String get saveReport => 'Αποθήκευση';
}
