import 'package:darnegar/core/locale/app_locale_controller.dart';
import 'package:darnegar/main.dart';
import 'package:darnegar/models/carpet_config.dart';
import 'package:darnegar/services/sample_pattern_generator.dart';
import 'package:darnegar/state/studio_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('DarNegar defaults to Persian (RTL) and supports all 8 languages', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final localeController = AppLocaleController();
    final studioController = StudioController();
    studioController.updateConfig(
      const CarpetConfig(maxWorkingGridSide: 80, colorCount: 6),
    );

    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      DarNegarApp(
        localeController: localeController,
        studioController: studioController,
      ),
    );
    await tester.pumpAndSettle();

    // Default locale is Persian ('fa') with RTL directionality & Tableau Rug default mode
    expect(localeController.locale.languageCode, 'fa');
    expect(studioController.config.deviceType, CarpetDeviceType.handKnotted);
    expect(find.text('دارنگار'), findsWidgets);
    expect(find.text('تابلوفرش و دستباف'), findsOneWidget);

    final directionality = Directionality.of(
      tester.element(find.text('دارنگار').first),
    );
    expect(directionality, TextDirection.rtl);

    // Verify all 8 requested languages switch cleanly
    final expectedTitles = <String, String>{
      'en': 'DarNegar',
      'it': 'DarNegar',
      'de': 'DarNegar',
      'fr': 'DarNegar',
      'ru': 'ДарНегар',
      'ar': 'دارنغار',
      'el': 'DarNegar',
      'fa': 'دارنگار',
    };

    for (final entry in expectedTitles.entries) {
      await localeController.setLocale(entry.key);
      await tester.pumpAndSettle();
      expect(find.text(entry.value), findsWidgets);
    }

    // Load sample Persian medallion via runAsync and verify report renders
    final sampleBytes = SamplePatternGenerator.generatePersianMedallionPng(
      width: 90,
      height: 120,
    );
    await tester.runAsync(() async {
      await studioController.loadImageBytes(
        bytes: sampleBytes,
        fileName: 'sample_test.png',
      );
    });
    await tester.pumpAndSettle();

    expect(studioController.result, isNotNull);
    expect(find.text('C01'), findsWidgets);

    // Open About screen (matching Salman project structure)
    await tester.tap(find.byIcon(Icons.info_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('داستان شکل‌گیری'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Maryam Karimi (مریم کریمی)'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Maryam Karimi (مریم کریمی)'), findsOneWidget);
    expect(find.text('maryamkarimi19689@gmail.com'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Mehdi Karimi'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Mehdi Karimi'), findsOneWidget);
  });

  testWidgets('Mobile Settings sticky Apply switches automatically to Pattern tab', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final localeController = AppLocaleController();
    final studioController = StudioController();
    studioController.updateConfig(
      const CarpetConfig(maxWorkingGridSide: 64, colorCount: 6),
    );

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      DarNegarApp(
        localeController: localeController,
        studioController: studioController,
      ),
    );
    await tester.pumpAndSettle();

    final sampleBytes = SamplePatternGenerator.generatePersianMedallionPng(
      width: 64,
      height: 80,
    );
    await tester.runAsync(() async {
      await studioController.loadImageBytes(
        bytes: sampleBytes,
        fileName: 'mobile_test.png',
      );
    });
    await tester.pumpAndSettle();

    // Switch to Settings tab on mobile
    await tester.tap(find.text('تنظیمات دستگاه'));
    await tester.pumpAndSettle();

    final navBarBefore = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navBarBefore.selectedIndex, 1);

    // Sticky Apply button should be visible immediately without scrolling
    final applyButton = find.text('پردازش نقشه');
    expect(applyButton, findsOneWidget);

    // Tap Apply inside runAsync so compute() runs in the real isolate zone,
    // and wait deterministically until processing completes (safe on slow CI).
    await tester.runAsync(() async {
      await tester.tap(applyButton);
      final deadline = DateTime.now().add(const Duration(seconds: 15));
      while (studioController.isProcessing && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    expect(studioController.isProcessing, isFalse);
    await tester.pumpAndSettle();

    // Automatically switched back to the Pattern tab (index 0)
    final navBarAfter = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navBarAfter.selectedIndex, 0);
  });
}
