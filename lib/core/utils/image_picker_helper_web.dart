import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'image_picker_helper.dart';

const String _kInputContainerId = '__darnegar_image_picker_container';
const int _kChunkSizeBytes = 1024 * 1024; // 1 MB
const int _kMaxCanvasFallbackSide = 2048;

_ActiveWebPickSession? _activeSession;

class _ActiveWebPickSession {
  _ActiveWebPickSession({
    required this.completer,
    required this.cleanup,
  });

  final Completer<PickedImageData?> completer;
  final void Function() cleanup;

  void cancel() {
    cleanup();
    if (!completer.isCompleted) {
      completer.complete(null);
    }
  }
}

web.Element _ensureContainer() {
  final existing = web.document.querySelector('#$_kInputContainerId');
  if (existing != null) return existing;

  final container = web.document.createElement('div')
    ..id = _kInputContainerId
    ..setAttribute('style', 'display:none;');
  web.document.body?.append(container);
  return container;
}

/// Web image picker that avoids `fetch('blob:...')` failures on Android Chrome
/// (such as Samsung One UI / Android Photo Picker throwing `TypeError: Failed to fetch`).
///
/// Key protections:
/// 1. Keeps the `<input type="file">` attached to the DOM until reading finishes.
/// 2. Reads bytes directly via `File.arrayBuffer()`, retrying briefly if the
///    Android content provider handle is still settling, then falling back to
///    `FileReader`, chunked `Blob.slice().arrayBuffer()`, and finally an
///    `<img>` -> `<canvas>` PNG transcode.
Future<PickedImageData?> pickImagePlatform() {
  // Cancel any stale unfinished picker session (e.g. browser dismissed without `cancel` event).
  _activeSession?.cancel();
  _activeSession = null;

  final completer = Completer<PickedImageData?>();
  final container = _ensureContainer();

  final input = web.document.createElement('input') as web.HTMLInputElement
    ..type = 'file'
    ..accept = 'image/*'
    ..style.display = 'none';

  var handled = false;
  late final JSFunction onChangeJs;
  late final JSFunction onCancelJs;

  void cleanup() {
    input.removeEventListener('change', onChangeJs);
    input.removeEventListener('cancel', onCancelJs);
    if (input.parentNode == container) {
      container.removeChild(input);
    }
  }

  final session = _ActiveWebPickSession(
    completer: completer,
    cleanup: cleanup,
  );
  _activeSession = session;

  void finish(PickedImageData? data, {Object? error, StackTrace? stackTrace}) {
    cleanup();
    if (identical(_activeSession, session)) {
      _activeSession = null;
    }
    if (completer.isCompleted) return;
    if (error != null) {
      completer.completeError(error, stackTrace);
    } else {
      completer.complete(data);
    }
  }

  onChangeJs = ((web.Event _) async {
    if (handled) return;
    handled = true;

    try {
      final files = input.files;
      final file = (files != null && files.length > 0) ? files.item(0) : null;
      if (file == null) {
        finish(null);
        return;
      }

      final bytes = await _readFileBytesResilient(file);
      if (bytes == null || bytes.isEmpty) {
        finish(null, error: 'invalid_image');
        return;
      }

      finish(
        PickedImageData(
          bytes: bytes,
          name: file.name.isEmpty ? 'image.png' : file.name,
        ),
      );
    } catch (e, st) {
      finish(null, error: e, stackTrace: st);
    }
  }).toJS;

  onCancelJs = ((web.Event _) {
    if (handled) return;
    handled = true;
    finish(null);
  }).toJS;

  input.addEventListener('change', onChangeJs);
  input.addEventListener('cancel', onCancelJs);
  container.append(input);

  // Must be triggered synchronously inside the user gesture call stack.
  input.click();

  return completer.future;
}

Future<Uint8List?> _readFileBytesResilient(web.File file) async {
  // Stage 1: Direct Blob.arrayBuffer() (with one brief retry for Android content:// URIs)
  for (var attempt = 0; attempt < 2; attempt++) {
    try {
      final buffer = await file.arrayBuffer().toDart;
      final bytes = buffer.toDart.asUint8List();
      if (bytes.isNotEmpty) return bytes;
    } catch (_) {
      if (attempt == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 120));
      }
    }
  }

  // Stage 2: Classic FileReader.readAsArrayBuffer()
  try {
    final bytes = await _readWithFileReader(file);
    if (bytes != null && bytes.isNotEmpty) return bytes;
  } catch (_) {
    // Fall through to next stage
  }

  // Stage 3: Chunked Blob.slice().arrayBuffer() for large mobile photos
  try {
    final bytes = await _readInChunks(file);
    if (bytes != null && bytes.isNotEmpty) return bytes;
  } catch (_) {
    // Fall through to next stage
  }

  // Stage 4: Decode via browser <img> -> <canvas> -> PNG blob
  try {
    final bytes = await _transcodeBlobViaCanvas(file);
    if (bytes != null && bytes.isNotEmpty) return bytes;
  } catch (_) {
    // All strategies exhausted
  }

  return null;
}

