// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'tap_semantics.dart';

class FocusTap extends StatefulWidget {
  const FocusTap({
    super.key,
    required this.onTap,
    required this.child,
    this.label,
    this.selected,
    this.focusColor = LannaColors.textStrong,
    this.borderRadius = LannaRadii.brMd,
  });

  final VoidCallback onTap;
  final Widget child;
  final String? label;
  final bool? selected;
  final Color focusColor;
  final BorderRadius borderRadius;

  @override
  State<FocusTap> createState() => _FocusTapState();
}

class _FocusTapState extends State<FocusTap> {
  bool _focused = false;

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        widget.onTap();
        return null;
      },
    ),
  };

  @override
  Widget build(BuildContext context) {
    return TapSemantics(
      label: widget.label,
      selected: widget.selected,
      child: FocusableActionDetector(
        actions: _actions,
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: GestureDetector(
          onTap: widget.onTap,
          child: FocusOutline(
            visible: _focused,
            color: widget.focusColor,
            borderRadius: widget.borderRadius,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class FocusOutline extends StatelessWidget {
  const FocusOutline({
    super.key,
    required this.visible,
    required this.child,
    this.color = LannaColors.textStrong,
    this.borderRadius = LannaRadii.brMd,
  });

  final bool visible;
  final Widget child;
  final Color color;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: visible
          ? BoxDecoration(
              border: Border.all(color: color, width: 2),
              borderRadius: borderRadius,
            )
          : const BoxDecoration(),
      child: child,
    );
  }
}
