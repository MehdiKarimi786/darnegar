import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/sample_pattern_generator.dart';

/// Visual gallery dialog letting users pick from all 6 prepared Persian carpet
/// and tableau-rug sample artworks.
class SampleGalleryDialog extends StatefulWidget {
  const SampleGalleryDialog({super.key});

  @override
  State<SampleGalleryDialog> createState() => _SampleGalleryDialogState();
}

class _SampleGalleryDialogState extends State<SampleGalleryDialog> {
  static final Map<SamplePatternType, Uint8List> _thumbCache = {};

  @override
  void initState() {
    super.initState();
    _ensureThumbnails();
  }

  void _ensureThumbnails() {
    for (final spec in SamplePatternGenerator.catalog) {
      _thumbCache.putIfAbsent(
        spec.type,
        () => SamplePatternGenerator.generatePng(
          spec.type,
          width: 144,
          height: spec.width > spec.height ? 104 : 184,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final langCode = Localizations.localeOf(context).languageCode;

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.auto_awesome_mosaic_outlined,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.loadSample,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 680,
        child: SingleChildScrollView(
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: SamplePatternGenerator.catalog.map((spec) {
              final thumb = _thumbCache[spec.type];
              return SizedBox(
                width: 210,
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(spec.type),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 136,
                          width: double.infinity,
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.45),
                          padding: const EdgeInsets.all(8),
                          child: thumb != null
                              ? Image.memory(
                                  thumb,
                                  fit: BoxFit.contain,
                                  gaplessPlayback: true,
                                )
                              : const Center(
                                  child: CircularProgressIndicator(),
                                ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                spec.localizedTitle(langCode),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                spec.localizedSubtitle(langCode),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: spec.accentColors
                                    .map(
                                      (argb) => Container(
                                        width: 14,
                                        height: 14,
                                        margin: const EdgeInsetsDirectional.only(
                                          end: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Color(argb),
                                          borderRadius:
                                              BorderRadius.circular(3),
                                          border:
                                              Border.all(color: Colors.black26),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
