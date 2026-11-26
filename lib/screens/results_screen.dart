import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/colors.dart';
import '../app/icons.dart';
import '../app/models.dart';
import '../widgets/common.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.record,
    required this.original,
    required this.enhanced,
    this.alreadySaved = false,
  });

  final AnalysisRecord record;
  final ImageProvider original, enhanced;
  final bool alreadySaved;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  double _split = 152 / 364;

  void _save() {
    final app = context.app;
    if (!widget.alreadySaved) {
      final r = widget.record;
      app.addRecord(AnalysisRecord(
        date: r.date,
        finding: r.finding,
        confidence: r.confidence,
        clarityDb: r.clarityDb,
        detailPct: r.detailPct,
        asset: r.asset,
        originalAsset: r.originalAsset,
      ));
    }
    app.goToTab(1);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tr = context.tr;
    final r = widget.record;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App bar
              SizedBox(
                height: 72,
                child: Padding(
                  padding: const EdgeInsets.only(left: 12, right: 24),
                  child: Row(
                    children: [
                      const AppBackButton(),
                      const SizedBox(width: 8),
                      Expanded(child: Text(tr('Analysis Results'), style: ts(21, c.text, w: kMedium, h: 26 / 21))),
                    ],
                  ),
                ),
              ),
              // Analysis context
              SizedBox(
                height: 32,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(width: 6, height: 6, decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)),
                          const SizedBox(width: 7),
                          Text(tr('AI analysis · On device'), style: ts(12, c.accent, w: kMedium)),
                        ],
                      ),
                      PillBadge(tr('DEMO ANALYSIS'), bg: c.surface),
                    ],
                  ),
                ),
              ),
              // Restoration comparison
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: Column(
                  children: [
                    _Comparison(
                      original: widget.original,
                      enhanced: widget.enhanced,
                      label: '${r.finding} - ${r.confidence}% ${tr('Confidence')}',
                      split: _split,
                      onSplit: (v) => setState(() => _split = v),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 18,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(tr('Drag to compare'), style: ts(11, c.muted)),
                          Text(tr('Illustrative sample'), style: ts(11, c.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Metrics
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: AppCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(tr('Image quality'), style: ts(17, c.text, w: kMedium)),
                          PillBadge(tr('DEMO VALUES'), bg: c.container, fg: c.accent, size: 9, hPad: 7),
                        ],
                      ),
                      const SizedBox(height: 14),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _Metric(label: tr('Image clarity'), value: r.clarityDb.toStringAsFixed(1), hint: tr('Higher = less noise'))),
                            const SizedBox(width: 20),
                            Container(width: 1, height: 56, color: c.divider),
                            const SizedBox(width: 20),
                            Expanded(child: _Metric(label: tr('Detail preserved'), value: '${r.detailPct}%', hint: tr('Match with original'))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(height: 1, color: c.divider),
                      const SizedBox(height: 14),
                      Text(tr('AI accuracy · Demo data'), style: ts(12, c.text, w: kMedium)),
                      const SizedBox(height: 3),
                      Text(tr('Overall AI performance, not this specific result.'), style: ts(11, c.muted)),
                      const SizedBox(height: 10),
                      _Bar(label: tr('Precision'), value: 0.932),
                      const SizedBox(height: 10),
                      _Bar(label: tr('Sensitivity'), value: 0.916),
                      const SizedBox(height: 10),
                      _Bar(label: tr('Overall'), value: 0.924),
                    ],
                  ),
                ),
              ),
              // Save and export
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  children: [
                    _ResultAction(icon: AppIcons.database, label: tr('Save Result'), bg: c.accent, fg: c.onAccent, onTap: _save),
                    const SizedBox(height: 10),
                    _ResultAction(
                      icon: AppIcons.fileDown,
                      label: tr('Export Report'),
                      bg: c.container,
                      fg: c.accent,
                      onTap: () {
                        // TODO: export report (PDF).
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr('Demo only · Not a medical diagnosis.\nConsult a dermatologist for clinical assessment.'),
                      textAlign: TextAlign.center,
                      style: ts(11, c.muted, h: 16 / 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Comparison extends StatelessWidget {
  const _Comparison({required this.original, required this.enhanced, required this.label, required this.split, required this.onSplit});

  final ImageProvider original, enhanced;
  final String label;
  final double split;
  final ValueChanged<double> onSplit;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tr = context.tr;
    const overlayText = Color(0xFFF0F5F1);
    final accent = AppColors.dark.accent;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth;
      final sx = w / 364;
      final dx = w * split;

      Widget chip(String text, Color color) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: AppColors.overlay, borderRadius: BorderRadius.circular(100)),
            child: Text(text, style: ts(11, color, w: kMedium)),
          );

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (d) => onSplit(((dx + d.delta.dx) / w).clamp(0.1, 0.9)),
        onTapDown: (d) => onSplit((d.localPosition.dx / w).clamp(0.1, 0.9)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            height: 272,
            color: c.surface,
            child: Stack(
              children: [
                Positioned.fill(child: AssetPhoto('', provider: enhanced)),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: dx,
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.centerLeft,
                      minWidth: w,
                      maxWidth: w,
                      child: SizedBox(width: w, height: 272, child: AssetPhoto('', provider: original)),
                    ),
                  ),
                ),
                Positioned(
                  left: 104 * sx,
                  top: 69,
                  width: 156 * sx,
                  height: 146,
                  child: Container(
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: accent, width: 2)),
                  ),
                ),
                Positioned(left: 182 * sx, top: 48, width: 1, height: 21, child: ColoredBox(color: accent)),
                Positioned(
                  left: 12,
                  right: 12,
                  top: 12,
                  height: 36,
                  child: Container(
                    decoration: BoxDecoration(color: AppColors.overlay, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(AppIcons.scan, size: 16, color: accent),
                        const SizedBox(width: 7),
                        Text(label, style: ts(14, accent, w: kMedium)),
                      ],
                    ),
                  ),
                ),
                Positioned(left: dx - 1, top: 48, width: 2, height: 224, child: const ColoredBox(color: overlayText)),
                Positioned(
                  left: dx - 18,
                  top: 211,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(color: overlayText, shape: BoxShape.circle),
                    child: const Icon(AppIcons.chevronsLeftRight, size: 22, color: Color(0xFF101615)),
                  ),
                ),
                Positioned(left: 12, top: 234, child: chip(tr('Original'), overlayText)),
                Positioned(right: 12, top: 234, child: chip(tr('Enhanced'), accent)),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.hint});

  final String label, value, hint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: ts(12, c.muted)),
        const SizedBox(height: 3),
        Text(value, style: ts(26, c.accent, w: kMedium, h: 30 / 26)),
        const SizedBox(height: 3),
        Text(hint, style: ts(10, c.muted)),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      children: [
        SizedBox(width: 63, child: Text(label, style: ts(12, c.text))),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: Stack(
              children: [
                Container(height: 4, color: c.divider),
                FractionallySizedBox(
                  widthFactor: value,
                  child: Container(height: 4, decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(100))),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 39,
          child: Text('${(value * 100).toStringAsFixed(1)}%', textAlign: TextAlign.right, style: ts(12, c.accent, w: kMedium)),
        ),
      ],
    );
  }
}

class _ResultAction extends StatelessWidget {
  const _ResultAction({required this.icon, required this.label, required this.bg, required this.fg, required this.onTap});

  final IconData icon;
  final String label;
  final Color bg, fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(100),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 50,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: 10),
              Text(label, style: ts(14, fg, w: kMedium)),
            ],
          ),
        ),
      ),
    );
  }
}
