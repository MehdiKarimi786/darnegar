// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'DarNegar';

  @override
  String get appSubtitle => 'Studio per Schemi Tappeti e Analisi Colore';

  @override
  String get appTagline => 'Dall\'immagine allo schema pronto per il telaio';

  @override
  String get tabStudio => 'Schema';

  @override
  String get tabSettings => 'Telaio';

  @override
  String get tabColorReport => 'Report Colori';

  @override
  String get tabExport => 'Esporta';

  @override
  String get loadImage => 'Apri Immagine';

  @override
  String get loadSample => 'Esempio Persiano';

  @override
  String get exportFiles => 'Esporta per Macchina';

  @override
  String get language => 'Lingua';

  @override
  String get themeLight => 'Tema Chiaro';

  @override
  String get themeDark => 'Tema Scuro';

  @override
  String get emptyTitle => 'Prepara il Tuo Schema Tappeto';

  @override
  String get emptySubtitle =>
      'Carica una foto o un disegno per convertirlo in una mappa nodi indicizzata per telai meccanici, tappeti annodati a mano o macchine tufting CNC.';

  @override
  String get dropOrPickImage => 'Seleziona Immagine (PNG, JPG, BMP, WebP)';

  @override
  String get trySamplePattern => 'Carica Medaglione Persiano di Esempio';

  @override
  String get deviceMode => 'Dispositivo Tappeti';

  @override
  String get deviceMachineLoom => 'Telaio Meccanico';

  @override
  String get deviceHandKnotted => 'Annodato a Mano';

  @override
  String get deviceTuftingCnc => 'CNC / Tufting';

  @override
  String get deviceMachineDesc =>
      'Telai Jacquard Van de Wiele e Schönherr (Shaneh × Tarakom)';

  @override
  String get deviceHandDesc =>
      'Telai tradizionali e lettori digitali di schemi (densità Raj)';

  @override
  String get deviceTuftingDesc =>
      'Pistole tufting e macchine CNC (livelli vettoriali e griglia)';

  @override
  String get carpetDimensions => 'Dimensioni e Densità Tappeto';

  @override
  String get widthCm => 'Larghezza (cm)';

  @override
  String get heightCm => 'Lunghezza (cm)';

  @override
  String get lockAspectRatio => 'Mantieni proporzioni immagine';

  @override
  String get reedShaneh => 'Densità Pettine (Shaneh)';

  @override
  String get pickTarakom => 'Densità Trama (Tarakom)';

  @override
  String get rajCount => 'Finezza Nodi (Raj / 7 cm)';

  @override
  String get tuftingDensity => 'Punti per 10 cm';

  @override
  String get gridResolution => 'Griglia Nodi';

  @override
  String get yarnPalette => 'Tavolozza Filati e Quantizzazione';

  @override
  String get colorCount => 'Numero di Colori Filato';

  @override
  String get ditheringMode => 'Transizione Colore (Dithering)';

  @override
  String get ditherNone => 'Tinta Unita Nitida (Consigliato)';

  @override
  String get ditherFloydSteinberg => 'Floyd-Steinberg';

  @override
  String get ditherOrdered => 'Bayer Ordinato';

  @override
  String get despeckleFilter => 'Pulizia Nodi Isolati';

  @override
  String get despeckleDesc =>
      'Rimuove i nodi singoli isolati per una tessitura più pulita';

  @override
  String get snapPersianPalette => 'Tavolozza Tinte Persiane Tradizionali';

  @override
  String get snapPersianPaletteDesc =>
      'Allinea i colori alle classiche tinte per tappeti persiani';

  @override
  String get applyChanges => 'Elabora Schema';

  @override
  String get processingPattern =>
      'Analisi colori e costruzione griglia nodi...';

  @override
  String get resetDefaults => 'Ripristina';

  @override
  String get viewQuantized => 'Mappa Nodi';

  @override
  String get viewCompare => 'Confronta';

  @override
  String get viewOriginal => 'Originale';

  @override
  String get showKnotGrid => 'Griglia Nodi';

  @override
  String get clearIsolation => 'Mostra Tutti i Colori';

  @override
  String isolatedColorBanner(String code) {
    return 'Filato isolato: $code';
  }

  @override
  String get knotInspector => 'Ispettore Nodi';

  @override
  String get rowLabel => 'Riga';

  @override
  String get colLabel => 'Col';

  @override
  String get yarnCodeLabel => 'Filato';

  @override
  String get reportTitle => 'Report Analisi Colore';

  @override
  String get reportSummary => 'Riepilogo Esecutivo';

  @override
  String get totalKnots => 'Nodi Totali';

  @override
  String get physicalSize => 'Dimensioni Tappeto';

  @override
  String get estYarnWeight => 'Peso Filato Stimato';

  @override
  String get estYarnLength => 'Lunghezza Filato Stimata';

  @override
  String get colorCountLabel => 'Filati Attivi';

  @override
  String get complexityScore => 'Complessità Tessitura';

  @override
  String get colorHarmony => 'Armonia Cromatica';

  @override
  String get harmonyMonochromatic => 'Monocromatico';

  @override
  String get harmonyAnalogous => 'Analogo';

  @override
  String get harmonyComplementary => 'Complementare';

  @override
  String get harmonyTriadic => 'Triadico';

  @override
  String get harmonyPolychromatic => 'Policromatico Ricco';

  @override
  String get temperatureBalance => 'Bilanciamento Temperatura Colore';

  @override
  String get warmColors => 'Caldi';

  @override
  String get coolColors => 'Freddi';

  @override
  String get neutralColors => 'Neutri';

  @override
  String get avgBrightness => 'Luminanza';

  @override
  String get avgSaturation => 'Saturazione';

  @override
  String get contrastRatio => 'Indice di Contrasto';

  @override
  String get yarnBreakdown => 'Dettaglio Colori Filato';

  @override
  String get swatchCol => 'Filato';

  @override
  String get colorNameCol => 'Tinta Tappeto Più Vicina';

  @override
  String get codesCol => 'HEX / CMYK / LAB';

  @override
  String get knotsCol => 'Nodi';

  @override
  String get shareCol => 'Quota';

  @override
  String get yarnCol => 'Filato St.';

  @override
  String get clickToIsolate =>
      'Tocca una riga per isolare i nodi sulla tela o modificare il colore del filato.';

  @override
  String get editColorTitle => 'Modifica Colore Filato';

  @override
  String get applyColor => 'Applica Colore';

  @override
  String get cancel => 'Annulla';

  @override
  String get gramsUnit => 'g';

  @override
  String get kgUnit => 'kg';

  @override
  String get metersUnit => 'm';

  @override
  String get cmUnit => 'cm';

  @override
  String get knotsUnit => 'nodi';

  @override
  String get exportTitle => 'Esporta per Macchine Tappeti';

  @override
  String get exportSubtitle =>
      'Scegli un formato pronto per il dispositivo o un report di analisi colore.';

  @override
  String get exportMachineSection => 'Telai per Tappeti Meccanici';

  @override
  String get exportHandSection => 'Annodati a Mano e Lettori Schema';

  @override
  String get exportTuftingSection => 'Macchine CNC e Tufting';

  @override
  String get exportReportSection => 'Report Analisi Colore';

  @override
  String get expBmp8Title => 'BMP Indicizzato 8-Bit (Pronto Jacquard)';

  @override
  String get expBmp8Desc =>
      'BMP Windows non compresso (1 pixel = 1 nodo) con tabella tavolozza esatta (Van de Wiele, Schönherr, NedGraphics).';

  @override
  String get expLoomCsvTitle => 'Matrice Nodi Telaio (CSV)';

  @override
  String get expLoomCsvDesc =>
      'Matrice riga×colonna degli indici filato per controller e PLC personalizzati.';

  @override
  String get expWeaveTxtTitle => 'Codici Tessitura Riga per Riga (RLE TXT)';

  @override
  String get expWeaveTxtDesc =>
      'Istruzioni compresse per riga (es. C01×12, C04×3) per tessitura manuale e lettori digitali.';

  @override
  String get expGridPngTitle => 'Grafico Griglia Stampabile (PNG)';

  @override
  String get expGridPngDesc =>
      'Schema ad alta risoluzione numerato con griglia 10×10 e legenda filati.';

  @override
  String get expTuftSvgTitle => 'Contorni Vettoriali a Livelli (SVG)';

  @override
  String get expTuftSvgDesc =>
      'Livelli SVG raggruppati per colore, pronti per tufting CNC e proiettori.';

  @override
  String get expPdfReportTitle => 'Report Analisi Colore e Filati (PDF)';

  @override
  String get expPdfReportDesc =>
      'Report completo stampabile con campioni colore, valori HEX/CMYK/LAB e stima filato.';

  @override
  String get expJsonReportTitle => 'Specifiche Macchina e Analisi (JSON)';

  @override
  String get expJsonReportDesc =>
      'File JSON strutturato con parametri telaio, tavolozza e statistiche cromatiche.';

  @override
  String get expCsvReportTitle => 'Distinta Filati (CSV)';

  @override
  String get expCsvReportDesc =>
      'Tabella compatibile con Excel con conteggio nodi, percentuali, peso e lunghezza stimata.';

  @override
  String exportSuccess(String fileName) {
    return 'Salvato con successo: $fileName';
  }

  @override
  String get exportCancelled => 'Esportazione annullata.';

  @override
  String exportFailed(String error) {
    return 'Esportazione non riuscita: $error';
  }

  @override
  String get close => 'Chiudi';

  @override
  String get errorInvalidImage =>
      'Impossibile decodificare il file immagine selezionato.';

  @override
  String get readyStatus => 'Schema pronto';

  @override
  String get processingStatus => 'Elaborazione...';

  @override
  String get aboutTitle => 'Informazioni';

  @override
  String get cropImage => 'Ritaglia Immagine';

  @override
  String get applyCrop => 'Applica Ritaglio';

  @override
  String get resetToOriginal => 'Ripristina Originale';

  @override
  String get cropFree => 'Libero';

  @override
  String get knotPaintEditor => 'Editor Nodi';

  @override
  String get eyedropper => 'Contagocce';

  @override
  String get undoAction => 'Annulla';

  @override
  String get redoAction => 'Ripeti';

  @override
  String get addCustomYarn => 'Aggiungi Filato';

  @override
  String get paintHint =>
      'Tocca o trascina sui nodi per dipingere con il filato selezionato';

  @override
  String get outerGridLabel => 'Cornice 10×10';

  @override
  String get innerGridLabel => 'Righe Interne';

  @override
  String get lineThickness => 'Spessore';

  @override
  String get reportTabYarns => 'Filati';

  @override
  String get reportTabShades => 'Famiglie Tinte';

  @override
  String get shadeMainTitle => 'Colori Principali (7 Tonalità)';

  @override
  String get shadeSecondaryTitle => 'Secondari e Incarnati (3 Tonalità)';

  @override
  String get shadeSingleTitle => 'Colori Singoli';

  @override
  String get shadeNewTitle => 'Nuovi Colori Rilevati';

  @override
  String get shadeNoneFound => 'Nessun colore rilevato in questa categoria';

  @override
  String get shadeSummaryTitle => 'Riepilogo Famiglie Tinte';

  @override
  String get expGridJpgTitle => 'Grafico Griglia Stampabile (JPG)';

  @override
  String get expGridJpgDesc =>
      'Immagine JPG compatta con linee cornice 10×10 e righe interne personalizzate.';

  @override
  String get unitPx => 'px';

  @override
  String get unitMm => 'mm';

  @override
  String get saveReport => 'Salva';
}
