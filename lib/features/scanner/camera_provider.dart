import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'camera_controller.dart';

/// Provides the application's camera controller to the scanner feature.
///
/// The controller is created only when the scanner feature needs it and is
/// disposed automatically when the provider is no longer used.
final cameraProvider = Provider.autoDispose<AppCameraController>((ref) {
  final AppCameraController cameraController = AppCameraController();

  ref.onDispose(cameraController.dispose);

  return cameraController;
});