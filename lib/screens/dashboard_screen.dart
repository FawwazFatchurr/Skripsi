import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/icons.dart';
import '../widgets/common.dart';
import 'camera_screen.dart';
import 'gallery_select_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenHistory});

  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tr = context.tr;
    final records = context.app.records;
    final averageConfidence = records.isEmpty
        ? null
        : records.fold<double>(
                0, (total, record) => total + record.confidence) /
            records.length;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome and engine status
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Good morning, Fawwaz'), style: ts(13, c.muted)),
                  const SizedBox(height: 5),
                  Text(tr('Skin analysis, made simple.'),
                      style: ts(28, c.text, w: kMedium, h: 1.15)),
                  const SizedBox(height: 18),
                  Container(
                    height: 38,
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: c.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(AppIcons.cpu, size: 16, color: c.accent),
                        const SizedBox(width: 8),
                        Text(tr('YOLO11 model configured for offline analysis'),
                            style: ts(12, c.accent, w: kMedium)),
                        const SizedBox(width: 8),
                        Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                                color: c.accent, shape: BoxShape.circle)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Analysis tools
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Start an analysis'),
                      style: ts(18, c.text, w: kMedium)),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 148,
                    child: Material(
                      color: c.accent,
                      borderRadius: BorderRadius.circular(24),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const CameraScreen())),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                        color: c.onAccent,
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                    child: Icon(AppIcons.camera,
                                        size: 24, color: c.accent),
                                  ),
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: c.onAccent),
                                    ),
                                    child: Icon(AppIcons.arrowUpRight,
                                        size: 18, color: c.onAccent),
                                  ),
                                ],
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(tr('Scan with Camera'),
                                        style: ts(23, c.onAccent, w: kMedium)),
                                    const SizedBox(height: 5),
                                    Text(
                                        tr('Instant results, right on your device.'),
                                        style: ts(13, c.onAccent)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _FeatureCard(
                          icon: AppIcons.imageUp,
                          title: tr('Choose from Gallery'),
                          subtitle: tr('Analyze a saved image'),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const GallerySelectScreen()),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _FeatureCard(
                          icon: AppIcons.database,
                          title: tr('Saved Analyses'),
                          subtitle: tr('Review past results'),
                          onTap: onOpenHistory,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Recent analysis statistics
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Column(
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(20),
                    onTap: onOpenHistory,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(tr('Recent activity'),
                                style: ts(17, c.text, w: kMedium)),
                            PillBadge(tr('ON-DEVICE DATA')),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            SizedBox(
                              width: 100,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tr('Total scans'),
                                      style: ts(12, c.muted)),
                                  const SizedBox(height: 7),
                                  Text('${records.length}',
                                      style:
                                          ts(30, c.text, w: kMedium, h: 1.05)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 18),
                            Container(width: 1, height: 50, color: c.divider),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tr('Average model confidence'),
                                      style: ts(12, c.muted)),
                                  const SizedBox(height: 7),
                                  Text(
                                    averageConfidence == null
                                        ? '—'
                                        : '${averageConfidence.toStringAsFixed(1)}%',
                                    style: ts(24, c.accent, w: kMedium, h: 1.3),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Container(height: 1, color: c.divider),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Icon(AppIcons.shieldCheck,
                                size: 15, color: c.accent),
                            const SizedBox(width: 7),
                            Text(tr('History is stored on this device only.'),
                                style: ts(12, c.muted)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr('Local analysis history · Not a medical diagnosis'),
                    textAlign: TextAlign.center,
                    style: ts(10, c.muted),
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

class _FeatureCard extends StatelessWidget {
  const _FeatureCard(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});

  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AppCard(
      height: 158,
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 26, color: c.accent),
              Icon(AppIcons.arrowUpRight, size: 18, color: c.muted),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: ts(18, c.text, w: kMedium, h: 1.2)),
                const SizedBox(height: 6),
                Text(subtitle, style: ts(12, c.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
