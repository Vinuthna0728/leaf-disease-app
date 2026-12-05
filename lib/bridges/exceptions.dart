// Custom exceptions thrown by Dev 3's Edge AI pipeline.

class LowConfidenceException implements Exception {
  LowConfidenceException({
    required this.confidence,
    this.predictedLabel,
    this.message =
        'Image unclear or not a leaf. Please adjust lighting and try again.',
  });

  final double confidence;
  final String? predictedLabel;
  final String message;

  @override
  String toString() =>
      'LowConfidenceException(confidence: ${(confidence * 100).toStringAsFixed(1)}%, '
      'label: $predictedLabel): $message';
}

class ModelNotLoadedException implements Exception {
  ModelNotLoadedException([
    this.message =
        'ML model is not loaded. Ensure model_int8.tflite is in assets/ml_models/ and initialize() was called.',
  ]);

  final String message;

  @override
  String toString() => 'ModelNotLoadedException: $message';
}