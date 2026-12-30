// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'دارنگار';

  @override
  String get appSubtitle => 'استودیو طراحی نقشه فرش و تحلیل رنگ';

  @override
  String get appTagline => 'تبدیل تصویر به نقشه آماده دستگاه‌های فرشبافی';

  @override
  String get tabStudio => 'نقشه فرش';

  @override
  String get tabSettings => 'تنظیمات دستگاه';

  @override
  String get tabColorReport => 'گزارش رنگ';

  @override
  String get tabExport => 'خروجی دستگاه';

  @override
  String get loadImage => 'انتخاب تصویر';

  @override
  String get loadSample => 'نمونه‌های آماده';

  @override
  String get exportFiles => 'خروجی برای دستگاه';

  @override
  String get language => 'زبان';

  @override
  String get themeLight => 'حالت روشن';

  @override
  String get themeDark => 'حالت تاریک';

  @override
  String get emptyTitle => 'نقشه فرش خود را آماده کنید';

  @override
  String get emptySubtitle =>
      'هر تصویر یا طرحی را بارگذاری کنید تا به نقشه گره‌بندی‌شده با پالت رنگ استاندارد برای دستگاه‌های فرش ماشینی، دارهای دستباف و تافتینگ تبدیل شود.';

  @override
  String get dropOrPickImage => 'انتخاب تصویر (PNG, JPG, BMP, WebP)';

  @override
  String get trySamplePattern => 'گالری نمونه‌های آماده (۶ طرح)';

  @override
  String get deviceMode => 'نوع دستگاه فرشبافی';

  @override
  String get deviceMachineLoom => 'فرش ماشینی (ژاکارد)';

  @override
  String get deviceHandKnotted => 'تابلوفرش و دستباف';

  @override
  String get deviceTuftingCnc => 'تافتینگ و CNC';

  @override
  String get deviceMachineDesc =>
      'دستگاه‌های وندویل و شونهر (بر اساس شانه و تراکم)';

  @override
  String get deviceHandDesc =>
      'دار قالی و دستگاه‌های نقشه‌خوان صوتی و عددی (بر اساس رج‌شمار)';

  @override
  String get deviceTuftingDesc =>
      'دستگاه‌های تافتینگ و CNC (لایه‌های برداری و شبکه‌ای)';

  @override
  String get carpetDimensions => 'ابعاد و تراکم فرش';

  @override
  String get widthCm => 'عرض (سانتی‌متر)';

  @override
  String get heightCm => 'طول (سانتی‌متر)';

  @override
  String get lockAspectRatio => 'حفظ تناسب تصویر اصلی';

  @override
  String get reedShaneh => 'شانه (تراکم عرضی)';

  @override
  String get pickTarakom => 'تراکم طولی';

  @override
  String get rajCount => 'رج‌شمار (گره در ۷ سانتی‌متر)';

  @override
  String get tuftingDensity => 'تعداد کوک در ۱۰ سانتی‌متر';

  @override
  String get gridResolution => 'شبکه گره (ستون × رج)';

  @override
  String get yarnPalette => 'پالت نخ و کاهش رنگ';

  @override
  String get colorCount => 'تعداد رنگ نخ';

  @override
  String get ditheringMode => 'انتقال رنگ (دیترینگ)';

  @override
  String get ditherNone => 'یکدست و تمیز (پیشنهادی)';

  @override
  String get ditherFloydSteinberg => 'فلوید-اشتاینبرگ';

  @override
  String get ditherOrdered => 'منظم (بایر)';

  @override
  String get despeckleFilter => 'حذف تک‌گره‌های مزاحم';

  @override
  String get despeckleDesc =>
      'پاک‌سازی گره‌های پراکنده برای بافت تمیزتر در دستگاه';

  @override
  String get snapPersianPalette => 'تطبیق با رنگ‌های اصیل فرش ایرانی';

  @override
  String get snapPersianPaletteDesc =>
      'نگاشت رنگ‌ها به رنگرزی سنتی فرش (لاکی، سرمه‌ای، فیروزه‌ای...)';

  @override
  String get applyChanges => 'پردازش نقشه';

  @override
  String get processingPattern => 'در حال تحلیل رنگ‌ها و ساخت شبکه گره...';

  @override
  String get resetDefaults => 'بازنشانی';

  @override
  String get viewQuantized => 'نقشه بافت';

  @override
  String get viewCompare => 'مقایسه';

  @override
  String get viewOriginal => 'تصویر اصلی';

  @override
  String get showKnotGrid => 'خط‌کشی گره';

  @override
  String get clearIsolation => 'نمایش همه رنگ‌ها';

  @override
  String isolatedColorBanner(String code) {
    return 'تفکیک رنگ نخ $code';
  }

  @override
  String get knotInspector => 'بازرس گره';

  @override
  String get rowLabel => 'رج';

  @override
  String get colLabel => 'گره';

  @override
  String get yarnCodeLabel => 'کد نخ';

  @override
  String get reportTitle => 'گزارش تحلیل رنگ تصویر';

  @override
  String get reportSummary => 'خلاصه تحلیل';

  @override
  String get totalKnots => 'تعداد کل گره‌ها';

  @override
  String get physicalSize => 'ابعاد فیزیکی فرش';

  @override
  String get estYarnWeight => 'وزن تقریبی نخ';

  @override
  String get estYarnLength => 'متراژ تقریبی نخ';

  @override
  String get colorCountLabel => 'تعداد رنگ فعال';

  @override
  String get complexityScore => 'پیچیدگی بافت';

  @override
  String get colorHarmony => 'هارمونی رنگ';

  @override
  String get harmonyMonochromatic => 'تک‌فام (مونوکروم)';

  @override
  String get harmonyAnalogous => 'هم‌جوار (آنالوگ)';

  @override
  String get harmonyComplementary => 'مکمل';

  @override
  String get harmonyTriadic => 'سه‌گانه (تریایک)';

  @override
  String get harmonyPolychromatic => 'چندرنگ غنی';

  @override
  String get temperatureBalance => 'تعادل دمای رنگ‌ها';

  @override
  String get warmColors => 'گرم';

  @override
  String get coolColors => 'سرد';

  @override
  String get neutralColors => 'خنثی';

  @override
  String get avgBrightness => 'روشنایی میانگین';

  @override
  String get avgSaturation => 'اشباع رنگ';

  @override
  String get contrastRatio => 'شاخص کنتراست';

  @override
  String get yarnBreakdown => 'جدول تفکیک رنگ نخ‌ها';

  @override
  String get swatchCol => 'کد نخ';

  @override
  String get colorNameCol => 'نزدیک‌ترین رنگ فرشی';

  @override
  String get codesCol => 'HEX / CMYK / LAB';

  @override
  String get knotsCol => 'تعداد گره';

  @override
  String get shareCol => 'درصد';

  @override
  String get yarnCol => 'مصرف نخ';

  @override
  String get clickToIsolate =>
      'برای تفکیک گره‌های هر رنگ روی ردیف آن کلیک کنید یا رنگ نخ را ویرایش کنید.';

  @override
  String get editColorTitle => 'ویرایش رنگ نخ';

  @override
  String get applyColor => 'اعمال رنگ';

  @override
  String get cancel => 'انصراف';

  @override
  String get gramsUnit => 'گرم';

  @override
  String get kgUnit => 'کیلوگرم';

  @override
  String get metersUnit => 'متر';

  @override
  String get cmUnit => 'سانتی‌متر';

  @override
  String get knotsUnit => 'گره';

  @override
  String get exportTitle => 'خروجی برای دستگاه‌های فرشبافی';

  @override
  String get exportSubtitle =>
      'فرمت مناسب دستگاه یا فایل گزارش تحلیل رنگ را برای ذخیره انتخاب کنید.';

  @override
  String get exportMachineSection => 'دستگاه‌های فرش ماشینی';

  @override
  String get exportHandSection => 'فرش دستباف و نقشه‌خوان‌ها';

  @override
  String get exportTuftingSection => 'دستگاه‌های تافتینگ و CNC';

  @override
  String get exportReportSection => 'گزارش‌های تحلیل رنگ';

  @override
  String get expBmp8Title => 'فایل BMP ۸ بیتی ایندکس‌شده (آماده ژاکارد)';

  @override
  String get expBmp8Desc =>
      'تصویر BMP بدون فشرده‌سازی با جدول رنگ دقیق (یک پیکسل = یک گره) سازگار با وندویل، شونهر، ندگرافیکس و بوریا.';

  @override
  String get expLoomCsvTitle => 'ماتریس گره دستگاه (CSV)';

  @override
  String get expLoomCsvDesc =>
      'جدول ردیف و ستون کدهای نخ برای کنترلرهای سفارشی و دستگاه‌های PLC.';

  @override
  String get expWeaveTxtTitle => 'نقشه عددی رج‌به‌رج (RLE TXT)';

  @override
  String get expWeaveTxtDesc =>
      'کدبندی فشرده بافت در هر رج (مثلاً C01×12, C04×3) مناسب نقشه‌خوان‌های صوتی و دستباف.';

  @override
  String get expGridPngTitle => 'نقشه چاپی خط‌کشی‌شده (PNG)';

  @override
  String get expGridPngDesc =>
      'تصویر باکیفیت با شماره‌گذاری رج و گره، خطوط ده‌تایی و راهنمای پالت رنگ.';

  @override
  String get expTuftSvgTitle => 'لایه‌های برداری تفکیک رنگ (SVG)';

  @override
  String get expTuftSvgDesc =>
      'خروجی برداری لایه‌بندی‌شده بر اساس رنگ نخ برای CNC و پروژکتور تافتینگ.';

  @override
  String get expPdfReportTitle => 'گزارش جامع تحلیل رنگ و نخ (PDF)';

  @override
  String get expPdfReportDesc =>
      'گزارش چاپی شامل نمونه رنگ‌ها، کدهای HEX/CMYK/LAB، نام رنگ فرشی و برآورد وزن نخ.';

  @override
  String get expJsonReportTitle => 'مشخصات فنی و تحلیل رنگ (JSON)';

  @override
  String get expJsonReportDesc =>
      'داده ساختاریافته شامل مشخصات دستگاه، پالت رنگ و شاخص‌های آماری رنگ.';

  @override
  String get expCsvReportTitle => 'فهرست مصرف نخ و رنگ (CSV)';

  @override
  String get expCsvReportDesc =>
      'جدول سازگار با اکسل شامل تعداد گره، درصد، وزن و متراژ تقریبی هر نخ.';

  @override
  String exportSuccess(String fileName) {
    return 'با موفقیت ذخیره شد: $fileName';
  }

  @override
  String get exportCancelled => 'عملیات ذخیره لغو شد.';

  @override
  String exportFailed(String error) {
    return 'خطا در ذخیره فایل: $error';
  }

  @override
  String get close => 'بستن';

  @override
  String get errorInvalidImage => 'خواندن فایل تصویر انتخاب‌شده ممکن نیست.';

  @override
  String get readyStatus => 'نقشه آماده است';

  @override
  String get processingStatus => 'در حال پردازش...';

  @override
  String get aboutTitle => 'درباره دارنگار';

  @override
  String get cropImage => 'برش تصویر';

  @override
  String get applyCrop => 'اعمال برش';

  @override
  String get resetToOriginal => 'بازگشت به اصل';

  @override
  String get cropFree => 'آزاد';

  @override
  String get knotPaintEditor => 'ادیتور تک‌گره';

  @override
  String get eyedropper => 'قطره‌چکان';

  @override
  String get undoAction => 'واگرد';

  @override
  String get redoAction => 'بازانجام';

  @override
  String get addCustomYarn => 'افزودن رنگ نخ';

  @override
  String get paintHint =>
      'روی هر گره کلیک کنید یا بکشید تا رنگ آن به نخ انتخاب‌شده تغییر کند';

  @override
  String get outerGridLabel => 'خطوط کادر ۱۰×۱۰';

  @override
  String get innerGridLabel => 'خطوط داخلی (زیررج)';

  @override
  String get lineThickness => 'ضخامت';

  @override
  String get reportTabYarns => 'تحلیل نخ‌ها';

  @override
  String get reportTabShades => 'طیف‌های رنگ';

  @override
  String get shadeMainTitle => 'رنگ‌های اصلی (۷ طیف)';

  @override
  String get shadeSecondaryTitle => 'رنگ‌های ثانویه و پوست (۳ طیف)';

  @override
  String get shadeSingleTitle => 'رنگ‌های تکی';

  @override
  String get shadeNewTitle => 'رنگ‌های جدید شناسایی‌شده';

  @override
  String get shadeNoneFound => 'هیچ رنگی در این گروه شناسایی نشد';

  @override
  String get shadeSummaryTitle => 'جمع‌بندی طیف رنگ‌ها';

  @override
  String get expGridJpgTitle => 'نقشه خط‌کشی‌شده سریع (JPG)';

  @override
  String get expGridJpgDesc =>
      'خروجی JPG سبک همراه با رنگ و ضخامت دلخواه خطوط کادر ۱۰×۱۰ و زیررج‌های داخلی.';

  @override
  String get unitPx => 'پیکسل';

  @override
  String get unitMm => 'میلی‌متر';

  @override
  String get saveReport => 'ذخیره';
}
