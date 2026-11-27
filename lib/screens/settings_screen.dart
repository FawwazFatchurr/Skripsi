import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/icons.dart';
import '../widgets/common.dart';
import '../widgets/data_options.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tr = context.tr;
    final app = context.app;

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
                Text(tr('Application Settings'),
                    style: ts(28, c.text, w: kMedium, h: 33 / 28)),
                const SizedBox(height: 6),
                Text(tr('Adjust how images are analyzed.'),
                    style: ts(13, c.muted, h: 18 / 13)),
                const SizedBox(height: 4),
                Text(
                  tr('Median noise reduction and CLAHE are applied before each prediction.'),
                  style: ts(11, c.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              children: [
                _Section(
                    icon: AppIcons.sliders, title: tr('Image Enhancement')),
                const SizedBox(height: 10),
                AppCard(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 62,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            children: [
                              Icon(AppIcons.scan, size: 19, color: c.accent),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(tr('Noise reduction'),
                                        style: ts(14, c.text)),
                                    const SizedBox(height: 3),
                                    Text(tr('Median filter · 3×3'),
                                        style: ts(11, c.muted)),
                                  ],
                                ),
                              ),
                              Icon(AppIcons.check, size: 18, color: c.accent),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Container(height: 1, color: c.divider),
                      ),
                      SettingSlider(
                        label: tr('Contrast boost'),
                        valueText: app.contrast.toStringAsFixed(1),
                        value: app.contrast,
                        min: 1,
                        max: 4,
                        minLabel: tr('Mild'),
                        maxLabel: tr('Strong'),
                        onChanged: (v) => app
                            .update(() => app.contrast = (v * 10).round() / 10),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Container(height: 1, color: c.divider),
                      ),
                      SizedBox(
                        height: 73,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(tr('Detail level'),
                                      style: ts(14, c.text)),
                                  const SizedBox(height: 3),
                                  Text(tr('Enhancement size'),
                                      style: ts(11, c.muted)),
                                ],
                              ),
                              _GridSizeSelector(
                                index: app.gridIndex,
                                labels: [
                                  tr('Broad'),
                                  tr('Standard'),
                                  tr('Fine')
                                ],
                                onChanged: (i) =>
                                    app.update(() => app.gridIndex = i),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _Section(
                    icon: AppIcons.cpu, title: tr('Detection Sensitivity')),
                const SizedBox(height: 10),
                AppCard(
                  child: SettingSlider(
                    label: tr('Minimum certainty to flag'),
                    valueText: '${(app.sensitivity * 100).round()}%',
                    value: app.sensitivity,
                    min: 0,
                    max: 1,
                    minLabel: '0%',
                    maxLabel: '100%',
                    onChanged: (v) => app.update(
                        () => app.sensitivity = (v * 100).round() / 100),
                  ),
                ),
                const SizedBox(height: 14),
                _Section(icon: AppIcons.database, title: tr('Data Management')),
                const SizedBox(height: 10),
                AppCard(
                  child: Column(
                    children: [
                      _ActionRow(
                        icon: AppIcons.database,
                        title: tr('Manage saved data'),
                        subtitle: tr('View or delete local analyses'),
                        onTap: () => showDataOptionsSheet(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _Section(icon: AppIcons.palette, title: tr('Appearance')),
                const SizedBox(height: 10),
                AppCard(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  onTap: () => app.setDark(!app.dark),
                  child: Row(
                    children: [
                      Icon(AppIcons.moon, size: 20, color: c.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('Dark mode'), style: ts(14, c.text)),
                            const SizedBox(height: 3),
                            Text(tr(app.dark ? 'On' : 'Off'),
                                style: ts(11, c.muted)),
                          ],
                        ),
                      ),
                      AppToggle(value: app.dark, onChanged: app.setDark),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                AppCard(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Icon(AppIcons.globe, size: 20, color: c.accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tr('Language'), style: ts(14, c.text)),
                            const SizedBox(height: 3),
                            Text(tr('English'), style: ts(11, c.muted)),
                          ],
                        ),
                      ),
                      _LanguageSwitch(
                          indonesian: app.indonesian,
                          onChanged: app.setIndonesian),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AppCard(
                  height: 64,
                  child: _ActionRow(
                    icon: AppIcons.info,
                    title: tr('About this app'),
                    subtitle: tr('Version 1.0.0 · Privacy & licenses'),
                    onTap: () {
                      // TODO: about / licenses page (showLicensePage).
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          Icon(icon, size: 18, color: c.accent),
          const SizedBox(width: 9),
          Expanded(
              child:
                  Text(title, style: ts(14, c.accent, w: kMedium, h: 20 / 14))),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow(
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
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Icon(icon, size: 20, color: c.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: ts(14, c.text, h: 18 / 14)),
                    const SizedBox(height: 3),
                    Text(subtitle, style: ts(11, c.muted, h: 14 / 11)),
                  ],
                ),
              ),
              Icon(AppIcons.chevronRight, size: 16, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridSizeSelector extends StatelessWidget {
  const _GridSizeSelector(
      {required this.index, required this.labels, required this.onChanged});

  final int index;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      width: 204,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: c.divider),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? c.container : Colors.transparent,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    labels[i],
                    style: ts(12, i == index ? c.accent : c.muted,
                        w: i == index ? kSemi : FontWeight.w400),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch({required this.indonesian, required this.onChanged});

  final bool indonesian;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget opt(String label, bool selected, VoidCallback onTap) =>
        GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? c.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(label,
                style: ts(12, selected ? c.onAccent : c.muted,
                    w: selected ? kSemi : kMedium)),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
          color: c.switchBg, borderRadius: BorderRadius.circular(100)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          opt('EN', !indonesian, () => onChanged(false)),
          const SizedBox(width: 2),
          opt('ID', indonesian, () => onChanged(true)),
        ],
      ),
    );
  }
}
