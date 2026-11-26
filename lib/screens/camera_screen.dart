import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/colors.dart';
import '../app/icons.dart';
import '../app/models.dart';
import '../widgets/common.dart';
import 'gallery_select_screen.dart';
import 'results_screen.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  void _capture(BuildContext context) {
    // TODO: take a real picture with the `camera` package, then run enhancement + YOLO.
    const asset = 'assets/images/lesion_a.png';
    final record = AnalysisRecord(
      date: DateTime.now(),
      finding: 'Melanoma',
      confidence: 94,
      clarityDb: 32.8,
      detailPct: 94,
      asset: asset,
      originalAsset: 'assets/images/lesion_original.png',
      saved: false,
    );
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ResultsScreen(
        record: record,
        original: const AssetImage('assets/images/lesion_original.png'),
        enhanced: const AssetImage(asset),
      ),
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
            // Camera header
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
                          Text(tr('Skin assessment'), style: ts(21, c.text, w: kMedium)),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(color: c.tool, borderRadius: BorderRadius.circular(6)),
                            child: Text('DEMO', style: ts(10, c.muted, w: kSemi)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(width: 6, height: 6, decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)),
                            const SizedBox(width: 8),
                            Text(tr('Offline AI active'), style: ts(13, c.accent, w: kMedium)),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(tr('Auto image enhancement'), style: ts(14, c.text)),
                            AppToggle(
                              value: app.autoEnhance,
                              onChanged: (v) => app.update(() => app.autoEnhance = v),
                              width: 50,
                              height: 30,
                              thumb: 24,
                              showCheck: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Live camera preview (illustrative feed + detection overlay)
            const Expanded(child: _Viewfinder()),
            // Capture controls
            Container(
              color: c.bg,
              padding: EdgeInsets.fromLTRB(36, 20, 36, 10 + MediaQuery.of(context).padding.bottom),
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
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GallerySelectScreen())),
                      ),
                      Column(
                        children: [
                          GestureDetector(
                            onTap: () => _capture(context),
                            child: Container(
                              width: 80,
                              height: 80,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)),
                              child: Container(
                                width: 66,
                                height: 66,
                                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                                child: Icon(AppIcons.camera, size: 28, color: c.onAccent),
                              ),
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(tr('Capture'), style: ts(12, c.text, w: kMedium)),
                        ],
                      ),
                      _Tool(
                        icon: AppIcons.chart,
                        label: tr('Details'),
                        bg: c.toolActive,
                        iconColor: c.accent,
                        labelColor: c.accent,
                        onTap: () {
                          // TODO: show detection details.
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(AppIcons.info, size: 12, color: c.muted),
                      const SizedBox(width: 6),
                      Text(tr('Illustrative preview · Not a medical diagnosis'), style: ts(11, c.muted)),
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
  const _Tool({required this.icon, required this.label, required this.bg, required this.iconColor, required this.labelColor, required this.onTap});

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
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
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

/// Figma preview is 412x484. Overlay positions are scaled to the available size.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tr = context.tr;
    return LayoutBuilder(builder: (context, box) {
      final sx = box.maxWidth / 412;
      final sy = box.maxHeight / 484;

      Widget pill({required Widget child, Color? border}) => Container(
            decoration: BoxDecoration(
              color: AppColors.overlay,
              borderRadius: BorderRadius.circular(100),
              border: border == null ? null : Border.all(color: border),
            ),
            child: child,
          );

      return ClipRect(
        child: Stack(
          children: [
            // TODO: replace with CameraPreview(controller) from the `camera` package.
            const Positioned.fill(child: AssetPhoto('assets/images/lesion_a.png')),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.3, 0.65, 1],
                    colors: [
                      const Color(0xFF101615).withValues(alpha: 0.314),
                      const Color(0xFF101615).withValues(alpha: 0),
                      const Color(0xFF101615).withValues(alpha: 0),
                      const Color(0xFF101615).withValues(alpha: 0.722),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              top: 18 * sy,
              child: pill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 5, height: 5, decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(tr('LIVE VIEW'), style: ts(10, const Color(0xFFF0F5F1), w: kSemi)),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 20,
              top: 18 * sy,
              child: pill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Text('Real-time', style: ts(10, AppColors.dark.accent, w: kMedium)),
                ),
              ),
            ),
            Positioned(
              left: 32 * sx,
              right: 32 * sx,
              top: 72 * sy,
              height: 44,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.overlay,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.overlayBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(AppIcons.scan, size: 18, color: AppColors.dark.accent),
                    const SizedBox(width: 8),
                    Text('Melanoma - 94% ${tr('Confidence')}', style: ts(15, AppColors.dark.accent, w: kMedium)),
                  ],
                ),
              ),
            ),
            Positioned(left: 205 * sx, top: 116 * sy, width: 1, height: 28 * sy, child: ColoredBox(color: AppColors.dark.accent)),
            Positioned(
              left: 108 * sx,
              top: 144 * sy,
              width: 196 * sx,
              height: 190 * sy,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: AppColors.dark.accent, width: 2),
                ),
              ),
            ),
            Positioned(
              left: 202 * sx,
              top: 140 * sy,
              child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.dark.accent, shape: BoxShape.circle)),
            ),
            Positioned(
              left: 184 * sx,
              top: 361 * sy,
              width: 44,
              height: 34,
              child: pill(
                border: AppColors.overlayBorder,
                child: Center(child: Text('1×', style: ts(13, AppColors.dark.accent, w: kSemi))),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 425 * sy,
              height: 32,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(AppIcons.focus, size: 18, color: Color(0xFFF0F5F1)),
                  const SizedBox(width: 8),
                  Text(tr('Hold steady. Keep the lesion in focus.'), style: ts(13, const Color(0xFFF0F5F1), w: kMedium)),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
