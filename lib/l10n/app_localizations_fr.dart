// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'DarNegar';

  @override
  String get appSubtitle => 'Studio de Motifs de Tapis & Analyse Couleur';

  @override
  String get appTagline => 'De l\'image au motif prêt pour le métier à tisser';

  @override
  String get tabStudio => 'Motif';

  @override
  String get tabSettings => 'Métier';

  @override
  String get tabColorReport => 'Rapport Couleur';

  @override
  String get tabExport => 'Exporter';

  @override
  String get loadImage => 'Ouvrir Image';

  @override
  String get loadSample => 'Exemple Persan';

  @override
  String get exportFiles => 'Exporter pour Machine';

  @override
  String get language => 'Langue';

  @override
  String get themeLight => 'Thème Clair';

  @override
  String get themeDark => 'Thème Sombre';

  @override
  String get emptyTitle => 'Préparez Votre Motif de Tapis';

  @override
  String get emptySubtitle =>
      'Chargez une photo ou une illustration pour la convertir en carte de nœuds indexée pour métiers mécaniques, tapis noués main ou machines tufting CNC.';

  @override
  String get dropOrPickImage => 'Sélectionner Image (PNG, JPG, BMP, WebP)';

  @override
  String get trySamplePattern => 'Charger Médaillon Persan d\'Exemple';

  @override
  String get deviceMode => 'Machine à Tapis Cible';

  @override
  String get deviceMachineLoom => 'Métier Mécanique';

  @override
  String get deviceHandKnotted => 'Noué Main / Tableau';

  @override
  String get deviceTuftingCnc => 'CNC / Tufting';

  @override
  String get deviceMachineDesc =>
      'Métiers Jacquard Van de Wiele & Schönherr (Shaneh × Tarakom)';

  @override
  String get deviceHandDesc =>
      'Métiers traditionnels & lecteurs numériques (densité Raj)';

  @override
  String get deviceTuftingDesc =>
      'Pistolets tufting & machines CNC (calques vectoriels & grille)';

  @override
  String get carpetDimensions => 'Dimensions & Densité du Tapis';

  @override
  String get widthCm => 'Largeur (cm)';

  @override
  String get heightCm => 'Longueur (cm)';

  @override
  String get lockAspectRatio => 'Conserver les proportions';

  @override
  String get reedShaneh => 'Densité Peigne (Shaneh)';

  @override
  String get pickTarakom => 'Densité Trame (Tarakom)';

  @override
  String get rajCount => 'Finesse Nœuds (Raj / 7 cm)';

  @override
  String get tuftingDensity => 'Points par 10 cm';

  @override
  String get gridResolution => 'Grille de Tissage';

  @override
  String get yarnPalette => 'Palette de Fils & Quantification';

  @override
  String get colorCount => 'Nombre de Couleurs de Fil';

  @override
  String get ditheringMode => 'Transition Couleur (Tramage)';

  @override
  String get ditherNone => 'Aplats Nets (Recommandé)';

  @override
  String get ditherFloydSteinberg => 'Floyd-Steinberg';

  @override
  String get ditherOrdered => 'Bayer Ordonné';

  @override
  String get despeckleFilter => 'Nettoyage Nœuds Isolés';

  @override
  String get despeckleDesc =>
      'Supprime les nœuds isolés pour un tissage plus propre';

  @override
  String get snapPersianPalette => 'Palette Teintures Persanes Traditionnelles';

  @override
  String get snapPersianPaletteDesc =>
      'Aligne les couleurs sur les teintures classiques de tapis persans';

  @override
  String get applyChanges => 'Traiter le Motif';

  @override
  String get processingPattern =>
      'Analyse des couleurs & création de la grille...';

  @override
  String get resetDefaults => 'Réinitialiser';

  @override
  String get viewQuantized => 'Carte Nœuds';

  @override
  String get viewCompare => 'Comparer';

  @override
  String get viewOriginal => 'Original';

  @override
  String get showKnotGrid => 'Grille Nœuds';

  @override
  String get clearIsolation => 'Tout Afficher';

  @override
  String isolatedColorBanner(String code) {
    return 'Fil isolé : $code';
  }

  @override
  String get knotInspector => 'Inspecteur de Nœuds';

  @override
  String get rowLabel => 'Rang';

  @override
  String get colLabel => 'Col';

  @override
  String get yarnCodeLabel => 'Fil';

  @override
  String get reportTitle => 'Rapport d\'Analyse Couleur';

  @override
  String get reportSummary => 'Résumé Exécutif';

  @override
  String get totalKnots => 'Nœuds Totaux';

  @override
  String get physicalSize => 'Taille du Tapis';

  @override
  String get estYarnWeight => 'Poids Fil Est.';

  @override
  String get estYarnLength => 'Longueur Fil Est.';

  @override
  String get colorCountLabel => 'Fils Actifs';

  @override
  String get complexityScore => 'Complexité Tissage';

  @override
  String get colorHarmony => 'Harmonie Chromatique';

  @override
  String get harmonyMonochromatic => 'Monochromatique';

  @override
  String get harmonyAnalogous => 'Analogue';

  @override
  String get harmonyComplementary => 'Complémentaire';

  @override
  String get harmonyTriadic => 'Triadique';

  @override
  String get harmonyPolychromatic => 'Polychromatique Riche';

  @override
  String get temperatureBalance => 'Équilibre Température Couleur';

  @override
  String get warmColors => 'Chauds';

  @override
  String get coolColors => 'Froids';

  @override
  String get neutralColors => 'Neutres';

  @override
  String get avgBrightness => 'Luminance';

  @override
  String get avgSaturation => 'Saturation';

  @override
  String get contrastRatio => 'Indice de Contraste';

  @override
  String get yarnBreakdown => 'Détail des Couleurs de Fil';

  @override
  String get swatchCol => 'Fil';

  @override
  String get colorNameCol => 'Teinte Tapis la Plus Proche';

  @override
  String get codesCol => 'HEX / CMYK / LAB';

  @override
  String get knotsCol => 'Nœuds';

  @override
  String get shareCol => 'Part';

  @override
  String get yarnCol => 'Fil Est.';

  @override
  String get clickToIsolate =>
      'Touchez une ligne pour isoler ses nœuds sur le canevas ou modifier sa couleur.';

  @override
  String get editColorTitle => 'Ajuster Couleur du Fil';

  @override
  String get applyColor => 'Appliquer';

  @override
  String get cancel => 'Annuler';

  @override
  String get gramsUnit => 'g';

  @override
  String get kgUnit => 'kg';

  @override
  String get metersUnit => 'm';

  @override
  String get cmUnit => 'cm';

  @override
  String get knotsUnit => 'nœuds';

  @override
  String get exportTitle => 'Exporter pour Machines à Tapis';

  @override
  String get exportSubtitle =>
      'Choisissez un fichier motif prêt pour machine ou un rapport d\'analyse couleur.';

  @override
  String get exportMachineSection => 'Métiers à Tapis Mécaniques';

  @override
  String get exportHandSection => 'Noué Main & Lecteurs de Motifs';

  @override
  String get exportTuftingSection => 'Machines CNC & Tufting';

  @override
  String get exportReportSection => 'Rapports d\'Analyse Couleur';

  @override
  String get expBmp8Title => 'BMP Indexé 8-Bits (Prêt Jacquard)';

  @override
  String get expBmp8Desc =>
      'BMP Windows non compressé (1 pixel = 1 nœud) avec palette exacte (Van de Wiele, Schönherr, NedGraphics).';

  @override
  String get expLoomCsvTitle => 'Matrice Nœuds Métier (CSV)';

  @override
  String get expLoomCsvDesc =>
      'Matrice ligne×colonne des indices de fil pour contrôleurs et automates PLC.';

  @override
  String get expWeaveTxtTitle => 'Codes Tissage Rang par Rang (RLE TXT)';

  @override
  String get expWeaveTxtDesc =>
      'Instructions compressées par rang (ex. C01×12, C04×3) pour tissage main & lecteurs numériques.';

  @override
  String get expGridPngTitle => 'Grille Imprimable (PNG)';

  @override
  String get expGridPngDesc =>
      'Carte numérotée haute résolution avec quadrillage 10×10 et légende des fils.';

  @override
  String get expTuftSvgTitle => 'Contours Vectoriels par Calque (SVG)';

  @override
  String get expTuftSvgDesc =>
      'Calques SVG groupés par couleur pour tufting CNC et guidage projecteur.';

  @override
  String get expPdfReportTitle => 'Rapport Analyse Couleur & Fils (PDF)';

  @override
  String get expPdfReportDesc =>
      'Rapport imprimable complet avec échantillons, valeurs HEX/CMYK/LAB et estimation de fil.';

  @override
  String get expJsonReportTitle => 'Spécification Machine & Analyse (JSON)';

  @override
  String get expJsonReportDesc =>
      'Fichier JSON structuré avec paramètres métier, palette et statistiques chromatiques.';

  @override
  String get expCsvReportTitle => 'Nomenclature des Fils (CSV)';

  @override
  String get expCsvReportDesc =>
      'Tableau tableur avec nombre de nœuds, pourcentages, poids et longueur estimés.';

  @override
  String exportSuccess(String fileName) {
    return 'Enregistré avec succès : $fileName';
  }

  @override
  String get exportCancelled => 'Exportation annulée.';

  @override
  String exportFailed(String error) {
    return 'Échec de l\'exportation : $error';
  }

  @override
  String get close => 'Fermer';

  @override
  String get errorInvalidImage =>
      'Impossible de décoder le fichier image sélectionné.';

  @override
  String get readyStatus => 'Motif prêt';

  @override
  String get processingStatus => 'Traitement...';

  @override
  String get aboutTitle => 'À propos';

  @override
  String get cropImage => 'Recadrer';

  @override
  String get applyCrop => 'Appliquer';

  @override
  String get resetToOriginal => 'Réinitialiser l\'original';

  @override
  String get cropFree => 'Libre';

  @override
  String get knotPaintEditor => 'Éditeur de nœuds';

  @override
  String get eyedropper => 'Pipette';

  @override
  String get undoAction => 'Annuler';

  @override
  String get redoAction => 'Rétablir';

  @override
  String get addCustomYarn => 'Ajouter un fil';

  @override
  String get paintHint =>
      'Touchez ou glissez sur les nœuds pour peindre avec le fil choisi';

  @override
  String get outerGridLabel => 'Cadre 10×10';

  @override
  String get innerGridLabel => 'Lignes internes';

  @override
  String get lineThickness => 'Épaisseur';

  @override
  String get reportTabYarns => 'Fils';

  @override
  String get reportTabShades => 'Familles teintes';

  @override
  String get shadeMainTitle => 'Couleurs principales (7 nuances)';

  @override
  String get shadeSecondaryTitle => 'Secondaires & carnations (3 nuances)';

  @override
  String get shadeSingleTitle => 'Couleurs uniques';

  @override
  String get shadeNewTitle => 'Nouvelles couleurs détectées';

  @override
  String get shadeNoneFound => 'Aucune couleur détectée dans cette catégorie';

  @override
  String get shadeSummaryTitle => 'Résumé des familles de teintes';

  @override
  String get expGridJpgTitle => 'Grille imprimable rapide (JPG)';

  @override
  String get expGridJpgDesc =>
      'Image JPG compacte avec cadre 10×10 et lignes internes personnalisées.';

  @override
  String get unitPx => 'px';

  @override
  String get unitMm => 'mm';

  @override
  String get saveReport => 'Enregistrer';
}
