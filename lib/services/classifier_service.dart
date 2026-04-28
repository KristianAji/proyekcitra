// lib/services/classifier_service.dart
import 'dart:math' as math;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../models/classification_result.dart';
import 'image_preprocessor.dart';

class ClassifierService {
  Interpreter? _interpreter;
  ModelType    _activeModel;
  bool         _isLoaded = false;

  ClassifierService({ModelType initial = ModelType.efficientnetB0})
      : _activeModel = initial;

  bool      get isLoaded    => _isLoaded;
  ModelType get activeModel => _activeModel;

  // ── Load model dari assets/ ───────────────────────────────
  Future<void> loadModel({ModelType? type}) async {
    final target = type ?? _activeModel;
    _interpreter?.close();
    _isLoaded = false;

    final opts = InterpreterOptions()..threads = 4;
    try {
      final gpu = GpuDelegateV2(
        options: GpuDelegateOptionsV2(isPrecisionLossAllowed: true),
      );
      opts.addDelegate(gpu);
    } catch (_) {
      // Fallback CPU jika GPU delegate tidak tersedia
    }

    _interpreter = await Interpreter.fromAsset(target.assetPath, options: opts);
    _activeModel = target;
    _isLoaded    = true;

    _logTensorInfo();
  }

  // ── Jalankan inferensi ────────────────────────────────────
  Future<ClassificationResult> classify(String imagePath) async {
    if (!_isLoaded || _interpreter == null) {
      throw Exception('Model belum dimuat. Panggil loadModel() terlebih dahulu.');
    }

    final preprocessor = ImagePreprocessor(modelType: _activeModel);
    final sw           = Stopwatch()..start();
    final inputTensor  = preprocessor.toInputTensor(imagePath);

    final numClasses  = kDamageClasses.length;
    final outputRaw   = List.generate(1, (_) => List.filled(numClasses, 0.0));
    _interpreter!.run(inputTensor, outputRaw);
    sw.stop();

    final probs   = _softmax(outputRaw[0]);
    var   bestIdx = 0;
    var   bestVal = probs[0];
    for (var i = 1; i < probs.length; i++) {
      if (probs[i] > bestVal) { bestVal = probs[i]; bestIdx = i; }
    }

    return ClassificationResult(
      id:             DateTime.now().millisecondsSinceEpoch.toString(),
      damageClass:    kDamageClasses[bestIdx],
      confidence:     bestVal,
      allScores:      probs,
      modelUsed:      _activeModel.displayName,
      inferenceTimeMs:sw.elapsedMilliseconds,
      timestamp:      DateTime.now(),
      imagePath:      imagePath,
    );
  }

  // ── Softmax (numerically stable) ─────────────────────────
  List<double> _softmax(List<double> logits) {
    final maxV = logits.reduce(math.max);
    final exps = logits.map((v) => math.exp(v - maxV)).toList();
    final sumE = exps.reduce((a, b) => a + b);
    return exps.map((v) => v / sumE).toList();
  }

  void _logTensorInfo() {
    if (_interpreter == null) return;
    for (final t in _interpreter!.getInputTensors()) {
      // ignore: avoid_print
      print('[Classifier] Input  → shape:${t.shape} type:${t.type}');
    }
    for (final t in _interpreter!.getOutputTensors()) {
      // ignore: avoid_print
      print('[Classifier] Output → shape:${t.shape} type:${t.type}');
    }
  }

  void dispose() { _interpreter?.close(); _isLoaded = false; }
}