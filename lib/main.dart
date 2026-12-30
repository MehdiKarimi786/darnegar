import 'package:material_ui/material_ui.dart';

import 'core/locale/app_locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'state/studio_controller.dart';
import 'ui/screens/studio_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localeController = AppLocaleController();
  await localeController.loadSavedPreferences();

  runApp(
    DarNegarApp(
      localeController: localeController,
    ),
  );
}

class DarNegarApp extends StatefulWidget {
  const DarNegarApp({
    super.key,
    this.localeController,
    this.studioController,
  });

  final AppLocaleController? localeController;
  final StudioController? studioController;

  @override
  State<DarNegarApp> createState() => _DarNegarAppState();
}

class _DarNegarAppState extends State<DarNegarApp> {
  late final AppLocaleController _localeController;
  late final StudioController _studioController;
  late final bool _ownsLocaleController;
  late final bool _ownsStudioController;

  @override
  void initState() {
    super.initState();
    _ownsLocaleController = widget.localeController == null;
    _ownsStudioController = widget.studioController == null;
    _localeController = widget.localeController ?? AppLocaleController();
    _studioController = widget.studioController ?? StudioController();
  }

  @override
  void dispose() {
    if (_ownsLocaleController) _localeController.dispose();
    if (_ownsStudioController) _studioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _localeController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          theme: DarNegarTheme.light(),
          darkTheme: DarNegarTheme.dark(),
          themeMode: _localeController.themeMode,
          locale: _localeController.locale,
          supportedLocales: AppLocaleController.supportedLanguages
              .map((lang) => lang.locale)
              .toList(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: StudioScreen(
            localeController: _localeController,
            studioController: _studioController,
          ),
        );
      },
    );
  }
}
