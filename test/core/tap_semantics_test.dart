// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/core/widgets/pressable.dart';
import 'package:lanna/core/widgets/tap_semantics.dart';

import '../support/semantics.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets(
    'una zona táctil se anuncia como botón con su nombre y se activa',
    (tester) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      await pump(
        tester,
        TapSemantics(
          label: 'Subrayar en verde',
          selected: true,
          child: GestureDetector(
            onTap: () => taps++,
            child: const SizedBox(width: 30, height: 30),
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(TapSemantics));
      expect(
        node,
        matchesSemantics(
          label: 'Subrayar en verde',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );

      tapBySemantics(tester, node);
      expect(taps, 1);
      semantics.dispose();
    },
  );

  testWidgets(
    'una portada se anuncia por su título, sin repetir el texto de dentro',
    (tester) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      await pump(
        tester,
        Pressable(
          semanticLabel: 'El título',
          onTap: () => taps++,
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [Text('El título'), Text('La autora')],
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(Pressable));
      expect(node.label, 'El título');
      expect(node.getSemanticsData().flagsCollection.isButton, isTrue);

      tapBySemantics(tester, node);
      expect(taps, 1);
      semantics.dispose();
    },
  );
}
