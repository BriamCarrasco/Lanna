// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/widgets.dart';

class TapSemantics extends StatelessWidget {
  const TapSemantics({
    super.key,
    required this.child,
    this.label,
    this.selected,
  });

  final Widget child;
  final String? label;
  final bool? selected;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      selected: selected,
      label: label,
      child: child,
    ),
  );
}
