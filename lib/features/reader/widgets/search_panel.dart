// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../reader_engine.dart';
import '../reader_theme.dart';
import 'reader_panel_frame.dart';

class SearchPanel extends StatefulWidget {
  const SearchPanel({
    super.key,
    required this.chrome,
    required this.hits,
    required this.busy,
    required this.query,
    required this.limit,
    required this.onSubmit,
    required this.onSelect,
    required this.onClose,
  });

  final ReaderChrome chrome;
  final List<SearchHit> hits;
  final bool busy;
  final String query;
  final int limit;
  final ValueChanged<String> onSubmit;
  final ValueChanged<SearchHit> onSelect;
  final VoidCallback onClose;

  @override
  State<SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<SearchPanel> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.query,
  );
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focusNode.requestFocus(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chrome = widget.chrome;
    return ReaderPanelFrame(
      chrome: chrome,
      children: [
        Container(
          height: 52,
          padding: const EdgeInsets.fromLTRB(
            LannaSpacing.s5,
            0,
            LannaSpacing.s3,
            0,
          ),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: chrome.barBorder)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.searchInBook,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LannaType.lg.copyWith(
                    fontFamily: AppFonts.serif,
                    color: chrome.onBar,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 17),
                color: chrome.onBarMuted,
                tooltip: context.l10n.close,
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            LannaSpacing.s4,
            LannaSpacing.s4,
            LannaSpacing.s4,
            LannaSpacing.s3,
          ),
          child: Container(
            height: LannaSpacing.fieldHeight,
            padding: const EdgeInsets.only(left: LannaSpacing.s3 - 2, right: 4),
            decoration: BoxDecoration(
              color: chrome.fieldBackground,
              borderRadius: LannaRadii.brMd,
              border: Border.all(color: chrome.panelBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.search, size: 15, color: chrome.onBarMuted),
                const SizedBox(width: LannaSpacing.s2),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    textInputAction: TextInputAction.search,
                    onSubmitted: widget.onSubmit,
                    cursorColor: chrome.accent,
                    cursorWidth: 1.5,
                    style: LannaType.md.copyWith(color: chrome.onBar),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: context.l10n.wordOrPhrase,
                      hintStyle: LannaType.md.copyWith(
                        color: chrome.onBarMuted,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: LannaSpacing.s2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            LannaSpacing.s5,
            0,
            LannaSpacing.s5,
            LannaSpacing.s2,
          ),
          child: Text(
            _statusLine(),
            style: LannaType.micro.copyWith(color: chrome.onBarMuted),
          ),
        ),
        Expanded(child: _results(chrome)),
      ],
    );
  }

  String _statusLine() {
    if (widget.busy) return context.l10n.searching;
    if (widget.query.isEmpty) return context.l10n.typeAndEnter;
    if (widget.query.length < minSearchLength) {
      return context.l10n.searchTooShort(minSearchLength);
    }
    final n = widget.hits.length;
    if (n == 0) return context.l10n.noMatches;
    if (n >= widget.limit) return context.l10n.matchesLimited(n);
    return context.l10n.matchesCount(n);
  }

  Widget _results(ReaderChrome chrome) {
    if (widget.hits.isEmpty) return const SizedBox.shrink();
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: LannaSpacing.s2),
      itemCount: widget.hits.length,
      itemBuilder: (context, i) {
        final hit = widget.hits[i];
        return InkWell(
          onTap: () => widget.onSelect(hit),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              LannaSpacing.s5,
              LannaSpacing.s2 + 1,
              LannaSpacing.s4,
              LannaSpacing.s2 + 1,
            ),
            child: Text(
              hit.excerpt,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: LannaType.sm.copyWith(color: chrome.onBarMuted),
            ),
          ),
        );
      },
    );
  }
}
