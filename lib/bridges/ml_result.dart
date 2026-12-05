/// Contract E: Standardized ML inference output passed from Dev 3 to Dev 4.
class MLResult {
  const MLResult({
    required this.status,
    required this.diseaseIdString,
    required this.confidenceScore,
    required this.executionTimeMs,
  });

  final String status; // "success" or "error_low_confidence"
  final String diseaseIdString; // Exact key matching labels.json & remedies_seed.json
  final double confidenceScore; // 0.0 to 1.0
  final int executionTimeMs;

  bool get isSuccess => status == 'success';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'status': status,
        'disease_id_string': diseaseIdString,
        'confidence_score': confidenceScore,
        'execution_time_ms': executionTimeMs,
      };
}