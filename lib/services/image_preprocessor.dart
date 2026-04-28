// lib/services/image_preprocessor.dart
// ══════════════════════════════════════════════════════════════
// FASE 4 — PRE-PROCESSING GAMBAR
// Mengubah foto mentah → tensor siap masuk model
// ══════════════════════════════════════════════════════════════

import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../models/classification_result.dart';
import '../utils/app_constants.dart';

// ── Konstanta normalisasi ImageNet (untuk ResNet-50) ──────────
// Nilai ini dari statistik dataset ImageNet
const List<double> _kMean = [0.485, 0.456, 0.406]; // R, G, B
const List<double> _kStd  = [0.229, 0.224, 0.225]; // R, G, B

class ImagePreprocessor {
  final ModelType modelType;

  const ImagePreprocessor({required this.modelType});

  // ── STEP 1: Baca file gambar dari disk ────────────────────
  img.Image _decode(String path) {
    final bytes   = File(path).readAsBytesSync();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception('Gagal membaca gambar: $path');
    return decoded;
  }

  // ── STEP 2: Resize → 224×224 (bilinear interpolation) ────
  img.Image _resize(img.Image src) => img.copyResize(
    src,
    width:         AppConstants.inputSize,
    height:        AppConstants.inputSize,
    interpolation: img.Interpolation.linear,
  );

  // ── STEP 3a: Normalisasi ResNet-50 ────────────────────────
  // Formula: (pixel/255 - mean) / std
  // Output range: ~[-2.1, 2.6] per channel
  Float32List _normalizeResNet(img.Image resized) {
    final total  = AppConstants.inputSize * AppConstants.inputSize * AppConstants.inputChannels;
    final buffer = Float32List(total);
    var   idx    = 0;

    for (var y = 0; y < AppConstants.inputSize; y++) {
      for (var x = 0; x < AppConstants.inputSize; x++) {
        final px = resized.getPixel(x, y);
        buffer[idx++] = (px.r / 255.0 - _kMean[0]) / _kStd[0]; // R
        buffer[idx++] = (px.g / 255.0 - _kMean[1]) / _kStd[1]; // G
        buffer[idx++] = (px.b / 255.0 - _kMean[2]) / _kStd[2]; // B
      }
    }
    return buffer;
  }

  // ── STEP 3b: Normalisasi EfficientNet-B0 ─────────────────
  // Formula: (pixel / 127.5) - 1.0
  // Output range: [-1.0, 1.0] per channel
  Float32List _normalizeEfficientNet(img.Image resized) {
    final total  = AppConstants.inputSize * AppConstants.inputSize * AppConstants.inputChannels;
    final buffer = Float32List(total);
    var   idx    = 0;

    for (var y = 0; y < AppConstants.inputSize; y++) {
      for (var x = 0; x < AppConstants.inputSize; x++) {
        final px = resized.getPixel(x, y);
        buffer[idx++] = (px.r / 127.5) - 1.0; // R → [-1, 1]
        buffer[idx++] = (px.g / 127.5) - 1.0; // G → [-1, 1]
        buffer[idx++] = (px.b / 127.5) - 1.0; // B → [-1, 1]
      }
    }
    return buffer;
  }

  // ── STEP 4: Bentuk tensor 4D [1, H, W, C] ─────────────────
  // Format yang diterima tflite_flutter
  List<List<List<List<double>>>> toInputTensor(String imagePath) {
    final src     = _decode(imagePath);
    final resized = _resize(src);
    final flat    = modelType == ModelType.resnet50
        ? _normalizeResNet(resized)
        : _normalizeEfficientNet(resized);

    final s = AppConstants.inputSize;
    final c = AppConstants.inputChannels;

    return List.generate(1, (_) =>           // batch = 1
      List.generate(s, (y) =>               // height
        List.generate(s, (x) =>             // width
          List.generate(c, (ch) =>          // channels (RGB)
            flat[(y * s + x) * c + ch]
          )
        )
      )
    );
  }

  // ── DEBUG: Cetak statistik tensor ke console ──────────────
  void debugStats(String imagePath) {
    final src     = _decode(imagePath);
    final resized = _resize(src);
    final flat    = modelType == ModelType.resnet50
        ? _normalizeResNet(resized)
        : _normalizeEfficientNet(resized);

    double min = flat[0], max = flat[0], sum = 0;
    for (final v in flat) {
      if (v < min) min = v;
      if (v > max) max = v;
      sum += v;
    }
    // ignore: avoid_print
    print('[Preprocessor] Model: ${modelType.displayName}');
    // ignore: avoid_print
    print('  Min: ${min.toStringAsFixed(3)} | Max: ${max.toStringAsFixed(3)} | Mean: ${(sum/flat.length).toStringAsFixed(3)}');
  }
}