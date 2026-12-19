import 'dart:io';

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugPrint, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'venue_signage_recognizer.dart';

/// On-device Latin-script OCR backend powered by Google ML Kit Text Recognition.
///
/// Privacy guarantees:
/// - All text recognition runs locally on the device.
/// - Images are never uploaded to any server.
/// - Temporary still-image files captured for scanning are deleted in `finally`
///   after OCR finishes.
class MlKitTextRecognitionBackend implements TextRecognitionBackend {
  MlKitTextRecognitionBackend({
    this._recognizer,
  });

  TextRecognizer? _recognizer;
  bool _disposed = false;

  @override
  bool get isAvailable =>
      !_disposed &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  TextRecognizer _getOrCreateRecognizer() {
    return _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);
  }

  @override
  Future<String?> recognizeTextFromFile(String filePath) async {
    if (_disposed || filePath.trim().isEmpty) {
      return null;
    }

    try {
      final inputImage = InputImage.fromFilePath(filePath);
      final recognizer = _getOrCreateRecognizer();
      final recognized = await recognizer.processImage(inputImage);
      final text = recognized.text.trim();
      return text.isEmpty ? null : text;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('[WorldLens/OCR] On-device recognition error: $error');
      }
      return null;
    } finally {
      await _deleteTempFileSafely(filePath);
    }
  }

  Future<void> _deleteTempFileSafely(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore cleanup failures so OCR flow never crashes the camera.
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    final recognizer = _recognizer;
    _recognizer = null;
    if (recognizer != null) {
      recognizer.close().catchError((Object _) {
        // Ignore teardown errors when closing native ML Kit resources.
      });
    }
  }
}
