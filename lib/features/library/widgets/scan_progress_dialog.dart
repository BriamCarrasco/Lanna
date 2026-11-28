// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../data/library/library_scanner.dart';
import '../../../l10n/l10n.dart';
import '../library_scan_controller.dart';

Future<void> addFolderWithProgress(BuildContext context, WidgetRef ref) {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final scan = ref.read(libraryScanProvider.notifier);

  Future<ScanReport?> work() async {
    final folder = await scan.pickFolder(dialogTitle: l10n.chooseBooksFolder);
    if (folder == null || !context.mounted) return null;
    var open = true;
    final dialog = showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (_) => ScanProgressDialog(folderName: folder.name),
    );
    dialog.whenComplete(() => open = false).ignore();
    try {
      return await scan.scanAfterCurrent();
    } finally {
      if (open) navigator.pop();
    }
  }

  return reportScan(messenger, l10n, work());
}

class ScanProgressDialog extends ConsumerWidget {
  const ScanProgressDialog({super.key, required this.folderName});

  final String folderName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scan = ref.watch(libraryScanProvider);
    final known = scan.running && scan.total > 0;
    final fraction = known ? scan.done / scan.total : null;
    return Dialog(
      backgroundColor: LannaColors.surfaceHigh,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: LannaSpacing.s6,
        vertical: LannaSpacing.s6,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: LannaRadii.brXl,
        side: BorderSide(color: LannaColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            LannaSpacing.s6,
            LannaSpacing.s6,
            LannaSpacing.s6,
            LannaSpacing.s4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: LannaColors.accentTint,
                      borderRadius: LannaRadii.brMd,
                    ),
                    child: const Icon(
                      Icons.folder_outlined,
                      size: 20,
                      color: LannaColors.accent,
                    ),
                  ),
                  const SizedBox(width: LannaSpacing.s3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.addingBooks,
                          style: LannaType.title.copyWith(
                            color: LannaColors.textStrong,
                          ),
                        ),
                        Text(
                          l10n.addingFromFolder(folderName),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LannaType.md.copyWith(
                            color: LannaColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: LannaSpacing.s6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      known
                          ? l10n.addingProgress(scan.done, scan.total)
                          : l10n.addingLooking,
                      style: LannaType.base.copyWith(
                        fontWeight: FontWeight.w600,
                        color: LannaColors.text,
                        fontFeatures: LannaType.tabular,
                      ),
                    ),
                  ),
                  if (fraction != null)
                    Text(
                      l10n.addingPercent((fraction * 100).floor()),
                      style: LannaType.md.copyWith(
                        color: LannaColors.textMuted,
                        fontFeatures: LannaType.tabular,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: LannaSpacing.s2),
              ClipRRect(
                borderRadius: LannaRadii.brXs,
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 4,
                  color: LannaColors.accent,
                  backgroundColor: LannaColors.border,
                ),
              ),
              const SizedBox(height: LannaSpacing.s2),
              Text(
                switch (scan.current) {
                  final name? => l10n.addingFile(name),
                  null => '',
                },
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LannaType.sm.copyWith(color: LannaColors.textMuted),
              ),
              const SizedBox(height: LannaSpacing.s4),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.keepInBackground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
