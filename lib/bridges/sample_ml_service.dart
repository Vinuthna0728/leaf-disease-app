import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../shared/models/diagnosis_result.dart';
import 'ml_service_interface.dart';
import 'sample_diagnosis_repository.dart';

/// Sample/demo implementation of [MLServiceInterface] created by Dev 2 so the
/// camera scanner and results workflow can be exercised end-to-end before
/// Dev 3 connects the TFLite interpreter.
///
/// IMPORTANT:
/// - Every result produced here has `isDemoData: true` so the UI always
///   displays a clear `DEMO DATA` badge and disclaimer.
/// - [processFrame] accepts a raw in-memory [CameraImage] directly without
///   writing or re-reading JPEGs, preserving the exact contract Dev 3 needs.
class SampleMLService implements MLServiceInterface {
  SampleMLService({
    this.simulatedLatency = const Duration(milliseconds: 650),
  });

  final Duration simulatedLatency;
  int _sampleCursor = 0;

  @override
  bool get isDemoImplementation => true;

  @override
  Future<void> initialize() async {
    // No TFLite model to load in the Dev 2 sample implementation.
  }

  @override
  Future<DiagnosisResult?> processFrame(CameraImage frame) async {
    debugPrint(
      'SampleMLService.processFrame received raw CameraImage '
      '(${frame.width}x${frame.height}, planes: ${frame.planes.length}, '
      'format: ${frame.format.group.name}). Returning DEMO DATA.',
    );

    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }

    return _nextSampleRecord();
  }

  @override
  Future<DiagnosisResult> runDemoDiagnosis({String? sampleId}) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }

    final List<DiagnosisResult> samples =
        SampleDiagnosisRepository.defaultSampleRecords;

    DiagnosisResult template;
    if (sampleId != null) {
      template = samples.firstWhere(
        (DiagnosisResult item) => item.scanId == sampleId,
        orElse: () => samples.first,
      );
    } else {
      template = samples[_sampleCursor % samples.length];
      _sampleCursor++;
    }

    final DateTime now = DateTime.now().toUtc();
    return template.copyWith(
      scanId: 'demo_scan_${now.microsecondsSinceEpoch}',
      timestamp: now,
      isDemoData: true,
    );
  }

  DiagnosisResult _nextSampleRecord() {
    final List<DiagnosisResult> samples =
        SampleDiagnosisRepository.defaultSampleRecords;
    final DiagnosisResult template = samples[_sampleCursor % samples.length];
    _sampleCursor++;

    final DateTime now = DateTime.now().toUtc();
    return template.copyWith(
      scanId: 'demo_frame_${now.microsecondsSinceEpoch}',
      timestamp: now,
      isDemoData: true,
    );
  }

  @override
  Future<void> dispose() async {
    // Nothing to dispose in the Dev 2 sample implementation.
  }
}
