import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shared/models/diagnosis_result.dart';
import 'diagnosis_repository_interface.dart';
import 'ml_service_interface.dart';
import 'sample_diagnosis_repository.dart';
import 'sample_ml_service.dart';
import 'tflite_ml_service.dart';
/// ===========================================================================
/// INTEGRATION ENTRY POINTS FOR DEV 3 (ML) AND DEV 4 (DATABASE)
/// ===========================================================================
///
/// Dev 3: Replace [SampleMLService] below with your TFLite implementation of
/// [MLServiceInterface].
///
/// Dev 4: Replace [SampleDiagnosisRepository] below with your SQLite
/// implementation of [DiagnosisRepositoryInterface].
/// ===========================================================================

/// Provides the active ML inference service.
///
/// Currently backed by [SampleMLService] (DEMO DATA).
final Provider<MLServiceInterface> mlServiceProvider =
    Provider<MLServiceInterface>((Ref ref) {
  final TfliteMLService service = TfliteMLService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});
/// Provides the active diagnosis persistence repository.
///
/// Currently backed by [SampleDiagnosisRepository] (in-memory DEMO DATA).
final Provider<DiagnosisRepositoryInterface> diagnosisRepositoryProvider =
    Provider<DiagnosisRepositoryInterface>((Ref ref) {
  return SampleDiagnosisRepository();
});

/// Reactive scan history controller shared by Dashboard, Scanner, Results,
/// and History screens.
class ScanHistoryNotifier extends AsyncNotifier<List<DiagnosisResult>> {
  @override
  Future<List<DiagnosisResult>> build() async {
    final DiagnosisRepositoryInterface repository =
        ref.watch(diagnosisRepositoryProvider);
    return repository.getAllScans();
  }

  /// Saves a new diagnosis and refreshes the reactive scan list.
  Future<void> addScan(DiagnosisResult result) async {
    final DiagnosisRepositoryInterface repository =
        ref.read(diagnosisRepositoryProvider);
    await repository.saveDiagnosis(result);
    state = AsyncData<List<DiagnosisResult>>(await repository.getAllScans());
  }

  /// Deletes a scan by [scanId] and refreshes the reactive scan list.
  Future<bool> deleteScan(String scanId) async {
    final DiagnosisRepositoryInterface repository =
        ref.read(diagnosisRepositoryProvider);
    final bool removed = await repository.deleteScan(scanId);
    state = AsyncData<List<DiagnosisResult>>(await repository.getAllScans());
    return removed;
  }

  /// Reloads all scans from the active repository.
  Future<void> refresh() async {
    state = const AsyncLoading<List<DiagnosisResult>>();
    state = await AsyncValue.guard(() async {
      final DiagnosisRepositoryInterface repository =
          ref.read(diagnosisRepositoryProvider);
      return repository.getAllScans();
    });
  }
}

/// Provides the full list of saved diagnosis records, ordered newest-first.
final AsyncNotifierProvider<ScanHistoryNotifier, List<DiagnosisResult>>
    scanHistoryProvider =
    AsyncNotifierProvider<ScanHistoryNotifier, List<DiagnosisResult>>(
  ScanHistoryNotifier.new,
);

/// Provides up to the 3 most recent scans for the Dashboard preview.
final Provider<AsyncValue<List<DiagnosisResult>>> recentScansProvider =
    Provider<AsyncValue<List<DiagnosisResult>>>((Ref ref) {
  final AsyncValue<List<DiagnosisResult>> historyAsync =
      ref.watch(scanHistoryProvider);
  return historyAsync.whenData(
    (List<DiagnosisResult> items) =>
        items.length <= 3 ? items : items.sublist(0, 3),
  );
});
