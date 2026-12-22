// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/data/comic/comic_archive.dart';
import 'package:lanna/data/comic/comic_book.dart';
import 'package:lanna/data/epub/epub_document.dart';
import 'package:lanna/data/epub/epub_extractor.dart';
import 'package:lanna/data/epub/epub_package.dart';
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
}
