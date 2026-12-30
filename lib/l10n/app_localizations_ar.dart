// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'دارنغار';

  @override
  String get appSubtitle => 'استوديو تصميم خرائط السجاد وتحليل الألوان';

  @override
  String get appTagline => 'تحويل الصور إلى خرائط جاهزة لأنوال السجاد';

  @override
  String get tabStudio => 'الخريطة';

  @override
  String get tabSettings => 'إعداد النول';

  @override
  String get tabColorReport => 'تقرير الألوان';

  @override
  String get tabExport => 'تصدير';

  @override
  String get loadImage => 'فتح صورة';

  @override
  String get loadSample => 'عينة سجاد';

  @override
  String get exportFiles => 'تصدير للجهاز';

  @override
  String get language => 'اللغة';

  @override
  String get themeLight => 'الوضع الفاتح';

  @override
  String get themeDark => 'الوضع الداكن';

  @override
  String get emptyTitle => 'جهّز خريطة السجاد الخاصة بك';

  @override
  String get emptySubtitle =>
      'قم بتحميل أي صورة أو تصميم لتحويلها إلى خريطة عقد مفهرسة لأنوال السجاد الآلي واليدوي وماكينات التافتنج CNC.';

  @override
  String get dropOrPickImage => 'اختر صورة (PNG, JPG, BMP, WebP)';

  @override
  String get trySamplePattern => 'تحميل نموذج سجاد تقليدي';

  @override
  String get deviceMode => 'نوع جهاز السجاد المستهدف';

  @override
  String get deviceMachineLoom => 'نول آلي (جاكار)';

  @override
  String get deviceHandKnotted => 'سجاد يدوي وتابلوه';

  @override
  String get deviceTuftingCnc => 'تافتنج و CNC';

  @override
  String get deviceMachineDesc =>
      'أنوال فان دي فيل وشونهير (كثافة المشط × اللحمة)';

  @override
  String get deviceHandDesc =>
      'الأنوال اليدوية وأجهزة قراءة الخرائط الرقمية (كثافة العقد)';

  @override
  String get deviceTuftingDesc => 'ماكينات التافتنج و CNC (طبقات متجهة وشبكية)';

  @override
  String get carpetDimensions => 'أبعاد وكثافة السجادة';

  @override
  String get widthCm => 'العرض (سم)';

  @override
  String get heightCm => 'الطول (سم)';

  @override
  String get lockAspectRatio => 'الحفاظ على نسبة الصورة';

  @override
  String get reedShaneh => 'كثافة المشط (شانة)';

  @override
  String get pickTarakom => 'كثافة اللحمة (تراكم)';

  @override
  String get rajCount => 'دقة العقد (رج / 7 سم)';

  @override
  String get tuftingDensity => 'الغرز لكل 10 سم';

  @override
  String get gridResolution => 'شبكة العقد';

  @override
  String get yarnPalette => 'لوحة الخيوط وتكميم الألوان';

  @override
  String get colorCount => 'عدد ألوان الخيوط';

  @override
  String get ditheringMode => 'تدرج الألوان (Dithering)';

  @override
  String get ditherNone => 'ألوان صلبة واضحة (موصى به)';

  @override
  String get ditherFloydSteinberg => 'فلويد-شتاينبرغ';

  @override
  String get ditherOrdered => 'باير المنظم';

  @override
  String get despeckleFilter => 'تنقية العقد المنفردة';

  @override
  String get despeckleDesc => 'إزالة العقد المعزولة للحصول على نسج أنظف';

  @override
  String get snapPersianPalette => 'لوحة صبغات السجاد التقليدية';

  @override
  String get snapPersianPaletteDesc =>
      'مطابقة الألوان مع صبغات السجاد الكلاسيكية الأصيلة';

  @override
  String get applyChanges => 'معالجة الخريطة';

  @override
  String get processingPattern => 'جاري تحليل الألوان وبناء شبكة العقد...';

  @override
  String get resetDefaults => 'إعادة ضبط';

  @override
  String get viewQuantized => 'خريطة النسج';

  @override
  String get viewCompare => 'مقارنة';

  @override
  String get viewOriginal => 'الأصلية';

  @override
  String get showKnotGrid => 'شبكة العقد';

  @override
  String get clearIsolation => 'عرض جميع الألوان';

  @override
  String isolatedColorBanner(String code) {
    return 'عزل الخيط $code';
  }

  @override
  String get knotInspector => 'فاحص العقد';

  @override
  String get rowLabel => 'صف';

  @override
  String get colLabel => 'عمود';

  @override
  String get yarnCodeLabel => 'خيط';

  @override
  String get reportTitle => 'تقرير تحليل ألوان الصورة';

  @override
  String get reportSummary => 'الملخص التنفيذي';

  @override
  String get totalKnots => 'إجمالي العقد';

  @override
  String get physicalSize => 'مقاس السجادة';

  @override
  String get estYarnWeight => 'وزن الخيط التقديري';

  @override
  String get estYarnLength => 'طول الخيط التقديري';

  @override
  String get colorCountLabel => 'الألوان النشطة';

  @override
  String get complexityScore => 'تعقيد النسج';

  @override
  String get colorHarmony => 'التناغم اللوني';

  @override
  String get harmonyMonochromatic => 'أحادي اللون';

  @override
  String get harmonyAnalogous => 'متجاور';

  @override
  String get harmonyComplementary => 'متكامل';

  @override
  String get harmonyTriadic => 'ثلاثي';

  @override
  String get harmonyPolychromatic => 'متعدد الألوان';

  @override
  String get temperatureBalance => 'توازن حرارة الألوان';

  @override
  String get warmColors => 'دافئة';

  @override
  String get coolColors => 'باردة';

  @override
  String get neutralColors => 'محايدة';

  @override
  String get avgBrightness => 'السطوع';

  @override
  String get avgSaturation => 'التشبع';

  @override
  String get contrastRatio => 'مؤشر التباين';

  @override
  String get yarnBreakdown => 'تفصيل ألوان الخيوط';

  @override
  String get swatchCol => 'الخيط';

  @override
  String get colorNameCol => 'أقرب صبغة سجاد';

  @override
  String get codesCol => 'HEX / CMYK / LAB';

  @override
  String get knotsCol => 'العقد';

  @override
  String get shareCol => 'النسبة';

  @override
  String get yarnCol => 'الاستهلاك';

  @override
  String get clickToIsolate =>
      'اضغط على أي صف لعزل عقده على اللوحة أو تعديل لون الخيط.';

  @override
  String get editColorTitle => 'تعديل لون الخيط';

  @override
  String get applyColor => 'تطبيق اللون';

  @override
  String get cancel => 'إلغاء';

  @override
  String get gramsUnit => 'جم';

  @override
  String get kgUnit => 'كجم';

  @override
  String get metersUnit => 'م';

  @override
  String get cmUnit => 'سم';

  @override
  String get knotsUnit => 'عقدة';

  @override
  String get exportTitle => 'تصدير لأجهزة صناعة السجاد';

  @override
  String get exportSubtitle =>
      'اختر ملف خريطة جاهز للجهاز أو ملف تقرير تحليل الألوان.';

  @override
  String get exportMachineSection => 'أنوال السجاد الآلية';

  @override
  String get exportHandSection => 'السجاد اليدوي وقارئات الخرائط';

  @override
  String get exportTuftingSection => 'ماكينات التافتنج و CNC';

  @override
  String get exportReportSection => 'تقارير تحليل الألوان';

  @override
  String get expBmp8Title => 'ملف BMP مفهرس 8-بت (جاهز للجاكار)';

  @override
  String get expBmp8Desc =>
      'ملف BMP غير مضغوط (بكسل لكل عقدة) مع جدول ألوان دقيق (Van de Wiele, Schönherr, NedGraphics).';

  @override
  String get expLoomCsvTitle => 'مصفوفة عقد النول (CSV)';

  @override
  String get expLoomCsvDesc =>
      'مصفوفة صفوف وأعمدة لأكواد الخيوط للتحكم الآلي و PLC.';

  @override
  String get expWeaveTxtTitle => 'رموز النسج صفاً بصف (RLE TXT)';

  @override
  String get expWeaveTxtDesc =>
      'تعليمات نسج مضغوطة لكل صف (مثل C01×12, C04×3) للسجاد اليدوي.';

  @override
  String get expGridPngTitle => 'خريطة شبكة قابلة للطباعة (PNG)';

  @override
  String get expGridPngDesc =>
      'صورة عالية الدقة مرقمة مع خطوط شبكة 10×10 ودليل الخيوط.';

  @override
  String get expTuftSvgTitle => 'طبقات متجهة مفصولة اللون (SVG)';

  @override
  String get expTuftSvgDesc =>
      'طبقات SVG مجمعة حسب لون الخيط لماكينات CNC والتافتنج.';

  @override
  String get expPdfReportTitle => 'تقرير تحليل الألوان والخيوط (PDF)';

  @override
  String get expPdfReportDesc =>
      'تقرير مطبوع شامل مع عينات الألوان وقيم HEX/CMYK/LAB وتقدير وزن الخيوط.';

  @override
  String get expJsonReportTitle => 'مواصفات الجهاز والتحليل (JSON)';

  @override
  String get expJsonReportDesc =>
      'ملف JSON منظم يحتوي على إعدادات النول ولوحة الألوان والإحصاءات.';

  @override
  String get expCsvReportTitle => 'جدول كميات الخيوط (CSV)';

  @override
  String get expCsvReportDesc =>
      'جدول جاهز لـ Excel يتضمن عدد العقد والنسب والوزن والطول التقديري.';

  @override
  String exportSuccess(String fileName) {
    return 'تم الحفظ بنجاح: $fileName';
  }

  @override
  String get exportCancelled => 'تم إلغاء التصدير.';

  @override
  String exportFailed(String error) {
    return 'فشل التصدير: $error';
  }

  @override
  String get close => 'إغلاق';

  @override
  String get errorInvalidImage => 'تعذر فك تشفير ملف الصورة المحدد.';

  @override
  String get readyStatus => 'الخريطة جاهزة';

  @override
  String get processingStatus => 'جاري المعالجة...';

  @override
  String get aboutTitle => 'حول التطبيق';

  @override
  String get cropImage => 'قص الصورة';

  @override
  String get applyCrop => 'تطبيق القص';

  @override
  String get resetToOriginal => 'استعادة الأصل';

  @override
  String get cropFree => 'حر';

  @override
  String get knotPaintEditor => 'محرر العقد';

  @override
  String get eyedropper => 'القطارة';

  @override
  String get undoAction => 'تراجع';

  @override
  String get redoAction => 'إعادة';

  @override
  String get addCustomYarn => 'إضافة لون خيط';

  @override
  String get paintHint => 'اضغط أو اسحب على العقد لتلوينها بلون الخيط المحدد';

  @override
  String get outerGridLabel => 'إطار 10×10';

  @override
  String get innerGridLabel => 'الخطوط الداخلية';

  @override
  String get lineThickness => 'السماكة';

  @override
  String get reportTabYarns => 'تحليل الخيوط';

  @override
  String get reportTabShades => 'عائلات الألوان';

  @override
  String get shadeMainTitle => 'الألوان الأساسية (7 درجات)';

  @override
  String get shadeSecondaryTitle => 'الألوان الثانوية والبشرة (3 درجات)';

  @override
  String get shadeSingleTitle => 'الألوان المفردة';

  @override
  String get shadeNewTitle => 'ألوان جديدة مكتشفة';

  @override
  String get shadeNoneFound => 'لم يتم العثور على ألوان في هذه الفئة';

  @override
  String get shadeSummaryTitle => 'ملخص عائلات الألوان';

  @override
  String get expGridJpgTitle => 'خريطة شبكة سريعة (JPG)';

  @override
  String get expGridJpgDesc =>
      'ملف JPG مضغوط مع ألوان وسماكة خطوط الإطار 10×10 والخطوط الداخلية المخصصة.';

  @override
  String get unitPx => 'بكسل';

  @override
  String get unitMm => 'مم';

  @override
  String get saveReport => 'حفظ';
}
