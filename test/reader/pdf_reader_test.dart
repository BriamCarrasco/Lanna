// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/features/reader/pdf/pdf_engine_view.dart';
import 'package:lanna/features/reader/widgets/search_panel.dart';

import '../support/pdfium.dart';
import '../support/reader_harness.dart';

const _pages = ['Primera hoja', 'Segunda hoja', 'Tercera hoja'];

void main() {
  setUpAll(usePdfiumBuiltForTests);

  readerTest('un PDF abre en la misma pantalla de lectura', (tester, h) async {
    await h.seedPdf(pages: _pages);
    await h.pumpReader(tester, id: 'pdf');
    await settleReader(tester, rounds: 8);

    expect(tester.takeException(), isNull);
    expect(find.byType(PdfEngineView), findsOneWidget);
    expect(find.text('Página 1 de 3'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });

  readerTest('pasar página en un PDF guarda el progreso', (tester, h) async {
    await h.seedPdf(pages: _pages);
    await h.pumpReader(tester, id: 'pdf');
    await h.setAnimation('none');
    await settleReader(tester, rounds: 8);

    await h.turnForward(tester);
    await settleReader(tester, rounds: 8);
    expect(find.text('Página 2 de 3'), findsOneWidget);

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 900)),
    );
    await settleReader(tester, rounds: 4);
    final progreso = await h.db.readProgress('pdf');
    expect(progreso?.locator, 'page:2');
  });

  readerTest('un PDF vuelve a la página guardada', (tester, h) async {
    await h.seedPdf(pages: _pages, locator: 'page:3');
    await h.pumpReader(tester, id: 'pdf');
    await settleReader(tester, rounds: 8);

    expect(find.text('Página 3 de 3'), findsOneWidget);
  });

  readerTest('buscar en un PDF encuentra su texto', (tester, h) async {
    await h.seedPdf(pages: _pages);
    await h.pumpReader(tester, id: 'pdf');
    await settleReader(tester, rounds: 8);

    await tester.tap(find.byIcon(Icons.search));
    await settleReader(tester, rounds: 4);
    await tester.enterText(
      find.descendant(
        of: find.byType(SearchPanel),
        matching: find.byType(EditableText),
      ),
      'Segunda',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    for (
      var i = 0;
      i < 20 && find.text('1 coincidencia').evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }

    expect(find.text('1 coincidencia'), findsOneWidget);
  });
}
