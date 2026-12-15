// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/tap_semantics.dart';
import '../../../l10n/l10n.dart';
import '../reader_theme.dart';

class AppearancePanel extends StatelessWidget {
  const AppearancePanel({
    super.key,
    required this.settings,
    required this.onPreset,
    required this.onColumns,
    this.bookFontAvailable = false,
    this.bookFontUnsupported = false,
    this.onFontFamily,
    this.onFontScale,
    this.onLineHeight,
    this.rtl = false,
    this.onDirection,
    this.onPageNumbers,
    this.onPageAnimation,
    this.maxHeight = double.infinity,
    this.width = 360,
  });

  final ReaderSettings settings;
  final ValueChanged<ReaderThemePreset> onPreset;
  final ValueChanged<String> onColumns;
  final bool bookFontAvailable;
  final bool bookFontUnsupported;
  final ValueChanged<String>? onFontFamily;
  final ValueChanged<int>? onFontScale;
  final ValueChanged<double>? onLineHeight;
  final bool rtl;
  final ValueChanged<bool>? onDirection;
  final ValueChanged<bool>? onPageNumbers;
  final ValueChanged<String>? onPageAnimation;
  final double maxHeight;
  final double width;

  bool get _typography =>
      onFontFamily != null && onFontScale != null && onLineHeight != null;

