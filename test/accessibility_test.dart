// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/app.dart';
import 'package:lanna/data/local/app_database.dart';
import 'package:lanna/data/local/database_provider.dart';
import 'package:lanna/data/models/book_format.dart';

import 'support/semantics.dart';

const _sections = ['Colecciones', 'Autores', 'Estadísticas', 'Ajustes'];

void main() {
  for (final size in const [Size(1400, 900), Size(400, 900)]) {
    final w = size.width.toInt();

    testWidgets('a ${w}px todo lo que se puede tocar tiene nombre', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      for (var i = 0; i < 3; i++) {
        await db.upsertBook(
          BooksCompanion.insert(
            id: 'b$i',
            title: 'Libro $i',
            filePath: '/libros/b$i.epub',
            format: BookFormat.epub,
            author: Value('Autor $i'),
          ),
        );
      }

      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.localesTestValue = const [Locale('es')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const LannaApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(unlabeledTapTargets(tester), isEmpty, reason: 'Biblioteca');
      expect(
        labelsNotStartingWithVisibleText(tester),
        isEmpty,
        reason: 'Biblioteca',
      );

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
        expect(unlabeledTapTargets(tester), isEmpty, reason: label);
        expect(
          labelsNotStartingWithVisibleText(tester),
          isEmpty,
          reason: label,
        );
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      semantics.dispose();
    });
  }
}
