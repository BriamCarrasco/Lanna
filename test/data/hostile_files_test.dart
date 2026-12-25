// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/core/theme/app_theme.dart';
import 'package:lanna/data/comic/comic_archive.dart';
import 'package:lanna/data/comic/comic_book.dart';
import 'package:lanna/data/epub/epub_document.dart';
import 'package:lanna/data/epub/epub_extractor.dart';
import 'package:lanna/data/epub/epub_package.dart';
import 'package:lanna/data/library/book_metadata.dart';
import 'package:lanna/data/models/book_format.dart';
import 'package:lanna/data/read_limits.dart';
import 'package:lanna/data/storage/random_source.dart';
import 'package:lanna/features/reader/native/book_source.dart';
import 'package:path/path.dart' as p;

import '../support/reader_harness.dart';

Uint8List zipOf(Map<String, List<int>> files) {
  final archive = Archive();
  files.forEach((name, bytes) {
    archive.addFile(
      ArchiveFile.bytes(name, bytes)..compression = CompressionType.deflate,
    );
  });
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void declareUncompressedSize(Uint8List zip, int size) {
  final view = ByteData.sublistView(zip);
  for (var i = 0; i + 4 <= zip.length; i++) {
    switch (view.getUint32(i, Endian.little)) {
      case 0x04034b50:
        view.setUint32(i + 22, size, Endian.little);
      case 0x02014b50:
        view.setUint32(i + 24, size, Endian.little);
    }
  }
}

String nested(String tag, int depth, String inner) =>
    '${'<$tag>' * depth}$inner${'</$tag>' * depth}';

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('lanna_hostile_'));
  tearDown(() {
    try {
      tmp.deleteSync(recursive: true);
    } catch (_) {}
  });

  test('una entrada que se infla más allá del límite se rechaza aunque '
      'el ZIP declare un tamaño pequeño', () {
    final zip = zipOf({'bomba.bin': Uint8List(1024 * 1024)});
    declareUncompressedSize(zip, 100);
    const limits = ReadLimits(entryBytes: 64 * 1024);

    final entry = decodeZip(InputMemoryStream(zip)).files.single;

    expect(entry.size, lessThan(limits.entryBytes));
    expect(
      () => readEntry(entry, limits: limits),
      throwsA(isA<InputLimitException>()),
    );
  });

  test('un ZIP con más entradas que el límite se rechaza', () {
    final zip = zipOf({
      for (var i = 0; i < 5; i++) '$i.txt': const [1],
    });

    expect(
      () => decodeZip(
        InputMemoryStream(zip),
        limits: const ReadLimits(entries: 3),
      ),
      throwsA(isA<InputLimitException>()),
    );
  });

  group('un EPUB que apunta fuera de su carpeta', () {
    late File secret;
    late NativeBookSource source;

    setUp(() {
      secret = File(p.join(tmp.path, 'secreto.xhtml'))
        ..writeAsStringSync('<html><body><p>privado</p></body></html>');
      final absolute = secret.absolute.path.replaceAll('\\', '/');
      final epub = zipOf({
        'META-INF/container.xml': utf8.encode(
          '<container><rootfiles>'
          '<rootfile full-path="OEBPS/content.opf"/>'
          '</rootfiles></container>',
        ),
        'OEBPS/content.opf': utf8.encode(
          '<package><manifest>'
          '<item id="relativo" href="../../secreto.xhtml" '
          'media-type="application/xhtml+xml"/>'
          '<item id="absoluto" href="$absolute" '
          'media-type="application/xhtml+xml"/>'
          '</manifest><spine>'
          '<itemref idref="relativo"/><itemref idref="absoluto"/>'
          '</spine></package>',
        ),
      });
      final dest = Directory(p.join(tmp.path, 'extract'));
      EpubExtractor.extract(decodeZip(InputMemoryStream(epub)), dest);
      source = NativeBookSource(root: dest, book: EpubPackage.parse(epub));
    });

    test('no lee un capítulo con ../ ni con ruta absoluta', () async {
      expect(source.chapterCount, 2);
      for (var i = 0; i < source.chapterCount; i++) {
        expect(source.hasFile(source.spine[i].href), isFalse);
        await expectLater(source.document(i), throwsA(anything));
      }
      expect(secret.existsSync(), isTrue);
    });

    test('no convierte una ruta de red en archivo', () {
      expect(source.fileFor('//servidor/recurso/x.css'), isNull);
      expect(source.fileFor(r'\\servidor\recurso\x.css'), isNull);
    });
  });

  test('la extracción se corta al pasar el total y no deja nada a medias', () {
    final archive = decodeZip(
      InputMemoryStream(
        zipOf({for (var i = 0; i < 4; i++) 'OEBPS/$i.xhtml': Uint8List(40000)}),
      ),
    );
    final dest = Directory(p.join(tmp.path, 'book'));

    expect(
      () => EpubExtractor.extract(
        archive,
        dest,
        limits: const ReadLimits(totalBytes: 100000),
      ),
      throwsA(isA<InputLimitException>()),
    );
    expect(dest.existsSync(), isFalse);
  });

  test('un container.xml demasiado anidado no se abre', () {
    final epub = zipOf({
      'META-INF/container.xml': nested(
        'x',
        ReadLimits.standard.nesting + 1,
        '<rootfile full-path="OEBPS/content.opf"/>',
      ).codeUnits,
    });

    expect(() => EpubPackage.parse(epub), throwsA(isA<InputLimitException>()));
  });

  test('un capítulo demasiado anidado no se procesa', () {
    final html =
        '<html><body>'
        '${nested('span', ReadLimits.standard.nesting + 1, 'texto')}'
        '</body></html>';

    expect(
      () => EpubDocumentParser.parse(html, spineIndex: 0, href: 'c1.xhtml'),
      throwsA(isA<InputLimitException>()),
    );
  });

  test('un ComicInfo demasiado anidado se ignora', () {
    final info = ComicInfo.parse(
      '<ComicInfo><Title>Título</Title>'
      '${nested('x', ReadLimits.standard.nesting + 1, '')}'
      '</ComicInfo>',
    );

    expect(info.title, isNull);
  });

  test(
    'una página de cómic con dimensiones desmesuradas no se entrega',
    () async {
      final huge = Uint8List.fromList(tinyPng);
      ByteData.sublistView(huge)
        ..setUint32(16, 100000)
        ..setUint32(20, 100000);
      final cbz = File(p.join(tmp.path, 'enorme.cbz'))
        ..writeAsBytesSync(
          buildComicZip(pages: ['p1.png'], images: {'p1.png': huge}),
        );

      final comic = await ComicArchive.open(
        pathSpec(cbz.path),
        cacheDir: p.join(tmp.path, 'cache'),
      );
      addTearDown(comic.close);

      await expectLater(comic.page(0), throwsA(isA<ComicFormatException>()));
    },
  );

  test('una página BMP desmesurada o una que no se puede medir no se entrega, '
      'y una BMP normal sí', () async {
    Uint8List bmp(int width, int height) {
      final bytes = Uint8List(64);
      bytes
        ..[0] = 0x42
        ..[1] = 0x4D;
      ByteData.sublistView(bytes)
        ..setUint32(14, 40, Endian.little)
        ..setInt32(18, width, Endian.little)
        ..setInt32(22, height, Endian.little);
      return bytes;
    }

    final cbz = File(p.join(tmp.path, 'bmp.cbz'))
      ..writeAsBytesSync(
        buildComicZip(
          pages: ['p1.bmp', 'p2.bmp', 'p3.png'],
          images: {
            'p1.bmp': bmp(100000, -100000),
            'p2.bmp': bmp(4, 4),
            'p3.png': utf8.encode('esto no es una imagen'),
          },
        ),
      );

    final comic = await ComicArchive.open(
      pathSpec(cbz.path),
      cacheDir: p.join(tmp.path, 'cache'),
    );
    addTearDown(comic.close);

    await expectLater(comic.page(0), throwsA(isA<ComicFormatException>()));
    expect(await comic.page(1), isNotEmpty);
    await expectLater(comic.page(2), throwsA(isA<ComicFormatException>()));
  });

  test('una portada que no se puede decodificar no se guarda', () async {
    final epub = zipOf({
      'META-INF/container.xml': utf8.encode(
        '<container><rootfiles>'
        '<rootfile full-path="OEBPS/content.opf"/>'
        '</rootfiles></container>',
      ),
      'OEBPS/content.opf': utf8.encode(
        '<package><metadata/><manifest>'
        '<item id="c" href="c.xhtml" media-type="application/xhtml+xml"/>'
        '<item id="portada" href="portada.jpg" media-type="image/jpeg" '
        'properties="cover-image"/>'
        '</manifest><spine><itemref idref="c"/></spine></package>',
      ),
      'OEBPS/c.xhtml': utf8.encode('<html><body><p>uno</p></body></html>'),
      'OEBPS/portada.jpg': utf8.encode('esto no es una imagen'),
    });
    final file = File(p.join(tmp.path, 'libro.epub'))..writeAsBytesSync(epub);
    final covers = Directory(p.join(tmp.path, 'covers'))..createSync();

    final meta = await readBookMeta(
      spec: pathSpec(file.path),
      format: BookFormat.epub,
      id: 'libro',
      coversDir: covers.path,
      cacheDir: p.join(tmp.path, 'cache'),
    );

    expect(meta.coverPath, isNull);
    expect(covers.listSync(), isEmpty);
  });

  test('una fuente del libro con el nombre de una de la interfaz no la '
      'sustituye', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final font = File('assets/fonts/Newsreader.ttf').readAsBytesSync();
    final epub = zipOf({
      'META-INF/container.xml': utf8.encode(
        '<container><rootfiles>'
        '<rootfile full-path="OEBPS/content.opf"/>'
        '</rootfiles></container>',
      ),
      'OEBPS/content.opf': utf8.encode(
        '<package><manifest>'
        '<item id="c" href="c.xhtml" media-type="application/xhtml+xml"/>'
        '<item id="css" href="estilo.css" media-type="text/css"/>'
        '<item id="f" href="letra.ttf" media-type="font/ttf"/>'
        '</manifest><spine><itemref idref="c"/></spine></package>',
      ),
      'OEBPS/c.xhtml': utf8.encode('<html><body><p>uno</p></body></html>'),
      'OEBPS/estilo.css': utf8.encode(
        '@font-face { font-family: "${AppFonts.ui}"; src: url(letra.ttf); }'
        'body { font-family: "${AppFonts.ui}"; }',
      ),
      'OEBPS/letra.ttf': font,
    });
    final dest = Directory(p.join(tmp.path, 'extract'));
    EpubExtractor.extract(decodeZip(InputMemoryStream(epub)), dest);
    final source = NativeBookSource(root: dest, book: EpubPackage.parse(epub));

    await source.loadFonts();

    expect(source.bookFontFamily, isNotNull);
    expect(source.bookFontFamily, isNot(anyOf(AppFonts.ui, AppFonts.serif)));
  });

  test('un archivo más grande que el límite no se lee entero', () {
    final file = File(p.join(tmp.path, 'grande.epub'))
      ..writeAsBytesSync(Uint8List(4096));
    final source = openSource(pathSpec(file.path));
    addTearDown(source.close);

    expect(
      () => source.readAllWithin(const ReadLimits(fileBytes: 1024)),
      throwsA(isA<InputLimitException>()),
    );
    expect(
      source.readAllWithin(const ReadLimits(fileBytes: 8192)),
      hasLength(4096),
    );
  });
}
