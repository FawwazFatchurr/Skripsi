import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../app/app_state.dart';
import '../app/icons.dart';

TextStyle ts(double size, Color color,
        {FontWeight w = FontWeight.w400, double? h}) =>
    GoogleFonts.roboto(fontSize: size, fontWeight: w, color: color, height: h);

const kMedium = FontWeight.w500;
const kSemi = FontWeight.w600;

/// Rounded surface card (Figma: surface fill, radius 24; thin border in Light).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 24,
    this.onTap,
    this.color,
    this.height,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget w = Material(
      color: color ?? c.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: c.cardBorder),
      ),
      child:
          InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
    if (height != null) w = SizedBox(height: height, child: w);
    return w;
  }
}

class PillBadge extends StatelessWidget {
  const PillBadge(this.label,
      {super.key,
      this.bg,
      this.fg,
      this.size = 10,
      this.hPad = 8,
      this.weight = kMedium});

  final String label;
  final Color? bg, fg;
  final double size, hPad;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 4),
      decoration: BoxDecoration(
          color: bg ?? c.badge, borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: ts(size, fg ?? c.muted, w: weight)),
    );
  }
}

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.size = 48, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: () => Navigator.of(context).maybePop(),
        icon:
            Icon(AppIcons.arrowLeft, size: 24, color: color ?? context.c.text),
      ),
    );
  }
}

/// Bottom navigation (Home / History / Settings).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.index, required this.onTap});

  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final items = [
      (AppIcons.house, context.tr('Home')),
      (AppIcons.clock, context.tr('History')),
      (AppIcons.settings, context.tr('Settings')),
    ];
    return Material(
      color: c.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    borderRadius: BorderRadius.circular(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 64,
                          height: 30,
                          decoration: BoxDecoration(
                            color:
                                i == index ? c.container : Colors.transparent,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Icon(items[i].$1,
                              size: 21, color: i == index ? c.accent : c.muted),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          items[i].$2,
                          style: ts(12, i == index ? c.accent : c.muted,
                              w: i == index ? kSemi : FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pill switch used for Dark mode (52x32) and camera enhancement (50x30).
class AppToggle extends StatelessWidget {
  const AppToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.width = 52,
    this.height = 32,
    this.thumb = 24,
    this.showCheck = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final double width, height, thumb;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: width,
        height: height,
        padding: EdgeInsets.all((height - thumb) / 2),
        decoration: BoxDecoration(
          color: value ? c.accent : c.divider,
          borderRadius: BorderRadius.circular(100),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: value ? thumb : thumb - 8,
            height: value ? thumb : thumb - 8,
            decoration: BoxDecoration(
                color: value ? c.onAccent : c.muted, shape: BoxShape.circle),
            child: showCheck && value
                ? Icon(AppIcons.check, size: 14, color: c.accent)
                : null,
          ),
        ),
      ),
    );
  }
}

/// Asset image with a quiet placeholder if the file hasn't been exported from Figma yet.
class AssetPhoto extends StatelessWidget {
  const AssetPhoto(this.asset, {super.key, this.provider, this.radius = 0});

  final String asset;
  final ImageProvider? provider;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image(
        image: provider ?? AssetImage(asset),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => Container(
          color: c.container,
          alignment: Alignment.center,
          child: Icon(AppIcons.imageUp, color: c.muted),
        ),
      ),
    );
  }
}

class DashedRRectPainter extends CustomPainter {
  DashedRRectPainter(
      {required this.color,
      required this.radius,
      this.strokeWidth = 1.5,
      this.dash = 8,
      this.gap = 6});

  final Color color;
  final double radius, strokeWidth, dash, gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final rrect =
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius))
            .deflate(strokeWidth / 2);
    final path = Path()..addRRect(rrect);
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedRRectPainter old) => old.color != color;
}

/// Slider block used in Settings (label + value chip + track + range labels).
class SettingSlider extends StatelessWidget {
  const SettingSlider({
    super.key,
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.minLabel,
    required this.maxLabel,
  });

  final String label, valueText, minLabel, maxLabel;
  final double value, min, max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      child: Column(
        children: [
          SizedBox(
            height: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: ts(14, c.text)),
                Container(
                  height: 24,
                  constraints: const BoxConstraints(minWidth: 46),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: c.container,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(valueText, style: ts(12, c.accent, w: kMedium)),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 32,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 6,
                activeTrackColor: c.accent,
                inactiveTrackColor: c.divider,
                thumbColor: c.accent,
                overlayShape: SliderComponentShape.noOverlay,
                thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 10, elevation: 0, pressedElevation: 0),
                trackShape: const RoundedRectSliderTrackShape(),
              ),
              child: Slider(
                  value: value, min: min, max: max, onChanged: onChanged),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(minLabel, style: ts(11, c.muted, h: 14 / 11)),
              Text(maxLabel, style: ts(11, c.muted, h: 14 / 11)),
            ],
          ),
        ],
      ),
    );
  }
}
