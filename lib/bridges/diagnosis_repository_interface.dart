import '../shared/models/diagnosis_result.dart';

/// Integration contract for Dev 4 (SQLite persistence & remedies storage).
///
/// The Dashboard, Results, and History screens depend only on this interface.
///
/// To integrate SQLite persistence:
/// 1. Implement [DiagnosisRepositoryInterface] in a new class
///    (e.g., `SqliteDiagnosisRepository`).
/// 2. Set [isDemoImplementation] to `false`.
/// 3. Replace `SampleDiagnosisRepository` in `lib/bridges/bridge_providers.dart`
///    (`diagnosisRepositoryProvider`).
abstract interface class DiagnosisRepositoryInterface {
  /// Returns `true` for Dev 2's in-memory sample repository and `false` for
  /// Dev 4's persistent SQLite repository.
  bool get isDemoImplementation;

  /// Persists a completed [DiagnosisResult].
  Future<void> saveDiagnosis(DiagnosisResult result);

  /// Retrieves the most recent scans, ordered newest-first.
  Future<List<DiagnosisResult>> getRecentScans({int limit = 5});

  /// Retrieves all stored scans, ordered newest-first.
  Future<List<DiagnosisResult>> getAllScans();

  /// Retrieves a single scan by its unique [scanId], or `null` if not found.
  Future<DiagnosisResult?> getScanById(String scanId);

  /// Deletes a scan by its unique [scanId].
  ///
  /// Returns `true` if a matching record was removed, `false` otherwise.
  Future<bool> deleteScan(String scanId);
}
