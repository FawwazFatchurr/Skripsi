import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../app/app_state.dart';
import '../app/colors.dart';
import '../app/icons.dart';
import '../app/models.dart';
import '../services/lesion_analysis_service.dart';
import '../widgets/common.dart';
import 'gallery_select_screen.dart';
import 'results_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  static const _analysisInterval = Duration(milliseconds: 900);

  final _analysisService = LesionAnalysisService();
  CameraController? _controller;
  Object? _cameraError;
  Object? _analysisError;
  LivePrediction? _livePrediction;
  DateTime? _lastFrameAt;
  bool _initializing = false;
  bool _processingFrame = false;
  bool _openingResult = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(_disposeCamera(controller));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final controller = _controller;
      _controller = null;
      if (mounted) setState(() {});
      if (controller != null) unawaited(_disposeCamera(controller));
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _disposeCamera(CameraController controller) async {
    try {
      await controller.dispose();
    } catch (error) {
      if (mounted) {
        setState(() => _cameraError = error);
      }
    }
  }

  Future<void> _initializeCamera() async {
    if (_initializing) return;
    _initializing = true;
    CameraController? controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw StateError('No camera is available on this device.');
      }
      final camera = cameras.firstWhere(
        (item) => item.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _cameraError = null;
        _analysisError = null;
        _livePrediction = null;
      });
      await controller.startImageStream(_onCameraFrame);
    } catch (error) {
      if (controller != null) {
        if (identical(_controller, controller)) {
          _controller = null;
        }
        await controller.dispose();
      }
      if (mounted) setState(() => _cameraError = error);
    } finally {
      _initializing = false;
    }
  }

  void _onCameraFrame(CameraImage frame) {
    final controller = _controller;
    if (_processingFrame ||
        controller == null ||
        !controller.value.isInitialized ||
        (_lastFrameAt != null &&
            DateTime.now().difference(_lastFrameAt!) < _analysisInterval)) {
      return;
    }
    _lastFrameAt = DateTime.now();
    _processingFrame = true;
    unawaited(_analyzeFrame(frame, controller));
  }

  Future<void> _analyzeFrame(
      CameraImage frame, CameraController controller) async {
    try {
      final app = context.app;
      final prediction = await _analysisService.analyzeCameraFrame(
        frame,
        rotationDegrees: _frameRotationDegrees(controller),
        tileGridSize: [4, 8, 12][app.gridIndex.clamp(0, 2).toInt()],
        clipLimit: app.contrast,
      );
      if (!mounted) return;
      setState(() {
        _livePrediction = prediction;
        _analysisError = null;
      });
    } catch (error) {
      if (mounted) setState(() => _analysisError = error);
    } finally {
      _processingFrame = false;
    }
  }

  int _frameRotationDegrees(CameraController controller) {
    final deviceRotation = switch (controller.value.deviceOrientation) {
      DeviceOrientation.portraitUp => 0,
      DeviceOrientation.landscapeLeft => 90,
      DeviceOrientation.portraitDown => 180,
      DeviceOrientation.landscapeRight => 270,
    };
    return (controller.description.sensorOrientation - deviceRotation + 360) %
        360;
  }

  Future<void> _openLiveResult() async {
    final prediction = _livePrediction;
    if (_openingResult || prediction == null) return;
    setState(() => _openingResult = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    String? temporaryPath;
    try {
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}${Platform.pathSeparator}live-analysis-${prediction.capturedAt.microsecondsSinceEpoch}.jpg',
      );
      temporaryPath = file.path;
      await file.writeAsBytes(prediction.processedJpeg, flush: true);
      final record = AnalysisRecord(
        date: prediction.capturedAt,
        finding: prediction.labelName,
        confidence: prediction.confidence * 100,
        asset: file.path,
      );
      await navigator.push(MaterialPageRoute(
        builder: (_) =>
            ResultsScreen(record: record, original: FileImage(file)),
      ));
    } catch (error) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Could not open live result: $error')),
        );
      }
    } finally {
      if (temporaryPath != null) {
        try {
          final file = File(temporaryPath);
          if (await file.exists()) await file.delete();
        } catch (error) {
          if (mounted) {
            messenger.showSnackBar(
              SnackBar(
                  content: Text('Could not clean temporary image: $error')),
            );
          }
        }
      }
      if (mounted) setState(() => _openingResult = false);
    }
  }

  void _showEnhancementDetails() {
    final c = context.c;
    final tr = context.tr;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('Enhancement details'),
                  style: ts(18, c.text, w: kMedium)),
              const SizedBox(height: 10),
              Text(
                tr('A 3×3 median filter reduces image noise. CLAHE improves local contrast before on-device classification.'),
                style: ts(14, c.muted, h: 20 / 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tr = context.tr;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  SizedBox(
                    height: 58,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const AppBackButton(size: 40),
                          const SizedBox(width: 12),
                          Text(tr('Skin assessment'),
                              style: ts(21, c.text, w: kMedium)),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                                color: c.tool,
                                borderRadius: BorderRadius.circular(6)),
                            child: Text('YOLO11 · LOCAL',
                                style: ts(10, c.muted, w: kSemi)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                    color: c.accent, shape: BoxShape.circle)),
                            const SizedBox(width: 8),
                            Text(tr('Offline AI active'),
                                style: ts(13, c.accent, w: kMedium)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                            tr('Live analysis runs automatically on this device.'),
                            style: ts(13, c.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _controller != null
                  ? _Viewfinder(
                      controller: _controller!,
                      prediction: _livePrediction,
                      analysisError: _analysisError,
                    )
                  : Center(
                      child: _cameraError == null
                          ? const CircularProgressIndicator()
                          : Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Camera unavailable: $_cameraError',
                                    textAlign: TextAlign.center,
                                    style: ts(14, c.muted),
                                  ),
                                  const SizedBox(height: 12),
                                  TextButton(
                                      onPressed: _initializeCamera,
                                      child: Text(tr('Retry'))),
                                ],
                              ),
                            ),
                    ),
            ),
            Container(
              color: c.bg,
              padding: EdgeInsets.fromLTRB(
                  36, 20, 36, 10 + MediaQuery.of(context).padding.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Tool(
                        icon: AppIcons.images,
                        label: tr('Gallery'),
                        bg: c.tool,
                        iconColor: c.muted,
                        labelColor: c.muted,
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const GallerySelectScreen())),
                      ),
                      _LiveResultButton(
                        enabled: _livePrediction != null && !_openingResult,
                        loading: _openingResult,
                        label: tr('View latest result'),
                        onTap: _openLiveResult,
                      ),
                      _Tool(
                        icon: AppIcons.chart,
                        label: tr('Details'),
                        bg: c.toolActive,
                        iconColor: c.accent,
                        labelColor: c.accent,
                        onTap: _showEnhancementDetails,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(AppIcons.info, size: 12, color: c.muted),
                      const SizedBox(width: 6),
                      Text(tr('Live camera · Not a medical diagnosis'),
                          style: ts(11, c.muted)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.label,
    required this.bg,
    required this.iconColor,
    required this.labelColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color bg, iconColor, labelColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 88,
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  color: bg, borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, size: 23, color: iconColor),
            ),
            const SizedBox(height: 10),
            Text(label, style: ts(12, labelColor)),
          ],
        ),
      ),
    );
  }
}

