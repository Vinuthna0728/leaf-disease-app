import 'package:flutter/foundation.dart';

/// Represents the chemical and organic treatment recommendations for a
/// diagnosed plant leaf condition.
///
/// Maps directly to the `remedies` object in the shared team JSON contract:
/// ```json
/// {
///   "chemical": ["..."],
///   "organic": ["..."]
/// }
/// ```
@immutable
class DiagnosisRemedies {
  DiagnosisRemedies({
    required List<String> chemical,
    required List<String> organic,
  })  : chemical = List<String>.unmodifiable(_validateList(chemical, 'chemical')),
        organic = List<String>.unmodifiable(_validateList(organic, 'organic'));

  /// Chemical treatment options (e.g., targeted fungicides or bactericides).
  final List<String> chemical;

  /// Organic and cultural care options (e.g., neem oil, pruning, airflow).
  final List<String> organic;

  /// Parses a [DiagnosisRemedies] instance from JSON.
  ///
  /// Accepts either a JSON array of strings or a single string for both
  /// `chemical` and `organic` fields to stay resilient during cross-team
  /// integration.
  factory DiagnosisRemedies.fromJson(Map<String, dynamic> json) {
    return DiagnosisRemedies(
      chemical: _parseRemedyField(json['chemical'], 'remedies.chemical'),
      organic: _parseRemedyField(json['organic'], 'remedies.organic'),
    );
  }

  /// Serializes this object to the team's JSON contract.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'chemical': List<String>.from(chemical),
      'organic': List<String>.from(organic),
    };
  }

  static List<String> _parseRemedyField(dynamic raw, String fieldName) {
    if (raw == null) {
      throw FormatException('Missing required field "$fieldName".');
    }

    if (raw is String) {
      final String trimmed = raw.trim();
      if (trimmed.isEmpty) {
        throw FormatException('Field "$fieldName" cannot be empty.');
      }
      return <String>[trimmed];
    }

    if (raw is List) {
      final List<String> items = raw
          .map((dynamic e) {
            if (e is! String) {
              throw FormatException(
                'Field "$fieldName" must contain only strings.',
              );
            }
            return e.trim();
          })
          .where((String s) => s.isNotEmpty)
          .toList();

      return items;
    }

    throw FormatException(
      'Field "$fieldName" must be a List<String> or String.',
    );
  }

  static List<String> _validateList(List<String> items, String fieldName) {
    final List<String> cleaned =
        items.map((String e) => e.trim()).where((String e) => e.isNotEmpty).toList();
    return cleaned;
  }

  DiagnosisRemedies copyWith({
    List<String>? chemical,
    List<String>? organic,
  }) {
    return DiagnosisRemedies(
      chemical: chemical ?? this.chemical,
      organic: organic ?? this.organic,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DiagnosisRemedies &&
        listEquals(other.chemical, chemical) &&
        listEquals(other.organic, organic);
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(chemical),
        Object.hashAll(organic),
      );
}

/// Shared diagnosis contract across Dev 2 (Flutter UI), Dev 3 (TFLite ML),
/// and Dev 4 (SQLite persistence).
///
/// Exact JSON schema:
/// ```json
/// {
///   "scan_id": "scan_001",
///   "timestamp": "2026-12-05T09:00:00.000Z",
///   "disease_name": "Apple Scab",
///   "confidence_score": 0.92,
///   "description": "...",
///   "remedies": {
///     "chemical": ["..."],
///     "organic": ["..."]
///   }
/// }
/// ```
///
/// Optional UI metadata fields (`image_path`, `is_demo_data`) are supported
/// with safe defaults so sample/demo records are always explicitly separated
/// from real AI inference results.
@immutable
class DiagnosisResult {
  DiagnosisResult({
    required String scanId,
    required this.timestamp,
    required String diseaseName,
    required double confidenceScore,
    required String description,
    required this.remedies,
    this.imagePath,
    this.isDemoData = false,
  })  : scanId = _requireNonEmpty(scanId, 'scan_id'),
        diseaseName = _requireNonEmpty(diseaseName, 'disease_name'),
        confidenceScore = _validateConfidence(confidenceScore),
        description = _requireNonEmpty(description, 'description');

  /// Unique identifier for this scan record (`scan_id`).
  final String scanId;

  /// When the scan was performed (`timestamp`, ISO-8601 in JSON).
  final DateTime timestamp;

  /// Diagnosed plant disease or healthy label (`disease_name`).
  final String diseaseName;

  /// Model confidence between 0.0 and 1.0 inclusive (`confidence_score`).
  final double confidenceScore;

  /// Human-readable description of symptoms and cause (`description`).
  final String description;

  /// Chemical and organic remedy lists (`remedies`).
  final DiagnosisRemedies remedies;

  /// Optional local file path or asset path for displaying a leaf thumbnail.
  ///
  /// Note: This is for UI presentation only; ML inference receives raw
  /// `CameraImage` frames in memory.
  final String? imagePath;

  /// Marks records generated from Dev 2's sample/demo datasets.
  ///
  /// Must always be `true` for placeholder/sample results and `false` for
  /// real TFLite inference output from Dev 3.
  final bool isDemoData;

