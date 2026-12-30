import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

enum _DragHandle { none, move, topLeft, topRight, bottomLeft, bottomRight }

/// Pure-Flutter responsive image crop dialog (works across Web, Windows, Android, iOS).
/// Returns a normalized [Rect] in [0..1] coordinates, or null if cancelled.
class ImageCropDialog extends StatefulWidget {
  const ImageCropDialog({
    super.key,
    required this.imageBytes,
    required this.imageWidth,
    required this.imageHeight,
    required this.isAlreadyCropped,
    this.onResetOriginal,
  });

  final Uint8List imageBytes;
  final int imageWidth;
  final int imageHeight;
  final bool isAlreadyCropped;
  final VoidCallback? onResetOriginal;

  @override
  State<ImageCropDialog> createState() => _ImageCropDialogState();
}

class _ImageCropDialogState extends State<ImageCropDialog> {
  // Normalized crop rect in [0..1]
  Rect _crop = const Rect.fromLTWH(0.08, 0.08, 0.84, 0.84);
  double? _lockedAspect; // width / height in image pixel space
  _DragHandle _activeHandle = _DragHandle.none;
  Offset? _lastNormPos;

  static const double _minSize = 0.08;

  void _applyAspectPreset(double? aspect) {
    setState(() {
      _lockedAspect = aspect;
      if (aspect == null) return;
      final imgAspect = widget.imageWidth / math.max(1, widget.imageHeight);
      // Normalized ratio = desiredAspect / imgAspect
      final normRatio = aspect / imgAspect;
      double w = 0.86;
      double h = w / normRatio;
      if (h > 0.86) {
        h = 0.86;
        w = h * normRatio;
      }
      w = w.clamp(_minSize, 1.0);
      h = h.clamp(_minSize, 1.0);
      _crop = Rect.fromLTWH((1.0 - w) / 2, (1.0 - h) / 2, w, h);
    });
  }

  _DragHandle _hitTestHandle(Offset normPos) {
    const tol = 0.075;
    if ((normPos - _crop.topLeft).distance <= tol) return _DragHandle.topLeft;
    if ((normPos - _crop.topRight).distance <= tol) return _DragHandle.topRight;
    if ((normPos - _crop.bottomLeft).distance <= tol) {
      return _DragHandle.bottomLeft;
    }
    if ((normPos - _crop.bottomRight).distance <= tol) {
      return _DragHandle.bottomRight;
    }
    if (_crop.contains(normPos)) return _DragHandle.move;
    return _DragHandle.none;
  }

  void _onPanStart(DragStartDetails details, Size boxSize) {
    final norm = Offset(
      (details.localPosition.dx / boxSize.width).clamp(0.0, 1.0),
      (details.localPosition.dy / boxSize.height).clamp(0.0, 1.0),
    );
    _activeHandle = _hitTestHandle(norm);
    _lastNormPos = norm;
  }

  void _onPanUpdate(DragUpdateDetails details, Size boxSize) {
    if (_activeHandle == _DragHandle.none || _lastNormPos == null) return;
    final norm = Offset(
      (details.localPosition.dx / boxSize.width).clamp(0.0, 1.0),
      (details.localPosition.dy / boxSize.height).clamp(0.0, 1.0),
    );
    final delta = norm - _lastNormPos!;
    _lastNormPos = norm;

    setState(() {
      var l = _crop.left;
      var t = _crop.top;
      var r = _crop.right;
      var b = _crop.bottom;

      switch (_activeHandle) {
        case _DragHandle.move:
          final dx = delta.dx.clamp(-l, 1.0 - r);
          final dy = delta.dy.clamp(-t, 1.0 - b);
          l += dx;
          r += dx;
          t += dy;
          b += dy;
        case _DragHandle.topLeft:
          l = (l + delta.dx).clamp(0.0, r - _minSize);
          t = (t + delta.dy).clamp(0.0, b - _minSize);
        case _DragHandle.topRight:
          r = (r + delta.dx).clamp(l + _minSize, 1.0);
          t = (t + delta.dy).clamp(0.0, b - _minSize);
        case _DragHandle.bottomLeft:
          l = (l + delta.dx).clamp(0.0, r - _minSize);
          b = (b + delta.dy).clamp(t + _minSize, 1.0);
        case _DragHandle.bottomRight:
          r = (r + delta.dx).clamp(l + _minSize, 1.0);
          b = (b + delta.dy).clamp(t + _minSize, 1.0);
        case _DragHandle.none:
          break;
      }

      if (_lockedAspect != null && _activeHandle != _DragHandle.move) {
        final imgAspect = widget.imageWidth / math.max(1, widget.imageHeight);
        final normRatio = _lockedAspect! / imgAspect;
        final w = (r - l).clamp(_minSize, 1.0);
        final desiredH = (w / normRatio).clamp(_minSize, 1.0);
        if (_activeHandle == _DragHandle.topLeft ||
            _activeHandle == _DragHandle.topRight) {
          t = (b - desiredH).clamp(0.0, b - _minSize);
        } else {
          b = (t + desiredH).clamp(t + _minSize, 1.0);
        }
      }

      _crop = Rect.fromLTRB(l, t, r, b);
    });
  }

