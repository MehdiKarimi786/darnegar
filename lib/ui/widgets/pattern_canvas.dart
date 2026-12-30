import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/carpet_pattern_result.dart';
import '../../models/grid_style_config.dart';
import '../../services/color_science.dart';
import '../../state/studio_controller.dart';
import 'image_crop_dialog.dart';

class PatternCanvas extends StatelessWidget {
  const PatternCanvas({
    super.key,
    required this.controller,
  });

  final StudioController controller;

  Future<void> _openCropDialog(BuildContext context) async {
    final bytes = controller.sourceBytes;
    if (bytes == null) return;
    final rect = await showDialog<Rect>(
      context: context,
      builder: (_) => ImageCropDialog(
        imageBytes: bytes,
        imageWidth: controller.sourceWidth,
        imageHeight: controller.sourceHeight,
        isAlreadyCropped: controller.isCropped,
        onResetOriginal: controller.resetToOriginalImage,
      ),
    );
    if (rect != null) {
      await controller.cropCurrentImage(rect);
    }
  }

  Future<void> _openAddYarnColorDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    var r = 162.0;
    var g = 34.0;
    var b = 38.0;

    final argb = await showDialog<int>(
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
            title: Text(l10n.addCustomYarn),
            content: SizedBox(
              width: 320,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 48,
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
                          vertical: 3,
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
                    const SizedBox(height: 10),
                    _SimpleRgbRow(
                      label: 'R',
                      value: r,
                      color: Colors.red,
                      onChanged: (v) => setState(() => r = v),
                    ),
                    _SimpleRgbRow(
                      label: 'G',
                      value: g,
                      color: Colors.green,
                      onChanged: (v) => setState(() => g = v),
                    ),
                    _SimpleRgbRow(
                      label: 'B',
                      value: b,
                      color: Colors.blue,
                      onChanged: (v) => setState(() => b = v),
                    ),
                    const SizedBox(height: 8),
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

    if (argb != null) {
      controller.addCustomYarnColor(argb);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final res = controller.result;

    if (controller.isProcessing && res == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              l10n.processingPattern,
              style: theme.textTheme.titleSmall,
            ),
          ],
        ),
      );
    }

    if (res == null) {
      return _EmptyStudioState(controller: controller);
    }

    final isolatedIdx = controller.isolatedPaletteIndex;
    final isolatedColor = (isolatedIdx != null &&
            isolatedIdx >= 0 &&
            isolatedIdx < res.report.colors.length)
        ? res.report.colors[isolatedIdx]
        : null;

    return Column(
      children: [
        // Top Canvas Toolbar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              SegmentedButton<CanvasViewMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: CanvasViewMode.quantized,
                    label: Text(l10n.viewQuantized),
                    icon: const Icon(Icons.grid_view_rounded, size: 15),
                  ),
                  ButtonSegment(
                    value: CanvasViewMode.compare,
                    label: Text(l10n.viewCompare),
                    icon: const Icon(Icons.compare_rounded, size: 15),
                  ),
                  ButtonSegment(
                    value: CanvasViewMode.original,
                    label: Text(l10n.viewOriginal),
                    icon: const Icon(Icons.photo_outlined, size: 15),
                  ),
                ],
                selected: {controller.viewMode},
                onSelectionChanged: (s) => controller.setViewMode(s.first),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilterChip(
                    selected: controller.isKnotEditorMode,
                    label: Text(l10n.knotPaintEditor),
                    avatar: const Icon(Icons.brush_rounded, size: 15),
                    onSelected: controller.setKnotEditorMode,
                  ),
                  FilterChip(
                    selected: controller.showKnotGrid,
                    label: Text(l10n.showKnotGrid),
                    avatar: const Icon(Icons.grid_on_rounded, size: 15),
                    onSelected: controller.setShowKnotGrid,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.crop_rounded, size: 15),
                    label: Text(l10n.cropImage),
                    onPressed: controller.isProcessing
                        ? null
                        : () => _openCropDialog(context),
                  ),
                  if (controller.isCropped)
                    Tooltip(
                      message: l10n.resetToOriginal,
                      child: IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: controller.isProcessing
                            ? null
                            : controller.resetToOriginalImage,
                        icon: const Icon(Icons.restore_rounded, size: 19),
                      ),
                    ),
                  if (controller.isProcessing)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ],
          ),
        ),

        // Knot Paint Editor Bar (visible when Knot Editor is active)
        if (controller.isKnotEditorMode)
          _KnotEditorToolbar(
            controller: controller,
            result: res,
            onAddCustomYarn: () => _openAddYarnColorDialog(context),
          ),

        // Customizable 10x10 Outer Frame & Inner Sub-Row Grid Styling Bar
        if (controller.showKnotGrid &&
            controller.viewMode != CanvasViewMode.original)
          _GridStyleBar(controller: controller),

        // Isolated Yarn Banner
        if (isolatedColor != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.7),
            child: Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: isolatedColor.color,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.black26),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${l10n.isolatedColorBanner(isolatedColor.yarnCode)} — ${isolatedColor.hex} (${isolatedColor.percentage.toStringAsFixed(1)}%)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: controller.clearIsolation,
                  child: Text(l10n.clearIsolation),
                ),
              ],
            ),
          ),

        // Main Interactive Viewport
        Expanded(
          child: Container(
            width: double.infinity,
            color: theme.brightness == Brightness.dark
                ? const Color(0xFF0C0F14)
                : const Color(0xFFEBE5DA),
            child: Center(
              child: InteractiveViewer(
                minScale: 0.6,
                maxScale: 14.0,
                panEnabled: !controller.isKnotEditorMode,
                boundaryMargin: const EdgeInsets.all(60),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: AspectRatio(
                    aspectRatio: res.gridWidth / res.gridHeight,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return GestureDetector(
                          onTapDown: (details) {
                            final nx =
                                details.localPosition.dx / constraints.maxWidth;
                            final ny =
                                details.localPosition.dy / constraints.maxHeight;
                            controller.paintOrInspectAtNormalized(nx, ny);
                          },
                          onPanStart: controller.isKnotEditorMode
                              ? (details) {
                                  controller.beginPaintStroke();
                                  final nx = details.localPosition.dx /
                                      constraints.maxWidth;
                                  final ny = details.localPosition.dy /
                                      constraints.maxHeight;
                                  controller.paintOrInspectAtNormalized(
                                    nx,
                                    ny,
                                    isDrag: true,
                                  );
                                }
                              : null,
                          onPanUpdate: controller.isKnotEditorMode
                              ? (details) {
                                  final nx = details.localPosition.dx /
                                      constraints.maxWidth;
                                  final ny = details.localPosition.dy /
                                      constraints.maxHeight;
                                  controller.paintOrInspectAtNormalized(
                                    nx,
                                    ny,
                                    isDrag: true,
                                  );
                                }
                              : null,
                          onPanEnd: controller.isKnotEditorMode
                              ? (_) => controller.endPaintStroke()
                              : null,
                          child: MouseRegion(
                            cursor: controller.isKnotEditorMode
                                ? SystemMouseCursors.precise
                                : SystemMouseCursors.click,
                            child: Container(
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.22),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                                border: Border.all(
                                  color: Colors.black.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  _buildViewportImage(res),
                                  if (controller.showKnotGrid &&
                                      controller.viewMode !=
                                          CanvasViewMode.original)
                                    IgnorePointer(
                                      child: CustomPaint(
                                        painter: _KnotGridPainter(
                                          cols: res.gridWidth,
                                          rows: res.gridHeight,
                                          style: controller.gridStyle,
                                        ),
                                      ),
                                    ),
                                  if (controller.inspectedKnot != null &&
                                      controller.viewMode ==
                                          CanvasViewMode.quantized)
                                    IgnorePointer(
                                      child: CustomPaint(
                                        painter: _SelectedKnotHighlightPainter(
                                          cols: res.gridWidth,
                                          rows: res.gridHeight,
                                          knot: controller.inspectedKnot!,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // Compare Slider bar when in Compare mode
        if (controller.viewMode == CanvasViewMode.compare)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            color: theme.cardTheme.color,
            child: Row(
              children: [
                Text(l10n.viewOriginal, style: theme.textTheme.labelSmall),
                Expanded(
                  child: Slider(
                    value: controller.compareSplit,
                    min: 0.05,
                    max: 0.95,
                    onChanged: controller.setCompareSplit,
                  ),
                ),
                Text(l10n.viewQuantized, style: theme.textTheme.labelSmall),
              ],
            ),
          ),

        // Bottom Status, Dimension Unit Switcher (cm/mm/px) & Knot Inspector Bar
        _KnotStatusFooter(controller: controller, result: res),
      ],
    );
  }

  Widget _buildViewportImage(CarpetPatternResult res) {
    final quantizedBytes = controller.activeQuantizedPreviewPng!;
    final quantizedImg = Image.memory(
      quantizedBytes,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.none,
      gaplessPlayback: true,
    );
    final originalImg = Image.memory(
      res.originalPreviewPng,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
    );

    switch (controller.viewMode) {
      case CanvasViewMode.quantized:
        return quantizedImg;
      case CanvasViewMode.original:
        return originalImg;
      case CanvasViewMode.compare:
        return Stack(
          fit: StackFit.expand,
          children: [
            quantizedImg,
            ClipRect(
              clipper: _HorizontalSplitClipper(controller.compareSplit),
              child: originalImg,
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final x = constraints.maxWidth * controller.compareSplit;
                return Positioned(
                  left: x - 1,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 2.5,
                    color: DarNegarTheme.saffronGold,
                  ),
                );
              },
            ),
          ],
        );
    }
  }
}

class _KnotEditorToolbar extends StatelessWidget {
  const _KnotEditorToolbar({
    required this.controller,
    required this.result,
    required this.onAddCustomYarn,
  });

  final StudioController controller;
  final CarpetPatternResult result;
  final VoidCallback onAddCustomYarn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.35),
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Yarn palette brush swatches
              ...List.generate(result.paletteArgb.length, (i) {
                final selected =
                    !controller.isEyedropperActive &&
                    controller.selectedBrushIndex == i;
                final code = 'C${(i + 1).toString().padLeft(2, '0')}';
                return Tooltip(
                  message: code,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => controller.selectBrushPaletteIndex(i),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Color(result.paletteArgb[i]),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: selected
                              ? theme.colorScheme.primary
                              : Colors.black38,
                          width: selected ? 2.6 : 1,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              // Add new custom yarn color
              if (result.paletteArgb.length < 32)
                Tooltip(
                  message: l10n.addCustomYarn,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: onAddCustomYarn,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: theme.colorScheme.primary),
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 6),
              FilterChip(
                visualDensity: VisualDensity.compact,
                selected: controller.isEyedropperActive,
                label: Text(l10n.eyedropper),
                avatar: const Icon(Icons.colorize_rounded, size: 15),
                onSelected: controller.setEyedropperActive,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.undoAction,
                onPressed: controller.canUndo ? controller.undoKnotEdit : null,
                icon: const Icon(Icons.undo_rounded, size: 19),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.redoAction,
                onPressed: controller.canRedo ? controller.redoKnotEdit : null,
                icon: const Icon(Icons.redo_rounded, size: 19),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.paintHint,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _GridStyleBar extends StatelessWidget {
  const _GridStyleBar({required this.controller});

  final StudioController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = controller.gridStyle;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Outer 10x10 frame color & thickness
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${l10n.outerGridLabel}:',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              ...GridStyleConfig.outerColorPresets.map(
                (argb) => Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: _GridColorDot(
                    argb: argb,
                    selected: style.outerColorArgb == argb,
                    onTap: () => controller.updateGridStyle(
                      style.copyWith(outerColorArgb: argb),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 82,
                child: Slider(
                  value: style.outerThickness.clamp(0.5, 5.0),
                  min: 0.5,
                  max: 5.0,
                  divisions: 9,
                  onChanged: (v) => controller.updateGridStyle(
                    style.copyWith(outerThickness: v),
                  ),
                ),
              ),
              Text(
                style.outerThickness.toStringAsFixed(1),
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),

          // Inner 1x1 sub-row/sub-col color & thickness
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 22,
                width: 24,
                child: Checkbox(
                  value: style.showInnerLines,
                  onChanged: (v) => controller.updateGridStyle(
                    style.copyWith(showInnerLines: v ?? true),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '${l10n.innerGridLabel}:',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              ...GridStyleConfig.innerColorPresets.map(
                (argb) => Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: _GridColorDot(
                    argb: argb,
                    selected: style.innerColorArgb == argb,
                    onTap: () => controller.updateGridStyle(
                      style.copyWith(innerColorArgb: argb),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 74,
                child: Slider(
                  value: style.innerThickness.clamp(0.2, 3.0),
                  min: 0.2,
                  max: 3.0,
                  divisions: 14,
                  onChanged: style.showInnerLines
                      ? (v) => controller.updateGridStyle(
                            style.copyWith(innerThickness: v),
                          )
                      : null,
                ),
              ),
              Text(
                style.innerThickness.toStringAsFixed(1),
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GridColorDot extends StatelessWidget {
  const _GridColorDot({
    required this.argb,
    required this.selected,
    required this.onTap,
  });

  final int argb;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: onTap,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: Color(argb),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade500,
            width: selected ? 2.2 : 1,
          ),
        ),
      ),
    );
  }
}

class _KnotStatusFooter extends StatelessWidget {
  const _KnotStatusFooter({
    required this.controller,
    required this.result,
  });

  final StudioController controller;
  final CarpetPatternResult result;

  String _formattedDimensions(AppLocalizations l10n) {
    final cfg = result.report.config;
    switch (controller.dimensionUnit) {
      case DimensionUnit.cm:
        return '${cfg.widthCm.toStringAsFixed(1)} × ${cfg.heightCm.toStringAsFixed(1)} ${l10n.cmUnit}';
      case DimensionUnit.mm:
        return '${(cfg.widthCm * 10).toStringAsFixed(0)} × ${(cfg.heightCm * 10).toStringAsFixed(0)} ${l10n.unitMm}';
      case DimensionUnit.px:
        return '${result.report.sourceWidth} × ${result.report.sourceHeight} ${l10n.unitPx}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final inspected = controller.inspectedKnot;
    final inspectedColor = (inspected != null &&
            inspected.paletteIndex < result.report.colors.length)
        ? result.report.colors[inspected.paletteIndex]
        : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${_formattedDimensions(l10n)}  •  ${result.gridWidth}×${result.gridHeight}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              DropdownButtonHideUnderline(
                child: DropdownButton<DimensionUnit>(
                  isDense: true,
                  value: controller.dimensionUnit,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: DimensionUnit.cm,
                      child: Text(l10n.cmUnit),
                    ),
                    DropdownMenuItem(
                      value: DimensionUnit.mm,
                      child: Text(l10n.unitMm),
                    ),
                    DropdownMenuItem(
                      value: DimensionUnit.px,
                      child: Text(l10n.unitPx),
                    ),
                  ],
                  onChanged: (u) {
                    if (u != null) controller.setDimensionUnit(u);
                  },
                ),
              ),
            ],
          ),
          if (inspected != null && inspectedColor != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: inspectedColor.color,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: Colors.black38),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${l10n.rowLabel} ${inspected.rowFromBottom} • '
                  '${l10n.colLabel} ${inspected.colFromLeft} • '
                  '${l10n.yarnCodeLabel}: ${inspectedColor.yarnCode} (${inspectedColor.hex})',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            )
          else
            Text(
              l10n.readyStatus,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyStudioState extends StatelessWidget {
  const _EmptyStudioState({required this.controller});

  final StudioController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        DarNegarTheme.lapisBlue,
                        DarNegarTheme.madderCrimson,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.texture_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.emptyTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.emptySubtitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: controller.pickImageFromDevice,
                    icon: const Icon(Icons.upload_file_rounded),
                    label: Text(l10n.dropOrPickImage),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: controller.loadSamplePattern,
                    icon: const Icon(Icons.auto_awesome_mosaic_outlined),
                    label: Text(l10n.trySamplePattern),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SimpleRgbRow extends StatelessWidget {
  const _SimpleRgbRow({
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

class _HorizontalSplitClipper extends CustomClipper<Rect> {
  _HorizontalSplitClipper(this.fraction);
  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction, size.height);

  @override
  bool shouldReclip(_HorizontalSplitClipper oldClipper) =>
      oldClipper.fraction != fraction;
}

class _KnotGridPainter extends CustomPainter {
  _KnotGridPainter({
    required this.cols,
    required this.rows,
    required this.style,
  });

  final int cols;
  final int rows;
  final GridStyleConfig style;

  @override
  void paint(Canvas canvas, Size size) {
    final stepX = size.width / cols;
    final stepY = size.height / rows;

    final minorPaint = Paint()
      ..color = style.innerColor.withValues(alpha: 0.65)
      ..strokeWidth = style.innerThickness.clamp(0.2, 3.0);
    final majorPaint = Paint()
      ..color = style.outerColor.withValues(alpha: 0.92)
      ..strokeWidth = style.outerThickness.clamp(0.5, 5.0);

    final drawMinor = style.showInnerLines && stepX >= 3.2 && stepY >= 3.2;

    if (drawMinor) {
      for (var x = 1; x < cols; x++) {
        if (x % 10 == 0) continue;
        final px = x * stepX;
        canvas.drawLine(Offset(px, 0), Offset(px, size.height), minorPaint);
      }
      for (var y = 1; y < rows; y++) {
        final rajFromBottom = rows - y;
        if (rajFromBottom % 10 == 0) continue;
        final py = y * stepY;
        canvas.drawLine(Offset(0, py), Offset(size.width, py), minorPaint);
      }
    }

    for (var x = 0; x <= cols; x++) {
      if (x % 10 != 0 && x != cols) continue;
      final px = x * stepX;
      canvas.drawLine(Offset(px, 0), Offset(px, size.height), majorPaint);
    }

    for (var y = 0; y <= rows; y++) {
      final rajFromBottom = rows - y;
      if (rajFromBottom % 10 != 0 && y != 0 && y != rows) continue;
      final py = y * stepY;
      canvas.drawLine(Offset(0, py), Offset(size.width, py), majorPaint);
    }
  }

  @override
  bool shouldRepaint(_KnotGridPainter oldDelegate) =>
      oldDelegate.cols != cols ||
      oldDelegate.rows != rows ||
      oldDelegate.style != style;
}

class _SelectedKnotHighlightPainter extends CustomPainter {
  _SelectedKnotHighlightPainter({
    required this.cols,
    required this.rows,
    required this.knot,
  });

  final int cols;
  final int rows;
  final InspectedKnot knot;

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final rect = Rect.fromLTWH(
      knot.colZeroBased * cellW,
      knot.rowFromTop * cellH,
      cellW,
      cellH,
    );

    final outerStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    final innerStroke = Paint()
      ..color = const Color(0xFFFF1744)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    canvas.drawRect(rect, outerStroke);
    canvas.drawRect(rect, innerStroke);
  }

  @override
  bool shouldRepaint(_SelectedKnotHighlightPainter oldDelegate) =>
      oldDelegate.knot != knot ||
      oldDelegate.cols != cols ||
      oldDelegate.rows != rows;
}
