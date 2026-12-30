import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

import '../../l10n/app_localizations.dart';
import '../../models/carpet_color_info.dart';
import '../../models/color_analysis_report.dart';
import '../../services/color_science.dart';
import '../../services/shade_family_analyzer.dart';
import '../../state/studio_controller.dart';

class ColorReportPanel extends StatefulWidget {
  const ColorReportPanel({
    super.key,
    required this.controller,
  });

  final StudioController controller;

  @override
  State<ColorReportPanel> createState() => _ColorReportPanelState();
}

class _ColorReportPanelState extends State<ColorReportPanel> {
  int _activeTab = 0; // 0 = Yarn Telemetry, 1 = Shade Families
  ExportFormatType? _exportingFormat;

  StudioController get controller => widget.controller;

  Future<void> _saveReport(ExportFormatType format) async {
    if (_exportingFormat != null) return;
    setState(() => _exportingFormat = format);

    final l10n = AppLocalizations.of(context);
    final langCode = Localizations.localeOf(context).languageCode;
    final messenger = ScaffoldMessenger.of(context);

    try {
      final outcome = await controller.exportFile(
        format,
        languageCode: langCode,
      );
      if (!mounted) return;
      if (outcome.saved) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.exportSuccess(outcome.savedLocation ?? format.name),
            ),
          ),
        );
      } else {
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportCancelled)));
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.exportFailed(e.toString()))),
      );
    } finally {
      if (mounted) {
        setState(() => _exportingFormat = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final res = controller.result;

    if (res == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.pie_chart_outline_rounded,
                size: 48,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.reportTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.emptySubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final report = res.report;
    final langCode = Localizations.localeOf(context).languageCode;
    final numFmt = intl.NumberFormat.decimalPattern();

    String formatWeight(double grams) {
      if (grams >= 1000) {
        return '${(grams / 1000.0).toStringAsFixed(2)} ${l10n.kgUnit}';
      }
      return '${grams.toStringAsFixed(0)} ${l10n.gramsUnit}';
    }

    String harmonyLabel(ColorHarmonyType h) {
      switch (h) {
        case ColorHarmonyType.monochromatic:
          return l10n.harmonyMonochromatic;
        case ColorHarmonyType.analogous:
          return l10n.harmonyAnalogous;
        case ColorHarmonyType.complementary:
          return l10n.harmonyComplementary;
        case ColorHarmonyType.triadic:
          return l10n.harmonyTriadic;
        case ColorHarmonyType.polychromatic:
          return l10n.harmonyPolychromatic;
      }
    }

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Header + Harmony Badge
        Row(
          children: [
            Icon(
              Icons.analytics_outlined,
              color: theme.colorScheme.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.reportTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Chip(
              visualDensity: VisualDensity.compact,
              label: Text(
                harmonyLabel(report.harmonyType),
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Direct Save / Export Report Bar (HTML, PDF, CSV, JSON)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                Icons.file_download_outlined,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              Text(
                '${l10n.saveReport}:',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
              for (final fmt in const [
                (ExportFormatType.htmlReport, 'HTML'),
                (ExportFormatType.pdfReport, 'PDF'),
                (ExportFormatType.csvReport, 'CSV'),
                (ExportFormatType.jsonReport, 'JSON'),
              ])
                ActionChip(
                  visualDensity: VisualDensity.compact,
                  avatar: _exportingFormat == fmt.$1
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                  label: Text(
                    fmt.$2,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: _exportingFormat != null
                      ? null
                      : () => _saveReport(fmt.$1),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 2-Tab Switcher: Yarn Telemetry vs Grouped Shade Families (incl. Skin Tones)
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: 0,
              label: Text(l10n.reportTabYarns),
              icon: const Icon(Icons.pie_chart_outline_rounded, size: 15),
            ),
            ButtonSegment(
              value: 1,
              label: Text(l10n.reportTabShades),
              icon: const Icon(Icons.palette_outlined, size: 15),
            ),
          ],
          selected: {_activeTab},
          onSelectionChanged: (s) => setState(() => _activeTab = s.first),
        ),
        const SizedBox(height: 12),

        if (_activeTab == 1) ...[
          _ShadeFamiliesView(
            report: ShadeFamilyAnalyzer.analyze(report.colors),
            langCode: langCode,
            numFmt: numFmt,
          ),
        ] else ...[

        // KPI Metric Grid (2x2)
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                label: l10n.totalKnots,
                value: numFmt.format(report.totalPhysicalKnots),
                icon: Icons.grid_4x4_rounded,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiTile(
                label: l10n.physicalSize,
                value:
                    '${report.config.widthCm.toStringAsFixed(0)}×${report.config.heightCm.toStringAsFixed(0)} ${l10n.cmUnit}',
                icon: Icons.aspect_ratio_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                label: l10n.estYarnWeight,
                value: formatWeight(report.totalEstimatedWeightGrams),
                icon: Icons.scale_outlined,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiTile(
                label: l10n.estYarnLength,
                value:
                    '${numFmt.format(report.totalEstimatedLengthMeters.round())} ${l10n.metersUnit}',
                icon: Icons.straighten_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Donut Chart & Colorimetry Telemetry Card
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 104,
                      height: 104,
                      child: CustomPaint(
                        painter: _ColorDonutPainter(report.colors),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${report.activeColorCount}',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                l10n.colorCountLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 9.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        children: [
                          _MetricBar(
                            label: l10n.avgBrightness,
                            value: report.averageBrightness,
                            valueText: '${report.averageBrightness.toStringAsFixed(0)}%',
                            color: const Color(0xFFD9A74A),
                          ),
                          const SizedBox(height: 6),
                          _MetricBar(
                            label: l10n.avgSaturation,
                            value: report.averageSaturation,
                            valueText: '${report.averageSaturation.toStringAsFixed(0)}%',
                            color: const Color(0xFF9E2A2B),
                          ),
                          const SizedBox(height: 6),
                          _MetricBar(
                            label: l10n.contrastRatio,
                            value: report.contrastIndex,
                            valueText: '${report.contrastIndex.toStringAsFixed(0)}/100',
                            color: const Color(0xFF1B365D),
                          ),
                          const SizedBox(height: 6),
                          _MetricBar(
                            label: l10n.complexityScore,
                            value: report.weaveComplexityScore,
                            valueText: '${report.weaveComplexityScore.toStringAsFixed(0)}/100',
                            color: const Color(0xFF1F7A8C),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 22),

                // Temperature Balance Bar
                Text(
                  l10n.temperatureBalance,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 12,
                    child: Row(
                      children: [
                        if (report.warmPercentage > 0.2)
                          Expanded(
                            flex: math.max(1, (report.warmPercentage * 10).round()),
                            child: Container(color: const Color(0xFFC84B31)),
                          ),
                        if (report.coolPercentage > 0.2)
                          Expanded(
                            flex: math.max(1, (report.coolPercentage * 10).round()),
                            child: Container(color: const Color(0xFF26679C)),
                          ),
                        if (report.neutralPercentage > 0.2)
                          Expanded(
                            flex: math.max(1, (report.neutralPercentage * 10).round()),
                            child: Container(color: const Color(0xFFA89F91)),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    _TempLegendDot(
                      color: const Color(0xFFC84B31),
                      label: '${l10n.warmColors}: ${report.warmPercentage.toStringAsFixed(1)}%',
                    ),
                    _TempLegendDot(
                      color: const Color(0xFF26679C),
                      label: '${l10n.coolColors}: ${report.coolPercentage.toStringAsFixed(1)}%',
                    ),
                    _TempLegendDot(
                      color: const Color(0xFFA89F91),
                      label: '${l10n.neutralColors}: ${report.neutralPercentage.toStringAsFixed(1)}%',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Yarn Color Breakdown Section
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.yarnBreakdown,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (controller.isolatedPaletteIndex != null)
              TextButton(
                onPressed: controller.clearIsolation,
                child: Text(l10n.clearIsolation),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.clickToIsolate,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),

        ...report.colors.map((c) {
          final isIsolated = controller.isolatedPaletteIndex == c.paletteIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _YarnColorCard(
              info: c,
              langCode: langCode,
              isIsolated: isIsolated,
              weightText: formatWeight(c.estimatedWeightGrams),
              lengthText: '${numFmt.format(c.estimatedLengthMeters.round())} ${l10n.metersUnit}',
              knotsText: '${numFmt.format(c.physicalKnotCount)} ${l10n.knotsUnit}',
              onTap: () => controller.toggleIsolateColor(c.paletteIndex),
              onEdit: () => _showEditYarnDialog(context, c),
            ),
          );
        }),
        ],
      ],
    );
  }

  Future<void> _showEditYarnDialog(
    BuildContext context,
    CarpetColorInfo info,
  ) async {
    final l10n = AppLocalizations.of(context);
    var r = info.r.toDouble();
    var g = info.g.toDouble();
    var b = info.b.toDouble();

    final selectedArgb = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final previewArgb = ColorScience.argbFromRgb(
            r.round(),
            g.round(),
            b.round(),
          );
          final previewHex =
              '#${r.round().toRadixString(16).padLeft(2, '0')}${g.round().toRadixString(16).padLeft(2, '0')}${b.round().toRadixString(16).padLeft(2, '0')}'
                  .toUpperCase();
          return AlertDialog(
            title: Text('${l10n.editColorTitle} (${info.yarnCode})'),
            content: SizedBox(
              width: 340,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 54,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Color(previewArgb),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black26),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          previewHex,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _RgbSlider(
                      label: 'R',
                      value: r,
                      color: Colors.red,
                      onChanged: (v) => setState(() => r = v),
                    ),
                    _RgbSlider(
                      label: 'G',
                      value: g,
                      color: Colors.green,
                      onChanged: (v) => setState(() => g = v),
                    ),
                    _RgbSlider(
                      label: 'B',
                      value: b,
                      color: Colors.blue,
                      onChanged: (v) => setState(() => b = v),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: ColorScience.persianCarpetDyes.map((dye) {
                        return Tooltip(
                          message: '${dye.persianName} — ${dye.englishName}',
                          child: InkWell(
                            onTap: () => setState(() {
                              r = ((dye.argb >> 16) & 0xFF).toDouble();
                              g = ((dye.argb >> 8) & 0xFF).toDouble();
                              b = (dye.argb & 0xFF).toDouble();
                            }),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Color(dye.argb),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: Colors.black26),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(previewArgb),
                child: Text(l10n.applyColor),
              ),
            ],
          );
        },
      ),
    );

    if (selectedArgb != null) {
      controller.updateYarnColor(info.paletteIndex, selectedArgb);
    }
  }
}

class _YarnColorCard extends StatelessWidget {
  const _YarnColorCard({
    required this.info,
    required this.langCode,
    required this.isIsolated,
    required this.weightText,
    required this.lengthText,
    required this.knotsText,
    required this.onTap,
    required this.onEdit,
  });

  final CarpetColorInfo info;
  final String langCode;
  final bool isIsolated;
  final String weightText;
  final String lengthText;
  final String knotsText;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isIsolated ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.7),
          width: isIsolated ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: info.color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.black26),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                info.yarnCode,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                info.dyeMatch.localizedName(langCode),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${info.hex}  •  ${info.cmyk.formatted}  •  ${info.lab.formatted}',
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 10.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    onPressed: onEdit,
                    icon: const Icon(Icons.colorize_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (info.percentage / 100.0).clamp(0.0, 1.0),
                  minHeight: 6,
                  color: info.color,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${info.percentage.toStringAsFixed(1)}%  ($knotsText)',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '$weightText • $lengthText',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: theme.colorScheme.primary),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricBar extends StatelessWidget {
  const _MetricBar({
    required this.label,
    required this.value,
    required this.valueText,
    required this.color,
  });

  final String label;
  final double value;
  final String valueText;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              valueText,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: (value / 100.0).clamp(0.0, 1.0),
            minHeight: 5,
            color: color,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}

class _TempLegendDot extends StatelessWidget {
  const _TempLegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _RgbSlider extends StatelessWidget {
  const _RgbSlider({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 22,
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: 0,
            max: 255,
            activeColor: color,
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 32,
          child: Text('${value.round()}', textAlign: TextAlign.end),
        ),
      ],
    );
  }
}

class _ColorDonutPainter extends CustomPainter {
  _ColorDonutPainter(this.colors);

  final List<CarpetColorInfo> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.butt;

    var startAngle = -math.pi / 2;
    for (final c in colors) {
      if (c.percentage <= 0) continue;
      final sweep = (c.percentage / 100.0) * math.pi * 2;
      paint.color = c.color;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(_ColorDonutPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

class _ShadeFamiliesView extends StatelessWidget {
  const _ShadeFamiliesView({
    required this.report,
    required this.langCode,
    required this.numFmt,
  });

  final ShadeFamilyReport report;
  final String langCode;
  final intl.NumberFormat numFmt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary card
        Card(
          margin: EdgeInsets.zero,
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.shadeSummaryTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    _SummaryChip(
                      label: l10n.shadeMainTitle,
                      count: report.mainEntries.length,
                    ),
                    _SummaryChip(
                      label: l10n.shadeSecondaryTitle,
                      count: report.secondaryEntries.length,
                    ),
                    _SummaryChip(
                      label: l10n.shadeSingleTitle,
                      count: report.singleEntries.length,
                    ),
                    _SummaryChip(
                      label: l10n.shadeNewTitle,
                      count: report.newEntries.length,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        _ShadeCategoryCard(
          title: l10n.shadeMainTitle,
          accentColor: const Color(0xFF1B365D),
          entries: report.mainEntries,
          langCode: langCode,
          numFmt: numFmt,
          emptyLabel: l10n.shadeNoneFound,
          knotsUnit: l10n.knotsUnit,
        ),
        const SizedBox(height: 10),
        _ShadeCategoryCard(
          title: l10n.shadeSecondaryTitle,
          accentColor: const Color(0xFF2E7D32),
          entries: report.secondaryEntries,
          langCode: langCode,
          numFmt: numFmt,
          emptyLabel: l10n.shadeNoneFound,
          knotsUnit: l10n.knotsUnit,
        ),
        const SizedBox(height: 10),
        _ShadeCategoryCard(
          title: l10n.shadeSingleTitle,
          accentColor: const Color(0xFF6A4C93),
          entries: report.singleEntries,
          langCode: langCode,
          numFmt: numFmt,
          emptyLabel: l10n.shadeNoneFound,
          knotsUnit: l10n.knotsUnit,
        ),
        const SizedBox(height: 10),
        _ShadeCategoryCard(
          title: l10n.shadeNewTitle,
          accentColor: const Color(0xFFD97706),
          entries: report.newEntries,
          langCode: langCode,
          numFmt: numFmt,
          emptyLabel: l10n.shadeNoneFound,
          knotsUnit: l10n.knotsUnit,
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Text(
        '$label: $count',
        style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ShadeCategoryCard extends StatelessWidget {
  const _ShadeCategoryCard({
    required this.title,
    required this.accentColor,
    required this.entries,
    required this.langCode,
    required this.numFmt,
    required this.emptyLabel,
    required this.knotsUnit,
  });

  final String title;
  final Color accentColor;
  final List<ShadeFamilyEntry> entries;
  final String langCode;
  final intl.NumberFormat numFmt;
  final String emptyLabel;
  final String knotsUnit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${entries.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  emptyLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              )
            else
              ...entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(entry.argb),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: Colors.black26),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.localizedLabel(langCode),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${entry.percentage.toStringAsFixed(1)}% (${numFmt.format(entry.knotCount)} $knotsUnit)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
