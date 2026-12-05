import 'dart:convert';


import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../shared/models/diagnosis_result.dart';
import 'exceptions.dart';
import 'image_utils.dart';
import 'ml_result.dart';
import 'ml_service_interface.dart';
import 'sample_ml_service.dart';

/// Dev 3 (Kavu) — Production Edge AI implementation of [MLServiceInterface].
class TfliteMLService implements MLServiceInterface {
  TfliteMLService({
    this.modelAssetPath = 'assets/ml_models/model_int8.tflite',
    this.fallbackModelAssetPath = 'assets/ml_models/model_fp16.tflite',
    this.labelsAssetPath = 'assets/ml_models/labels.json',
    this.confidenceThreshold = 0.75,
    this.rejectClasses = const <String>['background_noise'],
  });

  final String modelAssetPath;
  final String fallbackModelAssetPath;
  final String labelsAssetPath;
  final double confidenceThreshold;
  final List<String> rejectClasses;

  Interpreter? _interpreter;
  Map<int, String> _labels = <int, String>{};
  bool _isInitialized = false;

  // Kept strictly for Vinu's emulator "Use Sample Leaf (Demo)" button.
  final SampleMLService _demoFallback = SampleMLService();

  @override
  bool get isDemoImplementation => false;

  /// Loads `labels.json` and `model_int8.tflite` (with FP16 fallback) into memory.
  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    // 1. Parse labels.json into Map<int, String>
    final String labelsRaw = await rootBundle.loadString(labelsAssetPath);
    final Map<String, dynamic> decoded =
        json.decode(labelsRaw) as Map<String, dynamic>;
    _labels = decoded.map(
      (String key, dynamic value) => MapEntry<int, String>(
        int.parse(key),
        value.toString(),
      ),
    );

    // 2. Load TFLite model (try INT8 primary, fall back to FP16)
    try {
      _interpreter = await Interpreter.fromAsset(modelAssetPath);
    } catch (_) {
      try {
        _interpreter = await Interpreter.fromAsset(fallbackModelAssetPath);
      } catch (e) {
        debugPrint(
          'TfliteMLService: Could not load model asset ($modelAssetPath). '
          'Waiting for Dev 1 .tflite export. Error: $e',
        );
        return;
      }
    }

    _isInitialized = true;
  }

  /// Contract E: Runs preprocessing in a background Isolate and executes TFLite
  /// inference, returning a clean [MLResult] for Dev 4's SQLite Remedy Engine.
  Future<MLResult> runInference(CameraImage frame) async {
    if (!_isInitialized || _interpreter == null) {
      await initialize();
      if (!_isInitialized || _interpreter == null) {
        throw ModelNotLoadedException();
      }
    }

    final Stopwatch stopwatch = Stopwatch()..start();

    // 1. Copy raw bytes and preprocess on a background Dart Isolate
    final RawFrameData rawFrame = RawFrameData.fromCameraImage(frame);
    final Float32List inputTensor =
        await compute(ImageUtils.preprocessFrame, rawFrame);

    // 2. Reshape input to [1, 224, 224, 3] and allocate [1, 17] output buffer
    final int numClasses = _labels.isNotEmpty ? _labels.length : 17;
    final Object input = inputTensor.reshape(<int>[1, 224, 224, 3]);
    final List<List<double>> output = List<List<double>>.generate(
      1,
      (_) => List<double>.filled(numClasses, 0.0),
    );

    // 3. Run TFLite inference
    _interpreter!.run(input, output);
    stopwatch.stop();

    // 4. Argmax extraction
    final List<double> probabilities = output[0];
    int bestIndex = 0;
    double maxConfidence = probabilities[0];
    for (int i = 1; i < probabilities.length; i++) {
      if (probabilities[i] > maxConfidence) {
        maxConfidence = probabilities[i];
        bestIndex = i;
      }
    }

    final String predictedLabel = _labels[bestIndex] ?? 'unknown';

    // 5. Confidence thresholding & background_noise rejection
    if (maxConfidence < confidenceThreshold ||
        rejectClasses.contains(predictedLabel)) {
      throw LowConfidenceException(
        confidence: maxConfidence,
        predictedLabel: predictedLabel,
      );
    }

    return MLResult(
      status: 'success',
      diseaseIdString: predictedLabel,
      confidenceScore: maxConfidence,
      executionTimeMs: stopwatch.elapsedMilliseconds,
    );
  }

  /// Fulfills Dev 2's [MLServiceInterface.processFrame] contract.
  @override
  Future<DiagnosisResult?> processFrame(CameraImage frame) async {
    final MLResult mlResult = await runInference(frame);
    final DateTime now = DateTime.now().toUtc();

    // Formats "apple_scab" -> "Apple Scab" until Dev 4's SQLite lookup is wired
    final String displayName = mlResult.diseaseIdString
        .split('_')
        .map((String w) =>
            w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');

    return DiagnosisResult(
      scanId: 'scan_${now.microsecondsSinceEpoch}',
      timestamp: now,
      diseaseName: displayName,
      confidenceScore: mlResult.confidenceScore,
      description:
          'Detected $displayName (${(mlResult.confidenceScore * 100).toStringAsFixed(1)}% '
          'confidence in ${mlResult.executionTimeMs}ms). '
          'Remedy details will load from the offline database.',
      remedies: DiagnosisRemedies(
        chemical: <String>['Pending offline remedy database lookup (Dev 4).'],
        organic: <String>['Pending offline remedy database lookup (Dev 4).'],
      ),
      isDemoData: false,
    );
  }

  @override
  Future<DiagnosisResult> runDemoDiagnosis({String? sampleId}) {
    return _demoFallback.runDemoDiagnosis(sampleId: sampleId);
  }

  @override
  Future<void> dispose() async {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }
}