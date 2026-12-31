import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/carpet_pattern_result.dart';
import '../../models/grid_style_config.dart';
import '../../services/color_science.dart';
import '../../state/studio_controller.dart';
import '../../services/sample_pattern_generator.dart';
import 'image_crop_dialog.dart';
import 'sample_gallery_dialog.dart';

class PatternCanvas extends StatefulWidget {
  const PatternCanvas({
    super.key,
    required this.controller,
  });

  final StudioController controller;

  @override
  State<PatternCanvas> createState() => _PatternCanvasState();
}

class _PatternCanvasState extends State<PatternCanvas> {
  StudioController get controller => widget.controller;

  bool _isPanTool = false;
  bool _isDraggingPan = false;
  ({int col, int row})? _hoveredKnot;

  MouseCursor _resolveCanvasCursor() {
    final canPan = !controller.isKnotEditorMode || _isPanTool;
    if (canPan) {
      return _isDraggingPan
          ? SystemMouseCursors.grabbing
          : SystemMouseCursors.grab;
    }
    if (controller.isEyedropperActive) {
      return SystemMouseCursors.precise;
    }
    return SystemMouseCursors.cell;
  }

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

        // Reprocessing indicator bar (especially helpful after mobile Apply auto-switch)
        if (controller.isProcessing)
          const LinearProgressIndicator(minHeight: 3),

