// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

const _pdfiumAsset = 'package:pdfium_dart/libpdfium';

void usePdfiumBuiltForTests() {
  if (Pdfrx.pdfiumModulePath != null) return;
  final manifest = File(
    p.join(
      'build',
      'native_assets',
      Platform.operatingSystem,
      'native_assets.json',
    ),
  );
  if (!manifest.existsSync()) return;
  if (jsonDecode(manifest.readAsStringSync()) case {
    'native-assets': final Map<String, Object?> targets,
  }) {
    for (final assets in targets.values) {
      if (assets case {_pdfiumAsset: ['absolute', final String path]}
          when File(path).existsSync()) {
        Pdfrx.pdfiumModulePath = path;
        return;
      }
    }
  }
}
