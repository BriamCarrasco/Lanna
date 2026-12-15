// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/core/widgets/focus_tap.dart';
import 'package:lanna/core/widgets/pressable.dart';

import '../support/keyboard.dart';

void main() {
  Future<List<String>> pumpControls(WidgetTester tester) async {
    final taps = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              FocusTap(
                onTap: () => taps.add('tema'),
                child: const SizedBox(width: 40, height: 40),
              ),
              Pressable(
                onTap: () => taps.add('portada'),
                child: const SizedBox(width: 40, height: 40),
              ),
            ],
          ),
        ),
      ),
    );
    return taps;
  }

  testWidgets('Tab llega al control y Enter o Espacio lo activan', (
    tester,
  ) async {
    final taps = await pumpControls(tester);

    expect(await tabTo(tester, find.byType(FocusTap)), isTrue);
    await press(tester, LogicalKeyboardKey.enter);
    expect(await tabTo(tester, find.byType(Pressable)), isTrue);
    await press(tester, LogicalKeyboardKey.space);

    expect(taps, ['tema', 'portada']);
  });

  testWidgets('con el foco del teclado se ve un borde que antes no estaba', (
    tester,
  ) async {
    await pumpControls(tester);
    bool outlined() => tester
        .widgetList<FocusOutline>(find.byType(FocusOutline))
        .any((o) => o.visible);

    expect(outlined(), isFalse);
    await tabTo(tester, find.byType(FocusTap));
    await tester.pump();
    expect(outlined(), isTrue);
  });
}
