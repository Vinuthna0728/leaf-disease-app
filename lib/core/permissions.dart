import 'package:permission_handler/permission_handler.dart';

/// Provides centralized access to application permissions.
///
/// Keeping permission handling outside the UI makes the permission workflow
/// reusable and prevents platform-specific permission logic from leaking
/// into feature widgets.
abstract final class AppPermissions {
  /// Returns the current camera permission status.
  static Future<PermissionStatus> getCameraStatus() {
    return Permission.camera.status;
  }

  /// Requests camera access from the operating system.
  ///
  /// Returns the resulting permission status so the caller can decide
  /// whether to initialize the camera or display an appropriate fallback UI.
  static Future<PermissionStatus> requestCameraPermission() {
    return Permission.camera.request();
  }

  /// Determines whether camera access has been granted.
  static Future<bool> isCameraGranted() async {
    final PermissionStatus status = await getCameraStatus();

    return status == PermissionStatus.granted;
  }

  /// Determines whether the user has permanently denied camera access.
  ///
  /// In this state, requesting the permission again generally won't show
  /// the operating-system permission dialog. The user must enable it
  /// manually through the application settings.
  static Future<bool> isCameraPermanentlyDenied() async {
    final PermissionStatus status = await getCameraStatus();

    return status == PermissionStatus.permanentlyDenied;
  }

  /// Opens this application's settings page in the operating system.
  ///
  /// This is used when camera permission has been permanently denied.
  static Future<bool> openApplicationSettings() {
    return openAppSettings();
  }
}