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
    this.alreadySaved = false,
  });

  final AnalysisRecord record;
  final ImageProvider<Object> original;
  final bool alreadySaved;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final app = context.app;
    try {
      if (!widget.alreadySaved) {
        await app.addRecord(widget.record);
      }
      app.goToTab(1);
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save result: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
                      Expanded(
                          child: Text(tr('Analysis Results'),
                              style: ts(21, c.text, w: kMedium, h: 26 / 21))),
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
                          Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                  color: c.accent, shape: BoxShape.circle)),
                          const SizedBox(width: 7),
                          Text(tr('AI analysis · On device'),
                              style: ts(12, c.accent, w: kMedium)),
                        ],
                      ),
                      PillBadge(tr('YOLO11 CLASSIFICATION'), bg: c.surface),
                    ],
                  ),
                ),
              ),
              // Model input and prediction
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: Column(
                  children: [
                    _Comparison(
                      original: widget.original,
                      label:
                          '${r.finding} - ${r.confidence.toStringAsFixed(1)}% ${tr('Confidence')}',
                      referenceLabel: r.datasetLabel,
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 18,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(tr('On-device model prediction'),
                              style: ts(11, c.muted)),
                          Text(
                            r.datasetLabel == null
                                ? tr('New photo')
                                : '${tr('CSV reference')}: ${r.datasetLabel}',
                            style: ts(11, c.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Model prediction and dataset reference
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
                          Text(tr('Model prediction'),
                              style: ts(17, c.text, w: kMedium)),
                          PillBadge(tr('YOLO11-CLS'),
                              bg: c.container, fg: c.accent, size: 9, hPad: 7),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${r.finding} · ${r.confidence.toStringAsFixed(1)}% ${tr('Confidence')}',
                        style: ts(15, c.accent, w: kMedium),
                      ),
                      if (r.datasetLabel != null) ...[
                        const SizedBox(height: 14),
                        Container(height: 1, color: c.divider),
                        const SizedBox(height: 14),
                        Text(tr('HAM10000 reference'), style: ts(12, c.muted)),
                        const SizedBox(height: 4),
                        Text(r.datasetLabel!,
                            style: ts(15, c.text, w: kMedium)),
                        if (r.imageId != null) ...[
                          const SizedBox(height: 4),
                          Text('${r.imageId} · ${r.lesionId}',
                              style: ts(11, c.muted)),
                        ],
                        if (r.age != null ||
                            r.sex != null ||
                            r.localization != null) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            children: [
                              if (r.age != null)
                                Text('${tr('Age')}: ${r.age}',
                                    style: ts(11, c.muted)),
                              if (r.sex != null)
                                Text('${tr('Sex')}: ${r.sex}',
                                    style: ts(11, c.muted)),
                              if (r.localization != null)
                                Text('${tr('Location')}: ${r.localization}',
                                    style: ts(11, c.muted)),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              // Save and export
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  children: [
                    _ResultAction(
                      icon: AppIcons.database,
                      label: tr(_saving ? 'Saving' : 'Save Result'),
                      bg: c.accent,
                      fg: c.onAccent,
                      onTap: _save,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr('Research model only · Not a medical diagnosis.\nConsult a dermatologist for clinical assessment.'),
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
  const _Comparison({
    required this.original,
    required this.label,
    required this.referenceLabel,
  });

  final ImageProvider<Object> original;
  final String label;
  final String? referenceLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 272,
        color: c.surface,
        child: Stack(
          children: [
            Positioned.fill(child: Image(image: original, fit: BoxFit.cover)),
            Positioned(
              left: 12,
              right: 12,
              top: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                    color: AppColors.overlay,
                    borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(AppIcons.scan, size: 16, color: c.accent),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: ts(14, c.accent, w: kMedium),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    color: AppColors.overlay,
                    borderRadius: BorderRadius.circular(100)),
                child: Text(
                  referenceLabel == null
                      ? context.tr('Input photo')
                      : context.tr('HAM10000 sample'),
                  style: ts(11, c.onAccent, w: kMedium),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultAction extends StatelessWidget {
  const _ResultAction(
      {required this.icon,
      required this.label,
      required this.bg,
      required this.fg,
      required this.onTap});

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
