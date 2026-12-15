// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

List<SemanticsNode> tappableNodes(WidgetTester tester) {
  final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
  final root = owner.rootSemanticsNode!;
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().hasAction(SemanticsAction.tap)) {
      found.add(node);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(root);
  return found;
}

List<SemanticsNode> unlabeledTapTargets(WidgetTester tester) => [
  for (final node in tappableNodes(tester))
    if (_spokenText(node.getSemanticsData()).trim().isEmpty) node,
];

String _spokenText(SemanticsData data) =>
    '${data.label}${data.value}${data.tooltip}';

void tapBySemantics(WidgetTester tester, SemanticsNode node) {
  node.owner!.performAction(node.id, SemanticsAction.tap);
}
