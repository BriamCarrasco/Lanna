// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/features/reader/reader_theme.dart';
import 'package:lanna/features/reader/widgets/appearance_panel.dart';
import 'package:lanna/l10n/app_localizations.dart';

import '../support/semantics.dart';

void main() {
  final shotsDir = Platform.environment['LANNA_SHOTS'];
  final boundary = GlobalKey();

  setUpAll(() async {
    for (final (family, file) in const [
      ('Manrope', 'assets/fonts/Manrope.ttf'),
      ('Newsreader', 'assets/fonts/Newsreader.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(file))).load();
    }
  });

  testWidgets('el panel Aa permite elegir el paso de página', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    String? chosen;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          backgroundColor: ReaderThemePreset.dark.background,
          body: Center(
            child: RepaintBoundary(
              key: boundary,
              child: AppearancePanel(
                settings: const ReaderSettings(),
                onPreset: (_) {},
                onColumns: (_) {},
                onFontFamily: (_) {},
                onFontScale: (_) {},
                onLineHeight: (_) {},
                onPageNumbers: (_) {},
                onPageAnimation: (mode) => chosen = mode,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text('Animación de paso de página'), findsOneWidget);
    for (final label in ['Pasar hoja', 'Deslizar', 'Desvanecer', 'Ninguna']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Pasar hoja'));
    expect(chosen, 'curl');

    if (shotsDir == null) return;
    await tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$shotsDir/appearance_panel.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    });
  });

  testWidgets('angosto, el panel acomoda sus filas sin desbordar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          backgroundColor: ReaderThemePreset.dark.background,
          body: Center(
            child: RepaintBoundary(
              key: boundary,
              child: AppearancePanel(
                settings: const ReaderSettings(),
                width: 336,
                onPreset: (_) {},
                onColumns: (_) {},
                onFontFamily: (_) {},
                onFontScale: (_) {},
                onLineHeight: (_) {},
                onPageNumbers: (_) {},
                onPageAnimation: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(AppearancePanel)).width, 336);

    if (shotsDir == null) return;
    await tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$shotsDir/appearance_panel_336.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    });
  });

  testWidgets('con poco alto el panel se desplaza en vez de desbordar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Stack(
            children: [
              Positioned(
                right: 26,
                bottom: 58,
                child: AppearancePanel(
                  settings: const ReaderSettings(),
                  onPreset: (_) {},
                  onColumns: (_) {},
                  onFontFamily: (_) {},
                  onFontScale: (_) {},
                  onLineHeight: (_) {},
                  onPageAnimation: (_) {},
                  maxHeight: 280,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(AppearancePanel)).height,
      lessThanOrEqualTo(280),
    );
  });

  testWidgets('cada control del panel Aa tiene nombre para el lector de '
      'pantalla, y los temas dicen cuál está elegido', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    ReaderThemePreset? chosen;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: AppearancePanel(
              settings: const ReaderSettings(),
              onPreset: (preset) => chosen = preset,
              onColumns: (_) {},
              onFontFamily: (_) {},
              onFontScale: (_) {},
              onLineHeight: (_) {},
              onPageNumbers: (_) {},
              onPageAnimation: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));

    expect(unlabeledTapTargets(tester), isEmpty);
    expect(labelsNotStartingWithVisibleText(tester), isEmpty);
    final sepia = tappableNodes(tester).singleWhere((n) => n.label == 'Sepia');
    final dark = tappableNodes(tester).singleWhere((n) => n.label == 'Oscuro');
    expect(dark.getSemanticsData().flagsCollection.isSelected, Tristate.isTrue);
    expect(
      sepia.getSemanticsData().flagsCollection.isSelected,
      Tristate.isFalse,
    );

    tapBySemantics(tester, sepia);
    expect(chosen, ReaderThemePreset.sepia);
    semantics.dispose();
  });
}
