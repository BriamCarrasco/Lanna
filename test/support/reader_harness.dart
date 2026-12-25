// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/data/local/app_database.dart';
import 'package:lanna/data/local/database_provider.dart';
import 'package:lanna/data/models/book_format.dart';
import 'package:lanna/features/reader/native/book_source.dart';
import 'package:lanna/features/reader/native/native_epub_view.dart';
import 'package:lanna/features/reader/reader_screen.dart';
import 'package:lanna/features/reader/reader_theme.dart';
import 'package:lanna/l10n/app_localizations.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:wakelock_plus/wakelock_plus.dart' as wakelock;
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

class FakePathProvider extends PathProviderPlatform {
  FakePathProvider(this.root);

  final String root;

  Future<String> _sub(String name) async {
    final dir = Directory(p.join(root, name));
    await dir.create(recursive: true);
    return dir.path;
  }

  @override
  Future<String?> getTemporaryPath() => _sub('tmp');

  @override
  Future<String?> getApplicationSupportPath() => _sub('support');

  @override
  Future<String?> getApplicationCachePath() => _sub('cache');

  @override
  Future<String?> getApplicationDocumentsPath() => _sub('docs');

  @override
  Future<String?> getLibraryPath() => _sub('library');

  @override
  Future<String?> getDownloadsPath() => _sub('downloads');
}

class FakeWakelock extends WakelockPlusPlatformInterface {
  bool on = false;
  int toggles = 0;

  @override
  Future<void> toggle({required bool enable}) async {
    on = enable;
    toggles++;
  }

  @override
  Future<bool> get enabled async => on;
}

String chapterXhtml(String body) =>
    '<?xml version="1.0" encoding="utf-8"?>'
    '<html xmlns="http://www.w3.org/1999/xhtml"><head><title>c</title></head>'
    '<body>$body</body></html>';

Uint8List buildReaderEpub({
  required List<String> chapters,
  String title = 'Libro de prueba',
  String author = 'Autora',
  String spineAttrs = '',
}) {
  const opf = 'OEBPS/content.opf';
  final items = StringBuffer();
  final refs = StringBuffer();
  final archive = Archive()
    ..addFile(ArchiveFile.string('mimetype', 'application/epub+zip'))
    ..addFile(
      ArchiveFile.string(
        'META-INF/container.xml',
        '<?xml version="1.0"?>'
            '<container version="1.0" '
            'xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
            '<rootfiles><rootfile full-path="$opf" '
            'media-type="application/oebps-package+xml"/></rootfiles></container>',
      ),
    );

  for (var i = 0; i < chapters.length; i++) {
    final href = 'c$i.xhtml';
    archive.addFile(
      ArchiveFile.string('OEBPS/$href', chapterXhtml(chapters[i])),
    );
    items.write(
      '<item id="c$i" href="$href" media-type="application/xhtml+xml"/>',
    );
    refs.write('<itemref idref="c$i"/>');
  }

  archive.addFile(
    ArchiveFile.string(
      opf,
      '<?xml version="1.0"?>'
      '<package xmlns="http://www.idpf.org/2007/opf" version="3.0" '
      'unique-identifier="pub-id">'
      '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
      '<dc:identifier id="pub-id">urn:uuid:lanna-test</dc:identifier>'
      '<dc:title>$title</dc:title><dc:creator>$author</dc:creator>'
      '<dc:language>es</dc:language></metadata>'
      '<manifest>$items</manifest>'
      '<spine $spineAttrs>$refs</spine>'
      '</package>',
    ),
  );

  return Uint8List.fromList(ZipEncoder().encode(archive));
}

final tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

Uint8List solidPng(int width, int height) {
  List<int> chunk(String type, List<int> data) {
    final body = [...ascii.encode(type), ...data];
    final length = ByteData(4)..setUint32(0, data.length);
    final crc = ByteData(4)..setUint32(0, getCrc32(body));
    return [
      ...length.buffer.asUint8List(),
      ...body,
      ...crc.buffer.asUint8List(),
    ];
  }

  final header = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8)
    ..setUint8(9, 0);
  final rows = <int>[
    for (var y = 0; y < height; y++) ...[0, ...List.filled(width, 128)],
  ];
  return Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
    ...chunk('IHDR', header.buffer.asUint8List()),
    ...chunk('IDAT', ZLibCodec().encode(rows)),
    ...chunk('IEND', const []),
  ]);
}

