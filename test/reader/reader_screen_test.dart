// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/core/widgets/tap_semantics.dart';
import 'package:lanna/features/reader/reader_screen.dart';
import 'package:lanna/features/reader/reader_theme.dart';
import 'package:lanna/features/reader/widgets/appearance_panel.dart';
import 'package:lanna/features/reader/widgets/page_curl.dart';
import 'package:lanna/features/reader/widgets/reader_bar_button.dart';
import 'package:lanna/features/reader/widgets/reader_transitions.dart';
import 'package:lanna/features/reader/widgets/search_panel.dart';
import 'package:lanna/features/reader/widgets/toc_drawer.dart';

import '../support/keyboard.dart';
import '../support/reader_harness.dart';
import '../support/semantics.dart';

void main() {
  readerTest('abre el libro y pinta su primera página', (tester, h) async {
    await h.seedBook(chapters: ['<h1>Uno</h1><p>${h.words(60)}</p>']);
    await h.pumpReader(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Libro de prueba  ·  Autora'), findsOneWidget);
    expect(find.textContaining('palabra'), findsWidgets);
  });

  readerTest('el índice de un EPUB ofrece sus notas', (tester, h) async {
    await h.seedBook(chapters: ['<h1>Uno</h1><p>${h.words(60)}</p>']);
    await h.pumpReader(tester);
    await settleReader(tester, rounds: 4);

    await tester.tap(find.byTooltip('Índice'));
    await settleReader(tester, rounds: 4);

    expect(find.text('Notas'), findsOneWidget);
  });

  readerTest('un libro que no está en la base avisa', (tester, h) async {
    await h.pumpReader(tester, id: 'fantasma');

    expect(find.text('El libro no está en la biblioteca'), findsOneWidget);
  });

  readerTest('un EPUB corrupto avisa en vez de quedarse en blanco', (
    tester,
    h,
  ) async {
    await h.seedBook(chapters: ['<p>x</p>']);
    h.corrupt();
    await h.pumpReader(tester);

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  Future<void> abrirLargo(WidgetTester tester, ReaderHarness h) async {
    await h.seedBook(chapters: ['<p>${h.words(900)}</p>']);
    await h.pumpReader(tester);
    expect(find.textContaining('palabra'), findsWidgets);
  }

  Finder overlayDe(PageTransition modo) => find.byKey(modo.overlayKey);

  double desplazamientoEntrante(WidgetTester tester) => tester
      .widget<FractionalTranslation>(find.byKey(readerIncomingKey))
      .translation
      .dx;

  final seleccionables = [
    for (final m in ReaderSettings.pageAnimations)
      if (PageTransition.forSetting(m) != null) PageTransition.forSetting(m)!,
  ];

  for (final modo in seleccionables) {
    readerTest('el modo ${modo.name} superpone su transición', (
      tester,
      h,
    ) async {
      await h.setAnimation(modo.name);
      await abrirLargo(tester, h);

      await h.turnForward(tester);
      await settleReader(tester, rounds: 4);

      expect(
        overlayDe(modo),
        findsOneWidget,
        reason: 'el ajuste ${modo.name} no animó nada',
      );
      for (final otro in seleccionables) {
        if (otro != modo) expect(overlayDe(otro), findsNothing);
      }
      await settleReader(tester);
    });
  }

  for (final modo in seleccionables) {
    readerTest(
      'en la primera página el modo ${modo.name} no anima hacia atrás',
      (tester, h) async {
        await h.setAnimation(modo.name);
        await abrirLargo(tester, h);

        await h.turnForward(tester, back: true);
        await settleReader(tester, rounds: 4);
        expect(overlayDe(modo), findsNothing, reason: 'teclado');

        await tester.tapAt(const Offset(10, 400));
        await settleReader(tester, rounds: 4);
        expect(overlayDe(modo), findsNothing, reason: 'toque en el borde');

        await tester.flingFrom(
          const Offset(150, 400),
          const Offset(300, 0),
          1500,
        );
        await settleReader(tester, rounds: 4);
        expect(overlayDe(modo), findsNothing, reason: 'deslizamiento');
        expect(tester.takeException(), isNull);
      },
    );
  }

  readerTest('sin animación no se superpone nada', (tester, h) async {
    await h.setAnimation('none');
    await abrirLargo(tester, h);

    await h.turnForward(tester);
    await settleReader(tester, rounds: 4);

    for (final modo in seleccionables) {
      expect(overlayDe(modo), findsNothing);
    }
  });

  readerTest('solo el deslizado mueve la página entrante', (tester, h) async {
    await h.setAnimation('slide');
    await abrirLargo(tester, h);
    expect(desplazamientoEntrante(tester), 0);

    await h.turnForward(tester);
    await tester.pump(const Duration(milliseconds: 40));
    expect(
      desplazamientoEntrante(tester).abs(),
      greaterThan(0),
      reason: 'la entrante no acompaña al deslizamiento',
    );

    await settleReader(tester);
    expect(desplazamientoEntrante(tester), 0, reason: 'no acabó encajada');
  });

  readerTest('el fundido no desplaza la página entrante', (tester, h) async {
    await h.setAnimation('fade');
    await abrirLargo(tester, h);

    await h.turnForward(tester);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      expect(desplazamientoEntrante(tester), 0);
    }
    await settleReader(tester);
  });

  readerTest('pasar página guarda el progreso', (tester, h) async {
    await h.seedBook(chapters: ['<p>${h.words(900)}</p>']);
    await h.pumpReader(tester);
    expect(await h.db.readProgress('libro'), isNull);

    await h.setAnimation('none');
    await settleReader(tester, rounds: 4);
    await h.turnForward(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 900)),
    );
    await settleReader(tester, rounds: 4);

    final progreso = await h.db.readProgress('libro');
    expect(progreso, isNotNull, reason: 'no se guardó nada');
    expect(progreso!.percent, greaterThan(0));
    expect(progreso.locator, startsWith('spine:'));
  });

  readerTest('al reabrir vuelve al capítulo guardado', (tester, h) async {
    await h.seedBook(
      chapters: [
        '<p>Primero ${h.words(40)}</p>',
        '<p>Segundo ${h.words(40)}</p>',
        '<p>Tercero ${h.words(40)}</p>',
      ],
      locator: 'spine:2#0',
      percent: 0.9,
    );
    await h.pumpReader(tester);

    expect(find.textContaining('Tercero', findRichText: true), findsWidgets);
    expect(find.textContaining('Primero', findRichText: true), findsNothing);
  });

  readerTest('el marcador se pone y se quita', (tester, h) async {
    await h.seedBook(chapters: ['<p>${h.words(60)}</p>']);
    await h.pumpReader(tester);

    await tester.tap(find.byIcon(Icons.bookmark_border));
    await settleReader(tester, rounds: 4);
    expect(await h.bookmarks(), hasLength(1));
    expect(find.byIcon(Icons.bookmark), findsOneWidget);

    await tester.tap(find.byIcon(Icons.bookmark));
    await settleReader(tester, rounds: 4);
    expect(await h.bookmarks(), isEmpty);

    await tester.pump(const Duration(seconds: 3));
  });

  readerTest('el wakelock sigue al ajuste', (tester, h) async {
    await h.db.saveReaderPrefs(
      const ReaderSettings().copyWith(keepAwake: true).toCompanion(),
    );
    await h.seedBook(chapters: ['<p>${h.words(40)}</p>']);
    await h.pumpReader(tester);

    expect(h.wakelock.on, isTrue, reason: 'no se activó al abrir');
  });

  for (final width in const [360.0, 600.0]) {
    readerTest('a ${width.toInt()}px el panel Aa cabe en la pantalla', (
      tester,
      h,
    ) async {
      await h.seedBook(chapters: ['<p>${h.words(40)}</p>']);
      await h.pumpReader(tester, size: Size(width, 800));

      await tester.tap(find.text('Aa'));
      await settleReader(tester, rounds: 4);

      final panel = tester.getRect(find.byType(AppearancePanel));
      expect(panel.left, greaterThanOrEqualTo(0));
      expect(panel.right, lessThanOrEqualTo(width));
      expect(tester.takeException(), isNull);
    });
  }

  Future<void> abrirBusqueda(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.search));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  for (final width in const [360.0, 600.0]) {
    readerTest('a ${width.toInt()}px el panel de búsqueda se abre sin '
        'desbordar', (tester, h) async {
      await h.seedBook(chapters: ['<p>${h.words(40)}</p>']);
      await h.pumpReader(tester, size: Size(width, 800));

      await abrirBusqueda(tester);

      expect(find.byType(SearchPanel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in const [
    Size(400, 800),
    Size(1275, 800),
    Size(1919, 1000),
    Size(2560, 1400),
  ]) {
    readerTest('a ${size.width.toInt()}px los paneles del lector caben en la '
        'ventana', (tester, h) async {
      await h.seedBook(chapters: ['<p>${h.words(40)}</p>']);
      await h.pumpReader(tester, size: size);
      final window = Offset.zero & size;

      Future<void> expectFits(Finder panel, String name) async {
        expect(panel, findsOneWidget, reason: name);
        expect(tester.takeException(), isNull, reason: name);
        final rect = tester.getRect(panel);
        expect(rect.width, greaterThan(0), reason: name);
        expect(window.contains(rect.topLeft), isTrue, reason: name);
        expect(
          window.contains(rect.bottomRight - const Offset(1, 1)),
          isTrue,
          reason: name,
        );
      }

      await tester.tap(find.byTooltip('Índice'));
      await settleReader(tester, rounds: 4);
      await expectFits(find.byType(TocDrawer), 'índice');
      await tester.tap(find.byIcon(Icons.close).first);
      await settleReader(tester, rounds: 4);

      await tester.tap(find.widgetWithText(ReaderBarButton, 'Aa'));
      await settleReader(tester, rounds: 4);
      await expectFits(find.byType(AppearancePanel), 'apariencia');
      await tester.tap(find.widgetWithText(ReaderBarButton, 'Aa'));
      await settleReader(tester, rounds: 4);

      await abrirBusqueda(tester);
      await expectFits(find.byType(SearchPanel), 'búsqueda');
    });
  }

  readerTest('buscar una sola letra pide más letras', (tester, h) async {
    await h.seedBook(chapters: ['<p>${h.words(40)}</p>']);
    await h.pumpReader(tester);
    await abrirBusqueda(tester);
    final field = find.descendant(
      of: find.byType(SearchPanel),
      matching: find.byType(EditableText),
    );

    await tester.enterText(field, 'a');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();

    expect(find.text('Escribe al menos 2 letras'), findsOneWidget);
    expect(find.text('Sin coincidencias'), findsNothing);
  });

  readerTest('si las coincidencias llegan al tope, el panel lo dice', (
    tester,
    h,
  ) async {
    await h.seedBook(
      chapters: ['<p>${List.filled(500, 'gato').join(' ')}</p>'],
    );
    await h.pumpReader(tester);
    await abrirBusqueda(tester);
    final field = find.descendant(
      of: find.byType(SearchPanel),
      matching: find.byType(EditableText),
    );

    await tester.enterText(field, 'gato');
    await tester.runAsync(
      () => tester.testTextInput.receiveAction(TextInputAction.search),
    );
    final limited = find.textContaining('Las primeras');
    for (var i = 0; i < 40 && limited.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    expect(limited, findsOneWidget);
  });

  readerTest('los controles y paneles del lector tienen nombre', (
    tester,
    h,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await h.seedBook(chapters: ['<p>${h.words(60)}</p>']);
      await h.pumpReader(tester);
      expect(unlabeledTapTargets(tester), isEmpty, reason: 'barra');
      expect(
        labelsNotStartingWithVisibleText(tester),
        isEmpty,
        reason: 'barra',
      );

      await tester.tap(find.byIcon(Icons.format_list_bulleted));
      await settleReader(tester, rounds: 4);
      expect(find.byType(TocDrawer), findsOneWidget);
      expect(unlabeledTapTargets(tester), isEmpty, reason: 'índice');
      expect(
        labelsNotStartingWithVisibleText(tester),
        isEmpty,
        reason: 'índice',
      );
      await tester.tap(find.byIcon(Icons.close).first);
      await settleReader(tester, rounds: 4);

      await abrirBusqueda(tester);
      expect(find.byType(SearchPanel), findsOneWidget);
      expect(unlabeledTapTargets(tester), isEmpty, reason: 'búsqueda');
      expect(
        labelsNotStartingWithVisibleText(tester),
        isEmpty,
        reason: 'búsqueda',
      );
    } finally {
      semantics.dispose();
    }
  });

  readerTest('con teclado se abre el panel Aa, se elige un tema y Esc vuelve '
      'al lector', (tester, h) async {
    await h.seedBook(chapters: ['<p>${h.words(900)}</p>']);
    await h.pumpReader(tester);
    await h.setAnimation('none');
    await settleReader(tester, rounds: 4);
    Color background() => tester
        .widget<Scaffold>(
          find
              .descendant(
                of: find.byType(ReaderScreen),
                matching: find.byType(Scaffold),
              )
              .first,
        )
        .backgroundColor!;
    final before = background();

    final aa = find.widgetWithText(ReaderBarButton, 'Aa');
    expect(await tabTo(tester, aa), isTrue, reason: 'Tab no llega a Aa');
    await press(tester, LogicalKeyboardKey.enter);
    await settleReader(tester, rounds: 4);
    expect(find.byType(AppearancePanel), findsOneWidget);
    expect(
      focusIsIn(find.byType(AppearancePanel)),
      isTrue,
      reason: 'el foco no entra en el panel al abrirlo',
    );

    final sepia = find.byWidgetPredicate(
      (w) => w is TapSemantics && w.label == 'Sepia',
    );
    expect(await tabTo(tester, sepia), isTrue, reason: 'Tab no llega a Sepia');
    await press(tester, LogicalKeyboardKey.space);
    await settleReader(tester, rounds: 4);
    expect(background(), isNot(before), reason: 'Espacio no elige el tema');

    await press(tester, LogicalKeyboardKey.escape);
    await settleReader(tester, rounds: 4);
    expect(find.byType(AppearancePanel), findsNothing);
    Future<double> percent() async =>
        (await h.db.readProgress('libro'))?.percent ?? 0;
    final start = await percent();

    await h.turnForward(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 900)),
    );
    await settleReader(tester, rounds: 4);
    expect(
      await percent(),
      greaterThan(start),
      reason: 'tras Esc las flechas no pasan página',
    );
  });

  readerTest('con teclado se busca, se abre un resultado y Esc cierra la '
      'búsqueda', (tester, h) async {
    await h.seedBook(
      chapters: [
        '<p>Primero ${h.words(40)}</p>',
        '<p>Segundo ${h.words(40)}</p>',
        '<p>Tercero ${h.words(40)}</p>',
      ],
    );
    await h.pumpReader(tester);
    await h.setAnimation('none');
    await settleReader(tester, rounds: 4);
    Future<void> pumpFrames() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    final searchButton = find.byWidgetPredicate(
      (w) => w is ReaderBarButton && w.icon == Icons.search,
    );
    expect(await tabTo(tester, searchButton), isTrue, reason: 'Tab no llega');
    await press(tester, LogicalKeyboardKey.enter);
    await pumpFrames();
    final field = find.descendant(
      of: find.byType(SearchPanel),
      matching: find.byType(EditableText),
    );
    expect(focusIsIn(field), isTrue, reason: 'el foco no va al campo');

    await tester.enterText(field, 'Tercero');
    await press(tester, LogicalKeyboardKey.arrowRight);
    await tester.runAsync(
      () => tester.testTextInput.receiveAction(TextInputAction.search),
    );
    final hit = find.descendant(
      of: find.descendant(
        of: find.byType(SearchPanel),
        matching: find.byType(ListView),
      ),
      matching: find.byType(InkWell),
    );
    for (var i = 0; i < 40 && hit.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    expect(hit, findsOneWidget, reason: 'la búsqueda no dio el resultado');
    expect(
      find.textContaining('Primero', findRichText: true),
      findsWidgets,
      reason: 'escribir en el campo pasó la página',
    );

    expect(await tabTo(tester, hit), isTrue, reason: 'Tab no llega');
    await press(tester, LogicalKeyboardKey.enter);
    await settleReader(tester);
    expect(find.byType(SearchPanel), findsNothing);
    expect(find.textContaining('Tercero', findRichText: true), findsWidgets);

    await tabTo(tester, searchButton);
    await press(tester, LogicalKeyboardKey.enter);
    await pumpFrames();
    expect(find.byType(SearchPanel), findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    await settleReader(tester, rounds: 4);
    expect(find.byType(SearchPanel), findsNothing, reason: 'Esc no la cierra');

    await h.turnForward(tester, back: true);
    await settleReader(tester);
    expect(
      find.textContaining('Segundo', findRichText: true),
      findsWidgets,
      reason: 'tras Esc las flechas no pasan página',
    );
  });

  readerTest('Enter oculta y muestra los controles, y ocultos no reciben '
      'foco', (tester, h) async {
    await h.seedBook(chapters: ['<p>${h.words(60)}</p>']);
    await h.pumpReader(tester);
    final bars = find.byType(ReaderBar);
    bool barsShown() =>
        tester.widgetList<ReaderBar>(bars).every((bar) => bar.visible);
    expect(barsShown(), isTrue);

    await press(tester, LogicalKeyboardKey.enter);
    await settleReader(tester, rounds: 4);
    expect(barsShown(), isFalse, reason: 'Enter no oculta los controles');

    for (var i = 0; i < 6; i++) {
      await press(tester, LogicalKeyboardKey.tab);
      expect(
        focusIsIn(bars),
        isFalse,
        reason: 'el foco entra en la barra oculta',
      );
    }

    await press(tester, LogicalKeyboardKey.escape);
    await press(tester, LogicalKeyboardKey.enter);
    await settleReader(tester, rounds: 4);
    expect(barsShown(), isTrue, reason: 'Enter no vuelve a mostrarlos');
  });

  readerTest('Esc cierra primero el panel y después vuelve a la biblioteca', (
    tester,
    h,
  ) async {
    await h.seedBook(chapters: ['<p>${h.words(60)}</p>']);
    await h.pumpReader(tester, fromLibrary: true);
    expect(find.byType(ReaderScreen), findsOneWidget);

    await tester.tap(find.text('Aa'));
    await settleReader(tester, rounds: 4);
    await press(tester, LogicalKeyboardKey.escape);
    await settleReader(tester, rounds: 4);
    expect(find.byType(AppearancePanel), findsNothing);
    expect(find.byType(ReaderScreen), findsOneWidget, reason: 'salió de golpe');

    await press(tester, LogicalKeyboardKey.escape);
    await settleReader(tester, rounds: 4);
    expect(find.byType(ReaderScreen), findsNothing);
    expect(find.text('Biblioteca'), findsOneWidget);
  });
}
