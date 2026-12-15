// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'focus_tap.dart';
import 'tap_semantics.dart';

class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTapUp,
    this.scale = 0.97,
    this.semanticLabel,
    this.focusRadius = LannaRadii.brMd,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final GestureTapUpCallback? onSecondaryTapUp;
  final double scale;
  final String? semanticLabel;
  final BorderRadius focusRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _hover = false;
  bool _focused = false;

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        widget.onTap?.call();
        return null;
      },
    ),
  };

  void _setDown(bool value) {
    if (_down != value && mounted) setState(() => _down = value);
  }

  void _setHover(bool value) {
    if (_hover != value && mounted) setState(() => _hover = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final scale = switch ((reduce, _down, _hover)) {
      (true, _, _) => 1.0,
      (_, true, _) => widget.scale,
      (_, _, true) => 1.012,
      _ => 1.0,
    };
    final label = widget.semanticLabel;
    return TapSemantics(
      child: FocusableActionDetector(
        enabled: widget.onTap != null,
        actions: _actions,
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: _setHover,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setDown(true),
          onTapUp: (_) => _setDown(false),
          onTapCancel: () => _setDown(false),
          onTap: widget.onTap,
          onLongPress: widget.onLongPress == null
              ? null
              : () {
                  _setDown(false);
                  widget.onLongPress!.call();
                },
          onSecondaryTapUp: widget.onSecondaryTapUp,
          child: AnimatedScale(
            scale: scale,
            duration: LannaMotion.fast,
            curve: LannaMotion.ease,
            child: FocusOutline(
              visible: _focused,
              borderRadius: widget.focusRadius,
              child: label == null
                  ? widget.child
                  : Semantics(
                      label: label,
                      excludeSemantics: true,
                      child: widget.child,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
