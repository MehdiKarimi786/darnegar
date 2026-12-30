// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'ДарНегар';

  @override
  String get appSubtitle => 'Студия ковров и цветового анализа';

  @override
  String get appTagline => 'От изображения к схеме для ковроткацкого станка';

  @override
  String get tabStudio => 'Узор';

  @override
  String get tabSettings => 'Станок';

  @override
  String get tabColorReport => 'Анализ цвета';

  @override
  String get tabExport => 'Экспорт';

  @override
  String get loadImage => 'Открыть фото';

  @override
  String get loadSample => 'Персидский образец';

  @override
  String get exportFiles => 'Экспорт для станка';

  @override
  String get language => 'Язык';

  @override
  String get themeLight => 'Светлая тема';

  @override
  String get themeDark => 'Тёмная тема';

  @override
  String get emptyTitle => 'Подготовьте схему ковра';

  @override
  String get emptySubtitle =>
      'Загрузите фотографию или орнамент, чтобы преобразовать его в индексированную карту узлов для ткацких станков, ручного ковроткачества или CNC-тафтинга.';

  @override
  String get dropOrPickImage => 'Выбрать изображение (PNG, JPG, BMP, WebP)';

  @override
  String get trySamplePattern => 'Загрузить персидский медальон';

  @override
  String get deviceMode => 'Тип коврового оборудования';

  @override
  String get deviceMachineLoom => 'Машинный станок';

  @override
  String get deviceHandKnotted => 'Ручное ткачество';

  @override
  String get deviceTuftingCnc => 'CNC / Тафтинг';

  @override
  String get deviceMachineDesc =>
      'Жаккардовые станки Van de Wiele и Schönherr (Шане × Тараком)';

  @override
  String get deviceHandDesc =>
      'Ручные станки и цифровые считыватели схем (плотность Радж)';

  @override
  String get deviceTuftingDesc =>
      'Тафтинг-пистолеты и CNC-станки (векторные слои и сетка)';

  @override
  String get carpetDimensions => 'Размеры и плотность ковра';

  @override
  String get widthCm => 'Ширина (см)';

  @override
  String get heightCm => 'Длина (см)';

  @override
  String get lockAspectRatio => 'Сохранять пропорции';

  @override
  String get reedShaneh => 'Плотность основы (Шане)';

  @override
  String get pickTarakom => 'Плотность утка (Тараком)';

  @override
  String get rajCount => 'Плотность узлов (Радж / 7 см)';

  @override
  String get tuftingDensity => 'Стежков на 10 см';

  @override
  String get gridResolution => 'Сетка узлов';

  @override
  String get yarnPalette => 'Палитра пряжи и квантование';

  @override
  String get colorCount => 'Количество цветов пряжи';

  @override
  String get ditheringMode => 'Переход цветов (дизеринг)';

  @override
  String get ditherNone => 'Чёткие заливки (Рекомендуется)';

  @override
  String get ditherFloydSteinberg => 'Флойд-Стейнберг';

  @override
  String get ditherOrdered => 'Упорядоченный Байер';

  @override
  String get despeckleFilter => 'Очистка одиночных узлов';

  @override
  String get despeckleDesc =>
      'Удаляет изолированный шум для более чистого ткачества';

  @override
  String get snapPersianPalette => 'Традиционная персидская палитра';

  @override
  String get snapPersianPaletteDesc =>
      'Привязка к классическим красителям персидских ковров';

  @override
  String get applyChanges => 'Обработать узор';

  @override
  String get processingPattern => 'Анализ цветов и построение сетки узлов...';

  @override
  String get resetDefaults => 'Сброс';

  @override
  String get viewQuantized => 'Карта узлов';

  @override
  String get viewCompare => 'Сравнение';

  @override
  String get viewOriginal => 'Оригинал';

  @override
  String get showKnotGrid => 'Сетка узлов';

  @override
  String get clearIsolation => 'Показать все цвета';

  @override
  String isolatedColorBanner(String code) {
    return 'Изолирована нить $code';
  }

  @override
  String get knotInspector => 'Инспектор узлов';

  @override
  String get rowLabel => 'Ряд';

  @override
  String get colLabel => 'Стб';

  @override
  String get yarnCodeLabel => 'Нить';

  @override
  String get reportTitle => 'Отчёт анализа цвета';

  @override
  String get reportSummary => 'Сводка анализа';

  @override
  String get totalKnots => 'Всего узлов';

  @override
  String get physicalSize => 'Размер ковра';

  @override
  String get estYarnWeight => 'Вес пряжи (оц.)';

  @override
  String get estYarnLength => 'Длина нити (оц.)';

  @override
  String get colorCountLabel => 'Активных цветов';

  @override
  String get complexityScore => 'Сложность ткачества';

  @override
  String get colorHarmony => 'Цветовая гармония';

  @override
  String get harmonyMonochromatic => 'Монохромная';

  @override
  String get harmonyAnalogous => 'Аналоговая';

  @override
  String get harmonyComplementary => 'Комплементарная';

  @override
  String get harmonyTriadic => 'Триада';

  @override
  String get harmonyPolychromatic => 'Полихромная';

  @override
  String get temperatureBalance => 'Баланс цветовой температуры';

  @override
  String get warmColors => 'Тёплые';

  @override
  String get coolColors => 'Холодные';

  @override
  String get neutralColors => 'Нейтральные';

  @override
  String get avgBrightness => 'Яркость';

  @override
  String get avgSaturation => 'Насыщенность';

  @override
  String get contrastRatio => 'Индекс контраста';

  @override
  String get yarnBreakdown => 'Разбивка по цветам пряжи';

  @override
  String get swatchCol => 'Нить';

  @override
  String get colorNameCol => 'Ближайший краситель';

  @override
  String get codesCol => 'HEX / CMYK / LAB';

  @override
  String get knotsCol => 'Узлы';

  @override
  String get shareCol => 'Доля';

  @override
  String get yarnCol => 'Расход';

  @override
  String get clickToIsolate =>
      'Нажмите на строку нити, чтобы выделить её узлы на холсте или изменить цвет.';

  @override
  String get editColorTitle => 'Изменить цвет пряжи';

  @override
  String get applyColor => 'Применить';

  @override
  String get cancel => 'Отмена';

  @override
  String get gramsUnit => 'г';

  @override
  String get kgUnit => 'кг';

  @override
  String get metersUnit => 'м';

  @override
  String get cmUnit => 'см';

  @override
  String get knotsUnit => 'узлов';

  @override
  String get exportTitle => 'Экспорт для ковровых станков';

  @override
  String get exportSubtitle =>
      'Выберите файл схемы для оборудования или отчёт цветового анализа.';

  @override
  String get exportMachineSection => 'Ковроткацкие станки';

  @override
  String get exportHandSection => 'Ручное ткачество и считыватели';

  @override
  String get exportTuftingSection => 'CNC и тафтинг-машины';

  @override
  String get exportReportSection => 'Отчёты цветового анализа';

  @override
  String get expBmp8Title => '8-битный индексированный BMP (Жаккард)';

  @override
  String get expBmp8Desc =>
      'Несжатый Windows BMP (1 пиксель = 1 узел) с точной палитрой (Van de Wiele, Schönherr, NedGraphics).';

  @override
  String get expLoomCsvTitle => 'Матрица узлов станка (CSV)';

  @override
  String get expLoomCsvDesc =>
      'Таблица индексов пряжи (ряд × столбец) для контроллеров и ПЛК.';

  @override
  String get expWeaveTxtTitle => 'Построчные коды ткачества (RLE TXT)';

  @override
  String get expWeaveTxtDesc =>
      'Сжатые инструкции по рядам (напр. C01×12, C04×3) для ручного ткачества.';

  @override
  String get expGridPngTitle => 'Печатная сетка узлов (PNG)';

  @override
  String get expGridPngDesc =>
      'Схема высокого разрешения с нумерацией, сеткой 10×10 и легендой цветов.';

  @override
  String get expTuftSvgTitle => 'Векторные слои контуров (SVG)';

  @override
  String get expTuftSvgDesc =>
      'Слои SVG по цветам пряжи для CNC-тафтинга и проекторов.';

  @override
  String get expPdfReportTitle => 'Отчёт анализа цветов и пряжи (PDF)';

  @override
  String get expPdfReportDesc =>
      'Полный печатный отчёт с образцами, HEX/CMYK/LAB и расчётом расхода пряжи.';

  @override
  String get expJsonReportTitle => 'Спецификация и анализ (JSON)';

  @override
  String get expJsonReportDesc =>
      'Структурированный JSON с параметрами станка, палитрой и статистикой цвета.';

  @override
  String get expCsvReportTitle => 'Ведомость пряжи (CSV)';

  @override
  String get expCsvReportDesc =>
      'Таблица для Excel с количеством узлов, долями, весом и длиной нити.';

  @override
  String exportSuccess(String fileName) {
    return 'Успешно сохранено: $fileName';
  }

  @override
  String get exportCancelled => 'Экспорт отменён.';

  @override
  String exportFailed(String error) {
    return 'Ошибка экспорта: $error';
  }

  @override
  String get close => 'Закрыть';

  @override
  String get errorInvalidImage =>
      'Не удалось декодировать выбранный файл изображения.';

  @override
  String get readyStatus => 'Схема готова';

  @override
  String get processingStatus => 'Обработка...';

  @override
  String get aboutTitle => 'О программе';

  @override
  String get cropImage => 'Обрезать';

  @override
  String get applyCrop => 'Применить';

  @override
  String get resetToOriginal => 'Вернуть оригинал';

  @override
  String get cropFree => 'Свободно';

  @override
  String get knotPaintEditor => 'Редактор узлов';

  @override
  String get eyedropper => 'Пипетка';

  @override
  String get undoAction => 'Отменить';

  @override
  String get redoAction => 'Повторить';

  @override
  String get addCustomYarn => 'Добавить цвет нити';

  @override
  String get paintHint =>
      'Нажмите или проведите по узлам, чтобы перекрасить их выбранной нитью';

  @override
  String get outerGridLabel => 'Рамка 10×10';

  @override
  String get innerGridLabel => 'Внутренние ряды';

  @override
  String get lineThickness => 'Толщина';

  @override
  String get reportTabYarns => 'Пряжа';

  @override
  String get reportTabShades => 'Оттенки';

  @override
  String get shadeMainTitle => 'Основные цвета (7 оттенков)';

  @override
  String get shadeSecondaryTitle => 'Вторичные и оттенки кожи (3 оттенка)';

  @override
  String get shadeSingleTitle => 'Отдельные цвета';

  @override
  String get shadeNewTitle => 'Новые обнаруженные цвета';

  @override
  String get shadeNoneFound => 'В этой группе цвета не обнаружены';

  @override
  String get shadeSummaryTitle => 'Сводка по семействам оттенков';

  @override
  String get expGridJpgTitle => 'Печатная сетка (JPG)';

  @override
  String get expGridJpgDesc =>
      'Компактный JPG с вашими цветами и толщиной рамки 10×10 и внутренних линий.';

  @override
  String get unitPx => 'px';

  @override
  String get unitMm => 'мм';

  @override
  String get saveReport => 'Сохранить';
}
