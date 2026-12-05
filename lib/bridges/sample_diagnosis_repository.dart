import '../shared/models/diagnosis_result.dart';
import 'diagnosis_repository_interface.dart';

/// In-memory sample implementation of [DiagnosisRepositoryInterface] created
/// by Dev 2 for independent frontend development and testing.
///
/// Every pre-populated sample record is explicitly marked with
/// `isDemoData: true` so the UI always labels it as `DEMO DATA`.
///
/// Dev 4 should NOT modify the UI screens; instead, implement
/// [DiagnosisRepositoryInterface] with SQLite and swap
/// `diagnosisRepositoryProvider` in `lib/bridges/bridge_providers.dart`.
class SampleDiagnosisRepository implements DiagnosisRepositoryInterface {
  SampleDiagnosisRepository({
    bool seedWithSampleData = true,
    this.simulatedDelay = Duration.zero,
  }) : _records = seedWithSampleData
            ? List<DiagnosisResult>.from(defaultSampleRecords)
            : <DiagnosisResult>[];

  final Duration simulatedDelay;
  final List<DiagnosisResult> _records;

  @override
  bool get isDemoImplementation => true;

  /// Canonical sample records used for UI previews and demo scans.
  ///
  /// Every record is strictly labelled `isDemoData: true`.
  static List<DiagnosisResult> get defaultSampleRecords => <DiagnosisResult>[
        DiagnosisResult(
          scanId: 'demo_scan_apple_scab',
          timestamp: DateTime.utc(2026, 12, 4, 14, 30),
          diseaseName: 'Apple Scab',
          confidenceScore: 0.92,
          description:
              'Olive-green to dark brown velvety lesions appear on the upper '
              'leaf surface, caused by the fungus Venturia inaequalis. Severe '
              'infections can lead to leaf yellowing, premature defoliation, '
              'and corky spots on developing fruit.',
          remedies: DiagnosisRemedies(
            chemical: const <String>[
              'Apply a captan or myclobutanil-based fungicide according to '
                  'label intervals during wet spring periods.',
              'Rotate fungicide active ingredients to reduce fungal resistance.',
            ],
            organic: const <String>[
              'Spray wettable sulfur or copper-based organic fungicide early '
                  'in the growing season.',
              'Rake and destroy fallen leaves in autumn to eliminate '
                  'overwintering fungal spores.',
              'Prune dense canopy branches to improve airflow and speed leaf '
                  'drying after rain.',
            ],
          ),
          isDemoData: true,
        ),
        DiagnosisResult(
          scanId: 'demo_scan_tomato_early_blight',
          timestamp: DateTime.utc(2026, 12, 3, 10, 15),
          diseaseName: 'Tomato Early Blight',
          confidenceScore: 0.89,
          description:
              'Dark brown concentric rings ("target spots") form first on '
              'older lower leaves, often surrounded by a yellow halo. Caused '
              'by Alternaria solani, it spreads rapidly in warm, humid '
              'conditions and through splashing irrigation water.',
          remedies: DiagnosisRemedies(
            chemical: const <String>[
              'Apply chlorothalonil or azoxystrobin fungicide at the first '
                  'sign of lower-leaf spotting.',
              'Follow pre-harvest interval guidelines printed on the product '
                  'label.',
            ],
            organic: const <String>[
              'Apply copper octanoate or Bacillus subtilis biofungicide '
                  'weekly during humid weather.',
              'Remove and discard heavily affected lower leaves to slow '
                  'upward spore spread.',
              'Water at the soil base using drip irrigation and mulch to '
                  'prevent soil splash onto foliage.',
            ],
          ),
          isDemoData: true,
        ),
        DiagnosisResult(
          scanId: 'demo_scan_grape_black_rot',
          timestamp: DateTime.utc(2026, 12, 2, 16, 45),
          diseaseName: 'Grape Black Rot',
          confidenceScore: 0.95,
          description:
              'Reddish-brown circular leaf spots with dark borders and tiny '
              'black fruiting bodies (pycnidia) inside the lesions. Caused by '
              'Guignardia bidwellii, the disease can shrivel berries into '
              'hard, black mummies if left unmanaged.',
          remedies: DiagnosisRemedies(
            chemical: const <String>[
              'Apply mancozeb or myclobutanil starting from early shoot '
                  'growth through fruit set.',
              'Repeat protective sprays after prolonged rainfall events.',
            ],
            organic: const <String>[
              'Prune out infected shoots and remove all mummified fruit '
                  'clusters from vines and the ground.',
              'Use sulfur or copper sprays preventatively before warm, wet '
                  'weather.',
              'Train vines for open sun exposure and strong air circulation.',
            ],
          ),
          isDemoData: true,
        ),
        DiagnosisResult(
          scanId: 'demo_scan_healthy_leaf',
          timestamp: DateTime.utc(2026, 12, 1, 9, 0),
          diseaseName: 'Healthy Leaf',
          confidenceScore: 0.98,
          description:
              'The scanned leaf exhibits uniform green pigmentation, intact '
              'margins, and no visible fungal lesions, bacterial spots, or '
              'chlorotic halos. No disease treatment is required.',
          remedies: DiagnosisRemedies(
            chemical: const <String>[
              'No chemical treatment needed for a healthy plant.',
            ],
            organic: const <String>[
              'Maintain consistent watering at the root zone and avoid '
                  'wetting foliage late in the day.',
              'Inspect leaves weekly so any early stress or pest signs are '
                  'caught promptly.',
              'Apply balanced organic compost to support long-term plant '
                  'resilience.',
            ],
          ),
          isDemoData: true,
        ),
      ];

  Future<void> _waitIfNeeded() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  List<DiagnosisResult> _sortedCopy() {
    final List<DiagnosisResult> sorted = List<DiagnosisResult>.from(_records);
    sorted.sort(
      (DiagnosisResult a, DiagnosisResult b) =>
          b.timestamp.compareTo(a.timestamp),
    );
    return List<DiagnosisResult>.unmodifiable(sorted);
  }

  @override
  Future<void> saveDiagnosis(DiagnosisResult result) async {
    await _waitIfNeeded();
    _records.removeWhere((DiagnosisResult r) => r.scanId == result.scanId);
    _records.add(result);
  }

  @override
  Future<List<DiagnosisResult>> getRecentScans({int limit = 5}) async {
    await _waitIfNeeded();
    if (limit <= 0) {
      return const <DiagnosisResult>[];
    }
    final List<DiagnosisResult> sorted = _sortedCopy();
    if (sorted.length <= limit) {
      return sorted;
    }
    return List<DiagnosisResult>.unmodifiable(sorted.sublist(0, limit));
  }

  @override
  Future<List<DiagnosisResult>> getAllScans() async {
    await _waitIfNeeded();
    return _sortedCopy();
  }

  @override
  Future<DiagnosisResult?> getScanById(String scanId) async {
    await _waitIfNeeded();
    for (final DiagnosisResult record in _records) {
      if (record.scanId == scanId) {
        return record;
      }
    }
    return null;
  }

  @override
  Future<bool> deleteScan(String scanId) async {
    await _waitIfNeeded();
    final int initialLength = _records.length;
    _records.removeWhere((DiagnosisResult r) => r.scanId == scanId);
    return _records.length < initialLength;
  }
}
