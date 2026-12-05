import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_disease_app/bridges/diagnosis_repository_interface.dart';
import 'package:leaf_disease_app/bridges/sample_diagnosis_repository.dart';
import 'package:leaf_disease_app/shared/models/diagnosis_result.dart';

void main() {
  group('SampleDiagnosisRepository and DiagnosisRepositoryInterface', () {
    test('seeds with the 4 required sample records all labelled DEMO DATA',
        () async {
      final DiagnosisRepositoryInterface repo = SampleDiagnosisRepository();

      expect(repo.isDemoImplementation, isTrue);

      final List<DiagnosisResult> all = await repo.getAllScans();
      expect(all.length, 4);
      expect(all.every((DiagnosisResult r) => r.isDemoData), isTrue);

      final Map<String, int> diseaseConfidences = <String, int>{
        for (final DiagnosisResult r in all) r.diseaseName: r.confidencePercent,
      };
      expect(diseaseConfidences['Apple Scab'], 92);
      expect(diseaseConfidences['Tomato Early Blight'], 89);
      expect(diseaseConfidences['Grape Black Rot'], 95);
      expect(diseaseConfidences['Healthy Leaf'], 98);
    });

    test('supports saveDiagnosis, getRecentScans, getScanById, and deleteScan',
        () async {
      final DiagnosisRepositoryInterface repo =
          SampleDiagnosisRepository(seedWithSampleData: false);

      expect(await repo.getAllScans(), isEmpty);
      expect(await repo.getScanById('missing'), isNull);

      final DiagnosisResult older = DiagnosisResult(
        scanId: 'scan_older',
        timestamp: DateTime.utc(2026, 12, 1, 8, 0),
        diseaseName: 'Tomato Early Blight',
        confidenceScore: 0.89,
        description: 'Concentric rings on older foliage.',
        remedies: DiagnosisRemedies(
          chemical: const <String>['Chlorothalonil'],
          organic: const <String>['Copper spray'],
        ),
        isDemoData: true,
      );

      final DiagnosisResult newer = DiagnosisResult(
        scanId: 'scan_newer',
        timestamp: DateTime.utc(2026, 12, 5, 8, 0),
        diseaseName: 'Healthy Leaf',
        confidenceScore: 0.98,
        description: 'No signs of infection.',
        remedies: DiagnosisRemedies(
          chemical: const <String>['None'],
          organic: const <String>['Maintain watering'],
        ),
        isDemoData: true,
      );

      await repo.saveDiagnosis(older);
      await repo.saveDiagnosis(newer);

      final List<DiagnosisResult> recent = await repo.getRecentScans(limit: 1);
      expect(recent.length, 1);
      expect(recent.first.scanId, 'scan_newer');

      final DiagnosisResult? fetched = await repo.getScanById('scan_older');
      expect(fetched, equals(older));

      final bool deleted = await repo.deleteScan('scan_older');
      expect(deleted, isTrue);
      expect(await repo.getScanById('scan_older'), isNull);
      expect(await repo.deleteScan('scan_older'), isFalse);
    });
  });
}
