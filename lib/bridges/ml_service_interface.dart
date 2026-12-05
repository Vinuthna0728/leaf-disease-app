import 'package:camera/camera.dart';

import '../shared/models/diagnosis_result.dart';

/// Integration contract for Dev 3 (TFLite ML Inference).
///
/// Dev 2's camera scanner hands raw [CameraImage] frames directly in memory
/// to [processFrame] without saving JPEGs to disk and re-reading them.
///
/// To integrate the real TFLite model:
/// 1. Implement [MLServiceInterface] in a new class (e.g., `TfliteMLService`).
/// 2. Set [isDemoImplementation] to `false`.
/// 3. Return [DiagnosisResult] objects with `isDemoData: false`.
/// 4. Replace `SampleMLService` in `lib/bridges/bridge_providers.dart`
///    (`mlServiceProvider`).
abstract interface class MLServiceInterface {
  /// Returns `true` for Dev 2's sample/demo implementation and `false` for
  /// Dev 3's real TFLite inference implementation.
  bool get isDemoImplementation;

  /// Loads model weights/interpreter resources if needed.
  Future<void> initialize();

  /// Runs leaf disease inference on a raw in-memory [CameraImage] frame.
  ///
  /// Returns a [DiagnosisResult] when a diagnosis is produced, or `null` if
  /// the frame could not be classified.
  Future<DiagnosisResult?> processFrame(CameraImage frame);

  /// Runs a clearly labelled demo diagnosis without requiring camera hardware.
  ///
  /// Used by the scanner's separate sample-leaf UI testing workflow (e.g., on
  /// emulators without a virtual camera).
  Future<DiagnosisResult> runDemoDiagnosis({String? sampleId});

  /// Releases ML interpreter resources when no longer needed.
  Future<void> dispose();
}
