// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'DarNegar';

  @override
  String get appSubtitle => 'Studio für Teppichmuster & Farbanalyse';

  @override
  String get appTagline => 'Vom Bild zum webstuhlfertigen Teppichmuster';

  @override
  String get tabStudio => 'Muster';

  @override
  String get tabSettings => 'Webstuhl';

  @override
  String get tabColorReport => 'Farbbericht';

  @override
  String get tabExport => 'Export';

  @override
  String get loadImage => 'Bild öffnen';

  @override
  String get loadSample => 'Persisches Muster';

  @override
  String get exportFiles => 'Für Gerät exportieren';

  @override
  String get language => 'Sprache';

  @override
  String get themeLight => 'Helles Design';

  @override
  String get themeDark => 'Dunkles Design';

  @override
  String get emptyTitle => 'Teppichmuster vorbereiten';

  @override
  String get emptySubtitle =>
      'Laden Sie ein Foto oder Design, um es in eine indizierte Knotenkarte für Maschinenwebstühle, handgeknüpfte Teppiche oder CNC-Tufting-Maschinen umzuwandeln.';

  @override
  String get dropOrPickImage => 'Bild auswählen (PNG, JPG, BMP, WebP)';

  @override
  String get trySamplePattern => 'Persisches Medaillon-Beispiel laden';

  @override
  String get deviceMode => 'Ziel-Teppichmaschine';

  @override
  String get deviceMachineLoom => 'Maschinenwebstuhl';

  @override
  String get deviceHandKnotted => 'Handgeknüpft / Bildteppich';

  @override
  String get deviceTuftingCnc => 'CNC / Tufting';

  @override
  String get deviceMachineDesc =>
      'Van de Wiele & Schönherr Jacquard-Webstühle (Shaneh × Tarakom)';

  @override
  String get deviceHandDesc =>
      'Handwebstühle & digitale Musterleser (Raj-Knotendichte)';

  @override
  String get deviceTuftingDesc =>
      'Tufting-Pistolen & CNC-Maschinen (Vektor- & Rasterebenen)';

  @override
  String get carpetDimensions => 'Teppichmaße & Dichte';

  @override
  String get widthCm => 'Breite (cm)';

  @override
  String get heightCm => 'Länge (cm)';

  @override
  String get lockAspectRatio => 'Bildseitenverhältnis beibehalten';

  @override
  String get reedShaneh => 'Kamm-Dichte (Shaneh)';

  @override
  String get pickTarakom => 'Schuss-Dichte (Tarakom)';

  @override
  String get rajCount => 'Knotenfeinheit (Raj / 7 cm)';

  @override
  String get tuftingDensity => 'Stiche pro 10 cm';

  @override
  String get gridResolution => 'Knotenraster';

  @override
  String get yarnPalette => 'Garnpalette & Quantisierung';

  @override
  String get colorCount => 'Anzahl der Garnfarben';

  @override
  String get ditheringMode => 'Farbübergang (Dithering)';

  @override
  String get ditherNone => 'Klare Vollfarben (Empfohlen)';

  @override
  String get ditherFloydSteinberg => 'Floyd-Steinberg';

  @override
  String get ditherOrdered => 'Geordnetes Bayer';

  @override
  String get despeckleFilter => 'Webstuhl-Entrauschen';

  @override
  String get despeckleDesc =>
      'Entfernt isolierte Einzelknoten für ein saubereres Webbild';

  @override
  String get snapPersianPalette => 'Traditionelle Persische Farbpalette';

  @override
  String get snapPersianPaletteDesc =>
      'Ordnet Farben klassischen persischen Teppichgarnfarben zu';

  @override
  String get applyChanges => 'Muster berechnen';

  @override
  String get processingPattern =>
      'Analysiere Farben & erstelle Knotenraster...';

  @override
  String get resetDefaults => 'Zurücksetzen';

  @override
  String get viewQuantized => 'Webmuster';

  @override
  String get viewCompare => 'Vergleich';

  @override
  String get viewOriginal => 'Original';

  @override
  String get showKnotGrid => 'Knotenraster';

  @override
  String get clearIsolation => 'Alle Farben zeigen';

  @override
  String isolatedColorBanner(String code) {
    return 'Isoliertes Garn: $code';
  }

  @override
  String get knotInspector => 'Knoten-Inspektor';

  @override
  String get rowLabel => 'Reihe';

  @override
  String get colLabel => 'Spalte';

  @override
  String get yarnCodeLabel => 'Garn';

  @override
  String get reportTitle => 'Farbanalyse-Bericht';

  @override
  String get reportSummary => 'Zusammenfassung';

  @override
  String get totalKnots => 'Gesamtknoten';

  @override
  String get physicalSize => 'Teppichgröße';

  @override
  String get estYarnWeight => 'Gesch. Garngewicht';

  @override
  String get estYarnLength => 'Gesch. Garnlänge';

  @override
  String get colorCountLabel => 'Aktive Garne';

  @override
  String get complexityScore => 'Webkomplexität';

  @override
  String get colorHarmony => 'Farbharmonie';

  @override
  String get harmonyMonochromatic => 'Monochromatisch';

  @override
  String get harmonyAnalogous => 'Analog';

  @override
  String get harmonyComplementary => 'Komplementär';

  @override
  String get harmonyTriadic => 'Triadisch';

  @override
  String get harmonyPolychromatic => 'Reich Polychromatisch';

  @override
  String get temperatureBalance => 'Farbtemperatur-Balance';

  @override
  String get warmColors => 'Warm';

  @override
  String get coolColors => 'Kühl';

  @override
  String get neutralColors => 'Neutral';

  @override
  String get avgBrightness => 'Helligkeit';

  @override
  String get avgSaturation => 'Sättigung';

  @override
  String get contrastRatio => 'Kontrastindex';

  @override
  String get yarnBreakdown => 'Garnfarben-Aufschlüsselung';

  @override
  String get swatchCol => 'Garn';

  @override
  String get colorNameCol => 'Nächster Teppichfarbton';

  @override
  String get codesCol => 'HEX / CMYK / LAB';

  @override
  String get knotsCol => 'Knoten';

  @override
  String get shareCol => 'Anteil';

  @override
  String get yarnCol => 'Garnbedarf';

  @override
  String get clickToIsolate =>
      'Tippen Sie auf eine Garnzeile, um Knoten zu isolieren oder die Farbe anzupassen.';

  @override
  String get editColorTitle => 'Garnfarbe anpassen';

  @override
  String get applyColor => 'Farbe anwenden';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get gramsUnit => 'g';

  @override
  String get kgUnit => 'kg';

  @override
  String get metersUnit => 'm';

  @override
  String get cmUnit => 'cm';

  @override
  String get knotsUnit => 'Knoten';

  @override
  String get exportTitle => 'Export für Teppichmaschinen';

  @override
  String get exportSubtitle =>
      'Wählen Sie eine maschinenfertige Musterdatei oder einen Farbanalyse-Bericht.';

  @override
  String get exportMachineSection => 'Maschinen-Teppichwebstühle';

  @override
  String get exportHandSection => 'Handgeknüpft & Musterleser';

  @override
  String get exportTuftingSection => 'CNC & Tufting-Maschinen';

  @override
  String get exportReportSection => 'Farbanalyse-Berichte';

  @override
  String get expBmp8Title => '8-Bit Indiziertes BMP (Jacquard-fertig)';

  @override
  String get expBmp8Desc =>
      'Unkomprimiertes Windows-BMP (1 Pixel = 1 Knoten) mit exakter Palette (Van de Wiele, Schönherr, NedGraphics).';

  @override
  String get expLoomCsvTitle => 'Webstuhl-Knotenmatrix (CSV)';

  @override
  String get expLoomCsvDesc =>
      'Zeilen-Spalten-Matrix der Garnindizes für benutzerdefinierte Steuerungen und SPS.';

  @override
  String get expWeaveTxtTitle => 'Reihen-Webcodes (RLE TXT)';

  @override
  String get expWeaveTxtDesc =>
      'Lauflängenkodierte Webanweisungen pro Reihe (z. B. C01×12, C04×3) für Handknüpfung & Lesegeräte.';

  @override
  String get expGridPngTitle => 'Druckbares Knotenraster (PNG)';

  @override
  String get expGridPngDesc =>
      'Hochauflösende nummerierte Knüpfkarte mit 10×10 Hauptlinien und Garnlegende.';

  @override
  String get expTuftSvgTitle => 'Vektor-Konturebenen (SVG)';

  @override
  String get expTuftSvgDesc =>
      'Nach Garnfarbe gruppierte SVG-Ebenen für CNC-Tufting und Projektorführung.';

  @override
  String get expPdfReportTitle => 'Farb- & Garnanalyse-Bericht (PDF)';

  @override
  String get expPdfReportDesc =>
      'Druckfertiger Bericht mit Farbmustern, HEX/CMYK/LAB-Werten und Garngewichtsschätzung.';

  @override
  String get expJsonReportTitle => 'Maschinenspezifikation & Analyse (JSON)';

  @override
  String get expJsonReportDesc =>
      'Strukturierte JSON-Datei mit Webstuhlparametern, Palette und Farbstatistiken.';

  @override
  String get expCsvReportTitle => 'Garn-Stückliste (CSV)';

  @override
  String get expCsvReportDesc =>
      'Tabellenkalkulations-CSV mit Knotenzahl, Prozentanteilen, Gewicht und Länge.';

  @override
  String exportSuccess(String fileName) {
    return 'Erfolgreich gespeichert: $fileName';
  }

  @override
  String get exportCancelled => 'Export abgebrochen.';

  @override
  String exportFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get close => 'Schließen';

  @override
  String get errorInvalidImage =>
      'Die ausgewählte Bilddatei konnte nicht dekodiert werden.';

  @override
  String get readyStatus => 'Muster bereit';

  @override
  String get processingStatus => 'Verarbeitung...';

  @override
  String get aboutTitle => 'Über';

  @override
  String get cropImage => 'Bild zuschneiden';

  @override
  String get applyCrop => 'Zuschnitt anwenden';

  @override
  String get resetToOriginal => 'Original wiederherstellen';

  @override
  String get cropFree => 'Frei';

  @override
  String get knotPaintEditor => 'Knoten-Editor';

  @override
  String get eyedropper => 'Pipette';

  @override
  String get undoAction => 'Rückgängig';

  @override
  String get redoAction => 'Wiederholen';

  @override
  String get addCustomYarn => 'Garnfarbe hinzufügen';

  @override
  String get paintHint =>
      'Tippen oder ziehen Sie über Knoten, um sie mit der gewählten Garnfarbe zu färben';

  @override
  String get outerGridLabel => '10×10 Rahmen';

  @override
  String get innerGridLabel => 'Innere Zeilen';

  @override
  String get lineThickness => 'Stärke';

  @override
  String get reportTabYarns => 'Garndaten';

  @override
  String get reportTabShades => 'Farbfamilien';

  @override
  String get shadeMainTitle => 'Hauptfarben (7 Stufen)';

  @override
  String get shadeSecondaryTitle => 'Sekundär- & Hauttöne (3 Stufen)';

  @override
  String get shadeSingleTitle => 'Einzelfarben';

  @override
  String get shadeNewTitle => 'Neu erkannte Farben';

  @override
  String get shadeNoneFound => 'Keine Farben in dieser Kategorie erkannt';

  @override
  String get shadeSummaryTitle => 'Farbfamilien-Übersicht';

  @override
  String get expGridJpgTitle => 'Druckbares Knotenraster (JPG)';

  @override
  String get expGridJpgDesc =>
      'Kompaktes JPG mit angepassten 10×10 Rahmen- und inneren Zeilenlinien.';

  @override
  String get unitPx => 'px';

  @override
  String get unitMm => 'mm';

  @override
  String get saveReport => 'Speichern';
}
