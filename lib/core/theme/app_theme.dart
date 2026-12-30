import 'package:material_ui/material_ui.dart';

class DarNegarTheme {
  // Inspired by traditional Persian carpet dyes:
  // Lapis Lazuli (لاجوردی), Crimson Madder (لاکی/روناسی), Saffron Gold (زعفرانی), Ivory Wool (کرم)
  static const Color lapisBlue = Color(0xFF1B365D);
  static const Color madderCrimson = Color(0xFF9E2A2B);
  static const Color saffronGold = Color(0xFFC8922D);
  static const Color turquoiseAccent = Color(0xFF1F7A8C);
  static const Color warmIvory = Color(0xFFF9F6F0);
  static const Color parchmentCard = Color(0xFFFFFFFF);
  static const Color darkObsidian = Color(0xFF11141B);
  static const Color darkSurface = Color(0xFF1A1F2B);

  static const List<String> _fontFallback = <String>[
    'Vazirmatn',
    'Segoe UI',
    'Tahoma',
    'Roboto',
    'Noto Sans Arabic',
    'Arial',
  ];

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: lapisBlue,
      brightness: Brightness.light,
      primary: lapisBlue,
      secondary: madderCrimson,
      tertiary: saffronGold,
      surface: warmIvory,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: warmIvory,
      fontFamilyFallback: _fontFallback,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF162B49),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: parchmentCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: lapisBlue, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF5D8BF4),
      brightness: Brightness.dark,
      primary: const Color(0xFF7FA6FF),
      secondary: const Color(0xFFE06C6D),
      tertiary: const Color(0xFFE2B154),
      surface: darkSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkObsidian,
      fontFamilyFallback: _fontFallback,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF151A25),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF212736),
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
      ),
    );
  }
}
