// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../data/epub/epub_book.dart';
import '../../../l10n/l10n.dart';
import '../engine_support.dart';
import '../open_error.dart';
import '../reader_engine.dart';
import '../reader_theme.dart';

const fixedSpreadMinWidth = 820.0;

int? pageFromLocator(String? locator) {
  if (locator == null || !locator.startsWith('page:')) return null;
  return int.tryParse(locator.substring(5).split('#').first);
}

abstract class FixedLayoutEngine extends StatefulWidget {
  const FixedLayoutEngine({
    super.key,
    required this.callbacks,
    this.initialLocator,
    this.initialPercent,
    this.initialRtl,
  });

  final ReaderEngineCallbacks callbacks;
  final String? initialLocator;
  final double? initialPercent;
  final bool? initialRtl;
}

abstract class FixedLayoutEngineState<W extends FixedLayoutEngine>
    extends State<W>
    implements ReaderEngineController {
  final GlobalKey _boundary = GlobalKey();

  int _first = 1;
  int _spreadSize = 1;
  String _columnMode = 'auto';
  Color _background = ReaderThemePreset.dark.background;
  double _insetTop = 0;
  double _insetBottom = 0;
  Size _viewport = Size.zero;
  bool _ready = false;

  int get pageCount;

  Size? pageSize(int page) => null;

  Widget buildPage(BuildContext context, int page, Alignment alignment);

  List<EpubTocEntry> get toc => const [];

  bool get fitsInsets => true;

  Future<void> prepare() async {}

  void onPageChanged() {}

  int get currentPage => _first;

  int get initialPage {
    final fromLocator = pageFromLocator(widget.initialLocator);
    if (fromLocator != null) return fromLocator;
    final percent = widget.initialPercent;
    if (percent == null || percent <= 0) return 1;
    return _pageAt(percent);
  }

  int _pageAt(double percentage) =>
      (percentage.clamp(0.0, 1.0) * pageCount).ceil();

  List<int> get visiblePages => _pagesOf(_spreadIndex);

  @override
  ReaderCapabilities get capabilities =>
      const ReaderCapabilities(directional: true);

  bool get naturalRtl => false;

  late bool? _rtlOverride = widget.initialRtl;

  @override
  bool get rtl => _rtlOverride ?? naturalRtl;

  @override
  Future<void> setRtl(bool value) async {
    if (value == rtl) return;
    _rtlOverride = value;
    if (!mounted) return;
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.callbacks.onRendered?.call();
    });
  }

  @override
  int get chapterCount => 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    if (!mounted) return;
    try {
      await prepare();
    } catch (error) {
      if (!mounted) return;
      widget.callbacks.onError?.call(describeOpenError(error, context.l10n));
      return;
    }
    if (!mounted) return;
    if (pageCount == 0) {
      widget.callbacks.onError?.call(context.l10n.bookNoPages);
      return;
    }
    _starts = null;
    setState(() {
      _first = _align(initialPage);
      _ready = true;
    });
    widget.callbacks.onReady?.call(this);
    if (toc.isNotEmpty) widget.callbacks.onTocLoaded?.call(toc);
    widget.callbacks.onPageCount?.call(pageCount);
    _emit();
  }

  List<int>? _starts;

  List<int> get _spreadStarts => _starts ??= _computeStarts();

  bool isWidePage(int page) {
    final size = pageSize(page);
    return size != null && size.width > size.height;
  }

  List<int> _computeStarts() {
    final starts = <int>[];
    var page = 1;
    while (page <= pageCount) {
      starts.add(page);
      final pair =
          _spreadSize == 2 &&
          page < pageCount &&
          !isWidePage(page) &&
          !isWidePage(page + 1);
      page += pair ? 2 : 1;
    }
    return starts;
  }

  int _spreadAt(int page) {
    final starts = _spreadStarts;
    var low = 0;
    var high = starts.length - 1;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (starts[mid] <= page) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return math.max(0, low);
  }

  int get _spreadIndex => _spreadAt(_first);

  int get _spreadCount => _spreadStarts.length;

  int _firstOf(int spread) => _spreadStarts[spread];

  int _align(int page) {
    if (pageCount == 0) return 1;
    return _firstOf(_spreadAt(page.clamp(1, pageCount)));
  }

  List<int> _pagesOf(int spread) {
    final starts = _spreadStarts;
    if (spread < 0 || spread >= starts.length) return const [];
    final end = spread + 1 < starts.length ? starts[spread + 1] : pageCount + 1;
    return [for (var p = starts[spread]; p < end; p++) p];
  }

  void pageSizesChanged() {
    _starts = null;
    if (!_ready || !mounted) return;
    setState(() => _first = _align(_first));
    _emit();
  }

  int _resolveSpreadSize(double width) => switch (_columnMode) {
    'single' => 1,
    'double' => 2,
    _ => width >= fixedSpreadMinWidth ? 2 : 1,
  };

  void _syncSpread({bool notify = true}) {
    if (_viewport.isEmpty) return;
    final next = _resolveSpreadSize(_viewport.width);
    if (next == _spreadSize) return;
    _spreadSize = next;
    _starts = null;
    _first = _align(_first);
    if (!_ready || !notify) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _emit();
    });
  }

  void _onViewport(Size size) {
    if (size.isEmpty || size == _viewport) return;
    _viewport = size;
    _syncSpread();
  }

  void _emit() {
    if (!_ready) return;
    final pages = _pagesOf(_spreadIndex);
    final last = pages.last;
    widget.callbacks.onLocationChanged?.call(
      ReaderLocation(
        cfi: 'page:$_first',
        href: 'page:$_first',
        percentage: last / pageCount,
        chapterIndex: _first - 1,
        label: last > _first
            ? context.l10n.pageRange(_first, last, pageCount)
            : context.l10n.pageOf(_first, pageCount),
        atStart: _spreadIndex == 0,
        atEnd: _spreadIndex >= _spreadCount - 1,
      ),
    );
  }

  void _go(int page) {
    if (!_ready) return;
    final target = _align(page);
    if (target != _first) {
      setState(() => _first = target);
      onPageChanged();
    }
    widget.callbacks.onRendered?.call();
    _emit();
  }

  @override
  String scrubLabel(double fraction) {
    final page = (fraction * pageCount)
        .ceil()
        .clamp(1, math.max(1, pageCount))
        .toInt();
    return context.l10n.pageShortOf(page, pageCount);
  }

  @override
  Future<void> next() async {
    final spread = _spreadIndex;
    if (spread + 1 >= _spreadCount) return;
    _go(_firstOf(spread + 1));
  }

  @override
  Future<void> previous() async {
    final spread = _spreadIndex;
    if (spread <= 0) return;
    _go(_firstOf(spread - 1));
  }

  @override
  Future<void> goToCfi(String cfi) async {
    final page = pageFromLocator(cfi);
    if (page != null) _go(page);
  }

  @override
  Future<void> goToPercentage(double percentage) async {
    _go(_pageAt(percentage));
  }

  @override
  Future<void> applyPresentation(ReaderPresentation presentation) async {
    _background = parseCssColor(presentation.background, _background);
    _columnMode = presentation.columnMode;
    _syncSpread();
    if (mounted) setState(() {});
  }

  @override
  Future<void> setInsets(double top, double bottom) async {
    if (_insetTop == top && _insetBottom == bottom) return;
    _insetTop = top;
    _insetBottom = bottom;
    if (mounted && fitsInsets) setState(() {});
  }

  @override
  Future<void> setAnimating(bool value) async {}

  @override
  Future<void> search(String query) async {
    widget.callbacks.onSearchResults?.call(query, const []);
  }

  @override
  Future<void> applyHighlights(List<HighlightSpec> highlights) async {}

  @override
  Future<void> addHighlight(String cfi, String color) async {}

  @override
  Future<void> removeHighlight(String cfi) async {}

  @override
  Future<void> clearSelection() async {
    widget.callbacks.onSelectionCleared?.call();
  }

  @override
  Future<ui.Image?> snapshot() => captureBoundary(_boundary, context);

  EdgeInsets get _padding => fitsInsets
      ? EdgeInsets.fromLTRB(
          LannaSpacing.s5,
          _insetTop + LannaSpacing.s2,
          LannaSpacing.s5,
          _insetBottom + LannaSpacing.s2,
        )
      : EdgeInsets.zero;

  Widget _spread(BuildContext context, int spread) {
    final pages = _pagesOf(spread);
    if (pages.isEmpty) return const SizedBox.expand();
    final ordered = rtl ? pages.reversed.toList() : pages;

    Alignment alignFor(int i) {
      if (ordered.length == 1) return Alignment.center;
      return i == 0 ? Alignment.centerRight : Alignment.centerLeft;
    }

    final sizes = [for (final p in ordered) pageSize(p)];
    if (sizes.every((s) => s != null && !s.isEmpty)) {
      final width = sizes.fold<double>(0, (sum, s) => sum + s!.width);
      final height = sizes.fold<double>(0, (h, s) => math.max(h, s!.height));
      return Padding(
        padding: _padding,
        child: Center(
          child: AspectRatio(
            aspectRatio: width / height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < ordered.length; i++)
                  Expanded(
                    flex: math.max(1, (sizes[i]!.width * 100).round()),
                    child: buildPage(context, ordered[i], Alignment.center),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: _padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < ordered.length; i++)
            Expanded(child: buildPage(context, ordered[i], alignFor(i))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _onViewport(constraints.biggest);
        final current = _spreadIndex;
        final window = [
          for (final s in [current - 1, current + 1, current])
            if (s >= 0 && s < _spreadCount) s,
        ];
        return RepaintBoundary(
          key: _boundary,
          child: ColoredBox(
            color: _background,
            child: !_ready
                ? const SizedBox.expand()
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      for (final s in window)
                        Offstage(
                          key: ValueKey('spread-${_pagesOf(s).join('-')}'),
                          offstage: s != current,
                          child: TickerMode(
                            enabled: s == current,
                            child: _spread(context, s),
                          ),
                        ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
