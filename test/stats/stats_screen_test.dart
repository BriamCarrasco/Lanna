// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:ui' show Tristate;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lanna/data/local/app_database.dart';
import 'package:lanna/data/local/database_provider.dart';
import 'package:lanna/data/models/book_format.dart';
import 'package:lanna/features/reader/reader_theme.dart';
import 'package:lanna/features/stats/stats_screen.dart';
import 'package:lanna/l10n/app_localizations.dart';

import '../support/keyboard.dart';
import '../support/semantics.dart';

void main() {
  Future<AppDatabase> seeded() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.upsertBook(
      BooksCompanion.insert(
        id: 'b',
        title: 'Libro de prueba',
        filePath: '/libros/libro.epub',
        format: BookFormat.epub,
      ),
    );
    await db.saveReaderPrefs(
      const ReaderSettings(statsView: 'summary').toCompanion(),
    );
    return db;
  }

  Future<void> pump(
    WidgetTester tester,
    AppDatabase db, {
    double width = 1200,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: StatsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> addMinutes(AppDatabase db, int daysAgo, int minutes) {
    final now = DateTime.now();
    return db.addReadingSession(
      ReadingSessionsCompanion.insert(
        bookId: 'b',
        startedAt: DateTime(now.year, now.month, now.day - daysAgo, 0, 1),
        seconds: minutes * 60,
      ),
    );
  }

  testWidgets('sin sesiones explica desde cuándo se mide', (tester) async {
    final db = await seeded();
    addTearDown(db.close);
    await pump(tester, db);

    expect(find.textContaining('empieza a medir desde ahora'), findsOneWidget);
    expect(find.text('Sin racha'), findsOneWidget);
    expect(find.text('Faltan 20 min'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets('muestra el día, la racha y el calendario', (tester) async {
    final db = await seeded();
    addTearDown(db.close);
    await addMinutes(db, 0, 25);
    await addMinutes(db, 1, 30);
    await addMinutes(db, 2, 5);
    await db.markFinished('b');
    await pump(tester, db);

    expect(find.textContaining('empieza a medir'), findsNothing);
    expect(find.text('25 min'), findsWidgets);
    expect(find.text('Meta cumplida'), findsOneWidget);
    expect(find.text('2 días'), findsOneWidget);
    expect(find.text('1 libro terminado'), findsOneWidget);
    expect(find.text('Días con lectura'), findsOneWidget);
    expect(find.text('3 días'), findsOneWidget);
    expect(find.text('Tiempo por mes'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets('cambiar la meta recalcula la racha', (tester) async {
    final db = await seeded();
    addTearDown(db.close);
    await addMinutes(db, 0, 25);
    await pump(tester, db);
    expect(find.text('Sin racha'), findsNothing);

    await tester.tap(find.text('Meta: 20 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 min al día').last);
    await tester.pumpAndSettle();

    expect(find.text('Meta: 30 min'), findsOneWidget);
    expect(find.text('Sin racha'), findsOneWidget);
    expect(find.text('Faltan 5 min'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });

  for (final width in [360.0, 700.0]) {
    testWidgets('no desborda a ${width.toInt()} px', (tester) async {
      final db = await seeded();
      addTearDown(db.close);
      await addMinutes(db, 3, 40);
      await pump(tester, db, width: width);

      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  }

  testWidgets(
    'cada día del calendario se anuncia por su fecha y se elige con el lector '
    'de pantalla',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final db = await seeded();
      addTearDown(db.close);
      await addMinutes(db, 1, 30);
      await pump(tester, db);

      final now = DateTime.now();
      final yesterday = DateFormat.yMMMMEEEEd('es')
          .format(DateTime(now.year, now.month, now.day - 1));
      SemanticsNode day() =>
          tappableNodes(tester).firstWhere((n) => n.label == yesterday);

      expect(unlabeledTapTargets(tester), isEmpty);
      expect(labelsNotStartingWithVisibleText(tester), isEmpty);
      expect(
        day().getSemanticsData().flagsCollection.isSelected,
        Tristate.isFalse,
      );

      tapBySemantics(tester, day());
      await tester.pumpAndSettle();

      expect(
        day().getSemanticsData().flagsCollection.isSelected,
        Tristate.isTrue,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
      semantics.dispose();
    },
  );

  testWidgets('con el teclado se recorren los días del calendario', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final db = await seeded();
    addTearDown(db.close);
    await addMinutes(db, 1, 30);
    await pump(tester, db);

    final now = DateTime.now();
    String label(int daysAgo) =>
        DateFormat.yMMMMEEEEd('es')
            .format(DateTime(now.year, now.month, now.day - daysAgo));
    bool selected(int daysAgo) =>
        tappableNodes(tester)
            .firstWhere((n) => n.label == label(daysAgo))
            .getSemanticsData()
            .flagsCollection
            .isSelected ==
        Tristate.isTrue;

    var reached = false;
    for (var i = 0; i < 40 && !reached; i++) {
      await press(tester, LogicalKeyboardKey.tab);
      reached = selected(0);
    }
    expect(reached, isTrue, reason: 'Tab no llega al calendario');

    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(selected(1), isTrue, reason: 'la flecha no elige el día anterior');
    expect(selected(0), isFalse);

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(selected(1), isTrue, reason: 'pasó a un día futuro');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
    semantics.dispose();
  });
}