Future<Uint8List?> _readWithFileReader(web.Blob blob) {
  final completer = Completer<Uint8List?>();
  final reader = web.FileReader();

  late final JSFunction onLoad;
  late final JSFunction onError;
  late final JSFunction onAbort;

  void detach() {
    reader.removeEventListener('load', onLoad);
    reader.removeEventListener('error', onError);
    reader.removeEventListener('abort', onAbort);
  }

  onLoad = ((web.Event _) {
    detach();
    if (!completer.isCompleted) {
      final result = reader.result as JSArrayBuffer?;
      completer.complete(result?.toDart.asUint8List());
    }
  }).toJS;

  onError = ((web.Event _) {
    detach();
    if (!completer.isCompleted) {
      completer.complete(null);
    }
  }).toJS;

  onAbort = ((web.Event _) {
    detach();
    if (!completer.isCompleted) {
      completer.complete(null);
    }
  }).toJS;

  reader.addEventListener('load', onLoad);
  reader.addEventListener('error', onError);
  reader.addEventListener('abort', onAbort);
  reader.readAsArrayBuffer(blob);

  return completer.future;
}

Future<Uint8List?> _readInChunks(web.Blob blob) async {
  final totalSize = blob.size;
  if (totalSize <= 0) return null;

  final builder = BytesBuilder(copy: false);
  for (var start = 0; start < totalSize; start += _kChunkSizeBytes) {
    final end = math.min(start + _kChunkSizeBytes, totalSize);
    final chunk = blob.slice(start, end);
    final buffer = await chunk.arrayBuffer().toDart;
    builder.add(buffer.toDart.asUint8List());
  }
  return builder.takeBytes();
}

Future<Uint8List?> transcodeToPngFallbackPlatform(Uint8List bytes) async {
  if (bytes.isEmpty) return null;
  try {
    final blob = web.Blob(<web.BlobPart>[bytes.toJS].toJS);
    return await _transcodeBlobViaCanvas(blob);
  } catch (_) {
    return null;
  }
}

Future<Uint8List?> _transcodeBlobViaCanvas(web.Blob blob) async {
  final url = web.URL.createObjectURL(blob);
  try {
    final imgEl = web.HTMLImageElement();
    final loadCompleter = Completer<bool>();

    late final JSFunction onLoad;
    late final JSFunction onError;

    void detach() {
      imgEl.removeEventListener('load', onLoad);
      imgEl.removeEventListener('error', onError);
    }

    onLoad = ((web.Event _) {
      detach();
      if (!loadCompleter.isCompleted) loadCompleter.complete(true);
    }).toJS;

    onError = ((web.Event _) {
      detach();
      if (!loadCompleter.isCompleted) loadCompleter.complete(false);
    }).toJS;

    imgEl.addEventListener('load', onLoad);
    imgEl.addEventListener('error', onError);
    imgEl.src = url;

    final loaded = await loadCompleter.future;
    if (!loaded || imgEl.naturalWidth <= 0 || imgEl.naturalHeight <= 0) {
      return null;
    }

    var targetW = imgEl.naturalWidth;
    var targetH = imgEl.naturalHeight;
    final maxSide = math.max(targetW, targetH);
    if (maxSide > _kMaxCanvasFallbackSide) {
      final scale = _kMaxCanvasFallbackSide / maxSide;
      targetW = math.max(1, (targetW * scale).round());
      targetH = math.max(1, (targetH * scale).round());
    }

    final canvas = web.HTMLCanvasElement()
      ..width = targetW
      ..height = targetH;
    final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
    if (ctx == null) return null;

    ctx.drawImage(imgEl, 0, 0, targetW, targetH);

    final blobCompleter = Completer<web.Blob?>();
    canvas.toBlob(
      ((web.Blob? outBlob) {
        if (!blobCompleter.isCompleted) {
          blobCompleter.complete(outBlob);
        }
      }).toJS,
      'image/png',
    );

    final outBlob = await blobCompleter.future;
    if (outBlob == null) return null;

    final buffer = await outBlob.arrayBuffer().toDart;
    return buffer.toDart.asUint8List();
  } finally {
    web.URL.revokeObjectURL(url);
  }
}
