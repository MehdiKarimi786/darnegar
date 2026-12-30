import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/carpet_pattern_result.dart';
import '../../state/studio_controller.dart';

class PatternCanvas extends StatelessWidget {
  const PatternCanvas({
    super.key,
    required this.controller,
  });

  final StudioController controller;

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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Wrap(
            spacing: 10,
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
                    icon: const Icon(Icons.grid_view_rounded, size: 16),
                  ),
                  ButtonSegment(
                    value: CanvasViewMode.compare,
                    label: Text(l10n.viewCompare),
                    icon: const Icon(Icons.compare_rounded, size: 16),
                  ),
                  ButtonSegment(
                    value: CanvasViewMode.original,
                    label: Text(l10n.viewOriginal),
                    icon: const Icon(Icons.photo_outlined, size: 16),
                  ),
                ],
                selected: {controller.viewMode},
                onSelectionChanged: (s) => controller.setViewMode(s.first),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilterChip(
                    selected: controller.showKnotGrid,
                    label: Text(l10n.showKnotGrid),
                    avatar: const Icon(Icons.grid_on_rounded, size: 16),
                    onSelected: controller.setShowKnotGrid,
                  ),
                  if (controller.isProcessing) ...[
                    const SizedBox(width: 10),
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),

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
                maxScale: 12.0,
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
                            controller.inspectKnotAtNormalized(nx, ny);
                          },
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
                                      ),
                                    ),
                                  ),
                              ],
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

        // Bottom Status & Knot Inspector Bar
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

class _KnotStatusFooter extends StatelessWidget {
  const _KnotStatusFooter({
    required this.controller,
    required this.result,
  });

  final StudioController controller;
  final CarpetPatternResult result;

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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Text(
            '${result.report.sourceName}  •  ${result.gridWidth}×${result.gridHeight} (${result.report.activeColorCount} ${l10n.colorCountLabel})',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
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
  _KnotGridPainter({required this.cols, required this.rows});

  final int cols;
  final int rows;

  @override
  void paint(Canvas canvas, Size size) {
    final stepX = size.width / cols;
    final stepY = size.height / rows;

    final minorPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.16)
      ..strokeWidth = 0.5;
    final majorPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.48)
      ..strokeWidth = 1.1;

    final drawMinor = stepX >= 4.0 && stepY >= 4.0;

    for (var x = 0; x <= cols; x++) {
      final isMajor = x % 10 == 0 || x == cols;
      if (!isMajor && !drawMinor) continue;
      final px = x * stepX;
      canvas.drawLine(
        Offset(px, 0),
        Offset(px, size.height),
        isMajor ? majorPaint : minorPaint,
      );
    }

    for (var y = 0; y <= rows; y++) {
      final rajFromBottom = rows - y;
      final isMajor = rajFromBottom % 10 == 0 || y == 0 || y == rows;
      if (!isMajor && !drawMinor) continue;
      final py = y * stepY;
      canvas.drawLine(
        Offset(0, py),
        Offset(size.width, py),
        isMajor ? majorPaint : minorPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_KnotGridPainter oldDelegate) =>
      oldDelegate.cols != cols || oldDelegate.rows != rows;
}
