import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/carpet_config.dart';
import '../../state/studio_controller.dart';

class ConfigSidebar extends StatelessWidget {
  const ConfigSidebar({
    super.key,
    required this.controller,
    this.onApplied,
  });

  final StudioController controller;
  final VoidCallback? onApplied;

  static const List<int> _shanehOptions = [500, 700, 1000, 1200, 1500];
  static const List<int> _tarakomOptions = [1000, 1500, 2100, 2550, 3000, 3600, 4500];
  static const List<int> _rajOptions = [25, 30, 35, 40, 45, 50, 60, 70];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cfg = controller.config;
    final theme = Theme.of(context);

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
        // 1. Target Carpet Device
        _SectionCard(
          title: l10n.deviceMode,
          icon: Icons.precision_manufacturing_outlined,
          child: Column(
            children: [
              _DeviceOptionTile(
                selected: cfg.deviceType == CarpetDeviceType.handKnotted,
                icon: Icons.grid_4x4_rounded,
                title: l10n.deviceHandKnotted,
                subtitle: l10n.deviceHandDesc,
                onTap: () => controller.updateConfig(
                  cfg.copyWith(deviceType: CarpetDeviceType.handKnotted),
                ),
              ),
              const SizedBox(height: 8),
              _DeviceOptionTile(
                selected: cfg.deviceType == CarpetDeviceType.machineLoom,
                icon: Icons.view_module_rounded,
                title: l10n.deviceMachineLoom,
                subtitle: l10n.deviceMachineDesc,
                onTap: () => controller.updateConfig(
                  cfg.copyWith(deviceType: CarpetDeviceType.machineLoom),
                ),
              ),
              const SizedBox(height: 8),
              _DeviceOptionTile(
                selected: cfg.deviceType == CarpetDeviceType.tuftingCnc,
                icon: Icons.polyline_rounded,
                title: l10n.deviceTuftingCnc,
                subtitle: l10n.deviceTuftingDesc,
                onTap: () => controller.updateConfig(
                  cfg.copyWith(deviceType: CarpetDeviceType.tuftingCnc),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. Dimensions & Loom Density
        _SectionCard(
          title: l10n.carpetDimensions,
          icon: Icons.straighten_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SliderMetric(
                label: l10n.widthCm,
                valueLabel: '${cfg.widthCm.toStringAsFixed(0)} ${l10n.cmUnit}',
                value: cfg.widthCm.clamp(20, 400),
                min: 20,
                max: 400,
                divisions: 76,
                onChanged: (v) => controller.updateConfig(
                  cfg.copyWith(widthCm: v.roundToDouble()),
                ),
              ),
              _SliderMetric(
                label: l10n.heightCm,
                valueLabel: '${cfg.heightCm.toStringAsFixed(0)} ${l10n.cmUnit}',
                value: cfg.heightCm.clamp(20, 500),
                min: 20,
                max: 500,
                divisions: 96,
                onChanged: (v) => controller.updateConfig(
                  cfg.copyWith(heightCm: v.roundToDouble()),
                ),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  l10n.lockAspectRatio,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                value: cfg.lockAspectRatio,
                onChanged: (v) => controller.updateConfig(
                  cfg.copyWith(lockAspectRatio: v),
                ),
              ),
              const Divider(height: 16),

              // Device-specific density controls
              if (cfg.deviceType == CarpetDeviceType.machineLoom) ...[
                Text(
                  l10n.reedShaneh,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _shanehOptions.map((s) {
                    return ChoiceChip(
                      label: Text('$s'),
                      selected: cfg.reedShaneh == s,
                      onSelected: (_) => controller.updateConfig(
                        cfg.copyWith(reedShaneh: s),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.pickTarakom,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _tarakomOptions.map((t) {
                    return ChoiceChip(
                      label: Text('$t'),
                      selected: cfg.pickTarakom == t,
                      onSelected: (_) => controller.updateConfig(
                        cfg.copyWith(pickTarakom: t),
                      ),
                    );
                  }).toList(),
                ),
              ] else if (cfg.deviceType == CarpetDeviceType.handKnotted) ...[
                Text(
                  l10n.rajCount,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _rajOptions.map((r) {
                    return ChoiceChip(
                      label: Text('$r'),
                      selected: cfg.rajCount == r,
                      onSelected: (_) => controller.updateConfig(
                        cfg.copyWith(rajCount: r),
                      ),
                    );
                  }).toList(),
                ),
              ] else ...[
                _SliderMetric(
                  label: l10n.tuftingDensity,
                  valueLabel: '${cfg.tuftingStitchesPer10Cm}',
                  value: cfg.tuftingStitchesPer10Cm.toDouble().clamp(15, 80),
                  min: 15,
                  max: 80,
                  divisions: 65,
                  onChanged: (v) => controller.updateConfig(
                    cfg.copyWith(tuftingStitchesPer10Cm: v.round()),
                  ),
                ),
              ],

              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        l10n.gridResolution,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${cfg.effectiveGridWidth} × ${cfg.effectiveGridHeight}',
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. Yarn Palette & Quantization
        _SectionCard(
          title: l10n.yarnPalette,
          icon: Icons.palette_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SliderMetric(
                label: l10n.colorCount,
                valueLabel: '${cfg.colorCount}',
                value: cfg.colorCount.toDouble().clamp(4, 32),
                min: 4,
                max: 32,
                divisions: 28,
                onChanged: (v) => controller.updateConfig(
                  cfg.copyWith(colorCount: v.round()),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.ditheringMode,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<DitheringMode>(
                initialValue: cfg.ditheringMode,
                isExpanded: true,
                items: [
                  DropdownMenuItem(
                    value: DitheringMode.none,
                    child: Text(l10n.ditherNone),
                  ),
                  DropdownMenuItem(
                    value: DitheringMode.floydSteinberg,
                    child: Text(l10n.ditherFloydSteinberg),
                  ),
                  DropdownMenuItem(
                    value: DitheringMode.orderedBayer,
                    child: Text(l10n.ditherOrdered),
                  ),
                ],
                onChanged: (mode) {
                  if (mode != null) {
                    controller.updateConfig(cfg.copyWith(ditheringMode: mode));
                  }
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  l10n.despeckleFilter,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.despeckleDesc,
                  style: theme.textTheme.labelSmall,
                ),
                value: cfg.despeckleEnabled,
                onChanged: (v) => controller.updateConfig(
                  cfg.copyWith(despeckleEnabled: v),
                ),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  l10n.snapPersianPalette,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.snapPersianPaletteDesc,
                  style: theme.textTheme.labelSmall,
                ),
                value: cfg.snapToPersianPalette,
                onChanged: (v) => controller.updateConfig(
                  cfg.copyWith(snapToPersianPalette: v),
                ),
              ),
            ],
          ),
        ),
            ],
          ),
        ),

        // Sticky Apply & Reset Action Bar (always visible without scrolling)
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: (!controller.hasImage || controller.isProcessing)
                      ? null
                      : () {
                          controller.processCurrentImage();
                          onApplied?.call();
                        },
                  icon: controller.isProcessing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.auto_fix_high_rounded, size: 18),
                  label: Text(l10n.applyChanges),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed:
                    controller.isProcessing ? null : controller.resetConfig,
                child: Text(l10n.resetDefaults),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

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
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _DeviceOptionTile extends StatelessWidget {
  const _DeviceOptionTile({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.65)
              : scheme.surfaceContainerHighest.withValues(alpha: 0.25),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? scheme.primary : null,
                        ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderMetric extends StatelessWidget {
  const _SliderMetric({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valueLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
