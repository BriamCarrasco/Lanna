// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import 'package:archive/archive.dart';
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
    if (marker.existsSync()) return;

    limits.checkEntries(archive.files.length);
    dest.createSync(recursive: true);
    try {
      _writeEntries(archive, dest.path, limits);
    } catch (_) {
      dest.deleteSync(recursive: true);
      rethrow;
    }
    marker.writeAsStringSync('');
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
