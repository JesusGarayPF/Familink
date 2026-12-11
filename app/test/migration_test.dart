import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/data/database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

/// Base de datos como la dejaba una versión anterior: se crea la actual y se
/// le quita lo nuevo.
Future<File> oldDatabase(Directory dir, {required int version, bool partial = false}) async {
  final file = File('${dir.path}/familia.sqlite');
  final db = AppDatabase(NativeDatabase(file));
  await db.customSelect('SELECT 1').get();
  await db.close();
  final s = raw.sqlite3.open(file.path);
  for (final t in ['comment_reactions', 'stickers', 'wall_shares', 'person_locations']) {
    s.execute('DROP TABLE $t');
  }
  s.execute('ALTER TABLE comments DROP COLUMN audio_path');
  s.execute('ALTER TABLE comments DROP COLUMN audio_seconds');
  if (!partial) {
    s.execute('DROP TABLE event_date_options');
    s.execute('DROP TABLE event_date_votes');
    s.execute('ALTER TABLE families DROP COLUMN questions_per_week');
    for (final c in ['previous_starts_at', 'previous_location', 'cancel_note', 'date_open']) {
      s.execute('ALTER TABLE events DROP COLUMN $c');
    }
  }
  s.execute('PRAGMA user_version = $version');
  s.close();
  return file;
}

AppDatabase open(File f) =>
    AppDatabase(NativeDatabase.createInBackground(f, setup: (db) => db.execute('PRAGMA busy_timeout = 15000')));

Future<void> expectComplete(AppDatabase db) async {
  final tables = (await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get())
      .map((r) => r.read<String>('name'))
      .toSet();
  for (final t in db.allTables) {
    expect(tables, contains(t.actualTableName));
    final cols = (await db.customSelect('PRAGMA table_info(${t.actualTableName})').get())
        .map((r) => r.read<String>('name'))
        .toSet();
    for (final c in t.$columns) {
      expect(cols, contains(c.name), reason: '${t.actualTableName}.${c.name}');
    }
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('desde v14, con la app y la tarea de fondo abriendo a la vez', () async {
    final dir = await Directory.systemTemp.createTemp('migracion');
    final file = await oldDatabase(dir, version: 14);
    final a = open(file), b = open(file);
    await Future.wait([
      a.customSelect('SELECT count(*) FROM posts').get(),
      b.customSelect('SELECT count(*) FROM posts').get(),
    ]);
    await expectComplete(a);
    await a.close();
    await b.close();
    await dir.delete(recursive: true);
  });

  test('una v15 a medias (compilación de prueba) se completa', () async {
    final dir = await Directory.systemTemp.createTemp('migracion');
    final file = await oldDatabase(dir, version: 15, partial: true);
    final db = open(file);
    await expectComplete(db);
    final v = await db.customSelect('PRAGMA user_version').getSingle();
    expect(v.data.values.single, 21);
    await db.close();
    await dir.delete(recursive: true);
  });

  test('v14 con la columna ya añadida por un intento anterior (el móvil que no abría)', () async {
    final dir = await Directory.systemTemp.createTemp('migracion');
    final file = await oldDatabase(dir, version: 14);
    final s = raw.sqlite3.open(file.path);
    s.execute('ALTER TABLE families ADD COLUMN questions_per_week INTEGER NOT NULL DEFAULT 1');
    s.close();
    final db = open(file);
    await expectComplete(db);
    await db.close();
    await dir.delete(recursive: true);
  });
}