class _LiveResultButton extends StatelessWidget {
  const _LiveResultButton({
    required this.enabled,
    required this.loading,
    required this.label,
    required this.onTap,
  });

  final bool enabled;
  final bool loading;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: 112,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border:
                    Border.all(color: enabled ? c.accent : c.divider, width: 2),
              ),
              child: loading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          color: c.accent, strokeWidth: 2),
                    )
                  : Icon(AppIcons.scan,
                      size: 26, color: enabled ? c.accent : c.muted),
            ),
            const SizedBox(height: 9),
            Text(
              label,
              textAlign: TextAlign.center,
              style: ts(11, enabled ? c.text : c.muted, w: kMedium),
            ),
          ],
        ),
      ),
    );
  }
}

class _Viewfinder extends StatelessWidget {
  const _Viewfinder({
    required this.controller,
    required this.prediction,
    required this.analysisError,
  });

  final CameraController controller;
  final LivePrediction? prediction;
  final Object? analysisError;

  @override
  Widget build(BuildContext context) {
    final tr = context.tr;
    final c = context.c;
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(controller),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromRGBO(16, 22, 21, 0.4),
                  Color.fromRGBO(16, 22, 21, 0),
                  Color.fromRGBO(16, 22, 21, 0.55),
                ],
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 18,
            child: Container(
              decoration: BoxDecoration(
                  color: AppColors.overlay,
                  borderRadius: BorderRadius.circular(100)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Text(tr('LIVE VIEW'),
                  style: ts(10, const Color(0xFFF0F5F1), w: kSemi)),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 52,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.overlay,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (prediction != null)
                    Text(
                      '${prediction!.labelName} · ${(prediction!.confidence * 100).toStringAsFixed(1)}% ${tr('Confidence')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(14, c.accent, w: kSemi),
                    )
                  else
                    Text(
                      analysisError == null
                          ? tr('Analyzing live view...')
                          : 'Analysis unavailable: $analysisError',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ts(13, const Color(0xFFF0F5F1), w: kMedium),
                    ),
                  const SizedBox(height: 4),
                  Text(tr('Noise reduction · CLAHE'),
                      style: ts(11, const Color(0xFFD8E1DB))),
                ],
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 18,
            child: Text(
              tr('Analysis updates automatically; tap to view and save a result.'),
              textAlign: TextAlign.center,
              style: ts(11, const Color(0xFFF0F5F1), w: kMedium),
            ),
          ),
        ],
      ),
    );
  }
}