Uint8List buildComicZip({
  required List<String> pages,
  String? comicInfo,
  Map<String, List<int>> images = const {},
}) {
  final archive = Archive();
  for (final name in pages) {
    archive.addFile(ArchiveFile.bytes(name, images[name] ?? tinyPng));
  }
  if (comicInfo != null) {
    archive.addFile(ArchiveFile.string('ComicInfo.xml', comicInfo));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

Uint8List buildPdf(List<String> pages) {
  final objects = <String>[
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [${[for (var i = 0; i < pages.length; i++) '${4 + i * 2} 0 R'].join(' ')}] '
        '/Count ${pages.length} >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
  ];
  for (var i = 0; i < pages.length; i++) {
    final stream = 'BT /F1 24 Tf 72 720 Td (${pages[i]}) Tj ET';
    objects
      ..add(
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
        '/Resources << /Font << /F1 3 0 R >> >> /Contents ${5 + i * 2} 0 R >>',
      )
      ..add('<< /Length ${stream.length} >>\nstream\n$stream\nendstream');
  }
  final out = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
  }
  final xref = out.length;
  out
    ..write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n')
    ..writeAll([
      for (final offset in offsets)
        '${offset.toString().padLeft(10, '0')} 00000 n \n',
    ])
    ..write(
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$xref\n%%EOF\n',
    );
  return Uint8List.fromList(latin1.encode(out.toString()));
}

class ReaderHarness {
  ReaderHarness._(this.root, this.db, this.wakelock);

  final Directory root;
  final AppDatabase db;
  final FakeWakelock wakelock;

  String words(int count) =>
      List.generate(count, (i) => 'palabra${i % 10}').join(' ');
}

ReaderHarness setUpReader() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final root = Directory.systemTemp.createTempSync('lanna_reader_');
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  final fake = FakeWakelock();

  final previousPaths = PathProviderPlatform.instance;
  final previousWakelock = WakelockPlusPlatformInterface.instance;
  final previousFacade = wakelock.wakelockPlusPlatformInstance;
  PathProviderPlatform.instance = FakePathProvider(root.path);
  WakelockPlusPlatformInterface.instance = fake;
  wakelock.wakelockPlusPlatformInstance = fake;

  addTearDown(() async {
    PathProviderPlatform.instance = previousPaths;
    WakelockPlusPlatformInterface.instance = previousWakelock;
    wakelock.wakelockPlusPlatformInstance = previousFacade;
    await db.close();
    try {
      root.deleteSync(recursive: true);
    } catch (_) {}
  });

  return ReaderHarness._(root, db, fake);
}

extension ReaderHarnessX on ReaderHarness {
  Future<String> seedBook({
    required List<String> chapters,
    String id = 'libro',
    String title = 'Libro de prueba',
    String? spineAttrs,
    double percent = 0,
    String? locator,
  }) async {
    final file = File(p.join(root.path, '$id.epub'))
      ..writeAsBytesSync(
        buildReaderEpub(
          chapters: chapters,
          title: title,
          spineAttrs: spineAttrs ?? '',
        ),
      );

    await db.upsertBook(
      BooksCompanion.insert(
        id: id,
        title: title,
        filePath: file.path,
        format: BookFormat.epub,
        author: const Value('Autora'),
      ),
    );
    if (percent > 0 || locator != null) {
      await db.saveProgress(bookId: id, percent: percent, locator: locator);
    }
    return id;
  }

  Future<String> seedPdf({
    required List<String> pages,
    String id = 'pdf',
    String? locator,
  }) async {
    final file = File(p.join(root.path, '$id.pdf'))
      ..writeAsBytesSync(buildPdf(pages));
    await db.upsertBook(
      BooksCompanion.insert(
        id: id,
        title: 'PDF de prueba',
        filePath: file.path,
        format: BookFormat.pdf,
      ),
    );
    if (locator != null) {
      await db.saveProgress(bookId: id, percent: 0, locator: locator);
    }
    return id;
  }

  Future<String> seedComic({
    required List<String> pages,
    String id = 'comic',
    String? comicInfo,
    List<int>? bytes,
    String? locator,
    double percent = 0,
    Map<String, List<int>> images = const {},
  }) async {
    final file = File(p.join(root.path, '$id.cbz'))
      ..writeAsBytesSync(
        bytes ??
            buildComicZip(pages: pages, comicInfo: comicInfo, images: images),
      );
    await db.upsertBook(
      BooksCompanion.insert(
        id: id,
        title: 'Cómic de prueba',
        filePath: file.path,
        format: BookFormat.comic,
      ),
    );
    if (percent > 0 || locator != null) {
      await db.saveProgress(bookId: id, percent: percent, locator: locator);
    }
    return id;
  }

  void corrupt({String id = 'libro'}) {
    File(p.join(root.path, '$id.epub')).writeAsBytesSync([1, 2, 3, 4]);
  }

  Future<List<Bookmark>> bookmarks() => db.select(db.bookmarks).get();

  NativeBookSource sourceOf(WidgetTester tester) =>
      tester.widget<NativeEpubView>(find.byType(NativeEpubView)).source;

  Future<void> setAnimation(String mode) => db.saveReaderPrefs(
    const ReaderSettings().copyWith(pageAnimation: mode).toCompanion(),
  );

  Future<void> turnForward(WidgetTester tester, {bool back = false}) async {
    await tester.runAsync(() async {
      await tester.sendKeyEvent(
        back ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
      );
      await Future<void>.delayed(const Duration(milliseconds: 60));
    });
    await tester.pump();
  }

  Future<void> pumpReader(
    WidgetTester tester, {
    String id = 'libro',
    Size size = const Size(600, 800),
    bool fromLibrary = false,
  }) async {
    tester.view.physicalSize = size;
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
          home: fromLibrary
              ? Builder(
                  builder: (context) => TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ReaderScreen(bookId: id),
                      ),
                    ),
                    child: const Text('Biblioteca'),
                  ),
                )
              : ReaderScreen(bookId: id),
        ),
      ),
    );
    if (fromLibrary) {
      await tester.tap(find.text('Biblioteca'));
      await tester.pump();
    }
    await settleReader(tester);
  }
}

void readerTest(
  String description,
  Future<void> Function(WidgetTester tester, ReaderHarness h) body,
) {
  testWidgets(description, (tester) async {
    final h = setUpReader();
    try {
      await body(tester, h);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
    }
  });
}

Future<void> settleReader(WidgetTester tester, {int rounds = 40}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle(
    const Duration(milliseconds: 100),
    EnginePhase.sendSemanticsUpdate,
    const Duration(seconds: 10),
  );
}
