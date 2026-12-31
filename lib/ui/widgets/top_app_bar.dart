import 'package:material_ui/material_ui.dart';

import '../../core/locale/app_locale_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/sample_pattern_generator.dart';
import '../../state/studio_controller.dart';
import 'sample_gallery_dialog.dart';

class DarNegarTopBar extends StatelessWidget implements PreferredSizeWidget {
  const DarNegarTopBar({
    super.key,
    required this.localeController,
    required this.studioController,
    required this.onOpenExport,
    required this.onOpenAbout,
  });

  final AppLocaleController localeController;
  final StudioController studioController;
  final VoidCallback onOpenExport;
  final VoidCallback onOpenAbout;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 720;
    final isNarrow = screenWidth < 460;

    return AppBar(
      toolbarHeight: 64,
      titleSpacing: isCompact ? 10 : 16,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isNarrow ? 34 : 38,
            height: isNarrow ? 34 : 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [DarNegarTheme.madderCrimson, DarNegarTheme.saffronGold],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            child: Icon(
              Icons.grid_on_rounded,
              color: Colors.white,
              size: isNarrow ? 20 : 22,
            ),
          ),
          SizedBox(width: isNarrow ? 8 : 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.appTitle,
                  style: TextStyle(
                    fontSize: isNarrow ? 16 : 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (!isCompact)
                  Text(
                    l10n.appSubtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.white.withValues(alpha: 0.78),
                      fontWeight: FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (!isCompact) ...[
          TextButton.icon(
            onPressed: studioController.isProcessing
                ? null
                : studioController.pickImageFromDevice,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: const Icon(Icons.add_photo_alternate_outlined, size: 19),
            label: Text(l10n.loadImage),
          ),
          const SizedBox(width: 4),
          TextButton.icon(
            onPressed: studioController.isProcessing
                ? null
                : () async {
                    final selected = await showDialog<SamplePatternType>(
                      context: context,
                      builder: (_) => const SampleGalleryDialog(),
                    );
                    if (selected != null) {
                      await studioController.loadSamplePattern(selected);
                    }
                  },
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFF3D28B),
            ),
            icon: const Icon(Icons.auto_awesome_mosaic_outlined, size: 19),
            label: Text(l10n.loadSample),
          ),
          const SizedBox(width: 6),
        ] else ...[
          IconButton(
            visualDensity: isNarrow ? VisualDensity.compact : VisualDensity.standard,
            tooltip: l10n.loadImage,
            onPressed: studioController.isProcessing
                ? null
                : studioController.pickImageFromDevice,
            icon: const Icon(Icons.add_photo_alternate_outlined),
          ),
        ],

        // Export button
        if (studioController.result != null)
          Padding(
            padding: EdgeInsetsDirectional.only(end: isNarrow ? 2 : 6),
            child: isCompact
                ? IconButton(
                    visualDensity: isNarrow ? VisualDensity.compact : VisualDensity.standard,
                    tooltip: l10n.exportFiles,
                    onPressed: onOpenExport,
                    icon: const Icon(Icons.file_download_outlined),
                  )
                : FilledButton.icon(
                    onPressed: onOpenExport,
                    style: FilledButton.styleFrom(
                      backgroundColor: DarNegarTheme.saffronGold,
                      foregroundColor: const Color(0xFF1A140A),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                    ),
                    icon: const Icon(Icons.file_download_outlined, size: 18),
                    label: Text(
                      l10n.exportFiles,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
          ),

        // 8-Language Switcher
        PopupMenuButton<String>(
          tooltip: l10n.language,
          onSelected: localeController.setLocale,
          itemBuilder: (context) => AppLocaleController.supportedLanguages
              .map(
                (lang) => PopupMenuItem<String>(
                  value: lang.code,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          lang.code.toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          lang.nativeName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (lang.code == localeController.locale.languageCode)
                        Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                    ],
                  ),
                ),
              )
              .toList(),
          child: Container(
            margin: EdgeInsetsDirectional.only(end: isNarrow ? 2 : 6),
            padding: EdgeInsets.symmetric(
              horizontal: isNarrow ? 7 : 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language_rounded, size: 16, color: Colors.white),
                const SizedBox(width: 4),
                Text(
                  isNarrow
                      ? localeController.locale.languageCode.toUpperCase()
                      : localeController.currentLanguage.nativeName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Theme toggle
        IconButton(
          visualDensity: isNarrow ? VisualDensity.compact : VisualDensity.standard,
          tooltip: localeController.themeMode == ThemeMode.dark
              ? l10n.themeLight
              : l10n.themeDark,
          onPressed: localeController.toggleTheme,
          icon: Icon(
            localeController.themeMode == ThemeMode.dark
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
          ),
        ),
        // About button
        IconButton(
          visualDensity: isNarrow ? VisualDensity.compact : VisualDensity.standard,
          tooltip: l10n.aboutTitle,
          onPressed: onOpenAbout,
          icon: const Icon(Icons.info_outline_rounded),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
