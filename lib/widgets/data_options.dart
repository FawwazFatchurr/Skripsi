import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/colors.dart';
import '../app/icons.dart';
import 'common.dart';

/// Bottom sheet: "Add as supplementary data" or "Delete data".
Future<void> showDataOptionsSheet(BuildContext context) {
  final c = context.c;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: c.scrim,
    builder: (sheetContext) => _DataOptionsSheet(parentContext: context),
  );
}

String _count(BuildContext context, int n, String en, String id) =>
    (context.app.indonesian ? id : en).replaceAll('{n}', '$n');

class _DataOptionsSheet extends StatelessWidget {
  const _DataOptionsSheet({required this.parentContext});

  final BuildContext parentContext;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tr = context.tr;
    final n = context.app.records.length;
    final enabled = n > 0;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 28 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: c.sheetBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: c.muted.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 14),
          Text(tr('Manage saved data'), style: ts(22, c.text, w: kMedium, h: 1.25)),
          const SizedBox(height: 4),
          Text(
            _count(context, n, '{n} analyses are saved on this device only.', '{n} analisis tersimpan hanya di perangkat ini.'),
            style: ts(13, c.muted, h: 1.25),
          ),
          const SizedBox(height: 14),
          Opacity(
            opacity: enabled ? 1 : 0.4,
            child: _OptionRow(
              icon: AppIcons.cloudUpload,
              title: tr('Add as supplementary data'),
              description: tr('Convert records to anonymous metadata and upload them to the supplementary cloud.'),
              onTap: enabled
                  ? () {
                      Navigator.of(context).pop();
                      showUploadSuccessDialog(parentContext, n);
                    }
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          Opacity(
            opacity: enabled ? 1 : 0.4,
            child: _OptionRow(
              icon: AppIcons.trash,
              title: tr('Delete data'),
              description: tr('Permanently remove all saved analyses from this device.'),
              danger: true,
              onTap: enabled
                  ? () {
                      Navigator.of(context).pop();
                      showDeleteConfirmDialog(parentContext, n);
                    }
                  : null,
            ),
          ),
          const SizedBox(height: 14),
          Center(child: Text(tr('Includes skin photos and analysis results.'), style: ts(12, c.muted, h: 1.25))),
          const SizedBox(height: 14),
          _OutlinedButton(label: tr('Cancel'), onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.icon, required this.title, required this.description, required this.onTap, this.danger = false});

  final IconData icon;
  final String title, description;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final col = danger ? c.danger : c.accent;
    return Material(
      color: c.sheetCard,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: danger ? c.danger.withValues(alpha: 0.5) : c.sheetBorder),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: danger ? c.danger.withValues(alpha: 0.16) : c.container,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 22, color: col),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: ts(16, danger ? c.danger : c.text, w: kMedium, h: 1.25)),
                    const SizedBox(height: 3),
                    Text(description, style: ts(12, c.muted, h: 1.25)),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Icon(AppIcons.chevronRight, size: 18, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutlinedButton extends StatelessWidget {
  const _OutlinedButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: c.sheetBorder)),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          width: double.infinity,
          child: Center(child: Text(label, style: ts(15, c.text, w: kMedium))),
        ),
      ),
    );
  }
}

class _FilledButton extends StatelessWidget {
  const _FilledButton({required this.label, required this.fill, required this.fg, required this.onTap});

  final String label;
  final Color fill, fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          width: double.infinity,
          child: Center(child: Text(label, style: ts(15, fg, w: kMedium))),
        ),
      ),
    );
  }
}

class _DialogShell extends StatelessWidget {
  const _DialogShell({required this.icon, required this.iconColor, required this.title, required this.body, required this.actions});

  final IconData icon;
  final Color iconColor;
  final String title, body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Dialog(
      backgroundColor: c.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: c.sheetBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 348),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.16), shape: BoxShape.circle),
                child: Icon(icon, size: 30, color: iconColor),
              ),
              const SizedBox(height: 12),
              Text(title, textAlign: TextAlign.center, style: ts(20, c.text, w: kMedium, h: 1.25)),
              const SizedBox(height: 12),
              Text(body, textAlign: TextAlign.center, style: ts(14, c.muted, h: 1.25)),
              const SizedBox(height: 16),
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                actions[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showDeleteConfirmDialog(BuildContext context, int n) {
  final app = context.app;
  return showDialog<void>(
    context: context,
    barrierColor: context.c.scrim,
    builder: (dialogContext) {
      final c = dialogContext.c;
      final tr = dialogContext.tr;
      return _DialogShell(
        icon: AppIcons.trash,
        iconColor: c.danger,
        title: tr('Delete all saved data?'),
        body: _count(dialogContext, n,
            '{n} analyses will be permanently removed from this device. This cannot be undone.',
            '{n} analisis akan dihapus permanen dari perangkat ini. Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          _FilledButton(
            label: tr('Delete'),
            fill: AppColors.dangerFill,
            fg: Colors.white,
            onTap: () {
              app.clearRecords(); // TODO: also clear the SQLite database.
              Navigator.of(dialogContext).pop();
            },
          ),
          _OutlinedButton(label: tr('Cancel'), onTap: () => Navigator.of(dialogContext).pop()),
        ],
      );
    },
  );
}

Future<void> showUploadSuccessDialog(BuildContext context, int n) async {
  final app = context.app;
  await app.uploadAsSupplementary();
  if (!context.mounted) return;
  return showDialog<void>(
    context: context,
    barrierColor: context.c.scrim,
    builder: (dialogContext) {
      final c = dialogContext.c;
      final tr = dialogContext.tr;
      return _DialogShell(
        icon: AppIcons.check,
        iconColor: c.accent,
        title: tr('Metadata uploaded'),
        body: _count(dialogContext, n,
            '{n} records were added to the supplementary cloud as anonymous metadata.',
            '{n} rekaman ditambahkan ke cloud data tambahan sebagai metadata anonim.'),
        actions: [
          _FilledButton(
            label: tr('Done'),
            fill: c.accent,
            fg: c.onAccent,
            onTap: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      );
    },
  );
}
