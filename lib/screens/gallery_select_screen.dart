import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app/app_state.dart';
import '../app/icons.dart';
import '../app/models.dart';
import '../services/lesion_analysis_service.dart';
import '../widgets/common.dart';
import 'results_screen.dart';

class GallerySelectScreen extends StatefulWidget {
  const GallerySelectScreen({super.key});

  @override
  State<GallerySelectScreen> createState() => _GallerySelectScreenState();
}

class _GallerySelectScreenState extends State<GallerySelectScreen> {
  final _analysisService = LesionAnalysisService();
  List<DatasetSample> _samples = [];
  int _selected = 0;
  File? _picked;
  bool _loadingSamples = true;
  bool _analyzing = false;

  @override
  void initState() {
    super.initState();
    _loadSamples();
  }

  Future<void> _loadSamples() async {
    try {
      final samples = await loadDatasetSamples();
      if (!mounted) return;
      setState(() {
        _samples = samples;
        _loadingSamples = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadingSamples = false);
      _showError('Could not load HAM10000 demo samples: $error');
    }
  }

  Future<void> _browse() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image == null || !mounted) return;
      final file = File(image.path);
      final fileSize = await file.length();
      if (!mounted) return;
      if (fileSize > 20 * 1024 * 1024) {
        _showError(context.tr('Selected image is larger than 20 MB.'));
        return;
      }
      setState(() => _picked = file);
    } catch (error) {
      _showError('Could not open the image gallery: $error');
    }
  }

  Future<void> _analyze() async {
    if (_analyzing) return;
    setState(() => _analyzing = true);
    try {
      final app = context.app;
      final tileGridSize = [4, 8, 12][app.gridIndex.clamp(0, 2)];
      final record = _picked != null
          ? await _analysisService.analyzeFile(
              _picked!.path,
              tileGridSize: tileGridSize,
              clipLimit: app.contrast,
            )
          : await _analysisService.analyzeSample(
              _samples[_selected],
              tileGridSize: tileGridSize,
              clipLimit: app.contrast,
            );
      if (!mounted) return;
      final image = imageProviderFor(record.asset);
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ResultsScreen(record: record, original: image),
      ));
    } catch (error) {
      _showError('Analysis failed: $error');
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
            // App bar
            SizedBox(
              height: 64,
              child: Padding(
                padding: const EdgeInsets.only(left: 12, right: 20),
                child: Row(
                  children: [
                    const AppBackButton(),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(tr('Select Image from Gallery'),
                            style: ts(21, c.text, w: kMedium),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('A clearer look at the lesion.'),
                              style: ts(24, c.text, w: kMedium)),
                          const SizedBox(height: 8),
                          Text(
                              tr('Choose a close-up lesion photo. Noise reduction and adaptive contrast are applied before analysis.'),
                              style: ts(14, c.muted, h: 20 / 14)),
                          const SizedBox(height: 20),
                          GestureDetector(
                            onTap: _browse,
                            child: CustomPaint(
                              painter: DashedRRectPainter(
                                  color: c.dashed, radius: 24),
                              child: Container(
                                height: 240,
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                    color: c.surface,
                                    borderRadius: BorderRadius.circular(24)),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                          color: c.container,
                                          borderRadius:
                                              BorderRadius.circular(20)),
                                      child: Icon(AppIcons.imageUp,
                                          size: 32, color: c.accent),
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: 280,
                                      child: Text(
                                        tr('Tap to choose a skin lesion photo'),
                                        textAlign: TextAlign.center,
                                        style: ts(18, c.text,
                                            w: kMedium, h: 25 / 18),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(tr('JPG or PNG · Up to 20 MB'),
                                        style: ts(12, c.muted)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Quick test gallery
                    const SizedBox(height: 28),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tr('Try a HAM10000 sample'),
                                  style: ts(18, c.text, w: kMedium)),
                              const SizedBox(height: 4),
                              Text(tr('Reference labels from the dataset'),
                                  style: ts(12, c.muted)),
                            ],
                          ),
                          SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(AppIcons.arrowRight,
                                  size: 20, color: c.accent)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_loadingSamples)
                      const SizedBox(
                          height: 130,
                          child: Center(child: CircularProgressIndicator()))
                    else if (_samples.isNotEmpty)
                      SizedBox(
                        height: 130,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: _samples.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, i) {
                            final selected = i == _selected;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _selected = i;
                                _picked = null;
                              }),
                              child: SizedBox(
                                width: 104,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 104,
                                      height: 104,
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        color:
                                            selected ? c.container : c.surface,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color:
                                              selected ? c.accent : c.divider,
                                          width: selected ? 2 : 1,
                                        ),
                                      ),
                                      child: Stack(
                                        children: [
                                          Positioned.fill(
                                              child: AssetPhoto(
                                                  _samples[i].asset,
                                                  radius: 12)),
                                          if (selected)
                                            Positioned(
                                              top: 3,
                                              right: 3,
                                              child: Container(
                                                width: 22,
                                                height: 22,
                                                decoration: BoxDecoration(
                                                    color: c.accent,
                                                    shape: BoxShape.circle),
                                                child: Icon(AppIcons.check,
                                                    size: 14,
                                                    color: c.onAccent),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _samples[i].label,
                                      style: ts(
                                          12, selected ? c.accent : c.muted,
                                          w: selected
                                              ? kMedium
                                              : FontWeight.w400),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    if (!_loadingSamples && _samples.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                            tr('No dataset demo samples are available.'),
                            style: ts(13, c.muted)),
                      ),
                    if (_samples.isNotEmpty && _picked == null) ...[
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          '${_samples[_selected].labelName} · ${_samples[_selected].imageId} · ${tr('Reference label')}',
                          style: ts(12, c.muted),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Fixed bottom action
            Padding(
              padding: EdgeInsets.fromLTRB(
                  24, 6, 24, 10 + MediaQuery.of(context).padding.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                          tr(_picked != null
                              ? '1 photo selected'
                              : '1 sample selected'),
                          style: ts(12, c.muted)),
                      Row(
                        children: [
                          Icon(AppIcons.shieldCheck, size: 14, color: c.accent),
                          const SizedBox(width: 5),
                          Text(tr('Stays on device'), style: ts(12, c.accent)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: c.accent,
                    borderRadius: BorderRadius.circular(100),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _analyzing || (_picked == null && _samples.isEmpty)
                          ? null
                          : _analyze,
                      child: SizedBox(
                        height: 56,
                        width: double.infinity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (_analyzing)
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    color: c.onAccent, strokeWidth: 2),
                              )
                            else
                              Text(tr('Analyze with YOLO11'),
                                  style: ts(16, c.onAccent, w: kMedium)),
                            const SizedBox(width: 10),
                            Icon(AppIcons.arrowRight,
                                size: 20, color: c.onAccent),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(tr('Illustrative samples · Not a medical diagnosis'),
                      style: ts(10, c.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