  @override
  Widget build(BuildContext context) {
    final chrome = ReaderChrome.of(settings.preset);
    return Container(
      width: width,
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: chrome.panelBackground,
        borderRadius: LannaRadii.brLg,
        border: Border.all(color: chrome.panelBorder),
        boxShadow: LannaElevation.e3,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(LannaSpacing.s5),
        child: _content(context, chrome),
      ),
    );
  }

  Widget _content(BuildContext context, ReaderChrome chrome) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: LannaSpacing.s4),
          child: Text(
            context.l10n.appearance,
            style: LannaType.base.copyWith(
              fontFamily: AppFonts.serif,
              fontWeight: FontWeight.w600,
              color: chrome.onBar,
            ),
          ),
        ),
        _Row(
          label: context.l10n.theme,
          chrome: chrome,
          child: Row(
            children: [
              for (final preset in ReaderThemePreset.values) ...[
                if (preset != ReaderThemePreset.values.first)
                  const SizedBox(width: LannaSpacing.s2),
                Expanded(
                  child: _Swatch(
                    preset: preset,
                    selected: preset == settings.preset,
                    borderColor: chrome.panelBorder,
                    onTap: () => onPreset(preset),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_typography) ...[
          const SizedBox(height: LannaSpacing.s3),
          _Row(
            label: context.l10n.font,
            chrome: chrome,
            child: _Segmented(
              options: bookFontAvailable
                  ? {
                      'serif': 'Serif',
                      'sans': 'Sans',
                      'book': context.l10n.fontBook,
                    }
                  : const {'serif': 'Serif', 'sans': 'Sans'},
              value: settings.fontFamily,
              serifKey: 'serif',
              chrome: chrome,
              onChanged: onFontFamily!,
            ),
          ),
          if (bookFontUnsupported) ...[
            const SizedBox(height: LannaSpacing.s2),
            Text(
              context.l10n.woff2Unsupported,
              style: LannaType.sm.copyWith(color: chrome.onBarMuted),
            ),
          ],
          const SizedBox(height: LannaSpacing.s3),
          _Row(
            label: context.l10n.size,
            chrome: chrome,
            child: _SizeSlider(
              value: settings.fontScale,
              chrome: chrome,
              onChanged: onFontScale!,
            ),
          ),
          const SizedBox(height: LannaSpacing.s3),
          _Row(
            label: context.l10n.lineSpacing,
            chrome: chrome,
            child: _LineHeightSegmented(
              value: settings.lineHeight,
              chrome: chrome,
              onChanged: onLineHeight!,
            ),
          ),
        ],
        const SizedBox(height: LannaSpacing.s3),
        _Row(
          label: context.l10n.pages,
          chrome: chrome,
          child: _Segmented(
            options: {
              'auto': context.l10n.columnsAuto,
              'single': '1',
              'double': '2',
            },
            value: settings.columns,
            chrome: chrome,
            onChanged: onColumns,
          ),
        ),
        if (onPageNumbers case final onPageNumbers?) ...[
          const SizedBox(height: LannaSpacing.s3),
          _Row(
            label: context.l10n.pageNumbers,
            chrome: chrome,
            child: _Segmented(
              options: {'on': context.l10n.show, 'off': context.l10n.hide},
              value: settings.pageNumbers ? 'on' : 'off',
              chrome: chrome,
              onChanged: (v) => onPageNumbers(v == 'on'),
            ),
          ),
        ],
        if (onDirection case final onDirection?) ...[
          const SizedBox(height: LannaSpacing.s3),
          _Row(
            label: context.l10n.reading,
            chrome: chrome,
            child: _Segmented(
              options: {
                'ltr': context.l10n.leftToRight,
                'rtl': context.l10n.rightToLeft,
              },
              value: rtl ? 'rtl' : 'ltr',
              chrome: chrome,
              onChanged: (v) => onDirection(v == 'rtl'),
            ),
          ),
        ],
        if (onPageAnimation case final onPageAnimation?) ...[
          const SizedBox(height: LannaSpacing.s4),
          Container(height: 1, color: chrome.fieldActive),
          const SizedBox(height: LannaSpacing.s4),
          Text(
            context.l10n.pageAnimation,
            style: LannaType.micro.copyWith(
              fontWeight: FontWeight.w600,
              color: chrome.onBar,
            ),
          ),
          const SizedBox(height: LannaSpacing.s3),
          Row(
            children: [
              for (final (i, mode)
                  in ReaderSettings.pageAnimations.indexed) ...[
                if (i > 0) const SizedBox(width: LannaSpacing.s2),
                Expanded(
                  child: _AnimationChoice(
                    mode: mode,
                    label: switch (mode) {
                      'curl' => context.l10n.animationCurl,
                      'slide' => context.l10n.animationSlide,
                      'fade' => context.l10n.animationFade,
                      _ => context.l10n.animationNone,
                    },
                    selected: settings.pageAnimation == mode,
                    chrome: chrome,
                    onTap: () => onPageAnimation(mode),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _AnimationChoice extends StatelessWidget {
  const _AnimationChoice({
    required this.mode,
    required this.label,
    required this.selected,
    required this.chrome,
    required this.onTap,
  });

  final String mode;
  final String label;
  final bool selected;
  final ReaderChrome chrome;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapSemantics(
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(LannaSpacing.s1),
          decoration: BoxDecoration(
            color: selected ? chrome.fieldBackground : Colors.transparent,
            borderRadius: LannaRadii.brMd,
            border: Border.all(
              color: selected ? ReaderChrome.accent : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: LannaRadii.brSm,
                child: SizedBox(
                  height: 52,
                  child: _TransitionPreview(mode: mode, chrome: chrome),
                ),
              ),
              const SizedBox(height: LannaSpacing.s2 - 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: LannaType.micro.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? chrome.onBar : chrome.onBarMuted,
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

class _TransitionPreview extends StatefulWidget {
  const _TransitionPreview({required this.mode, required this.chrome});

  final String mode;
  final ReaderChrome chrome;

  @override
  State<_TransitionPreview> createState() => _TransitionPreviewState();
}

class _TransitionPreviewState extends State<_TransitionPreview>
    with SingleTickerProviderStateMixin {
  static const _turn = Interval(0.3, 0.6, curve: Curves.easeInOut);

  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  bool _played = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop
        ..stop()
        ..value = 0;
    } else if (!_played) {
      _played = true;
      _loop.repeat(count: 3).whenCompleteOrCancel(() {
        if (mounted) _loop.value = 0;
      });
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chrome = widget.chrome;
    return AnimatedBuilder(
      animation: _loop,
      builder: (context, _) {
        final v = _loop.value;
        final t = _turn.transform(v);
        final current = _MiniPage(
          paper: chrome.fieldActive,
          ink: chrome.onBarMuted,
          shadow: true,
        );
        return LayoutBuilder(
          builder: (context, constraints) => Stack(
            fit: StackFit.expand,
            children: [
              _MiniPage(paper: chrome.fieldBackground, ink: chrome.panelBorder),
              switch (widget.mode) {
                'curl' => ClipPath(clipper: _CurlClipper(t), child: current),
                'slide' => Transform.translate(
                  offset: Offset(-t * constraints.maxWidth * 1.05, 0),
                  child: current,
                ),
                'fade' => Opacity(opacity: 1 - t, child: current),
                _ => v < 0.45 ? current : const SizedBox.shrink(),
              },
            ],
          ),
        );
      },
    );
  }
}

class _MiniPage extends StatelessWidget {
  const _MiniPage({
    required this.paper,
    required this.ink,
    this.shadow = false,
  });

  final Color paper;
  final Color ink;
  final bool shadow;

  static const _lines = [0.9, 0.7, 0.85, 0.6];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: paper,
        boxShadow: shadow
            ? const [
                BoxShadow(
                  color: Color(0x73000000),
                  blurRadius: 6,
                  offset: Offset(2, 0),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, width) in _lines.indexed) ...[
              if (i > 0) const SizedBox(height: LannaSpacing.s1),
              FractionallySizedBox(
                widthFactor: width,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: ink,
                    borderRadius: LannaRadii.brXs,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CurlClipper extends CustomClipper<Path> {
  const _CurlClipper(this.t);

  final double t;

  @override
  Path getClip(Size size) {
    final first = (t * 2).clamp(0.0, 1.0);
    final second = (t * 2 - 1).clamp(0.0, 1.0);
    final top = size.width * (1 - second);
    final bottom = size.width * (1 - 0.55 * first) * (1 - second);
    return Path()
      ..moveTo(0, 0)
      ..lineTo(top, 0)
      ..lineTo(bottom, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_CurlClipper oldClipper) => oldClipper.t != t;
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.chrome, required this.child});
  final String label;
  final ReaderChrome chrome;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(
            label,
            style: LannaType.micro.copyWith(color: chrome.onBarMuted),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

String _themeName(BuildContext context, ReaderThemePreset preset) =>
    switch (preset) {
      ReaderThemePreset.light => context.l10n.themeLight,
      ReaderThemePreset.sepia => context.l10n.themeSepia,
      ReaderThemePreset.dark => context.l10n.themeDark,
      ReaderThemePreset.black => context.l10n.themeBlack,
    };

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.preset,
    required this.selected,
    required this.borderColor,
    required this.onTap,
  });
  final ReaderThemePreset preset;
  final bool selected;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapSemantics(
      label: _themeName(context, preset),
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 34,
          decoration: BoxDecoration(
            color: preset.background,
            borderRadius: LannaRadii.brMd,
            border: Border.all(
              color: selected ? ReaderChrome.accent : borderColor,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({
    required this.options,
    required this.value,
    required this.chrome,
    required this.onChanged,
    this.serifKey,
  });
  final Map<String, String> options;
  final String value;
  final ReaderChrome chrome;
  final ValueChanged<String> onChanged;
  final String? serifKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: chrome.fieldBackground,
        borderRadius: LannaRadii.brMd,
        border: Border.all(color: chrome.panelBorder),
      ),
      child: Row(
        children: [
          for (final entry in options.entries)
            Expanded(
              child: TapSemantics(
                selected: entry.key == value,
                child: GestureDetector(
                  onTap: () => onChanged(entry.key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: LannaSpacing.s2 - 1,
                    ),
                    decoration: BoxDecoration(
                      color: entry.key == value
                          ? chrome.fieldActive
                          : Colors.transparent,
                      borderRadius: LannaRadii.brSm,
                    ),
                    child: Text(
                      entry.value,
                      textAlign: TextAlign.center,
                      style: LannaType.sm.copyWith(
                        fontFamily: entry.key == serifKey
                            ? AppFonts.serif
                            : AppFonts.ui,
                        color: entry.key == value
                            ? chrome.onBar
                            : chrome.onBarMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SizeSlider extends StatelessWidget {
  const _SizeSlider({
    required this.value,
    required this.chrome,
    required this.onChanged,
  });
  final int value;
  final ReaderChrome chrome;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: LannaSpacing.s3 - 2),
      height: 34,
      decoration: BoxDecoration(
        color: chrome.fieldBackground,
        borderRadius: LannaRadii.brMd,
        border: Border.all(color: chrome.panelBorder),
      ),
      child: Row(
        children: [
          Text('A', style: LannaType.sm.copyWith(color: chrome.onBarMuted)),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                activeTrackColor: ReaderChrome.accent,
                inactiveTrackColor: chrome.panelBorder,
                thumbColor: ReaderChrome.accent,
                overlayColor: ReaderChrome.accent.withValues(alpha: 0.12),
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 6.5,
                ),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                trackShape: const RoundedRectSliderTrackShape(),
              ),
              child: Slider(
                value: value.toDouble().clamp(
                  ReaderSettings.minScale.toDouble(),
                  ReaderSettings.maxScale.toDouble(),
                ),
                min: ReaderSettings.minScale.toDouble(),
                max: ReaderSettings.maxScale.toDouble(),
                onChanged: (v) => onChanged((v / 5).round() * 5),
              ),
            ),
          ),
          Text(
            'A',
            style: LannaType.title.copyWith(
              fontFamily: AppFonts.ui,
              color: chrome.onBar,
            ),
          ),
        ],
      ),
    );
  }
}

class _LineHeightSegmented extends StatelessWidget {
  const _LineHeightSegmented({
    required this.value,
    required this.chrome,
    required this.onChanged,
  });
  final double value;
  final ReaderChrome chrome;
  final ValueChanged<double> onChanged;

  static const _icons = [
    Icons.density_small,
    Icons.density_medium,
    Icons.density_large,
  ];

  static List<String> _labels(BuildContext context) => [
    context.l10n.lineSpacingTight,
    context.l10n.lineSpacingNormal,
    context.l10n.lineSpacingWide,
  ];

  @override
  Widget build(BuildContext context) {
    var nearest = 0;
    for (var i = 1; i < ReaderSettings.lineHeights.length; i++) {
      if ((ReaderSettings.lineHeights[i] - value).abs() <
          (ReaderSettings.lineHeights[nearest] - value).abs()) {
        nearest = i;
      }
    }

    return Row(
      children: [
        for (var i = 0; i < ReaderSettings.lineHeights.length; i++) ...[
          if (i > 0) const SizedBox(width: LannaSpacing.s2),
          Expanded(
            child: TapSemantics(
              label: _labels(context)[i],
              selected: i == nearest,
              child: GestureDetector(
                onTap: () => onChanged(ReaderSettings.lineHeights[i]),
                child: Container(
                  height: 32,
                  decoration: BoxDecoration(
                    color: i == nearest
                        ? chrome.fieldActive
                        : chrome.fieldBackground,
                    borderRadius: LannaRadii.brMd,
                    border: Border.all(
                      color: i == nearest
                          ? ReaderChrome.accent
                          : chrome.panelBorder,
                    ),
                  ),
                  child: Icon(
                    _icons[i],
                    size: 16,
                    color: i == nearest ? chrome.onBar : chrome.onBarMuted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
