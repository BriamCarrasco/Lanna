// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../read_limits.dart';

abstract final class EpubExtractor {
  static const markerName = '.lanna-complete';

  static void extract(
    Archive archive,
    Directory dest, {
    ReadLimits limits = ReadLimits.standard,
  }) {
    final marker = File(p.join(dest.path, markerName));
    limits.checkEntries(archive.files.length);
    final signature = _signature(archive);
    if (_readMarker(marker) == signature) return;

    if (dest.existsSync()) dest.deleteSync(recursive: true);
    dest.createSync(recursive: true);
    try {
      _writeEntries(archive, dest.path, limits);
    } catch (_) {
      dest.deleteSync(recursive: true);
      rethrow;
    }
    marker.writeAsStringSync(signature);
  }

  static String? _readMarker(File marker) {
    try {
      return marker.existsSync() ? marker.readAsStringSync() : null;
    } on FileSystemException {
      return null;
    }
  }

  static String _signature(Archive archive) {
    final entries = [
      for (final file in archive.files)
        if (file.isFile)
          '${file.name}\u0000${file.size}\u0000'
              '${file.crc32 ?? getCrc32(file.content)}',
    ];
    return sha256.convert(utf8.encode(entries.join('\n'))).toString();
  }

  static void _writeEntries(Archive archive, String root, ReadLimits limits) {
    var total = 0;
    for (final file in archive.files) {
      if (!file.isFile) continue;
      final name = file.name.replaceAll('\\', '/');
      final target = p.normalize(p.join(root, name));

      if (!p.isWithin(root, target)) continue;

      final bytes = readEntry(file, limits: limits);
      total += bytes.length;
      limits.checkTotal(total);

      final out = File(target);
      out.parent.createSync(recursive: true);
      out.writeAsBytesSync(bytes);
    }
  }
}
