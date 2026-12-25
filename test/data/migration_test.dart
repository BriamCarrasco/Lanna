// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lanna/data/local/app_database.dart';

const _bookColumnsSince = {
  11: ['content_hash'],
  13: ['reading_direction'],
  14: ['folder_id', 'relative_path', 'file_modified', 'available', 'hidden'],
  15: ['favorited_at'],
  16: ['series'],
  18: ['finished_at'],
};

void main() {
  Future<bool> hasTable(AppDatabase db, String name) async {
    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
          variables: [Variable.withString(name)],
        )
        .get();
    return rows.isNotEmpty;
  }

  Future<List<String>> columns(AppDatabase db, String table) async {
    final rows = await db.customSelect('PRAGMA table_info($table)').get();
    return [for (final r in rows) r.data['name'] as String];
  }

  Future<AppDatabase> atSchema(
    int version, {
    bool withDeadTable = false,
  }) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final newer = {
      for (final entry in _bookColumnsSince.entries)
        if (entry.key > version) ...entry.value,
    };
    final keep = [
      for (final c in await columns(db, 'books'))
        if (!newer.contains(c)) c,
    ].join(', ');
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await db.customStatement(
      'CREATE TABLE books_old AS SELECT $keep FROM books',
    );
    await db.customStatement('DROP TABLE books');
    await db.customStatement('ALTER TABLE books_old RENAME TO books');
    if (version < 14) await db.customStatement('DROP TABLE library_folders');
    if (version < 17) {
      await db.customStatement(
        'ALTER TABLE reader_prefs DROP COLUMN page_numbers',
      );
    }
    if (version < 18) {
      await db.customStatement(
        'ALTER TABLE reader_prefs DROP COLUMN daily_goal_minutes',
      );
      await db.customStatement('DROP TABLE reading_sessions');
    }
    if (version < 19) {
      await db.customStatement('ALTER TABLE reader_prefs DROP COLUMN language');
    }
    if (version < 20) {
      await db.customStatement(
        'ALTER TABLE reader_prefs DROP COLUMN stats_view',
      );
    }
    if (version >= 9 && version < 22) {
      await db.customStatement(
        "ALTER TABLE reader_prefs ADD COLUMN engine TEXT NOT NULL DEFAULT 'webview'",
      );
    }
    if (version < 8) await db.customStatement('DROP TABLE highlights');
    if (version < 7) {
      await db.customStatement('DROP TABLE collection_entries');
      await db.customStatement('DROP TABLE collections');
    }
    if (version < 6) await db.customStatement('DROP TABLE bookmarks');
    if (version < 2) {
      await db.customStatement('DROP TABLE reader_prefs');
      await db.customStatement(
        'ALTER TABLE reading_progress DROP COLUMN chapter_index',
      );
    }
    if (withDeadTable) {
      await db.customStatement(
        'CREATE TABLE book_locations ('
        'book_id TEXT NOT NULL PRIMARY KEY, data TEXT NOT NULL)',
      );
      await db.customStatement(
        "INSERT INTO book_locations VALUES ('a', '[\"cfi\"]')",
      );
    }
    return db;
  }

  test(
    'de v9 a la actual: cae la tabla muerta y llegan las columnas nuevas',
    () async {
      final db = await atSchema(9, withDeadTable: true);
      addTearDown(db.close);
      expect(await hasTable(db, 'book_locations'), isTrue);
      expect(await columns(db, 'books'), isNot(contains('content_hash')));

      await db.migration.onUpgrade(Migrator(db), 9, db.schemaVersion);

      expect(await hasTable(db, 'book_locations'), isFalse);
      expect(await hasTable(db, 'library_folders'), isTrue);
      expect(await columns(db, 'books'), containsAll(_allNewColumns));
    },
  );

  test('si book_locations nunca existió, la migración no revienta', () async {
    final db = await atSchema(9);
    addTearDown(db.close);

    await expectLater(
      db.migration.onUpgrade(Migrator(db), 9, db.schemaVersion),
      completes,
    );
    expect(await columns(db, 'books'), contains('content_hash'));
  });

  test('las tablas vivas siguen ahí tras migrar', () async {
    final db = await atSchema(9, withDeadTable: true);
    addTearDown(db.close);

    await db.migration.onUpgrade(Migrator(db), 9, db.schemaVersion);

    for (final name in const [
      'books',
      'library_folders',
      'reading_progress',
      'reader_prefs',
      'bookmarks',
      'collections',
      'collection_entries',
      'highlights',
    ]) {
      expect(await hasTable(db, name), isTrue, reason: 'falta $name');
    }
  });

  test('de v19 a v20 llega la vista de estadísticas, en Diario', () async {
    final db = await atSchema(19);
    addTearDown(db.close);
    await db.customStatement('INSERT INTO reader_prefs (id) VALUES (0)');
    expect(await columns(db, 'reader_prefs'), isNot(contains('stats_view')));

    await db.migration.onUpgrade(Migrator(db), 19, db.schemaVersion);

    expect(await columns(db, 'reader_prefs'), contains('stats_view'));
    final row = await db
        .customSelect('SELECT stats_view FROM reader_prefs')
        .getSingle();
    expect(row.data['stats_view'], 'diary');
  });

  test('de v12 a v13 llega la dirección de lectura', () async {
    final db = await atSchema(12);
    addTearDown(db.close);

    await db.migration.onUpgrade(Migrator(db), 12, 13);

    expect(await columns(db, 'books'), contains('reading_direction'));
  });

  test('de v13 a v14 llegan las carpetas y los libros siguen ahí', () async {
    final db = await atSchema(13);
    addTearDown(db.close);
    await db.customStatement(
      'INSERT INTO books (id, title, file_path, format, added_at) '
      "VALUES ('uno', 'Uno', '/libros/uno.epub', 'epub', 0)",
    );

    await db.migration.onUpgrade(Migrator(db), 13, 14);

    expect(await hasTable(db, 'library_folders'), isTrue);
    final book = await db.findBook('uno');
    expect(book?.available, isTrue);
    expect(book?.hidden, isFalse);
    expect(book?.folderId, isNull);
  });

  test('de v14 a v15 llegan los favoritos sin tocar los libros', () async {
    final db = await atSchema(14);
    addTearDown(db.close);
    await db.customStatement(
      'INSERT INTO books '
      '(id, title, file_path, format, added_at, available, hidden) '
      "VALUES ('uno', 'Uno', '/libros/uno.epub', 'epub', 0, 1, 0)",
    );

    await db.migration.onUpgrade(Migrator(db), 14, 15);

    final book = await db.findBook('uno');
    expect(book?.favoritedAt, isNull);
    expect(await db.watchFavorites().first, isEmpty);
  });

  test('de v16 a v17 llega el número de página, activado', () async {
    final db = await atSchema(16);
    addTearDown(db.close);

    await db.migration.onUpgrade(Migrator(db), 16, 17);

    expect(await columns(db, 'reader_prefs'), contains('page_numbers'));
  });

  test('de v17 a v18 llegan las sesiones, la meta y los terminados', () async {
    final db = await atSchema(17);
    addTearDown(db.close);

    await db.migration.onUpgrade(Migrator(db), 17, 18);

    expect(await hasTable(db, 'reading_sessions'), isTrue);
    expect(await columns(db, 'reader_prefs'), contains('daily_goal_minutes'));
    expect(await columns(db, 'reader_prefs'), isNot(contains('language')));
    expect(await columns(db, 'books'), contains('finished_at'));
  });

  test('de v1 a la actual: no repite columnas que ya creó', () async {
    final db = await atSchema(1);
    addTearDown(db.close);
    expect(await hasTable(db, 'reader_prefs'), isFalse);

    await db.migration.onUpgrade(Migrator(db), 1, db.schemaVersion);

    expect(await columns(db, 'books'), containsAll(_allNewColumns));
    expect(await columns(db, 'reading_progress'), contains('chapter_index'));
    expect(
      await columns(db, 'reader_prefs'),
      containsAll(['columns', 'page_numbers', 'language', 'stats_view']),
    );
    for (final name in const ['bookmarks', 'collections', 'highlights']) {
      expect(await hasTable(db, name), isTrue, reason: 'falta $name');
    }
  });

  test(
    'de v21 a v22 se retira engine y se conservan las preferencias',
    () async {
      final db = await atSchema(21);
      addTearDown(db.close);
      await db.customStatement(
        'INSERT INTO reader_prefs (id, font_scale, line_height, language) '
        "VALUES (0, 1.3, 2.0, 'en')",
      );

      await db.migration.onUpgrade(Migrator(db), 21, 22);

      expect(await columns(db, 'reader_prefs'), isNot(contains('engine')));
      final row = await db
          .customSelect(
            'SELECT font_scale, line_height, language FROM reader_prefs',
          )
          .getSingle();
      expect(row.data['font_scale'], 1.3);
      expect(row.data['line_height'], 2.0);
      expect(row.data['language'], 'en');
    },
  );

  test(
    'de v20 a v21 los libros leídos hasta el final quedan terminados',
    () async {
      final db = await atSchema(20);
      addTearDown(db.close);
      for (final id in ['leido', 'a-medias', 'marcado']) {
        await db.customStatement(
          'INSERT INTO books '
          '(id, title, file_path, format, added_at, available, hidden) '
          "VALUES ('$id', '$id', '/libros/$id.epub', 'epub', 0, 1, 0)",
        );
      }
      final read = DateTime(2026, 3, 4);
      await db.saveProgress(bookId: 'leido', percent: 0.995);
      await db.customStatement(
        'UPDATE reading_progress SET updated_at = ? WHERE book_id = ?',
        [read.millisecondsSinceEpoch ~/ 1000, 'leido'],
      );
      await db.saveProgress(bookId: 'a-medias', percent: 0.5);
      await db.saveProgress(bookId: 'marcado', percent: 1);
      final marked = DateTime(2025, 1, 2);
      await db.updateBook('marcado', BooksCompanion(finishedAt: Value(marked)));

      await db.migration.onUpgrade(Migrator(db), 20, 21);

      expect((await db.findBook('leido'))?.finishedAt, read);
      expect((await db.findBook('a-medias'))?.finishedAt, isNull);
      expect((await db.findBook('marcado'))?.finishedAt, marked);
    },
  );

  test('una base ya en la versión actual no se toca', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final version = db.schemaVersion;

    await expectLater(
      db.migration.onUpgrade(Migrator(db), version, version),
      completes,
    );
    expect(await columns(db, 'books'), containsAll(_allNewColumns));
  });
}

final _allNewColumns = [for (final c in _bookColumnsSince.values) ...c];
