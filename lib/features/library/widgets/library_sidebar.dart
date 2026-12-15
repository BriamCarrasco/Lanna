// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/features.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/tap_semantics.dart';
import '../../../l10n/l10n.dart';

enum LibrarySection {
  home,
  library,
  favorites,
  folders,
  collections,
  authors,
  stats,
  settings,
}

List<(IconData, String, LibrarySection)> librarySections(
  AppLocalizations l10n,
) => [
  (Icons.home_outlined, l10n.home, LibrarySection.home),
  (Icons.menu_book_outlined, l10n.library, LibrarySection.library),
  (Icons.favorite_border, l10n.favorites, LibrarySection.favorites),
  (Icons.folder_outlined, l10n.folders, LibrarySection.folders),
  (
    Icons.collections_bookmark_outlined,
    l10n.collections,
    LibrarySection.collections,
  ),
  (Icons.person_outline, l10n.authors, LibrarySection.authors),
  (Icons.insights_outlined, l10n.stats, LibrarySection.stats),
  (Icons.settings_outlined, l10n.settings, LibrarySection.settings),
];

void goToLibrarySection(BuildContext context, LibrarySection section) {
  switch (section) {
    case LibrarySection.home:
      context.go('/');
    case LibrarySection.library:
      context.go('/library');
    case LibrarySection.favorites:
      context.go('/favorites');
    case LibrarySection.folders:
      context.go('/folders');
    case LibrarySection.collections:
      context.go('/collections');
    case LibrarySection.authors:
      context.go('/authors');
    case LibrarySection.stats:
      context.go('/stats');
    case LibrarySection.settings:
      context.go('/settings');
  }
}

class LibrarySidebar extends StatelessWidget {
  const LibrarySidebar({
    super.key,
    required this.active,
    required this.onSelect,
    this.searchController,
    this.searchFocusNode,
    this.onSearchChanged,
  });

  final LibrarySection active;
  final ValueChanged<LibrarySection> onSelect;
  final TextEditingController? searchController;
  final FocusNode? searchFocusNode;
  final ValueChanged<String>? onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final all = librarySections(context.l10n);
    Widget item((IconData, String, LibrarySection) e) => _NavItem(
      icon: e.$1,
      label: e.$2,
      selected: e.$3 == active,
      onTap: () => onSelect(e.$3),
    );

    return Container(
      width: 232,
      decoration: const BoxDecoration(
        color: LannaColors.bg,
        border: Border(right: BorderSide(color: LannaColors.borderSubtle)),
      ),
      padding: const EdgeInsets.fromLTRB(
        LannaSpacing.s4,
        LannaSpacing.s5,
        LannaSpacing.s4,
        LannaSpacing.s4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: LannaSpacing.s1),
            child: Row(
              children: [
                Image.asset('assets/logo/lanna.png', width: 30, height: 30),
                const SizedBox(width: LannaSpacing.s3 - 2),
                Flexible(
                  child: Text(
                    'Lanna',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LannaType.display.copyWith(
                      color: LannaColors.textStrong,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LannaSpacing.s5),
          if (searchController != null && onSearchChanged != null) ...[
            LibrarySearchField(
              controller: searchController!,
              focusNode: searchFocusNode,
              onChanged: onSearchChanged!,
              minimal: true,
            ),
            const SizedBox(height: LannaSpacing.s5),
          ],
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final e in all)
                    if (e.$3 != LibrarySection.settings) item(e),
                ],
              ),
            ),
          ),
          item(all.firstWhere((e) => e.$3 == LibrarySection.settings)),
          if (driveSyncEnabled) ...[
            const SizedBox(height: LannaSpacing.s3),
            const _AccountChip(),
          ],
        ],
      ),
    );
  }
}

bool get _desktop => Platform.isWindows || Platform.isMacOS || Platform.isLinux;

class LibrarySearchField extends StatelessWidget {
  const LibrarySearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.focusNode,
    this.minimal = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;
  final bool minimal;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: LannaSpacing.fieldHeight,
      padding: minimal
          ? const EdgeInsets.only(left: LannaSpacing.s1)
          : const EdgeInsets.only(left: LannaSpacing.s3 - 2, right: 4),
      decoration: minimal
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: LannaColors.border)),
            )
          : BoxDecoration(
              color: LannaColors.bg,
              borderRadius: LannaRadii.brMd,
              border: Border.all(color: LannaColors.border),
            ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 15, color: LannaColors.textMuted),
          const SizedBox(width: LannaSpacing.s2),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              cursorColor: LannaColors.accent,
              cursorWidth: 1.5,
              style: LannaType.md.copyWith(color: LannaColors.text),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: minimal
                    ? context.l10n.search
                    : context.l10n.searchLibrary,
                hintStyle: LannaType.md.copyWith(color: LannaColors.textMuted),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: LannaSpacing.s2,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => switch ((
              value.text.isEmpty,
              _desktop,
            )) {
              (true, true) => Padding(
                padding: const EdgeInsets.only(right: LannaSpacing.tight),
                child: Text(
                  Platform.isMacOS ? '⌘F' : 'Ctrl F',
                  style: LannaType.micro.copyWith(color: LannaColors.textMuted),
                ),
              ),
              (true, false) => const SizedBox(width: 4),
              _ => TapSemantics(
                label: context.l10n.clearSearch,
                child: InkWell(
                  onTap: () {
                    controller.clear();
                    onChanged('');
                  },
                  borderRadius: LannaRadii.brPill,
                  child: const Padding(
                    padding: EdgeInsets.all(LannaSpacing.s1 + 2),
                    child: Icon(
                      Icons.close,
                      size: 14,
                      color: LannaColors.textMuted,
                    ),
                  ),
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const style = LannaType.base;
    return Semantics(
      selected: selected,
      child: SizedBox(
        height: 38,
        child: InkWell(
          onTap: onTap,
          borderRadius: LannaRadii.brMd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: LannaSpacing.s1),
            child: Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: selected ? 1 : 0),
                  duration: LannaMotion.slow,
                  curve: LannaMotion.ease,
                  builder: (context, t, _) => Icon(
                    icon,
                    size: 18,
                    color: Color.lerp(
                      LannaColors.textMuted,
                      LannaColors.accent,
                      t,
                    ),
                  ),
                ),
                const SizedBox(width: LannaSpacing.s3),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: LannaMotion.base,
                    curve: LannaMotion.ease,
                    style: style.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected
                          ? LannaColors.textStrong
                          : LannaColors.textMuted,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountChip extends StatelessWidget {
  const _AccountChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: LannaSpacing.s3,
        vertical: LannaSpacing.s2 + 1,
      ),
      decoration: BoxDecoration(
        color: LannaColors.bg,
        borderRadius: LannaRadii.brPill,
        border: Border.all(color: LannaColors.borderSubtle),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 17,
            color: LannaColors.textMuted,
          ),
          const SizedBox(width: LannaSpacing.s2 + 1),
          Expanded(
            child: Text(
              context.l10n.driveDisconnected,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LannaType.sm.copyWith(color: LannaColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
