import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/repository.dart';

import 'features_test.dart' show Fam;

void main() {
  test('Nombres de parentesco según el género', () {
    expect(kinshipName('Tío', 'F'), 'Tía');
    expect(kinshipName('Tío', 'M'), 'Tío');
    expect(kinshipName('Primo', null), 'Primo o prima');
    expect(kinshipName('Pareja', null), 'Pareja');
    expect(kinshipName('Abuelo', 'F'), 'Abuela');
  });

  test('Árbol: tíos (con sus parejas) y primos, sin repetir padres ni hermanos', () async {
    final f = await Fam.create();
    final r = f.repo, s = f.s, me = s.person.id;
    Future<String> add(String name, [String? g]) async {
      final id = await r.addTreePerson(s, name: name);
      await (r.db.update(r.db.persons)..where((t) => t.id.equals(id))).write(PersonsCompanion(gender: Value(g)));
      return id;
    }

    final madre = await add('Madre', 'F'), abuela = await add('Abuela', 'F');
    final tia = await add('Tía', 'F'), tioPolitico = await add('Tío político', 'M');
    final prima = await add('Prima', 'F'), hermano = await add('Hermano', 'M');
    await r.addRelationship(s, madre, me, 'parent');
    await r.addRelationship(s, madre, hermano, 'parent');
    await r.addRelationship(s, abuela, madre, 'parent');
    await r.addRelationship(s, abuela, tia, 'parent');
    await r.addRelationship(s, tia, tioPolitico, 'partner');
    await r.addRelationship(s, tia, prima, 'parent');

    final tree = await r.watchTree(s.family.id).first;
    expect({for (final p in tree.auntsUnclesOf(me)) p.name}, {'Tía', 'Tío político'});
    expect({for (final p in tree.cousinsOf(me)) p.name}, {'Prima'});
    expect({for (final p in tree.siblingsOf(me)) p.name}, {'Hermano'});
    expect(kinshipName('Tío', tree.persons[tia]!.gender), 'Tía');
    await f.close();
  });
}
