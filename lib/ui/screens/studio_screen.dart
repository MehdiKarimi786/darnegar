import 'package:material_ui/material_ui.dart';

import '../../core/locale/app_locale_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../state/studio_controller.dart';
import '../widgets/color_report_panel.dart';
import '../widgets/config_sidebar.dart';
import '../widgets/export_dialog.dart';
import '../widgets/pattern_canvas.dart';
import '../widgets/top_app_bar.dart';
import 'about_screen.dart';

class StudioScreen extends StatefulWidget {
  const StudioScreen({
    super.key,
    required this.localeController,
    required this.studioController,
  });

  final AppLocaleController localeController;
  final StudioController studioController;

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> {
  int _mobileTabIndex = 0;
  int _tabletSideTabIndex = 0;

  void _openExportDialog() {
    if (widget.studioController.result == null) return;
    showDialog<void>(
      context: context,
      builder: (_) => ExportDialog(controller: widget.studioController),
    );
  }

  void _openAboutScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AboutScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.studioController,
      builder: (context, _) {
        final width = MediaQuery.sizeOf(context).width;
        final isDesktop = width >= 1120;
        final isTablet = width >= 740 && width < 1120;

        Widget body;
        if (isDesktop) {
          body = Row(
            children: [
              SizedBox(
                width: 315,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      end: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                  ),
                  child: ConfigSidebar(controller: widget.studioController),
                ),
              ),
              Expanded(
                child: PatternCanvas(controller: widget.studioController),
              ),
              SizedBox(
                width: 385,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                  ),
                  child: ColorReportPanel(controller: widget.studioController),
                ),
              ),
            ],
          );
        } else if (isTablet) {
          body = Row(
            children: [
              Expanded(
                child: PatternCanvas(controller: widget.studioController),
              ),
              SizedBox(
                width: 350,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                        child: SegmentedButton<int>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: 0,
                              label: Text(l10n.tabSettings),
                              icon: const Icon(Icons.tune_rounded, size: 16),
                            ),
                            ButtonSegment(
                              value: 1,
                              label: Text(l10n.tabColorReport),
                              icon: const Icon(Icons.pie_chart_outline_rounded, size: 16),
                            ),
                          ],
                          selected: {_tabletSideTabIndex},
                          onSelectionChanged: (s) =>
                              setState(() => _tabletSideTabIndex = s.first),
                        ),
                      ),
                      Expanded(
                        child: _tabletSideTabIndex == 0
                            ? ConfigSidebar(controller: widget.studioController)
                            : ColorReportPanel(controller: widget.studioController),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        } else {
          // Mobile layout with bottom navigation
          body = IndexedStack(
            index: _mobileTabIndex,
            children: [
              PatternCanvas(controller: widget.studioController),
              ConfigSidebar(
                controller: widget.studioController,
                onApplied: () => setState(() => _mobileTabIndex = 0),
              ),
              ColorReportPanel(controller: widget.studioController),
            ],
          );
        }

        return Scaffold(
          appBar: DarNegarTopBar(
            localeController: widget.localeController,
            studioController: widget.studioController,
            onOpenExport: _openExportDialog,
            onOpenAbout: _openAboutScreen,
          ),
          body: Column(
            children: [
              if (widget.studioController.errorMessage != null)
                MaterialBanner(
                  backgroundColor: theme.colorScheme.errorContainer,
                  content: Text(
                    widget.studioController.errorMessage == 'invalid_image'
                        ? l10n.errorInvalidImage
                        : widget.studioController.errorMessage!,
                    style: TextStyle(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        widget.studioController.loadSamplePattern();
                        if (!isDesktop && !isTablet) {
                          setState(() => _mobileTabIndex = 0);
                        }
                      },
                      child: Text(l10n.loadSample),
                    ),
                    TextButton(
                      onPressed: widget.studioController.clearError,
                      child: Text(l10n.close),
                    ),
                  ],
                ),
              Expanded(child: body),
            ],
          ),
          bottomNavigationBar: (!isDesktop && !isTablet)
              ? NavigationBar(
                  selectedIndex: _mobileTabIndex,
                  onDestinationSelected: (idx) =>
                      setState(() => _mobileTabIndex = idx),
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.grid_view_outlined),
                      selectedIcon: const Icon(Icons.grid_view_rounded),
                      label: l10n.tabStudio,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.tune_outlined),
                      selectedIcon: const Icon(Icons.tune_rounded),
                      label: l10n.tabSettings,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.pie_chart_outline_rounded),
                      selectedIcon: const Icon(Icons.pie_chart_rounded),
                      label: l10n.tabColorReport,
                    ),
                  ],
                )
              : null,
        );
      },
    );
  }
}
