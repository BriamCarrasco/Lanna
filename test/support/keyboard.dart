// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

bool focusIsIn(Finder target) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final targets = target.evaluate().toSet();
  if (targets.contains(focused)) return true;
  var inside = false;
  focused.visitAncestorElements((ancestor) {
    inside = targets.contains(ancestor);
    return !inside;
  });
  return inside;
}

Future<bool> tabTo(WidgetTester tester, Finder target, {int max = 40}) async {
  for (var i = 0; i < max; i++) {
    if (focusIsIn(target)) return true;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }
  return focusIsIn(target);
}

Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}
