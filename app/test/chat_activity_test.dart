import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/data/santa_draw.dart';

import 'features_test.dart' show Fam;

/// Sesión de otra persona de la misma familia (como si usara su móvil).
Future<Session> sessionOf(Fam f, String personId) async {
  final pv = (await f.repo.watchPersons(f.s.family.id).first).firstWhere((pv) => pv.person.id == personId);
  return Session(f.s.family, pv.membership, pv.person);
}

void main() {
  test('amigo invisible: impares sí; exclusiones imposibles se detectan', () {
    // Tres personas sin exclusiones: se puede (cadena A→B→C→A).
    for (var i = 0; i < 20; i++) {
      final r = drawSecretSanta(['a', 'b', 'c'], random: Random(i))!;
      expect(r.keys.toSet(), {'a', 'b', 'c'});
      expect(r.values.toSet(), {'a', 'b', 'c'});
      for (final e in r.entries) {
        expect(e.key, isNot(e.value));
      }
    }
    // Con tres, excluir a una pareja lo hace imposible.
    expect(santaPossible(['a', 'b', 'c'], {('a', 'b')}), isFalse);
    // Con cuatro y dos parejas, se puede.
    expect(santaPossible(['a', 'b', 'c', 'd'], {('a', 'b'), ('c', 'd')}), isTrue);
    // Caso difícil que el azar no encuentra fácil: solo hay una solución.
    final many = [for (var i = 0; i < 9; i++) 'p$i'];
    final excl = <(String, String)>{
      for (var i = 0; i < 9; i++)
        for (var j = 0; j < 9; j++)
          if (j != (i + 1) % 9 && i != j && !((j + 1) % 9 == i)) (many[i], many[j]),
    };
    expect(santaPossible(many, excl), isTrue);
  });

  test('árbol: hermanos con y sin padres conocidos', () async {
    final f = await Fam.create();
    final me = f.s.person.id;
    final ana = await f.repo.addTreePerson(f.s, name: 'Ana');
    var tree = await f.repo.watchTree(f.s.family.id).first;
    await f.repo.addSibling(f.s, tree, me, ana);
    final luis = await f.repo.addTreePerson(f.s, name: 'Luis');
    tree = await f.repo.watchTree(f.s.family.id).first;
    await f.repo.addSibling(f.s, tree, ana, luis);
    tree = await f.repo.watchTree(f.s.family.id).first;
    expect(tree.siblingsOf(me).map((p) => p.name).toSet(), {'Ana', 'Luis'});

    // Si hay padres, el hermano nuevo pasa a ser hijo de esos padres.
    final mama = await f.repo.addTreePerson(f.s, name: 'Mamá');
    await f.repo.addRelationship(f.s, mama, me, 'parent');
    final eva = await f.repo.addTreePerson(f.s, name: 'Eva');
    tree = await f.repo.watchTree(f.s.family.id).first;
    await f.repo.addSibling(f.s, tree, me, eva);
    tree = await f.repo.watchTree(f.s.family.id).first;
    expect(tree.parentsOf(eva).map((p) => p.name), ['Mamá']);
    expect(tree.siblingsOf(me).map((p) => p.name).toSet(), {'Ana', 'Luis', 'Eva'});
    await f.db.close();
  });

  test('novedades: planes nuevos, cambios y quién se apunta a los míos', () async {
    final f = await Fam.create();
    final rosa = await sessionOf(f, await f.addPerson('Rosa'));
    final since = DateTime.now().subtract(const Duration(minutes: 1));

    await f.repo.createEvent(f.s, title: 'Comida', startsAt: DateTime.now().add(const Duration(days: 3)), allDay: false);
    await f.repo.createEvent(rosa, title: 'Cine', startsAt: DateTime.now().add(const Duration(days: 5)), allDay: false);
    final comida = (await f.repo.watchCalendar(f.s.family.id).first).firstWhere((c) => c.title == 'Comida').event!;
    await f.repo.setAttendance(comida.id, rosa.person.id, 'yes');
    await f.repo.updateEvent(rosa, comida.id,
        title: 'Comida en casa', notes: 'Trae postre', startsAt: comida.startsAt, allDay: false);

    final items = await f.repo.loadActivity(f.s, since);
    final texts = items.map((a) => '${a.who.name} ${a.text}').toList();
    expect(texts, contains('Rosa ha propuesto un plan: Cine'));
    expect(texts, contains('Rosa va a ir a Comida en casa'));
    expect(texts, contains('Rosa ha cambiado el plan Comida en casa'));
    // Lo mío no me lo cuenta.
    expect(texts.where((t) => t.startsWith('Daniel')), isEmpty);
    await f.db.close();
  });

  test('chat: familia siempre, grupos solo para sus miembros y sin leer', () async {
    final f = await Fam.create();
    final rosa = await sessionOf(f, await f.addPerson('Rosa'));
    final tio = await sessionOf(f, await f.addPerson('Tío Paco'));

    final mine = await f.repo.watchChats(f.s).first;
    expect(mine.single.chat.kind, 'family');

    final g = await f.repo.createGroup(f.s, title: 'Primos', emoji: '🎉', personIds: {rosa.person.id});
    await f.repo.sendMessage(rosa, f.repo.familyChatId(f.s), 'Hola a todos');
    await f.repo.sendMessage(rosa, g, 'Solo primos');
    // En la prueba todos comparten dispositivo: lo que Rosa marcó como leído
    // al enviar no cuenta para mí.
    await f.db.customStatement("DELETE FROM settings WHERE name LIKE 'chat_leido:%'");

    final chats = await f.repo.watchChats(f.s).first;
    expect(chats.map((c) => c.chat.title), ['Toda la familia', 'Primos']);
    expect(chats.map((c) => c.unread), [1, 1]);
    expect((await f.repo.watchChats(tio).first).map((c) => c.chat.title), ['Toda la familia']);

    final news = await f.repo.newChatMessages(f.s, DateTime.now().subtract(const Duration(minutes: 1)));
    expect(news.map((n) => n.$2.message.body).toSet(), {'Hola a todos', 'Solo primos'});

    await f.repo.markChatRead(g);
    expect((await f.repo.watchChats(f.s).first).map((c) => c.unread), [1, 0]);

    // Al quitar a Rosa del grupo deja de verlo.
    await f.repo.updateGroup(g, title: 'Primos', emoji: '🎉', personIds: {f.s.person.id});
    expect((await f.repo.watchChats(rosa).first).map((c) => c.chat.title), ['Toda la familia']);
    await f.db.close();
  });
}
