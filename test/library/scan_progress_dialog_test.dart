// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/features/library/library_scan_controller.dart';
import 'package:lanna/features/library/widgets/scan_progress_dialog.dart';
import 'package:lanna/l10n/app_localizations.dart';

class _FixedScan extends LibraryScanController {
  _FixedScan(this.initial);

  final ScanState initial;

  @override
  ScanState build() => initial;
}

Future<void> _pump(WidgetTester tester, ScanState state) => tester.pumpWidget(
  ProviderScope(
    overrides: [libraryScanProvider.overrideWith(() => _FixedScan(state))],
    child: const MaterialApp(
      locale: Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: ScanProgressDialog(folderName: 'Libros')),
    ),
  ),
);

void main() {
  testWidgets('muestra cuántos libros lleva y qué archivo lee', (tester) async {
    await _pump(
      tester,
      const ScanState(
        running: true,
        done: 34,
        total: 120,
        current: 'novela.epub',
      ),
    );

    expect(find.text('Añadiendo libros'), findsOneWidget);
    expect(find.text('Carpeta «Libros»'), findsOneWidget);
    expect(find.text('34 de 120 libros'), findsOneWidget);
    expect(find.text('28 %'), findsOneWidget);
    expect(find.text('Leyendo «novela.epub»'), findsOneWidget);
    expect(find.text('Seguir en segundo plano'), findsOneWidget);
  });

  testWidgets('antes de contar los libros dice que los está buscando', (
    tester,
  ) async {
    await _pump(tester, const ScanState(running: true));

    expect(find.text('Buscando libros…'), findsOneWidget);
    expect(find.text('28 %'), findsNothing);
  });
}
