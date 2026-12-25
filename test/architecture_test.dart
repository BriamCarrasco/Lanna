// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

final _import = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

const _flutterWidgets = {
  'package:flutter/material.dart',
  'package:flutter/widgets.dart',
  'package:flutter/cupertino.dart',
};

typedef _Import = ({String file, String target});

List<_Import> _importsUnder(String folder) => [
  for (final file in Directory(folder).listSync(recursive: true))
    if (file is File && file.path.endsWith('.dart'))
      for (final line in file.readAsLinesSync())
        if (_import.firstMatch(line)?.group(1) case final uri?)
          (
            file: p.posix.joinAll(p.split(file.path)),
            target: _resolve(file.path, uri),
          ),
];

String _resolve(String from, String uri) {
  if (uri.startsWith('package:lanna/')) {
    return 'lib/${uri.substring('package:lanna/'.length)}';
  }
  if (uri.contains(':')) return uri;
  return p.posix.normalize(
    p.posix.join(p.posix.joinAll(p.split(p.dirname(from))), uri),
  );
}

List<String> _violations(
  Iterable<_Import> imports,
  bool Function(_Import import) forbidden,
) => [
  for (final import in imports)
    if (forbidden(import)) '${import.file} → ${import.target}',
];

void main() {
  test('lib/data no depende de las pantallas ni de los widgets de Flutter', () {
    final found = _violations(
      _importsUnder('lib/data'),
      (i) =>
          i.target.startsWith('lib/features/') ||
          _flutterWidgets.contains(i.target),
    );

    expect(found, isEmpty, reason: 'regla 17 de AGENTS.md');
  });

  test(
    'lib/core no depende de lib/data ni de las pantallas, salvo el router',
    () {
      final found = _violations(
        _importsUnder('lib/core'),
        (i) =>
            !i.file.startsWith('lib/core/router/') &&
            (i.target.startsWith('lib/data/') ||
                i.target.startsWith('lib/features/')),
      );

      expect(found, isEmpty, reason: 'regla 17 de AGENTS.md');
    },
  );
}
