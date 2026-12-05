import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../bridges/bridge_providers.dart';
import '../../bridges/ml_service_interface.dart';
import '../../bridges/sample_diagnosis_repository.dart';
import '../../core/permissions.dart';
import '../../core/routing.dart';
import '../../core/theme.dart';
import '../../shared/models/diagnosis_result.dart';
import '../../shared/widgets/widgets.dart';
import 'camera_controller.dart';
import 'camera_provider.dart';

/// Camera scanner screen for capturing a plant leaf and handing raw
/// [CameraImage] frames to [MLServiceInterface.processFrame].
///
/// When camera hardware is unavailable (e.g., emulators without a virtual
/// camera), a clear unavailable-camera state is shown alongside a separate
/// sample-leaf demo workflow for UI testing.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  bool _isAnalyzing = false;
  String _loadingMessage = 'Analyzing leaf frame...';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCamera();
    });
  }

  Future<void> _initializeCamera() async {
    if (!mounted) return;

    final AppCameraController camera = ref.read(cameraProvider);

    await camera.initialize();

    if (!mounted) return;

    if (camera.isReady) {
      await camera.startImageStream();
    }

    if (mounted) setState(() {});
  }

  Future<void> _retryCamera() async {
    await _initializeCamera();
  }

  Future<void> _openSettings() async {
    await AppPermissions.openApplicationSettings();
  }

  /// Captures the latest raw [CameraImage] frame in memory and passes it
  /// directly to [MLServiceInterface.processFrame].
  ///
  /// Does NOT save a JPEG to disk and re-read it as ML input.
  Future<void> _captureLeaf(AppCameraController camera) async {
    if (_isAnalyzing) return;

    final CameraController? controller = camera.controller;

    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    final CameraImage? rawFrame = camera.latestFrame;
    if (rawFrame == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Camera frame is still stabilizing. Hold steady and try again.',
          ),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _loadingMessage = 'Analyzing leaf frame...';
    });

    try {
      await camera.stopImageStream();

      final MLServiceInterface mlService = ref.read(mlServiceProvider);
      final DiagnosisResult? diagnosis = await mlService.processFrame(rawFrame);

      if (!mounted) return;

      if (diagnosis == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not classify leaf frame. Center the leaf and try again.',
            ),
          ),
        );
        return;
      }

      await ref.read(scanHistoryProvider.notifier).addScan(diagnosis);

      if (!mounted) return;

      await context.push(AppRoutes.result, extra: diagnosis);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not analyze leaf frame: $error')),
      );
    } finally {
      if (mounted) {
        if (camera.isReady) {
          await camera.startImageStream();
        }
        if (mounted) {
          setState(() => _isAnalyzing = false);
        }
      }
    }
  }

  /// Opens a separate sample-leaf selector for UI testing when hardware camera
  /// is unavailable or when testing the results/history flow with demo data.
  Future<void> _openSampleDemoSheet() async {
    if (_isAnalyzing) return;

    final List<DiagnosisResult> samples =
        SampleDiagnosisRepository.defaultSampleRecords;

    final DiagnosisResult? selected =
        await showModalBottomSheet<DiagnosisResult>(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Test with Sample Leaf',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    DemoDataBadge(),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose a sample leaf record to test the diagnosis results '
                  'and history screens without camera hardware.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: samples.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int index) {
                      final DiagnosisResult item = samples[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: Color(0xFFE4ECE4)),
                        ),
                        leading: LeafThumbnail(
                          diagnosis: item,
                          width: 48,
                          height: 48,
                          borderRadius: 10,
                        ),
                        title: Text(
                          item.diseaseName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Sample confidence: ${item.confidencePercent}%',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(sheetContext).pop(item),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null || !mounted) return;

    await _runSampleDemoWorkflow(selected.scanId);
  }

  Future<void> _runSampleDemoWorkflow(String sampleId) async {
    setState(() {
      _isAnalyzing = true;
      _loadingMessage = 'Loading sample diagnosis (DEMO DATA)...';
    });

    try {
      final MLServiceInterface mlService = ref.read(mlServiceProvider);
      final DiagnosisResult result =
          await mlService.runDemoDiagnosis(sampleId: sampleId);

      if (!mounted) return;

      await ref.read(scanHistoryProvider.notifier).addScan(result);

      if (!mounted) return;

      await context.push(AppRoutes.result, extra: result);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not run demo scan: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppCameraController camera = ref.watch(cameraProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan Leaf'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: <Widget>[
          TextButton.icon(
            onPressed: _isAnalyzing ? null : _openSampleDemoSheet,
            icon: const Icon(
              Icons.science_outlined,
              size: 18,
              color: Colors.white,
            ),
            label: const Text(
              'Demo',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ListenableBuilder(
            listenable: camera,
            builder: (BuildContext context, Widget? child) {
              return _buildCameraContent(context, camera);
            },
          ),
          if (_isAnalyzing) LoadingOverlay(message: _loadingMessage),
        ],
      ),
    );
  }

  Widget _buildCameraContent(
    BuildContext context,
    AppCameraController camera,
  ) {
    switch (camera.state) {
      case CameraState.idle:
      case CameraState.initializing:
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 16),
              Text(
                'Initializing back camera...',
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
        );

      case CameraState.ready:
        return _buildCameraPreview(context, camera);

      case CameraState.paused:
        return _CameraPausedView(onResume: _retryCamera);

      case CameraState.error:
        return _CameraErrorView(
          reason: camera.errorReason,
          message: camera.errorMessage ?? 'Unable to access the camera.',
          onRetry: _retryCamera,
          onOpenSettings: _openSettings,
          onTrySampleDemo: _openSampleDemoSheet,
        );
    }
  }

  Widget _buildCameraPreview(
    BuildContext context,
    AppCameraController camera,
  ) {
    final CameraController? controller = camera.controller;

    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final Size? previewSize = controller.value.previewSize;

    if (previewSize == null) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        // Fit the camera preview to the available screen.
        Positioned.fill(
          child: ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: previewSize.height,
                height: previewSize.width,
                child: CameraPreview(controller),
              ),
            ),
          ),
        ),

        const _ScannerOverlay(),

        // Keep controls inside the safe screen area.
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Column(
              children: <Widget>[
                const Spacer(),

                const Text(
                  'Center the diseased leaf in the frame and hold still.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    shadows: <Shadow>[
                      Shadow(
                        color: Colors.black87,
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                FloatingActionButton.large(
                  heroTag: 'captureLeafButton',
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primaryGreen,
                  onPressed: _isAnalyzing ? null : () => _captureLeaf(camera),
                  child: _isAnalyzing
                      ? const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppTheme.primaryGreen,
                          ),
                        )
                      : const Icon(
                          Icons.camera_alt_rounded,
                          size: 32,
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CameraPausedView extends StatelessWidget {
  const _CameraPausedView({required this.onResume});

  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.camera_alt_outlined,
              color: Colors.white,
              size: 56,
            ),
            const SizedBox(height: 20),
            const Text(
              'Camera paused',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Resume the camera to continue scanning.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Resume Camera',
              icon: Icons.play_arrow_rounded,
              onPressed: onResume,
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraErrorView extends StatelessWidget {
  const _CameraErrorView({
    required this.reason,
    required this.message,
    required this.onRetry,
    required this.onOpenSettings,
    required this.onTrySampleDemo,
  });

  final CameraErrorReason reason;
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;
  final VoidCallback onTrySampleDemo;

  bool get _isPermissionError =>
      reason == CameraErrorReason.permissionDenied ||
      reason == CameraErrorReason.permissionPermanentlyDenied ||
      reason == CameraErrorReason.permissionRestricted;

  @override
  Widget build(BuildContext context) {
    final String title = _isPermissionError
        ? 'Camera permission required'
        : 'Camera hardware unavailable';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                _isPermissionError
                    ? Icons.lock_outline_rounded
                    : Icons.no_photography_outlined,
                color: Colors.white,
                size: 56,
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Try Again',
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Open Settings',
                icon: Icons.settings_outlined,
                isOutlined: true,
                foregroundColor: Colors.white,
                onPressed: onOpenSettings,
              ),
              const SizedBox(height: 24),
              const Divider(color: Colors.white24),
              const SizedBox(height: 16),
              const Text(
                'Testing without camera hardware?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Use Sample Leaf (Demo)',
                icon: Icons.science_outlined,
                backgroundColor: const Color(0xFF2D3E30),
                foregroundColor: Colors.white,
                onPressed: onTrySampleDemo,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double size =
            (constraints.maxWidth < constraints.maxHeight
                    ? constraints.maxWidth
                    : constraints.maxHeight) *
                0.72;

        return Center(
          child: SizedBox(
            width: size,
            height: size,
            child: const CustomPaint(
              painter: _ScannerTargetPainter(),
            ),
          ),
        );
      },
    );
  }
}

class _ScannerTargetPainter extends CustomPainter {
  const _ScannerTargetPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const double length = 32;

    final Paint boxPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(12),
      ),
      boxPaint,
    );

    final Paint paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double w = size.width;
    final double h = size.height;

    // Top-left
    canvas
      ..drawLine(const Offset(0, length), Offset.zero, paint)
      ..drawLine(Offset.zero, const Offset(length, 0), paint)

      // Top-right
      ..drawLine(Offset(w - length, 0), Offset(w, 0), paint)
      ..drawLine(Offset(w, 0), Offset(w, length), paint)

      // Bottom-left
      ..drawLine(Offset(0, h - length), Offset(0, h), paint)
      ..drawLine(Offset(0, h), Offset(length, h), paint)

      // Bottom-right
      ..drawLine(Offset(w - length, h), Offset(w, h), paint)
      ..drawLine(Offset(w, h), Offset(w, h - length), paint);
  }

  @override
  bool shouldRepaint(covariant _ScannerTargetPainter oldDelegate) => false;
}
