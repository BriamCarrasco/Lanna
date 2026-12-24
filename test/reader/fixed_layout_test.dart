// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/features/reader/comic/comic_engine_view.dart';
import 'package:lanna/features/reader/reader_theme.dart';
import 'package:lanna/features/reader/widgets/page_curl.dart';

import '../support/reader_harness.dart';

const _pages = ['01.png', '02.png', '03.png'];

void main() {
  readerTest('un cómic abre en la misma carcasa que un EPUB', (
    tester,
    h,
  ) async {
    await h.seedComic(pages: _pages);
    await h.pumpReader(tester, id: 'comic');

    expect(tester.takeException(), isNull);
    expect(find.byType(ComicEngineView), findsOneWidget);
    expect(find.text('Página 1 de 3'), findsOneWidget);
    expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
    expect(find.byIcon(Icons.search), findsNothing, reason: 'sin texto');
  });

  readerTest('el índice de un cómic no ofrece notas, que no se pueden crear', (
    tester,
    h,
  ) async {
    await h.seedComic(pages: _pages);
    await h.pumpReader(tester, id: 'comic');
    await settleReader(tester, rounds: 4);

    await tester.tap(find.byTooltip('Índice'));
    await settleReader(tester, rounds: 4);

    expect(find.text('Marcadores'), findsOneWidget);
    expect(find.text('Notas'), findsNothing);
  });

  readerTest('pasar página en un cómic guarda el progreso', (tester, h) async {
    await h.seedComic(pages: _pages);
    await h.pumpReader(tester, id: 'comic');
    await h.setAnimation('none');
    await settleReader(tester, rounds: 4);

    await h.turnForward(tester);
    await settleReader(tester, rounds: 4);
    expect(find.text('Página 2 de 3'), findsOneWidget);

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 900)),
    );
    await settleReader(tester, rounds: 4);
    final progreso = await h.db.readProgress('comic');
    expect(progreso?.locator, 'page:2');
  });

  readerTest('el curl también funciona en un cómic', (tester, h) async {
    await h.seedComic(pages: _pages);
    await h.pumpReader(tester, id: 'comic');
    await h.setAnimation('slide');
    await settleReader(tester, rounds: 4);

    await h.turnForward(tester);
    await settleReader(tester);

    expect(find.text('Página 2 de 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  readerTest('en los extremos del cómic no hay animación de paso', (
    tester,
    h,
  ) async {
    await h.seedComic(pages: _pages, locator: 'page:3');
    await h.pumpReader(tester, id: 'comic');
    await h.setAnimation('slide');
    await settleReader(tester, rounds: 4);
    final overlay = find.byKey(PageTransition.slide.overlayKey);

    await h.turnForward(tester);
    await settleReader(tester, rounds: 2);
    expect(overlay, findsNothing, reason: 'avanzó desde la última');
    expect(find.text('Página 3 de 3'), findsOneWidget);

    await h.turnForward(tester, back: true);
    await settleReader(tester, rounds: 2);
    expect(overlay, findsOneWidget, reason: 'retroceder sí debe animar');
    await settleReader(tester);
    await h.turnForward(tester, back: true);
    await settleReader(tester);
    expect(find.text('Página 1 de 3'), findsOneWidget);

    await h.turnForward(tester, back: true);
    await settleReader(tester, rounds: 2);
    expect(overlay, findsNothing, reason: 'retrocedió desde la primera');
    expect(find.text('Página 1 de 3'), findsOneWidget);
  });

  readerTest('al reabrir vuelve a la página guardada', (tester, h) async {
    await h.seedComic(pages: _pages, locator: 'page:3');
    await h.pumpReader(tester, id: 'comic');

    expect(find.text('Página 3 de 3'), findsOneWidget);
  });

  readerTest('con solo un porcentaje guardado, como tras importar el progreso, '
      'abre en esa altura y no lo pisa', (tester, h) async {
    await h.seedComic(pages: _pages, percent: 1);
    await h.pumpReader(tester, id: 'comic');
    await settleReader(tester, rounds: 4);

    expect(find.text('Página 3 de 3'), findsOneWidget);

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 900)),
    );
    await settleReader(tester, rounds: 4);
    final progreso = await h.db.readProgress('comic');
    expect(progreso?.percent, greaterThan(2 / 3));
  });

  readerTest('en pantalla ancha muestra páginas dobles', (tester, h) async {
    await h.db.saveReaderPrefs(
      const ReaderSettings().copyWith(columns: 'double').toCompanion(),
    );
    await h.seedComic(pages: _pages);
    await h.pumpReader(tester, id: 'comic', size: const Size(1200, 800));

    expect(find.text('Páginas 1–2 de 3'), findsOneWidget);

    await h.turnForward(tester);
    await settleReader(tester, rounds: 4);
    expect(find.text('Página 3 de 3'), findsOneWidget);
  });

  readerTest('una doble página apaisada ocupa la pantalla sola', (
    tester,
    h,
  ) async {
    await h.db.saveReaderPrefs(
      const ReaderSettings().copyWith(columns: 'double').toCompanion(),
    );
    const pages = ['01.png', '02.png', '03.png', '04.png', '05.png'];
    await h.seedComic(
      pages: pages,
      images: {
        for (final name in pages) name: solidPng(6, 9),
        '02.png': solidPng(12, 9),
      },
    );
    await h.pumpReader(tester, id: 'comic', size: const Size(1200, 800));
    await h.setAnimation('none');
    await settleReader(tester, rounds: 4);

    expect(find.text('Página 1 de 5'), findsOneWidget);

    await h.turnForward(tester);
    await settleReader(tester, rounds: 4);
    expect(find.text('Página 2 de 5'), findsOneWidget);

    await h.turnForward(tester);
    await settleReader(tester, rounds: 4);
    expect(find.text('Páginas 3–4 de 5'), findsOneWidget);

    await h.turnForward(tester);
    await settleReader(tester, rounds: 4);
    expect(find.text('Página 5 de 5'), findsOneWidget);
  });

  readerTest('en una sola columna las páginas apaisadas no cambian nada', (
    tester,
    h,
  ) async {
    const pages = ['01.png', '02.png', '03.png'];
    await h.seedComic(pages: pages, images: {'02.png': solidPng(12, 9)});
    await h.pumpReader(tester, id: 'comic');
    await h.setAnimation('none');
    await settleReader(tester, rounds: 4);

    await h.turnForward(tester);
    await settleReader(tester, rounds: 4);
    expect(find.text('Página 2 de 3'), findsOneWidget);

    await h.turnForward(tester);
    await settleReader(tester, rounds: 4);
    expect(find.text('Página 3 de 3'), findsOneWidget);
  });

  readerTest('al reabrir en una doble página, se muestra entera', (
    tester,
    h,
  ) async {
    await h.db.saveReaderPrefs(
      const ReaderSettings().copyWith(columns: 'double').toCompanion(),
    );
    const pages = ['01.png', '02.png', '03.png', '04.png'];
    await h.seedComic(
      pages: pages,
      images: {'03.png': solidPng(12, 9)},
      locator: 'page:3',
    );
    await h.pumpReader(tester, id: 'comic', size: const Size(1200, 800));

    expect(find.text('Página 3 de 4'), findsOneWidget);
  });

  readerTest('un manga se lee de derecha a izquierda', (tester, h) async {
    await h.seedComic(
      pages: _pages,
      comicInfo: '<ComicInfo><Manga>YesAndRightToLeft</Manga></ComicInfo>',
    );
    await h.pumpReader(tester, id: 'comic');
    await h.setAnimation('none');
    await settleReader(tester, rounds: 4);

    await tester.flingFrom(const Offset(150, 400), const Offset(300, 0), 1200);
    await settleReader(tester, rounds: 4);

    expect(find.text('Página 2 de 3'), findsOneWidget);
  });

  readerTest('la dirección elegida para el libro manda sobre ComicInfo', (
    tester,
    h,
  ) async {
    await h.seedComic(
      pages: _pages,
      comicInfo: '<ComicInfo><Manga>YesAndRightToLeft</Manga></ComicInfo>',
    );
    await h.db.setReadingDirection('comic', 'ltr');
    await h.pumpReader(tester, id: 'comic');
    await h.setAnimation('none');
    await settleReader(tester, rounds: 4);

    await tester.flingFrom(const Offset(300, 400), const Offset(-300, 0), 1200);
    await settleReader(tester, rounds: 4);

    expect(find.text('Página 2 de 3'), findsOneWidget);
  });

  readerTest('desde Apariencia se cambia a derecha a izquierda', (
    tester,
    h,
  ) async {
    await h.seedComic(pages: _pages);
    await h.pumpReader(tester, id: 'comic');
    await h.setAnimation('none');
    await settleReader(tester, rounds: 4);

    await tester.tap(find.text('Aa'));
    await settleReader(tester, rounds: 4);
    expect(find.text('Lectura'), findsOneWidget);
    await tester.tap(find.text('Der → Izq'));
    await settleReader(tester, rounds: 4);
    await tester.tap(find.text('Aa'));
    await settleReader(tester, rounds: 4);

    await tester.flingFrom(const Offset(150, 400), const Offset(300, 0), 1200);
    await settleReader(tester, rounds: 4);
    expect(find.text('Página 2 de 3'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await settleReader(tester, rounds: 4);
    expect(find.text('Página 3 de 3'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await settleReader(tester, rounds: 4);
    expect(find.text('Página 2 de 3'), findsOneWidget);

    final book = await tester.runAsync(() => h.db.findBook('comic'));
    expect(book?.readingDirection, 'rtl');
  });

  readerTest('un EPUB no ofrece cambiar la dirección', (tester, h) async {
    await h.seedBook(chapters: const ['<p>Hola</p>']);
    await h.pumpReader(tester);

    await tester.tap(find.text('Aa'));
    await settleReader(tester, rounds: 4);

    expect(find.text('Apariencia'), findsWidgets);
    expect(find.text('Lectura'), findsNothing);
  });

  readerTest('un CBZ dañado muestra un error en vez de colgarse', (
    tester,
    h,
  ) async {
    await h.seedComic(pages: _pages, bytes: [1, 2, 3, 4, 5, 6, 7, 8]);
    await h.pumpReader(tester, id: 'comic');

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(
      find.text('El archivo no es un CBZ ni un CBR válido'),
      findsOneWidget,
    );
  });
}
