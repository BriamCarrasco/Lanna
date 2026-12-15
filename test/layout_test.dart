// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/app.dart';
import 'package:lanna/data/local/app_database.dart';
import 'package:lanna/data/local/database_provider.dart';
import 'package:lanna/data/models/book_format.dart';
import 'package:lanna/features/library/widgets/section_scaffold.dart';

const _sections = ['Colecciones', 'Autores', 'Estadísticas', 'Ajustes'];

void expectFillsWidth(WidgetTester tester, Size window, String reason) {
  final header = find.descendant(
    of: find.byType(SectionScaffold),
    matching: find.byType(Divider),
  );
  final contentTop = header.evaluate().isEmpty
      ? 0.0
      : tester.getRect(header.first).bottom;
  final content = [
    for (final element in [
      ...find.byType(Scrollable).evaluate(),
      ...find.byType(Text).evaluate(),
    ])
      tester.getRect(find.byElementPredicate((e) => e == element)),
  ].where((r) => r.top >= contentTop && r.width > 0).toList();
  final left = content.map((r) => r.left).reduce(math.min);
  final right = content.map((r) => r.right).reduce(math.max);

  expect(
    window.width - right,
    lessThanOrEqualTo(window.width * 0.05),
    reason: '$reason: queda espacio vacío a la derecha',
  );
  expect(
    left,
    lessThan(window.width / 2),
    reason: '$reason: el contenido no empieza en la mitad izquierda',
  );
}

void main() {
  for (final size in const [
    Size(400, 900),
    Size(760, 900),
    Size(1275, 800),
    Size(1919, 1000),
    Size(2560, 1400),
  ]) {
    final w = size.width.toInt();

    testWidgets('a ${w}px las secciones llenan el ancho sin desbordar', (
      tester,
    ) async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      for (var i = 0; i < 4; i++) {
        await db.upsertBook(
          BooksCompanion.insert(
            id: 'b$i',
            title: 'Un título de libro bastante largo número $i',
            filePath: '/libros/b$i.epub',
            format: BookFormat.epub,
            author: Value('Autor $i'),
          ),
        );
      }
      await db.createCollection('c', 'Una colección');

      tester.view.physicalSize = size;
      tester.platformDispatcher.localesTestValue = const [Locale('es')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const LannaApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Biblioteca a ${w}px');
      expectFillsWidth(tester, size, 'Biblioteca a ${w}px');

      for (final label in _sections) {
        if (find.text(label).evaluate().isEmpty) {
          await tester.tap(
            find.descendant(
              of: find.byType(NavigationBar),
              matching: find.byIcon(Icons.menu_book_outlined),
            ),
          );
          await tester.pumpAndSettle();
        }
        await tester.ensureVisible(find.text(label).first);
        await tester.tap(find.text(label).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$label a ${w}px');
        expectFillsWidth(tester, size, '$label a ${w}px');
      }

      expect(find.text('Animación de paso de página'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  }
}