        // Knot Paint Editor Bar (visible when Knot Editor is active)
        if (controller.isKnotEditorMode)
          _KnotEditorToolbar(
            controller: controller,
            result: res,
            isPanTool: _isPanTool,
            onTogglePanTool: (v) => setState(() => _isPanTool = v),
            onBrushPicked: () {
              if (_isPanTool) setState(() => _isPanTool = false);
            },
            onAddCustomYarn: () {
              if (_isPanTool) setState(() => _isPanTool = false);
              _openAddYarnColorDialog(context);
            },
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
                maxScale: 24.0,
                panEnabled: (!controller.isKnotEditorMode || _isPanTool) && controller.viewMode != CanvasViewMode.compare,
                onInteractionStart: (_) {
                  if (!controller.isKnotEditorMode || _isPanTool) {
                    setState(() => _isDraggingPan = true);
                  }
                },
                onInteractionEnd: (_) {
                  if (_isDraggingPan) {
                    setState(() => _isDraggingPan = false);
                  }
                },
                boundaryMargin: const EdgeInsets.all(60),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: AspectRatio(
                    aspectRatio: res.gridWidth / res.gridHeight,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isPaintingActive =
                            controller.isKnotEditorMode && !_isPanTool;
                        return MouseRegion(
                          cursor: _resolveCanvasCursor(),
                          onHover: (event) {
                            if (!isPaintingActive) return;
                            final col = (event.localPosition.dx /
                                    constraints.maxWidth *
                                    res.gridWidth)
                                .floor()
                                .clamp(0, res.gridWidth - 1);
                            final row = (event.localPosition.dy /
                                    constraints.maxHeight *
                                    res.gridHeight)
                                .floor()
                                .clamp(0, res.gridHeight - 1);
                            if (_hoveredKnot?.col != col ||
                                _hoveredKnot?.row != row) {
                              setState(
                                () => _hoveredKnot = (col: col, row: row),
                              );
                            }
                          },
                          onExit: (_) {
                            if (_hoveredKnot != null) {
                              setState(() => _hoveredKnot = null);
                            }
                          },
                          child: GestureDetector(
                            onTapDown: isPaintingActive ||
                                    !controller.isKnotEditorMode
                                ? (details) {
                                    final nx = details.localPosition.dx /
                                        constraints.maxWidth;
                                    final ny = details.localPosition.dy /
                                        constraints.maxHeight;
                                    controller.paintOrInspectAtNormalized(
                                      nx,
                                      ny,
                                    );
                                  }
                                : null,
                            onPanStart: isPaintingActive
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
                            onPanUpdate: isPaintingActive
                                ? (details) {
                                    final nx = details.localPosition.dx /
                                        constraints.maxWidth;
                                    final ny = details.localPosition.dy /
                                        constraints.maxHeight;
                                    final col = (nx * res.gridWidth)
                                        .floor()
                                        .clamp(0, res.gridWidth - 1);
                                    final row = (ny * res.gridHeight)
                                        .floor()
                                        .clamp(0, res.gridHeight - 1);
                                    if (_hoveredKnot?.col != col ||
                                        _hoveredKnot?.row != row) {
                                      setState(
                                        () =>
                                            _hoveredKnot = (col: col, row: row),
                                      );
                                    }
                                    controller.paintOrInspectAtNormalized(
                                      nx,
                                      ny,
                                      isDrag: true,
                                    );
                                  }
                                : null,
                            onPanEnd: isPaintingActive
                                ? (_) => controller.endPaintStroke()
                                : null,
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
                                  if (isPaintingActive &&
                                      _hoveredKnot != null &&
                                      controller.viewMode ==
                                          CanvasViewMode.quantized)
                                    IgnorePointer(
                                      child: CustomPaint(
                                        painter: _HoverKnotPreviewPainter(
                                          cols: res.gridWidth,
                                          rows: res.gridHeight,
                                          col: _hoveredKnot!.col,
                                          row: _hoveredKnot!.row,
                                          previewColor: controller
                                                  .isEyedropperActive
                                              ? null
                                              : Color(
                                                  res.paletteArgb[controller
                                                      .selectedBrushIndex
                                                      .clamp(
                                                        0,
                                                        res.paletteArgb.length -
                                                            1,
                                                      )],
                                                ),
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
                                  if (controller.viewMode ==
                                      CanvasViewMode.compare)
                                    Positioned.fill(
                                      child: MouseRegion(
                                        cursor:
                                            SystemMouseCursors.resizeLeftRight,
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTapDown: (details) {
                                            final isRtl =
                                                Directionality.of(context) ==
                                                    TextDirection.rtl;
                                            final nx = (details.localPosition.dx /
                                                    constraints.maxWidth)
                                                .clamp(0.0, 1.0);
                                            controller.setCompareSplit(
                                              isRtl ? 1.0 - nx : nx,
                                            );
                                          },
                                          onHorizontalDragStart: (details) {
                                            final isRtl =
                                                Directionality.of(context) ==
                                                    TextDirection.rtl;
                                            final nx = (details.localPosition.dx /
                                                    constraints.maxWidth)
                                                .clamp(0.0, 1.0);
                                            controller.setCompareSplit(
                                              isRtl ? 1.0 - nx : nx,
                                            );
                                          },
                                          onHorizontalDragUpdate: (details) {
                                            final isRtl =
                                                Directionality.of(context) ==
                                                    TextDirection.rtl;
                                            final nx = (details.localPosition.dx /
                                                    constraints.maxWidth)
                                                .clamp(0.0, 1.0);
                                            controller.setCompareSplit(
                                              isRtl ? 1.0 - nx : nx,
                                            );
                                          },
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
                    value: controller.compareSplit.clamp(0.0, 1.0),
                    min: 0.0,
                    max: 1.0,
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
        final isRtl = Directionality.of(context) == TextDirection.rtl;
        return Stack(
          fit: StackFit.expand,
          children: [
            quantizedImg,
            ClipRect(
              clipper: _HorizontalSplitClipper(
                controller.compareSplit,
                fromRight: isRtl,
              ),
              child: originalImg,
            ),
            IgnorePointer(
              child: CustomPaint(
                painter: _CompareDividerPainter(
                  fraction: controller.compareSplit,
                  fromRight: isRtl,
                ),
              ),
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
    required this.isPanTool,
    required this.onTogglePanTool,
    required this.onBrushPicked,
    required this.onAddCustomYarn,
  });

  final StudioController controller;
  final CarpetPatternResult result;
  final bool isPanTool;
  final ValueChanged<bool> onTogglePanTool;
  final VoidCallback onBrushPicked;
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
                    !isPanTool &&
                    !controller.isEyedropperActive &&
                    controller.selectedBrushIndex == i;
                final code = 'C${(i + 1).toString().padLeft(2, '0')}';
                return Tooltip(
                  message: code,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      onBrushPicked();
                      controller.selectBrushPaletteIndex(i);
                    },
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
                selected: !isPanTool && controller.isEyedropperActive,
                label: Text(l10n.eyedropper),
                avatar: const Icon(Icons.colorize_rounded, size: 15),
                onSelected: (v) {
                  if (v) onTogglePanTool(false);
                  controller.setEyedropperActive(v);
                },
              ),
              FilterChip(
                visualDensity: VisualDensity.compact,
                selected: isPanTool,
                label: const Icon(Icons.pan_tool_outlined, size: 16),
                onSelected: (v) {
                  if (v) controller.setEyedropperActive(false);
                  onTogglePanTool(v);
                },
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
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${_formattedDimensions(l10n)}  •  ${result.gridWidth}×${result.gridHeight}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                padding: const EdgeInsets.all(2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final entry in [
                      (DimensionUnit.cm, l10n.cmUnit),
                      (DimensionUnit.mm, l10n.unitMm),
                      (DimensionUnit.px, l10n.unitPx),
                    ])
                      InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () => controller.setDimensionUnit(entry.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: controller.dimensionUnit == entry.$1
                                ? theme.colorScheme.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            entry.$2,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: controller.dimensionUnit == entry.$1
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (inspected != null && inspectedColor != null)
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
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
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: DarNegarTheme.saffronGold.withValues(alpha: 0.75),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      'assets/images/darnegar_logo.png',
                      fit: BoxFit.cover,
                    ),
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
                    onPressed: () async {
                      final selected = await showDialog<SamplePatternType>(
                        context: context,
                        builder: (_) => const SampleGalleryDialog(),
                      );
                      if (selected != null) {
                        await controller.loadSamplePattern(selected);
                      }
                    },
                    icon: const Icon(Icons.auto_awesome_mosaic_outlined),
                    label: Text(l10n.trySamplePattern),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: SamplePatternGenerator.catalog.map((spec) {
                    final lang = Localizations.localeOf(context).languageCode;
                    return ActionChip(
                      visualDensity: VisualDensity.compact,
                      avatar: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Color(spec.accentColors.first),
                          shape: BoxShape.circle,
                        ),
                      ),
                      label: Text(
                        spec.localizedTitle(lang),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      onPressed: () => controller.loadSamplePattern(spec.type),
                    );
                  }).toList(),
                ),
                ],
              ),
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
  _HorizontalSplitClipper(this.fraction, {this.fromRight = false});

  final double fraction;
  final bool fromRight;

  @override
  Rect getClip(Size size) {
    final splitW = size.width * fraction;
    if (fromRight) {
      return Rect.fromLTWH(size.width - splitW, 0, splitW, size.height);
    }
    return Rect.fromLTWH(0, 0, splitW, size.height);
  }

  @override
  bool shouldReclip(_HorizontalSplitClipper oldClipper) =>
      oldClipper.fraction != fraction || oldClipper.fromRight != fromRight;
}

class _CompareDividerPainter extends CustomPainter {
  _CompareDividerPainter({
    required this.fraction,
    required this.fromRight,
  });

  final double fraction;
  final bool fromRight;

  @override
  void paint(Canvas canvas, Size size) {
    if (fraction <= 0.001 || fraction >= 0.999) return;
    final x = fromRight ? size.width * (1.0 - fraction) : size.width * fraction;

    // Subtle dark halo + crisp saffron-gold vertical split line
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..strokeWidth = 4.0,
    );
    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      Paint()
        ..color = DarNegarTheme.saffronGold
        ..strokeWidth = 2.2,
    );

    // Center divider handle dot
    final center = Offset(x, size.height / 2);
    canvas.drawCircle(
      center,
      7,
      Paint()..color = DarNegarTheme.saffronGold,
    );
    canvas.drawCircle(
      center,
      7,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(_CompareDividerPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.fromRight != fromRight;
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
    final minStep = math.min(stepX, stepY);

    // Keep inner 1x1 sub-row/sub-column lines always visible while preventing
    // them from completely covering knot cells on high-density patterns.
    final maxSafeInnerStroke = math.max(0.22, minStep * 0.42);
    final effectiveInnerStroke =
        (style.innerThickness * 0.45).clamp(0.18, maxSafeInnerStroke);

    final minorPaint = Paint()
      ..color = style.innerColor.withValues(alpha: 0.85)
      ..strokeWidth = effectiveInnerStroke;
    final majorPaint = Paint()
      ..color = style.outerColor.withValues(alpha: 0.95)
      ..strokeWidth = style.outerThickness.clamp(0.5, 5.0);

    if (style.showInnerLines) {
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
    final minCell = math.min(cellW, cellH);

    // Exact 1-knot (smallest gereh) bounding rectangle with inward-inset strokes
    // so the selection frame never bleeds onto adjacent knots at any grid density or zoom.
    final cellRect = Rect.fromLTWH(
      knot.colZeroBased * cellW,
      knot.rowFromTop * cellH,
      cellW,
      cellH,
    );

    final outerWidth = (minCell * 0.24).clamp(0.16, 1.4);
    final innerWidth = (minCell * 0.14).clamp(0.10, 0.85);

    final outerRect = cellRect.deflate(math.min(outerWidth / 2, minCell * 0.25));
    final innerRect = cellRect.deflate(math.min(innerWidth / 2, minCell * 0.25));

    final outerStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerWidth;
    final innerStroke = Paint()
      ..color = const Color(0xFFFF1744)
      ..style = PaintingStyle.stroke
      ..strokeWidth = innerWidth;

    canvas.drawRect(outerRect, outerStroke);
    canvas.drawRect(innerRect, innerStroke);
  }

  @override
  bool shouldRepaint(_SelectedKnotHighlightPainter oldDelegate) =>
      oldDelegate.knot != knot ||
      oldDelegate.cols != cols ||
      oldDelegate.rows != rows;
}

class _HoverKnotPreviewPainter extends CustomPainter {
  _HoverKnotPreviewPainter({
    required this.cols,
    required this.rows,
    required this.col,
    required this.row,
    required this.previewColor,
  });

  final int cols;
  final int rows;
  final int col;
  final int row;
  final Color? previewColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final minCell = math.min(cellW, cellH);

    final cellRect = Rect.fromLTWH(col * cellW, row * cellH, cellW, cellH);

    if (previewColor != null) {
      canvas.drawRect(
        cellRect,
        Paint()..color = previewColor!.withValues(alpha: 0.72),
      );
    }

    final borderWidth = (minCell * 0.16).clamp(0.14, 1.0);
    final insetRect = cellRect.deflate(math.min(borderWidth / 2, minCell * 0.2));
    canvas.drawRect(
      insetRect,
      Paint()
        ..color = Colors.amberAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderWidth,
    );
  }

  @override
  bool shouldRepaint(_HoverKnotPreviewPainter oldDelegate) =>
      oldDelegate.col != col ||
      oldDelegate.row != row ||
      oldDelegate.previewColor != previewColor ||
      oldDelegate.cols != cols ||
      oldDelegate.rows != rows;
}