  void _onPanEnd(DragEndDetails _) {
    _activeHandle = _DragHandle.none;
    _lastNormPos = null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cropWpx = (_crop.width * widget.imageWidth).round();
    final cropHpx = (_crop.height * widget.imageHeight).round();

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.crop_rounded, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.cropImage,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            '$cropWpx × $cropHpx ${l10n.unitPx}',
            textDirection: TextDirection.ltr,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 560,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                ChoiceChip(
                  label: Text(l10n.cropFree),
                  selected: _lockedAspect == null,
                  onSelected: (_) => _applyAspectPreset(null),
                ),
                ChoiceChip(
                  label: const Text('1:1'),
                  selected: _lockedAspect == 1.0,
                  onSelected: (_) => _applyAspectPreset(1.0),
                ),
                ChoiceChip(
                  label: const Text('2:3'),
                  selected: _lockedAspect == 2 / 3,
                  onSelected: (_) => _applyAspectPreset(2 / 3),
                ),
                ChoiceChip(
                  label: const Text('3:2'),
                  selected: _lockedAspect == 3 / 2,
                  onSelected: (_) => _applyAspectPreset(3 / 2),
                ),
                ChoiceChip(
                  label: const Text('3:4'),
                  selected: _lockedAspect == 3 / 4,
                  onSelected: (_) => _applyAspectPreset(3 / 4),
                ),
                ChoiceChip(
                  label: const Text('4:3'),
                  selected: _lockedAspect == 4 / 3,
                  onSelected: (_) => _applyAspectPreset(4 / 3),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 390),
              child: Center(
                child: AspectRatio(
                  aspectRatio:
                      widget.imageWidth / math.max(1, widget.imageHeight),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final boxSize = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      return GestureDetector(
                        onPanStart: (d) => _onPanStart(d, boxSize),
                        onPanUpdate: (d) => _onPanUpdate(d, boxSize),
                        onPanEnd: _onPanEnd,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(
                              widget.imageBytes,
                              fit: BoxFit.fill,
                              gaplessPlayback: true,
                            ),
                            CustomPaint(
                              painter: _CropOverlayPainter(_crop),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.isAlreadyCropped && widget.onResetOriginal != null)
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onResetOriginal!();
            },
            icon: const Icon(Icons.restore_rounded, size: 18),
            label: Text(l10n.resetToOriginal),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(_crop),
          icon: const Icon(Icons.check_rounded, size: 18),
          label: Text(l10n.applyCrop),
        ),
      ],
    );
  }
}

class _CropOverlayPainter extends CustomPainter {
  _CropOverlayPainter(this.normCrop);

  final Rect normCrop;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(
      normCrop.left * size.width,
      normCrop.top * size.height,
      normCrop.right * size.width,
      normCrop.bottom * size.height,
    );

    // Dim outside area
    final dimPaint = Paint()..color = Colors.black.withValues(alpha: 0.52);
    final path = Path()
      ..addRect(Offset.zero & size)
      ..addRect(rect)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, dimPaint);

    // Rule of thirds guide lines
    final thirdPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 0.8;
    for (var i = 1; i <= 2; i++) {
      final gx = rect.left + rect.width * (i / 3.0);
      final gy = rect.top + rect.height * (i / 3.0);
      canvas.drawLine(Offset(gx, rect.top), Offset(gx, rect.bottom), thirdPaint);
      canvas.drawLine(Offset(rect.left, gy), Offset(rect.right, gy), thirdPaint);
    }

    // Bright crop border
    final borderPaint = Paint()
      ..color = DarNegarTheme.saffronGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRect(rect, borderPaint);

    // 4 Corner handles
    final handlePaint = Paint()..color = Colors.white;
    final handleBorder = Paint()
      ..color = DarNegarTheme.lapisBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (final pt in [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ]) {
      canvas.drawCircle(pt, 7, handlePaint);
      canvas.drawCircle(pt, 7, handleBorder);
    }
  }

  @override
  bool shouldRepaint(_CropOverlayPainter oldDelegate) =>
      oldDelegate.normCrop != normCrop;
}
