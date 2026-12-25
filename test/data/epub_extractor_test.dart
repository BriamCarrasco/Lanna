// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/data/epub/epub_extractor.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('lanna_extract_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('extrae los archivos preservando rutas', () {
    final archive = Archive()
      ..addFile(ArchiveFile.string('META-INF/container.xml', '<container/>'))
      ..addFile(ArchiveFile.string('OEBPS/c1.xhtml', '<html>1</html>'))
      ..addFile(ArchiveFile.bytes('OEBPS/img/a.png', [1, 2, 3]));

    final dest = Directory(p.join(tmp.path, 'book'));
    EpubExtractor.extract(archive, dest);

    expect(
      File(p.join(dest.path, 'META-INF', 'container.xml')).existsSync(),
      isTrue,
    );
    expect(
      File(p.join(dest.path, 'OEBPS', 'c1.xhtml')).readAsStringSync(),
      '<html>1</html>',
    );
    expect(File(p.join(dest.path, 'OEBPS', 'img', 'a.png')).readAsBytesSync(), [
      1,
      2,
      3,
    ]);
  });

  Archive libro(String capitulo) =>
      Archive()..addFile(ArchiveFile.string('OEBPS/c1.xhtml', capitulo));

  test('no vuelve a extraer si la extracción anterior terminó', () {
    final dest = Directory(p.join(tmp.path, 'book'));
    EpubExtractor.extract(libro('uno'), dest);
    File(p.join(dest.path, 'marcador.txt')).writeAsStringSync('intacto');

    EpubExtractor.extract(libro('uno'), dest);

    expect(
      File(p.join(dest.path, 'marcador.txt')).readAsStringSync(),
      'intacto',
    );
  });

  test('si el libro cambió por dentro, vuelve a extraerlo', () {
    final dest = Directory(p.join(tmp.path, 'book'));
    EpubExtractor.extract(libro('uno'), dest);
    File(p.join(dest.path, '.lanna-pages.json')).writeAsStringSync('{}');

    EpubExtractor.extract(libro('dos'), dest);

    expect(
      File(p.join(dest.path, 'OEBPS', 'c1.xhtml')).readAsStringSync(),
      'dos',
    );
    expect(File(p.join(dest.path, '.lanna-pages.json')).existsSync(), isFalse);
  });

  test('reextrae si la extracción anterior quedó a medias', () {
    final dest = Directory(p.join(tmp.path, 'book'))
      ..createSync(recursive: true);
    File(p.join(dest.path, 'a-medias.txt')).writeAsStringSync('parcial');

    EpubExtractor.extract(
      Archive()..addFile(ArchiveFile.string('OEBPS/c1.xhtml', 'completo')),
      dest,
    );

    expect(
      File(p.join(dest.path, 'OEBPS', 'c1.xhtml')).readAsStringSync(),
      'completo',
    );
  });

  test('deja el marcador al terminar', () {
    final dest = Directory(p.join(tmp.path, 'book'));
    EpubExtractor.extract(
      Archive()..addFile(ArchiveFile.string('a.txt', 'x')),
      dest,
    );

    expect(
      File(p.join(dest.path, EpubExtractor.markerName)).existsSync(),
      isTrue,
    );
  });

  test('ignora entradas que escaparían del destino (zip slip)', () {
    final dest = Directory(p.join(tmp.path, 'book'));
    EpubExtractor.extract(
      Archive()..addFile(ArchiveFile.string('../fuera.txt', 'malicioso')),
      dest,
    );

    expect(File(p.join(tmp.path, 'fuera.txt')).existsSync(), isFalse);
  });

  test('ignora entradas con ruta absoluta', () {
    final dest = Directory(p.join(tmp.path, 'book'));
    final outside = File(p.join(tmp.path, 'absoluto.txt'));
    final absolute = outside.absolute.path.replaceAll('\\', '/');
    EpubExtractor.extract(
      Archive()..addFile(ArchiveFile.string(absolute, 'malicioso')),
      dest,
    );

    expect(outside.existsSync(), isFalse);
  });
}
