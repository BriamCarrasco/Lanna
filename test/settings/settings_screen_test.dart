// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/app.dart';
import 'package:lanna/data/local/app_database.dart';
import 'package:lanna/data/local/database_provider.dart';
import 'package:lanna/data/transfer/progress_transfer.dart';
import 'package:package_info_plus/package_info_plus.dart';

final class _HugeFile extends PlatformFile {
  bool read = false;

  @override
  String get name => 'progreso.json';

  @override
  Uri get uri => Uri.file('progreso.json');

  @override
  Future<int> length() async => maxProgressFileBytes + 1;

  @override
  Future<Uint8List> readAsBytes() async {
    read = true;
    return Uint8List(0);
  }

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(Uint8List(0));

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _PickerReturning extends FilePickerPlatform {
  _PickerReturning(this.file);

  final PlatformFile file;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    void Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => file;
}

void main() {
  final shotsDir = Platform.environment['LANNA_SHOTS'];
  final boundary = GlobalKey();

  setUpAll(() async {
    for (final (family, files) in const [
      ('Manrope', ['assets/fonts/Manrope.ttf']),
      (
        'Newsreader',
        ['assets/fonts/Newsreader.ttf', 'assets/fonts/Newsreader-Italic.ttf'],
      ),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load(file));
      }
      await loader.load();
    }
  });

  Future<void> shot(WidgetTester tester, String name) async {
    if (shotsDir == null) return;
    await tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$shotsDir/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  for (final size in const [
    Size(400, 860),
    Size(1275, 800),
    Size(1919, 1000),
    Size(2560, 1400),
  ]) {
    testWidgets('a ${size.width.toInt()}px Ajustes agrupa sin cajas', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.localesTestValue = const [Locale('es')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: const LannaApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajustes').last);
      await tester.pumpAndSettle();

      expect(find.text('Lectura'), findsOneWidget);
      expect(find.text('LECTURA'), findsNothing);
      expect(find.text('Respaldo'), findsOneWidget);
      expect(find.text('Exportar'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final heading = tester.getRect(find.text('Lectura'));
      final row = tester.getRect(find.text('Animación de paso de página'));
      expect(row.top, greaterThan(heading.bottom));
      expect(row.left, moreOrLessEquals(heading.left, epsilon: 1));
      final backup = tester.getRect(find.text('Respaldo'));
      expect(backup.left, moreOrLessEquals(heading.left, epsilon: 1));
      expect(backup.top, greaterThan(row.bottom));

      final folders = tester.getRect(find.text('Carpetas de la biblioteca'));
      final about = tester.getRect(find.text('Acerca de'));
      if (size.width >= 1275) {
        expect(about.left, greaterThan(folders.right));
        expect(about.top, moreOrLessEquals(folders.top, epsilon: 1));
      } else {
        expect(about.top, greaterThan(folders.bottom));
      }

      await shot(tester, 'ajustes-${size.width.toInt()}');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    });
  }

  testWidgets('Ajustes muestra la versión con la que se compiló la app', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'Lanna',
      packageName: 'com.lanna.reader',
      version: '9.9.9',
      buildNumber: '99',
      buildSignature: '',
    );
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const LannaApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Lanna 9.9.9'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets('importar progreso avisa antes y cancelar no importa nada', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const LannaApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Importar'));
    await tester.tap(find.text('Importar'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.text('¿Importar progreso?')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: dialog, matching: find.text('Cancelar')),
    );
    await tester.pumpAndSettle();

    expect(dialog, findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets('un archivo de progreso demasiado grande se rechaza sin leerlo', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('es')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final previous = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = previous);
    final file = _HugeFile();
    FilePickerPlatform.instance = _PickerReturning(file);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const LannaApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Importar'));
    await tester.tap(find.text('Importar'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Importar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(file.read, isFalse);
    expect(find.text('El archivo es demasiado grande'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });
}
