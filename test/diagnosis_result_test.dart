import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_disease_app/shared/models/diagnosis_result.dart';

void main() {
  group('DiagnosisResult serialization and validation', () {
    final Map<String, dynamic> validJson = <String, dynamic>{
      'scan_id': 'scan_001',
      'timestamp': '2026-12-04T14:30:00.000Z',
      'disease_name': 'Apple Scab',
      'confidence_score': 0.92,
      'description': 'Dark velvety lesions on the leaf surface.',
      'remedies': <String, dynamic>{
        'chemical': <String>['Apply captan fungicide'],
        'organic': <String>['Apply wettable sulfur', 'Prune dense branches'],
      },
      'is_demo_data': true,
    };

    test('parses valid JSON and round-trips via toJson()', () {
      final DiagnosisResult result = DiagnosisResult.fromJson(validJson);

      expect(result.scanId, 'scan_001');
      expect(result.timestamp, DateTime.utc(2026, 12, 4, 14, 30));
      expect(result.diseaseName, 'Apple Scab');
      expect(result.confidenceScore, 0.92);
      expect(result.confidencePercent, 92);
      expect(result.isHealthy, isFalse);
      expect(result.isDemoData, isTrue);
      expect(result.description, 'Dark velvety lesions on the leaf surface.');
      expect(result.remedies.chemical, <String>['Apply captan fungicide']);
      expect(
        result.remedies.organic,
        <String>['Apply wettable sulfur', 'Prune dense branches'],
      );

      final Map<String, dynamic> serialized = result.toJson();
      expect(serialized['scan_id'], 'scan_001');
      expect(serialized['timestamp'], '2026-12-04T14:30:00.000Z');
      expect(serialized['disease_name'], 'Apple Scab');
      expect(serialized['confidence_score'], 0.92);
      expect(serialized['description'], result.description);
      expect(
        (serialized['remedies'] as Map<String, dynamic>)['chemical'],
        <String>['Apply captan fungicide'],
      );
      expect(
        (serialized['remedies'] as Map<String, dynamic>)['organic'],
        <String>['Apply wettable sulfur', 'Prune dense branches'],
      );
      expect(DiagnosisResult.fromJson(serialized), equals(result));
    });

    test('accepts single-string remedy values in fromJson()', () {
      final Map<String, dynamic> singleRemedyJson = <String, dynamic>{
        ...validJson,
        'remedies': <String, dynamic>{
          'chemical': 'Use copper fungicide',
          'organic': 'Use neem oil spray',
        },
      };

      final DiagnosisResult result = DiagnosisResult.fromJson(singleRemedyJson);
      expect(result.remedies.chemical, <String>['Use copper fungicide']);
      expect(result.remedies.organic, <String>['Use neem oil spray']);
    });

    test('rejects confidence_score outside 0.0..1.0', () {
      expect(
        () => DiagnosisResult.fromJson(<String, dynamic>{
          ...validJson,
          'confidence_score': 1.05,
        }),
        throwsRangeError,
      );

      expect(
        () => DiagnosisResult.fromJson(<String, dynamic>{
          ...validJson,
          'confidence_score': -0.01,
        }),
        throwsRangeError,
      );

      expect(
        () => DiagnosisResult(
          scanId: 'scan_bad',
          timestamp: DateTime.utc(2026, 12, 4),
          diseaseName: 'Apple Scab',
          confidenceScore: double.nan,
          description: 'Invalid confidence',
          remedies: DiagnosisRemedies(
            chemical: const <String>['A'],
            organic: const <String>['B'],
          ),
        ),
        throwsRangeError,
      );
    });

    test('rejects missing or invalid required fields', () {
      expect(
        () => DiagnosisResult.fromJson(<String, dynamic>{
          ...validJson,
          'scan_id': '   ',
        }),
        throwsFormatException,
      );

      expect(
        () => DiagnosisResult.fromJson(<String, dynamic>{
          ...validJson,
          'timestamp': 'not-a-date',
        }),
        throwsFormatException,
      );

      expect(
        () => DiagnosisResult.fromJson(<String, dynamic>{
          ...validJson,
          'disease_name': null,
        }),
        throwsFormatException,
      );

      expect(
        () => DiagnosisResult.fromJson(<String, dynamic>{
          ...validJson,
          'remedies': 'invalid',
        }),
        throwsFormatException,
      );
    });
  });
}
