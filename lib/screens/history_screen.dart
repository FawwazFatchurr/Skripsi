import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/icons.dart';
import '../app/models.dart';
import '../widgets/common.dart';
import '../widgets/data_options.dart';
import 'results_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _query = '';
  bool _newestFirst = true;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tr = context.tr;
    final app = context.app;
    final id = app.indonesian;

    var list = app.records.where((r) {
      if (_query.trim().isEmpty) return true;
      final q = _query.toLowerCase();
      return r.finding.toLowerCase().contains(q) ||
          formatRecordDate(r.date, id).toLowerCase().contains(q);
    }).toList();
    list.sort((a, b) =>
        _newestFirst ? b.date.compareTo(a.date) : a.date.compareTo(b.date));

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('Analysis History'),
                    style: ts(28, c.text, w: kMedium, h: 33 / 28)),
                const SizedBox(height: 6),
                Text(tr('Analyses saved on this device.'),
                    style: ts(13, c.muted, h: 18 / 13)),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: c.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(AppIcons.search, size: 22, color: c.muted),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _query = v),
                            style: ts(14, c.text),
                            cursorColor: c.accent,
                            decoration: InputDecoration(
                              isCollapsed: true,
                              border: InputBorder.none,
                              hintText: tr('Search findings or dates'),
                              hintStyle: ts(14, c.muted),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _SquareButton(
                    icon: AppIcons.database,
                    onTap: () => showDataOptionsSheet(context)),
                const SizedBox(width: 10),
                _SquareButton(
                    icon: AppIcons.sliders,
                    onTap: () => setState(() => _newestFirst = !_newestFirst)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              height: 32,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        id
                            ? '${list.length} catatan'
                            : '${list.length} records',
                        style: ts(14, c.text, w: kMedium),
                      ),
                      const SizedBox(width: 8),
                      PillBadge(tr('ON-DEVICE DATA'), size: 9, hPad: 7),
                    ],
                  ),
                  InkWell(
                    onTap: () => setState(() => _newestFirst = !_newestFirst),
                    child: Row(
                      children: [
                        Text(tr(_newestFirst ? 'Newest first' : 'Oldest first'),
                            style: ts(12, c.muted)),
                        const SizedBox(width: 5),
                        AnimatedRotation(
                          turns: _newestFirst ? 0 : 0.5,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(AppIcons.arrowDown,
                              size: 14, color: c.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: Text(tr('No saved analyses yet.'),
                        style: ts(14, c.muted)))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                    children: [
                      for (final r in list) ...[
                        _RecordCard(record: r),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        '${tr('Predictions, not confirmed diagnoses.')}\n${tr('Consult a dermatologist for clinical assessment.')}',
                        textAlign: TextAlign.center,
                        style: ts(10, c.muted, h: 14 / 10),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: c.container,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, size: 22, color: c.accent)),
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record});

  final AnalysisRecord record;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tr = context.tr;
    final r = record;
    Widget chip(String label, String value) => Container(
          height: 24,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: c.badge, borderRadius: BorderRadius.circular(8)),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: label, style: ts(11, c.muted)),
            TextSpan(text: '  $value', style: ts(11, c.accent, w: kMedium)),
          ])),
        );
    return AppCard(
      height: 126,
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ResultsScreen(
          record: r,
          original: imageProviderFor(r.asset),
          alreadySaved: true,
        ),
      )),
      child: Column(
        children: [
          SizedBox(
            height: 64,
            child: Row(
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: AssetPhoto(r.asset,
                      provider: imageProviderFor(r.asset), radius: 14),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(formatRecordDate(r.date, context.app.indonesian),
                          style: ts(12, c.muted, h: 16 / 12)),
                      const SizedBox(height: 4),
                      Text(tr('AI finding'),
                          style: ts(10, c.muted, h: 13 / 10)),
                      const SizedBox(height: 4),
                      Text(
                        '${r.finding} - ${r.confidence.toStringAsFixed(1)}%',
                        style: ts(16, c.text, w: kMedium, h: 20 / 16),
                      ),
                    ],
                  ),
                ),
                Icon(AppIcons.chevronRight, size: 18, color: c.muted),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                chip(
                  tr(r.isDatasetSample ? 'HAM10000 sample' : 'On-device scan'),
                  r.imageId ?? tr('Local'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
