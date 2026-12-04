// Arreglos de la ronda de pruebas del 4 de diciembre.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/notify/notifier.dart';

import 'features_test.dart' show Fam;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('un plan que ya pasó deja de estar en «Próximamente»', () async {
    final f = await Fam.create();
    final now = DateTime.now();
    await f.repo.createEvent(f.s, title: 'Ya pasó', startsAt: now.subtract(const Duration(hours: 2)), allDay: false);
    await f.repo.createEvent(f.s, title: 'Empieza ahora', startsAt: now.subtract(const Duration(minutes: 10)), allDay: false);
    await f.repo.createEvent(f.s, title: 'Luego', startsAt: now.add(const Duration(hours: 3)), allDay: false);
    final titles = (await f.repo.watchCalendar(f.s.family.id).first).map((c) => c.title).toList();
    expect(titles, containsAll(['Empieza ahora', 'Luego']));
    expect(titles, isNot(contains('Ya pasó')));
    await f.close();
  });

  test('los avisos son de cada persona y un admin puede cambiar los de otro', () async {
    final f = await Fam.create();
    final ana = await f.addPerson('Ana');
    final alerts = AlertService(f.repo.sync);
    expect((await alerts.prefs(ana)).plans, isTrue);
    expect((await alerts.prefs(ana)).posts, isFalse);

    await alerts.setPref(ana, 'notif_plans', false);
    await alerts.setPref(ana, 'notif_posts', true);
    final a = await alerts.prefs(ana);
    expect([a.plans, a.posts], [false, true]);
    // Lo de Ana no toca a los demás.
    final me = await alerts.prefs(f.s.person.id);
    expect([me.plans, me.posts], [true, false]);
    // Se sincroniza (no es un ajuste local del dispositivo).
    final pending = await f.db.customSelect("SELECT 1 FROM sync_pending WHERE tbl = 'person_settings'").get();
    expect(pending, isNotEmpty);
    await f.close();
  });

  test('un admin quita a alguien: sale de Familia; si está en el árbol, sigue en él', () async {
    final f = await Fam.create();
    final ana = await f.addPerson('Ana');
    final luis = await f.addPerson('Luis');
    await f.repo.addRelationship(f.s, f.s.person.id, luis, 'parent');
    Future<List<String>> names() async =>
        (await f.repo.watchPersons(f.s.family.id).first).map((pv) => pv.person.name).toList();
    Future<dynamic> view(String id) async =>
        (await f.repo.watchPersons(f.s.family.id).first).firstWhere((pv) => pv.person.id == id);

    await f.repo.removeFromFamily(f.s, await view(ana));
    await f.repo.removeFromFamily(f.s, await view(luis));
    expect(await names(), isNot(anyOf(contains('Ana'), contains('Luis'))));
    // Luis sigue en el árbol (es hijo); Ana no estaba en él.
    final tree = await f.repo.watchTree(f.s.family.id).first;
    expect(tree.childrenOf(f.s.person.id).map((p) => p.name), ['Luis']);
    // Nadie puede quitarse a sí mismo por aquí.
    await f.repo.removeFromFamily(f.s, await view(f.s.person.id));
    expect(await names(), contains(f.s.person.name));
    await f.close();
  });

  test('añadir a alguien al árbol no le crea cuenta en la familia de la app', () async {
    final f = await Fam.create();
    final abuelo = await f.repo.addTreePerson(f.s, name: 'Abuelo Pepe');
    final inApp = (await f.repo.watchPersons(f.s.family.id).first).map((pv) => pv.person.id);
    expect(inApp, isNot(contains(abuelo)));
    await f.repo.setTreeOnly(abuelo, false);
    final after = (await f.repo.watchPersons(f.s.family.id).first).map((pv) => pv.person.id);
    expect(after, contains(abuelo));
    await f.close();
  });
}
