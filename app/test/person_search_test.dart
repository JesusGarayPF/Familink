import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'dart:io';

import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/sync/sync_store.dart';
import 'package:red_familiar/ui/common.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('buscar sin mayúsculas ni acentos, por nombre o apodo y en cualquier orden', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final tmp = await Directory.systemTemp.createTemp('buscar');
    final files = FileStore(p.join(tmp.path, 'archivo'));
    final repo = AppRepository(db, files, SyncStore(db, files));
    await repo.createFamily(familyName: 'Robles', personName: 'Daniel');
    final s = (await repo.watchSession().first)!;
    await repo.addPerson(s, name: 'José Ángel Robles Muñoz', nickname: 'Pepe');
    final jose = (await db.select(db.persons).get()).firstWhere((x) => x.name.startsWith('José'));

    expect(searchKey('José Ángel'), 'jose angel');
    expect(searchKey('Muñoz'), 'muñoz');
    for (final q in ['', 'jose', 'JOSÉ', 'angel', 'robles jose', 'pepe', 'muñoz']) {
      expect(personMatches(jose, q), isTrue, reason: q);
    }
    for (final q in ['maria', 'munoz', 'jose maria']) {
      expect(personMatches(jose, q), isFalse, reason: q);
    }
    await db.close();
  });
}
