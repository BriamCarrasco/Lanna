// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/data/library/library_scanner.dart';
import 'package:lanna/features/library/library_scan_controller.dart';
import 'package:lanna/l10n/app_localizations.dart';

void main() {
  testWidgets('si la revisión falla, el aviso no lleva el texto técnico', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );
    final context = tester.element(find.byType(SizedBox));

    await reportScan(
      ScaffoldMessenger.of(context),
      AppLocalizations.of(context),
      Future<ScanReport?>.error(
        const FileSystemException('The folder no longer exists', '/Libros'),
      ),
    );
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.textContaining('The folder'), findsNothing);
    expect(find.textContaining('/Libros'), findsNothing);
  });
}
