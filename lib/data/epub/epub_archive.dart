// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import '../read_limits.dart';
import 'epub_paths.dart';

class EpubArchive {
  EpubArchive._(this._archive, this.opfPath, this._limits);

  final Archive _archive;
  final ReadLimits _limits;

  final String opfPath;

  String get rootDir => p.dirname(opfPath);

  static EpubArchive open(
    Uint8List epubBytes, {
    ReadLimits limits = ReadLimits.standard,
  }) {
    final Archive archive;
    try {
      archive = decodeZip(InputMemoryStream(epubBytes), limits: limits);
    } on InputLimitException {
      rethrow;
    } catch (_) {
      throw const FormatException('The file is not a valid ZIP/EPUB');
    }
    return EpubArchive.fromDecoded(archive, limits: limits);
  }

  static EpubArchive fromDecoded(
    Archive archive, {
    ReadLimits limits = ReadLimits.standard,
  }) {
    limits.checkEntries(archive.files.length);
    return EpubArchive._(archive, _findOpfPath(archive, limits), limits);
  }

  bool exists(String path) => _file(path) != null;

  Uint8List? bytes(String path) {
    final f = _file(path);
    return f == null ? null : readEntry(f, limits: _limits);
  }

  String? string(String path) {
    final b = bytes(path);
    return b == null ? null : utf8.decode(b, allowMalformed: true);
  }

  XmlDocument xml(String path) {
    final s = string(path);
    if (s == null) throw FormatException('Recurso no encontrado: $path');
    return parseXml(s, limits: _limits);
  }

  String resolveFromOpf(String href) {
    final decoded = decodeHref(href.split('#').first);
    return p.normalize(p.join(rootDir, decoded)).replaceAll('\\', '/');
  }

  Iterable<String> get paths =>
      _archive.files.where((f) => f.isFile).map((f) => f.name);

  late final ({Map<String, ArchiveFile> exact, Map<String, ArchiveFile> lower})
  _index = _buildIndex();

  ({Map<String, ArchiveFile> exact, Map<String, ArchiveFile> lower})
  _buildIndex() {
    final exact = <String, ArchiveFile>{};
    final lower = <String, ArchiveFile>{};
    for (final f in _archive.files) {
      if (!f.isFile) continue;
      exact.putIfAbsent(f.name, () => f);
      lower.putIfAbsent(f.name.toLowerCase(), () => f);
    }
    return (exact: exact, lower: lower);
  }

  ArchiveFile? _file(String path) {
    final normalized = path.replaceAll('\\', '/');
    return _index.exact[normalized] ?? _index.lower[normalized.toLowerCase()];
  }

  static String _findOpfPath(Archive archive, ReadLimits limits) {
    ArchiveFile? container;
    for (final f in archive.files) {
      if (f.isFile && f.name == 'META-INF/container.xml') {
        container = f;
        break;
      }
    }
    if (container == null) {
      throw const FormatException('EPUB sin META-INF/container.xml');
    }
    final doc = parseXml(
      utf8.decode(readEntry(container, limits: limits), allowMalformed: true),
      limits: limits,
    );
    final rootfile = doc.findAllElements('rootfile').firstOrNull;
    final fullPath = rootfile?.getAttribute('full-path');
    if (fullPath == null || fullPath.isEmpty) {
      throw const FormatException('container.xml has no valid rootfile');
    }
    return fullPath.replaceAll('\\', '/');
  }
}