  /// Confidence expressed as a whole-number percentage (0..100).
  int get confidencePercent => (confidenceScore * 100).round();

  /// Whether this result represents a healthy leaf rather than a disease.
  bool get isHealthy => diseaseName.toLowerCase().contains('healthy');

  /// Parses a [DiagnosisResult] from a JSON map with strict field validation.
  factory DiagnosisResult.fromJson(Map<String, dynamic> json) {
    final dynamic rawScanId = json['scan_id'];
    if (rawScanId is! String || rawScanId.trim().isEmpty) {
      throw const FormatException(
        'Field "scan_id" must be a non-empty string.',
      );
    }

    final dynamic rawTimestamp = json['timestamp'];
    DateTime parsedTimestamp;
    if (rawTimestamp is String && rawTimestamp.trim().isNotEmpty) {
      try {
        parsedTimestamp = DateTime.parse(rawTimestamp.trim());
      } on FormatException {
        throw FormatException(
          'Field "timestamp" is not a valid ISO-8601 date: "$rawTimestamp".',
        );
      }
    } else {
      throw const FormatException(
        'Field "timestamp" must be a valid ISO-8601 string.',
      );
    }

    final dynamic rawDiseaseName = json['disease_name'];
    if (rawDiseaseName is! String || rawDiseaseName.trim().isEmpty) {
      throw const FormatException(
        'Field "disease_name" must be a non-empty string.',
      );
    }

    final dynamic rawConfidence = json['confidence_score'];
    if (rawConfidence is! num) {
      throw const FormatException(
        'Field "confidence_score" must be a number between 0.0 and 1.0.',
      );
    }
    final double confidence = rawConfidence.toDouble();
    if (confidence.isNaN || confidence < 0.0 || confidence > 1.0) {
      throw RangeError(
        'Field "confidence_score" must be between 0.0 and 1.0, got $confidence.',
      );
    }

    final dynamic rawDescription = json['description'];
    if (rawDescription is! String || rawDescription.trim().isEmpty) {
      throw const FormatException(
        'Field "description" must be a non-empty string.',
      );
    }

    final dynamic rawRemedies = json['remedies'];
    if (rawRemedies is! Map<String, dynamic>) {
      throw const FormatException(
        'Field "remedies" must be a JSON object with "chemical" and "organic".',
      );
    }

    final dynamic rawImagePath = json['image_path'];
    if (rawImagePath != null && rawImagePath is! String) {
      throw const FormatException(
        'Optional field "image_path" must be a string when provided.',
      );
    }

    final dynamic rawIsDemoData = json['is_demo_data'];
    if (rawIsDemoData != null && rawIsDemoData is! bool) {
      throw const FormatException(
        'Optional field "is_demo_data" must be a boolean when provided.',
      );
    }

    return DiagnosisResult(
      scanId: rawScanId,
      timestamp: parsedTimestamp,
      diseaseName: rawDiseaseName,
      confidenceScore: confidence,
      description: rawDescription,
      remedies: DiagnosisRemedies.fromJson(rawRemedies),
      imagePath: (rawImagePath as String?)?.trim().isEmpty == true
          ? null
          : rawImagePath,
      isDemoData: (rawIsDemoData as bool?) ?? false,
    );
  }

  /// Serializes this diagnosis to the exact team JSON contract.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'scan_id': scanId,
      'timestamp': timestamp.toUtc().toIso8601String(),
      'disease_name': diseaseName,
      'confidence_score': confidenceScore,
      'description': description,
      'remedies': remedies.toJson(),
      if (imagePath != null) 'image_path': imagePath,
      if (isDemoData) 'is_demo_data': true,
    };
  }

  DiagnosisResult copyWith({
    String? scanId,
    DateTime? timestamp,
    String? diseaseName,
    double? confidenceScore,
    String? description,
    DiagnosisRemedies? remedies,
    String? imagePath,
    bool? isDemoData,
  }) {
    return DiagnosisResult(
      scanId: scanId ?? this.scanId,
      timestamp: timestamp ?? this.timestamp,
      diseaseName: diseaseName ?? this.diseaseName,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      description: description ?? this.description,
      remedies: remedies ?? this.remedies,
      imagePath: imagePath ?? this.imagePath,
      isDemoData: isDemoData ?? this.isDemoData,
    );
  }

  static String _requireNonEmpty(String value, String fieldName) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(
        value,
        fieldName,
        'Field "$fieldName" cannot be empty.',
      );
    }
    return trimmed;
  }

  static double _validateConfidence(double value) {
    if (value.isNaN || value < 0.0 || value > 1.0) {
      throw RangeError(
        'confidence_score must be between 0.0 and 1.0 inclusive, got $value.',
      );
    }
    return value;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DiagnosisResult &&
        other.scanId == scanId &&
        other.timestamp.toUtc() == timestamp.toUtc() &&
        other.diseaseName == diseaseName &&
        other.confidenceScore == confidenceScore &&
        other.description == description &&
        other.remedies == remedies &&
        other.imagePath == imagePath &&
        other.isDemoData == isDemoData;
  }

  @override
  int get hashCode => Object.hash(
        scanId,
        timestamp.toUtc(),
        diseaseName,
        confidenceScore,
        description,
        remedies,
        imagePath,
        isDemoData,
      );
}
