// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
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

List<String> labelsNotStartingWithVisibleText(WidgetTester tester) {
  final firstText = <SemanticsNode, (Offset, String)>{};
  for (final element in find.byType(RichText).evaluate()) {
    final render = element.renderObject;
    if (render is! RenderParagraph || !render.hasSize) continue;
    if (element.findAncestorWidgetOfExactType<Icon>() != null) continue;
    final text = render.text.toPlainText().trim();
    if (text.isEmpty) continue;
    final node = _semanticsFor(render);
    if (node == null ||
        !node.getSemanticsData().hasAction(SemanticsAction.tap)) {
      continue;
    }
    final at = render.localToGlobal(Offset.zero);
    final current = firstText[node];
    if (current == null || _readsBefore(at, current.$1)) {
      firstText[node] = (at, text);
    }
  }
  return [
    for (final MapEntry(key: node, value: (_, text)) in firstText.entries)
      if (!_spokenText(node.getSemanticsData()).trim().startsWith(text))
        '"${_spokenText(node.getSemanticsData())}" no empieza por "$text"',
  ];
}

bool _readsBefore(Offset a, Offset b) =>
    (a.dy - b.dy).abs() > 1 ? a.dy < b.dy : a.dx < b.dx;

SemanticsNode? _semanticsFor(RenderObject render) {
  RenderObject? current = render;
  while (current != null) {
    var node = current.debugSemantics;
    if (node != null) {
      while (node!.isMergedIntoParent && node.parent != null) {
        node = node.parent;
      }
      return node;
    }
    current = current.parent;
  }
  return null;
}

String _spokenText(SemanticsData data) =>
    '${data.label}${data.value}${data.tooltip}';

void tapBySemantics(WidgetTester tester, SemanticsNode node) {
  node.owner!.performAction(node.id, SemanticsAction.tap);
}
