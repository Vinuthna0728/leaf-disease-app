import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/permissions.dart';

/// Callback used to deliver raw camera frames to the ML integration layer.
///
/// Dev 3 will consume these [CameraImage] frames through the ML service
/// contract.
typedef CameraFrameCallback = void Function(CameraImage frame);

/// Represents the current state of the application camera.
enum CameraState {
  idle,
  initializing,
  ready,
  paused,
  error,
}

/// Categorizes why camera initialization failed so the UI can display
/// targeted guidance (e.g., permission-denied vs unavailable hardware).
enum CameraErrorReason {
  none,
  permissionDenied,
  permissionPermanentlyDenied,
  permissionRestricted,
  hardwareUnavailable,
  initializationFailed,
}

/// Manages camera hardware for the scanner feature.
///
/// Responsibilities:
/// - Camera permission handling
/// - Back-facing camera selection
/// - Controlled camera resolution
/// - Raw CameraImage streaming
/// - Application lifecycle handling
/// - Camera resource cleanup
///
/// The scanner UI should not directly manage [CameraController].
class AppCameraController extends ChangeNotifier
    with WidgetsBindingObserver {
  AppCameraController({
    this.onFrame,
  }) {
    WidgetsBinding.instance.addObserver(this);
  }

  /// Receives raw camera frames.
  ///
  /// Dev 3 / MLService can consume these frames directly in memory.
  final CameraFrameCallback? onFrame;

  CameraController? _cameraController;

  CameraDescription? _cameraDescription;

  CameraState _state = CameraState.idle;

  CameraErrorReason _errorReason = CameraErrorReason.none;

  String? _errorMessage;

  CameraImage? _latestFrame;

  bool _isDisposed = false;

  bool _isStreaming = false;

  // ---------------------------------------------------------------------------
  // Public properties
  // ---------------------------------------------------------------------------

  /// Current camera state.
  CameraState get state => _state;

  /// Categorized reason when [state] is [CameraState.error].
  CameraErrorReason get errorReason => _errorReason;

  /// Latest camera error message.
  String? get errorMessage => _errorMessage;

  /// Most recent raw [CameraImage] received from the active image stream.
  ///
  /// Passed directly in memory to Dev 3's [MLServiceInterface.processFrame]
  /// without saving or re-reading a JPEG file.
  CameraImage? get latestFrame => _latestFrame;

  /// Underlying Flutter camera controller.
  ///
  /// Used by the scanner UI for [CameraPreview].
  CameraController? get controller => _cameraController;

  /// Whether the camera is initialized and ready.
  bool get isReady =>
      _state == CameraState.ready &&
      _cameraController?.value.isInitialized == true;

  /// Whether raw camera frames are currently being streamed.
  bool get isStreaming => _isStreaming;

  // ---------------------------------------------------------------------------
  // Camera initialization
  // ---------------------------------------------------------------------------

  /// Initializes the device camera.
  ///
  /// The back-facing camera is preferred because this application scans
  /// physical plant leaves.
  ///
  /// [ResolutionPreset.high] provides a controlled high-resolution stream
  /// without explicitly requesting 4K.
  Future<void> initialize() async {
    if (_isDisposed) {
      return;
    }

    if (_state == CameraState.initializing) {
      return;
    }

    _setState(CameraState.initializing);
    _errorReason = CameraErrorReason.none;
    _errorMessage = null;

    try {
      // ---------------------------------------------------------------------
      // 1. Check camera permission
      // ---------------------------------------------------------------------

      bool permissionGranted = await AppPermissions.isCameraGranted();

      if (!permissionGranted) {
        final PermissionStatus status =
            await AppPermissions.requestCameraPermission();

        permissionGranted = status.isGranted;

        if (!permissionGranted) {
          if (status.isPermanentlyDenied) {
            throw const CameraInitializationException(
              'Camera permission is permanently denied. '
              'Please enable camera access from app settings.',
              reason: CameraErrorReason.permissionPermanentlyDenied,
            );
          }

          if (status.isRestricted) {
            throw const CameraInitializationException(
              'Camera access is restricted on this device.',
              reason: CameraErrorReason.permissionRestricted,
            );
          }

          throw const CameraInitializationException(
            'Camera permission was denied. Grant access to scan plant leaves.',
            reason: CameraErrorReason.permissionDenied,
          );
        }
      }

      if (_isDisposed) {
        return;
      }

      // ---------------------------------------------------------------------
      // 2. Discover cameras
      // ---------------------------------------------------------------------

      final List<CameraDescription> cameras =
          await availableCameras();

      if (cameras.isEmpty) {
        throw const CameraInitializationException(
          'No camera hardware was detected on this device or emulator.',
          reason: CameraErrorReason.hardwareUnavailable,
        );
      }

      // ---------------------------------------------------------------------
      // 3. Select back-facing camera
      // ---------------------------------------------------------------------

      _cameraDescription = _selectBackCamera(cameras);

      // ---------------------------------------------------------------------
      // 4. Create camera controller
      // ---------------------------------------------------------------------

      final CameraController controller = CameraController(
        _cameraDescription!,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      _cameraController = controller;

      // ---------------------------------------------------------------------
      // 5. Initialize camera hardware
      // ---------------------------------------------------------------------

      await controller.initialize();

      if (_isDisposed) {
        await controller.dispose();
        return;
      }

      _setState(CameraState.ready);
    } on CameraException catch (error, stackTrace) {
      debugPrint(
        'Camera initialization error: '
        '${error.code}: ${error.description}\n$stackTrace',
      );

      _handleError(
        error.description ?? 'Unable to initialize the camera.',
        reason: CameraErrorReason.hardwareUnavailable,
      );
    } on CameraInitializationException catch (error) {
      _handleError(error.message, reason: error.reason);
    } catch (error, stackTrace) {
      debugPrint(
        'Unexpected camera initialization error: '
        '$error\n$stackTrace',
      );

      _handleError(
        'Unable to initialize the camera. Please try again.',
        reason: CameraErrorReason.initializationFailed,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Camera selection
  // ---------------------------------------------------------------------------

  /// Selects the device's back-facing camera.
  ///
  /// Falls back to the first available camera if no back-facing camera is
  /// reported by the platform.
  CameraDescription _selectBackCamera(
    List<CameraDescription> cameras,
  ) {
    for (final CameraDescription camera in cameras) {
      if (camera.lensDirection == CameraLensDirection.back) {
        return camera;
      }
    }

    return cameras.first;
  }

  // ---------------------------------------------------------------------------
  // Camera image stream
  // ---------------------------------------------------------------------------

  /// Starts streaming raw [CameraImage] frames.
  ///
  /// Frames are delivered through [onFrame].
  Future<void> startImageStream() async {
    if (_isDisposed) {
      return;
    }

    final CameraController? controller = _cameraController;

    if (controller == null) {
      return;
    }

    if (!controller.value.isInitialized) {
      return;
    }

    if (_isStreaming) {
      return;
    }

    try {
      _isStreaming = true;

      await controller.startImageStream(
        _handleCameraFrame,
      );

      if (!_isDisposed) {
        notifyListeners();
      }
    } on CameraException catch (error, stackTrace) {
      _isStreaming = false;

      debugPrint(
        'Camera stream error: '
        '${error.code}: ${error.description}\n$stackTrace',
      );

      _handleError(
        error.description ?? 'Unable to start camera stream.',
        reason: CameraErrorReason.hardwareUnavailable,
      );
    } catch (error, stackTrace) {
      _isStreaming = false;

      debugPrint(
        'Unexpected camera stream error: '
        '$error\n$stackTrace',
      );

      _handleError(
        'Unable to start the camera stream.',
        reason: CameraErrorReason.initializationFailed,
      );
    }
  }

  /// Handles an individual camera frame.
  void _handleCameraFrame(CameraImage frame) {
    if (_isDisposed || !_isStreaming) {
      return;
    }

    _latestFrame = frame;

    final CameraFrameCallback? callback = onFrame;

    if (callback == null) {
      return;
    }

    try {
      callback(frame);
    } catch (error, stackTrace) {
      debugPrint(
        'Camera frame callback error: '
        '$error\n$stackTrace',
      );
    }
  }

  /// Stops the raw camera image stream.
  ///
  /// The camera controller itself remains initialized.
  Future<void> stopImageStream() async {
    final CameraController? controller = _cameraController;

    if (controller == null || !_isStreaming) {
      return;
    }

    try {
      await controller.stopImageStream();
    } on CameraException catch (error, stackTrace) {
      debugPrint(
        'Camera stream stop error: '
        '${error.code}: ${error.description}\n$stackTrace',
      );
    } finally {
      _isStreaming = false;
      _latestFrame = null;

      if (!_isDisposed) {
        notifyListeners();
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Application lifecycle
  // ---------------------------------------------------------------------------

  /// Handles application lifecycle changes.
  ///
  /// Camera resources are released when the application leaves the
  /// foreground and recreated when it returns.
  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (_isDisposed) {
      return;
    }

    switch (state) {
      case AppLifecycleState.resumed:
        unawaited(_resumeCamera());

      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        unawaited(_pauseCamera());
    }
  }

  /// Pauses camera usage when the application goes into the background.
  Future<void> _pauseCamera() async {
    if (_isDisposed) {
      return;
    }

    final CameraController? controller = _cameraController;

    if (controller == null) {
      return;
    }

    await stopImageStream();

    _cameraController = null;

    try {
      await controller.dispose();
    } catch (error, stackTrace) {
      debugPrint(
        'Camera disposal error: $error\n$stackTrace',
      );
    }

    if (!_isDisposed) {
      _setState(CameraState.paused);
    }
  }

  /// Reinitializes the camera when the application resumes.
  Future<void> _resumeCamera() async {
    if (_isDisposed) {
      return;
    }

    final CameraController? controller = _cameraController;

    if (controller != null && controller.value.isInitialized) {
      return;
    }

    await initialize();
  }

  // ---------------------------------------------------------------------------
  // Error handling
  // ---------------------------------------------------------------------------

  void _handleError(
    String message, {
    CameraErrorReason reason = CameraErrorReason.initializationFailed,
  }) {
    _errorReason = reason;
    _errorMessage = message;
    _setState(CameraState.error);
  }

  void _setState(CameraState state) {
    _state = state;

    if (!_isDisposed) {
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Resource cleanup
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    if (_isDisposed) {
      return;
    }

    _isDisposed = true;

    WidgetsBinding.instance.removeObserver(this);

    final CameraController? controller = _cameraController;

    _cameraController = null;
    _latestFrame = null;
    _isStreaming = false;

    unawaited(
      controller?.dispose(),
    );

    super.dispose();
  }
}

/// Internal exception used when camera initialization cannot continue.
final class CameraInitializationException implements Exception {
  const CameraInitializationException(
    this.message, {
    this.reason = CameraErrorReason.initializationFailed,
  });

  final String message;
  final CameraErrorReason reason;

  @override
  String toString() {
    return 'CameraInitializationException: $message';
  }
}