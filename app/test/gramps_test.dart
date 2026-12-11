import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/gramps.dart';
import 'package:red_familiar/data/repository.dart';

import 'features_test.dart' show Fam;

const _sample = '''<?xml version="1.0" encoding="UTF-8"?>
<database xmlns="http://gramps-project.org/xml/1.7.1/">
  <events>
    <event handle="_e1" id="E1"><type>Birth</type><dateval val="1934-06-27"/><place hlink="_p1"/></event>
    <event handle="_e2" id="E2"><type>Death</type><dateval val="2019-01-27"/></event>
    <event handle="_e3" id="E3"><type>Birth</type><dateval val="1680" type="about"/></event>
    <event handle="_e4" id="E4"><type>Marriage</type><dateval val="1958-05"/><place hlink="_p1"/></event>
    <event handle="_e5" id="E5"><type>Birth</type><dateval val="1960-02-03"/></event>
  </events>
  <people>
    <person handle="_a" id="I1"><gender>F</gender>
      <name type="Birth Name"><first>Rosario</first><surname>Ferrer</surname><surname prim="0">Lluch</surname></name>
      <eventref hlink="_e1" role="Primary"/><eventref hlink="_e2" role="Primary"/><noteref hlink="_n1"/></person>
    <person handle="_b" id="I2"><gender>M</gender>
      <name type="Birth Name"><first>Tomás</first><surname prefix="de">Valverde</surname></name>
      <eventref hlink="_e3" role="Primary"/></person>
    <person handle="_c" id="I3"><gender>M</gender>
      <name type="Birth Name"><first>Daniel</first><surname>Robles</surname><surname>Ferrer</surname></name>
      <eventref hlink="_e5" role="Primary"/></person>
    <person handle="_d" id="I4"><gender>M</gender>
      <name type="Birth Name"><first>Luis</first><surname>Soler</surname></name></person>
    <person handle="_e" id="I5"><gender>M</gender>
      <name type="Birth Name"><first>Luis</first><surname>Soler</surname></name></person>
  </people>
  <families>
    <family handle="_f1" id="F1"><rel type="Married"/><father hlink="_b"/><mother hlink="_a"/>
      <eventref hlink="_e4" role="Family"/><childref hlink="_c"/></family>
  </families>
  <places>
    <placeobj handle="_p1" id="P1" type="City"><pname value="Alcoy"/><placeref hlink="_p2"/></placeobj>
    <placeobj handle="_p2" id="P2" type="Country"><pname value="España"/></placeobj>
  </places>
  <notes><note handle="_n1" id="N1" type="Person Note"><text>Le encantaba coser.</text></note></notes>
</database>''';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Gramps: lee personas, fechas, lugares, notas y familias (también en gzip)', () {
    final g = parseGramps(grampsText(gzip.encode(utf8.encode(_sample))));
    final v = g.persons['_a']!;
    expect(v.name, 'Rosario Ferrer Lluch');
    expect(v.gender, 'F');
    expect(v.birth, DateTime(1934, 6, 27));
    expect(v.deceased, isTrue);
    expect(v.notes, ['Le encantaba coser.']);
    expect(v.facts.first.place, 'Alcoy, España');
    expect(v.facts.first.dateText, '27 jun 1934');
    final gab = g.persons['_b']!;
    expect(gab.name, 'Tomás de Valverde');
    expect(gab.facts.single.dateText, 'hacia 1680');
    expect(gab.birth, isNull, reason: 'una fecha aproximada no inventa cumpleaños');
    expect(g.families.single.facts.single.dateText, 'may 1958');
    expect(g.families.single.children, ['_c']);
  });

  test('Gramps: importar solo añade; completa a quien ya está sin cambiar sus datos', () async {
    final f = await Fam.create(); // «Daniel», sin apellidos
    await (f.db.update(
      f.db.persons,
    )..where((t) => t.id.equals(f.s.person.id))).write(const PersonsCompanion(name: Value('Daniel Robles')));
    final rosario = await f.addPerson('Rosario Ferrer');
    await (f.db.update(
      f.db.persons,
    )..where((t) => t.id.equals(rosario))).write(const PersonsCompanion(notes: Value('Lo que ya había')));
    final pepe = await f.addPerson('Luis Soler');
    final before = (await f.db.select(f.db.persons).get()).length;

    final g = parseGramps(_sample);
    final r = await f.repo.importGramps(f.s, g);
    expect(r.matched, 2, reason: 'Daniel y Rosario ya estaban');
    expect(r.created, 3, reason: 'Tomás y los dos Luis Soler (repetidos en el archivo, no se adivina)');

    final all = await f.db.select(f.db.persons).get();
    expect(all.length, before + 3, reason: 'nadie se borra');
    final v = all.firstWhere((p) => p.id == rosario);
    expect(v.name, 'Rosario Ferrer', reason: 'el nombre de la app no se cambia');
    expect(v.notes, 'Lo que ya había', reason: 'lo que ya había no se pisa');
    expect(v.birthDate, DateTime(1934, 6, 27));
    expect(v.deceased, isTrue);
    expect(v.gender, 'F');
    expect(all.firstWhere((p) => p.id == pepe).grampsRef, isNull);
    final me = all.firstWhere((p) => p.id == f.s.person.id);
    expect(me.birthDate, DateTime(1960, 2, 3));

    final facts = await f.repo.watchFacts(rosario).first;
    expect(facts.map((x) => x.kind), containsAll(['birth', 'death', 'marriage']));
    final tree = await f.repo.watchTree(f.s.family.id).first;
    expect(tree.parentsOf(f.s.person.id).length, 2);

    // Volver a importar no duplica nada.
    final again = await f.repo.importGramps(f.s, g);
    expect(again.created, 0);
    expect(again.matched, 5);
    expect(again.facts, 0);
    expect((await f.db.select(f.db.persons).get()).length, before + 3);
    await f.close();
  });

  test('Soy yo: la ficha importada se une a la mía sin perder nada y reimportar no duplica', () async {
    final f = await Fam.create(); // «Daniel», sin apellidos: el importador no le reconoce
    final g = parseGramps(_sample);
    final r = await f.repo.importGramps(f.s, g);
    expect(r.matched, 0);
    var tree = await f.repo.watchTree(f.s.family.id).first;
    final dup = tree.persons.values.firstWhere((p) => p.name == 'Daniel Robles Ferrer');
    expect(tree.parentsOf(f.s.person.id), isEmpty);

    // Otro miembro (no admin) reclama una ficha: queda pendiente.
    final ana = await f.addPerson('Ana');
    final anaP = await (f.db.select(f.db.persons)..where((t) => t.id.equals(ana))).getSingle();
    final anaM = await (f.db.select(f.db.memberships)..where((t) => t.personId.equals(ana))).getSingle();
    final anaS = Session(f.s.family, anaM, anaP);
    final luis = tree.persons.values.firstWhere((p) => p.name == 'Tomás de Valverde');
    expect(await f.repo.claimPerson(anaS, luis.id), isFalse);
    expect((await f.repo.watchPendingClaims(f.s.family.id).first).single.claimantId, ana);
    final act = await f.repo.loadActivity(f.s, DateTime(2000));
    expect(act.where((a) => a.kind == ActivityKind.claim), hasLength(1), reason: 'el admin lo ve en Novedades');
    // El admin lo rechaza: no se une nada.
    await f.repo.decideClaim(f.s, (await f.repo.watchPendingClaims(f.s.family.id).first).single, approve: false);
    expect(await f.repo.watchPendingClaims(f.s.family.id).first, isEmpty);
    expect((await f.repo.watchTree(f.s.family.id).first).persons.containsKey(luis.id), isTrue);

    // Yo (admin) digo «Soy yo» sobre mi ficha repetida: se une al momento.
    expect(await f.repo.claimPerson(f.s, dup.id), isTrue);
    tree = await f.repo.watchTree(f.s.family.id).first;
    expect(tree.persons.containsKey(dup.id), isFalse, reason: 'la repetida sale del árbol');
    expect(tree.parentsOf(f.s.person.id).map((p) => p.name).toSet(), {'Tomás de Valverde', 'Rosario Ferrer Lluch'});
    final me = await (f.db.select(f.db.persons)..where((t) => t.id.equals(f.s.person.id))).getSingle();
    expect(me.name, 'Daniel', reason: 'lo mío no cambia');
    expect(me.birthDate, DateTime(1960, 2, 3));
    expect(me.gender, 'M');
    expect(me.grampsRef, '_c');
    expect((await f.repo.watchFacts(f.s.person.id).first).map((x) => x.kind), contains('birth'));
    expect(
      await (f.db.select(f.db.persons)..where((t) => t.id.equals(dup.id))).getSingleOrNull(),
      isNotNull,
      reason: 'la fila no se borra',
    );

    // Reimportar ya me reconoce: ni personas ni hechos nuevos.
    final before = (await f.db.select(f.db.persons).get()).length;
    final again = await f.repo.importGramps(f.s, g);
    expect(again.created, 0);
    expect(again.facts, 0);
    expect((await f.db.select(f.db.persons).get()).length, before);
    await f.close();
  });

  test('Unir dos fichas repetidas: quitan parentescos duplicados', () async {
    final f = await Fam.create();
    final a = await f.repo.addTreePerson(f.s, name: 'Luis Soler');
    final b = await f.repo.addTreePerson(f.s, name: 'Luis Soler Pla');
    await f.repo.addRelationship(f.s, a, f.s.person.id, 'parent');
    await f.repo.addRelationship(f.s, b, f.s.person.id, 'parent');
    await f.repo.mergePersons(f.s, keepId: a, goneId: b);
    final tree = await f.repo.watchTree(f.s.family.id).first;
    expect(tree.parentsOf(f.s.person.id).map((p) => p.id), [a]);
    expect(tree.relationships.where((r) => r.personB == f.s.person.id), hasLength(1));
    await f.close();
  });

  test('Unir una ficha de la familia sin cuenta con la del árbol: sigue en la familia', () async {
    final f = await Fam.create();
    final arbol = await f.repo.addTreePerson(f.s, name: 'Lucía Robles Pla');
    final familia = await f.addPerson('Lucía Robles');
    await f.repo.mergePersons(f.s, keepId: arbol, goneId: familia);
    final persons = await f.repo.watchPersons(f.s.family.id).first;
    expect(persons.map((pv) => pv.person.id), contains(arbol), reason: 'tiene que seguir en la lista de la familia');
    expect(persons.map((pv) => pv.person.id), isNot(contains(familia)));
    await f.close();
  });

  // Un árbol real, solo en tu PC: FAMILINK_GRAMPS=ruta\al\archivo.gramps
  final path = Platform.environment['FAMILINK_GRAMPS'];
  final real = File(path ?? '');
  test(
    'Gramps: un árbol real completo (si se indica en FAMILINK_GRAMPS)',
    () async {
      final g = parseGramps(grampsText(await real.readAsBytes()));
      expect(g.persons.values.where((p) => p.name.isEmpty), isEmpty);
      final f = await Fam.create();
      final r = await f.repo.importGramps(f.s, g);
      expect(r.created + r.matched, g.persons.length);
      final again = await f.repo.importGramps(f.s, g);
      expect(again.created, 0);
      expect(again.facts, 0);
      // ignore: avoid_print
      print('Árbol real: ${r.created} nuevas, ${r.matched} ya estaban, ${r.links} parentescos, ${r.facts} hechos');
      await f.close();
    },
    skip: path != null && real.existsSync()
        ? false
        : 'Sin FAMILINK_GRAMPS: el árbol de la familia no va en el repositorio',
  );
}
