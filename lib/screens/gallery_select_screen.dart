import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app/app_state.dart';
import '../app/icons.dart';
import '../app/models.dart';
import '../widgets/common.dart';
import 'results_screen.dart';

class GallerySelectScreen extends StatefulWidget {
  const GallerySelectScreen({super.key});

  @override
  State<GallerySelectScreen> createState() => _GallerySelectScreenState();
}

class _GallerySelectScreenState extends State<GallerySelectScreen> {
  static const _samples = [
    ('Sample A', 'assets/images/lesion_a.png'),
    ('Sample B', 'assets/images/sample_b.png'),
    ('Sample C', 'assets/images/sample_c.png'),
    ('Sample D', 'assets/images/lesion_a.png'),
  ];

  int _selected = 0; // index into _samples, -1 when a picked photo is used
  File? _picked;

  Future<void> _browse() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x == null) return;
    setState(() {
      _picked = File(x.path);
      _selected = -1;
    });
  }

  void _analyze() {
    // TODO: replace this demo record with the real enhancement + YOLO inference result.
    final asset = _selected >= 0 ? _samples[_selected].$2 : _samples[0].$2;
    final record = AnalysisRecord(
      date: DateTime.now(),
      finding: 'Melanoma',
      confidence: 94,
      clarityDb: 32.8,
      detailPct: 94,
      asset: asset,
      originalAsset: _selected == 0 ? 'assets/images/lesion_original.png' : null,
      saved: false,
    );
    late final ImageProvider<Object> enhanced;
    late final ImageProvider<Object> original;
    if (_picked != null) {
      enhanced = FileImage(_picked!);
      original = FileImage(_picked!);
    } else {
      enhanced = AssetImage(asset);
      original = AssetImage(record.originalAsset ?? asset);
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ResultsScreen(record: record, original: original, enhanced: enhanced),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tr = context.tr;
    final app = context.app;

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
                    Expanded(child: Text(tr('Select Image from Gallery'), style: ts(21, c.text, w: kMedium), maxLines: 1, overflow: TextOverflow.ellipsis)),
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
                          Text(tr('A clearer look at the lesion.'), style: ts(24, c.text, w: kMedium)),
                          const SizedBox(height: 8),
                          Text(tr('Choose a close-up lesion photo. It is sharpened before analysis.'), style: ts(14, c.muted, h: 20 / 14)),
                          const SizedBox(height: 20),
                          GestureDetector(
                            onTap: _browse,
                            child: CustomPaint(
                              painter: DashedRRectPainter(color: c.dashed, radius: 24),
                              child: Container(
                                height: 240,
                                width: double.infinity,
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(24)),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(20)),
                                      child: Icon(AppIcons.imageUp, size: 32, color: c.accent),
                                    ),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: 280,
                                      child: Text(
                                        tr('Tap to browse or drop skin lesion photo here'),
                                        textAlign: TextAlign.center,
                                        style: ts(18, c.text, w: kMedium, h: 25 / 18),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(tr('JPG or PNG · Up to 20 MB'), style: ts(12, c.muted)),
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
                              Text(tr('Try a sample image'), style: ts(18, c.text, w: kMedium)),
                              const SizedBox(height: 4),
                              Text(tr('Illustrative samples · For quick testing'), style: ts(12, c.muted)),
                            ],
                          ),
                          SizedBox(width: 40, height: 40, child: Icon(AppIcons.arrowRight, size: 20, color: c.accent)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 130,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: _samples.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, i) {
                          final sel = i == _selected;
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
                                      color: sel ? c.container : c.surface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: sel ? c.accent : c.divider, width: sel ? 2 : 1),
                                    ),
                                    child: Stack(
                                      children: [
                                        Positioned.fill(child: AssetPhoto(_samples[i].$2, radius: 12)),
                                        if (sel)
                                          Positioned(
                                            top: 3,
                                            right: 3,
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                                              child: Icon(AppIcons.check, size: 14, color: c.onAccent),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(tr(_samples[i].$1), style: ts(12, sel ? c.accent : c.muted, w: sel ? kMedium : FontWeight.w400)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    // Restoration summary
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: AppCard(
                        radius: 16,
                        height: 70,
                        padding: const EdgeInsets.all(16),
                        onTap: () => app.update(() => app.autoEnhance = !app.autoEnhance),
                        child: Row(
                          children: [
                            Icon(AppIcons.sparkles, size: 22, color: c.accent),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tr('Auto image enhancement'), style: ts(14, c.text, w: kMedium)),
                                  const SizedBox(height: 5),
                                  Text(tr('Improves contrast and reduces grain.'), style: ts(12, c.muted)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(tr(app.autoEnhance ? 'On' : 'Off'), style: ts(12, c.accent, w: kMedium)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Fixed bottom action
            Padding(
              padding: EdgeInsets.fromLTRB(24, 6, 24, 10 + MediaQuery.of(context).padding.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tr(_picked != null ? '1 photo selected' : '1 sample selected'), style: ts(12, c.muted)),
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
                      onTap: _analyze,
                      child: SizedBox(
                        height: 56,
                        width: double.infinity,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(tr('Enhance & Analyze Image'), style: ts(16, c.onAccent, w: kMedium)),
                            const SizedBox(width: 10),
                            Icon(AppIcons.arrowRight, size: 20, color: c.onAccent),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(tr('Illustrative samples · Not a medical diagnosis'), style: ts(10, c.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
