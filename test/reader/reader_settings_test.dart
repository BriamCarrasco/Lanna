// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show Color;
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/core/theme/app_theme.dart';
import 'package:lanna/data/local/app_database.dart';
import 'package:lanna/features/reader/reader_theme.dart';

void main() {
  test('ReaderSettings.fromRow usa defaults sin fila', () {
    const s = ReaderSettings();
    final fromNull = ReaderSettings.fromRow(null);
    expect(fromNull.preset, s.preset);
    expect(fromNull.fontScale, s.fontScale);
  });

  test('ReaderThemePreset expone CSS hex de 6 dígitos', () {
    expect(ReaderThemePreset.dark.cssBackground, matches(r'#[0-9a-f]{6}$'));
    expect(ReaderThemePreset.sepia.cssForeground, '#5b4636');
    expect(ReaderThemePreset.dark.cssLink, matches(r'#[0-9a-f]{6}$'));
    expect(ReaderThemePreset.fromId('desconocido'), ReaderThemePreset.dark);
  });

  test('toPresentation lleva fondo, texto y enlace del preset', () {
    const s = ReaderSettings(preset: ReaderThemePreset.dark);
    final p = s.toPresentation();
    expect(p.background, ReaderThemePreset.dark.cssBackground);
    expect(p.foreground, ReaderThemePreset.dark.cssForeground);
    expect(p.link, ReaderThemePreset.dark.cssLink);
  });

  test('toPresentation lleva animación de página y toques de borde', () {
    const s = ReaderSettings(pageAnimation: 'fade', edgeTaps: false);
    final p = s.toPresentation();
    expect(p.pageAnimation, 'fade');
    expect(p.edgeTaps, false);
  });

  test('fromRow y copyWith conservan los ajustes de interacción', () {
    const s = ReaderSettings();
    expect(s.pageAnimation, 'slide');
    expect(s.edgeTaps, true);
    expect(s.keepAwake, false);

    final next = s.copyWith(pageAnimation: 'fade', keepAwake: true);
    expect(next.pageAnimation, 'fade');
    expect(next.keepAwake, true);
    expect(next.edgeTaps, true);
  });

  double contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
  }

  void expectContrast(
    Color color,
    List<Color> backgrounds,
    double min,
    String what,
  ) {
    for (final background in backgrounds) {
      expect(
        contrast(color, background),
        greaterThanOrEqualTo(min),
        reason: '$what sobre $background',
      );
    }
  }

  test(
    'los textos y el acento del lector cumplen el contraste en cada tema',
    () {
      for (final preset in ReaderThemePreset.values) {
        final chrome = ReaderChrome.of(preset);
        final name = preset.id;
        final surfaces = [
          chrome.barBackground,
          chrome.panelBackground,
          chrome.fieldBackground,
        ];
        expectContrast(
          chrome.onBar,
          [...surfaces, chrome.fieldActive],
          4.5,
          '$name: texto',
        );
        expectContrast(
          chrome.onBarMuted,
          surfaces,
          4.5,
          '$name: texto atenuado',
        );
        expectContrast(
          preset.muted,
          [preset.background],
          4.5,
          '$name: pie de página',
        );
        expectContrast(chrome.accent, surfaces, 3, '$name: acento');
        expect(
          contrast(chrome.onBar, chrome.barBackground),
          greaterThan(contrast(chrome.onBarMuted, chrome.barBackground)),
          reason: '$name: el atenuado debe destacar menos que el texto',
        );
      }
    },
  );

  test('el texto atenuado de la interfaz cumple el contraste', () {
    expectContrast(
      LannaColors.textMuted,
      const [
        LannaColors.bg,
        LannaColors.surface,
        LannaColors.surfaceHigh,
        LannaColors.surfaceActive,
      ],
      4.5,
      'textMuted',
    );
  });

  test('fontScale se limita al rango permitido', () {
    const s = ReaderSettings(fontScale: 110);
    expect(s.copyWith(fontScale: 999).fontScale, ReaderSettings.maxScale);
    expect(s.copyWith(fontScale: 10).fontScale, ReaderSettings.minScale);
  });

  test('preferencias del lector: una sola fila que se actualiza', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    expect(await db.watchReaderPrefs().first, isNull);

    await db.saveReaderPrefs(
      ReaderPrefsCompanion.insert(
        theme: const Value('sepia'),
        fontScale: const Value(130),
      ),
    );
    await db.saveReaderPrefs(
      ReaderPrefsCompanion.insert(fontFamily: const Value('sans')),
    );

    final row = await db.watchReaderPrefs().first;
    expect(row, isNotNull);
    expect(row!.fontFamily, 'sans');
    expect(row.theme, 'sepia');
    expect((await db.select(db.readerPrefs).get()).length, 1);
  });

  test('una animación aparcada cae a la de por defecto', () {
    for (final aparcada in [...ReaderSettings.parkedAnimations, 'inventada']) {
      expect(ReaderSettings.pageAnimations, isNot(contains(aparcada)));
      expect(
        const ReaderSettings().copyWith(pageAnimation: aparcada).pageAnimation,
        'slide',
        reason: '"$aparcada" sigue siendo elegible',
      );
    }
    expect(ReaderSettings.sanitizeAnimation('inventada'), 'slide');
  });
}
