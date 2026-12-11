import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/data/database.dart';

import 'chat_activity_test.dart' show sessionOf;
import 'features_test.dart' show Fam;

/// Le da cuenta en la app (como al entrar con una invitación).
Future<void> withAccount(Fam f, String personId) => f.db
    .into(f.db.users)
    .insert(UsersCompanion.insert(id: 'u-$personId', personId: personId, createdAt: DateTime.now()));

void main() {
  test('Ticks: enviado, entregado a todos y visto por todos', () async {
    final f = await Fam.create();
    final r = f.repo;
    final ana = await sessionOf(f, await f.addPerson('Ana'));
    final luis = await sessionOf(f, await f.addPerson('Luis'));
    await withAccount(f, ana.person.id);
    await withAccount(f, luis.person.id);
    // Un niño sin móvil en el grupo: no cuenta para los ticks.
    final nino = await f.addPerson('Pablo');
    final g = await r.createGroup(f.s, title: 'Primos', emoji: '🎉', personIds: {ana.person.id, luis.person.id, nino});
    // La base de datos guarda segundos: el mensaje, un segundo antes.
    await r.sendMessage(f.s, g, 'Hola');
    Future<int> ticks() async {
      final d = await r.watchChat(f.s, g).first;
      return d!.ticksFor(d.lines.last.message);
    }

    expect(await ticks(), 1);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    await r.markChatsDelivered(ana);
    expect(await ticks(), 1, reason: 'falta que le llegue a Luis');
    await r.markChatsDelivered(luis);
    expect(await ticks(), 2);
    await r.markChatRead(g, s: ana);
    expect(await ticks(), 2, reason: 'Luis aún no lo ha visto');
    await r.markChatRead(g, s: luis);
    expect(await ticks(), 3);
    await f.close();
  });

  test('Ticks en el chat de la familia: no esperan a fichas sin cuenta ni a las del árbol', () async {
    final f = await Fam.create();
    final r = f.repo;
    final ana = await sessionOf(f, await f.addPerson('Ana'));
    await withAccount(f, ana.person.id);
    await f.addPerson('Abuela Carmen'); // sin cuenta
    await r.addTreePerson(f.s, name: 'Tatarabuelo Robles'); // solo en el árbol
    await r.watchChats(f.s).first; // crea el chat de la familia
    final fam = r.familyChatId(f.s);
    await r.sendMessage(f.s, fam, 'Hola a todos');
    Future<int> ticks() async {
      final d = await r.watchChat(f.s, fam).first;
      return d!.ticksFor(d.lines.last.message);
    }

    expect(await ticks(), 1);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    await r.markChatsDelivered(ana);
    expect(await ticks(), 2);
    await r.markChatRead(fam, s: ana);
    expect(await ticks(), 3);
    await f.close();
  });

  test('Reenviar un mensaje lo copia a otra conversación marcado como reenviado', () async {
    final f = await Fam.create();
    final r = f.repo;
    final ana = await sessionOf(f, await f.addPerson('Ana'));
    final g = await r.createGroup(f.s, title: 'Primos', emoji: '🎉', personIds: {ana.person.id});
    await r.sendMessage(ana, g, 'La receta de la abuela');
    final original = (await r.watchChat(f.s, g).first)!.lines.single.message;
    await r.watchChats(f.s).first; // crea el chat de la familia
    await r.forwardMessage(f.s, original.id, {r.familyChatId(f.s)});
    final family = (await r.watchChat(f.s, r.familyChatId(f.s)).first)!.lines.single;
    expect(family.message.body, 'La receta de la abuela');
    expect(family.message.forwarded, isTrue);
    expect(family.message.authorMembershipId, f.s.membership.id);
    await f.close();
  });

  test('Reenviar varios mensajes a la vez llegan en su orden', () async {
    final f = await Fam.create();
    final r = f.repo;
    final ana = await sessionOf(f, await f.addPerson('Ana'));
    final g = await r.createGroup(f.s, title: 'Primos', emoji: '🎉', personIds: {ana.person.id});
    for (final t in ['Uno', 'Dos', 'Tres']) {
      await r.sendMessage(ana, g, t);
      await Future<void>.delayed(const Duration(milliseconds: 1100));
    }
    final ids = [for (final l in (await r.watchChat(f.s, g).first)!.lines) l.message.id];
    await r.watchChats(f.s).first;
    final fam = r.familyChatId(f.s);
    await r.forwardMessages(f.s, ids, {fam});
    final got = (await r.watchChat(f.s, fam).first)!.lines;
    expect([for (final l in got) l.message.body], ['Uno', 'Dos', 'Tres']);
    expect(got.every((l) => l.message.forwarded), isTrue);
    await f.close();
  });

  test('Editar un mensaje propio y fijar uno arriba de la conversación', () async {
    final f = await Fam.create();
    final r = f.repo;
    await r.watchChats(f.s).first;
    final fam = r.familyChatId(f.s);
    await r.sendMessage(f.s, fam, 'Comemos a las dos');
    await r.sendMessage(f.s, fam, 'Traed postre');
    final first = (await r.watchChat(f.s, fam).first)!.lines.first.message;
    await r.editMessage(f.s, first.id, 'Comemos a las tres');
    await r.pinMessage(fam, first.id);
    var d = (await r.watchChat(f.s, fam).first)!;
    expect(d.lines.first.message.body, 'Comemos a las tres');
    expect(d.lines.first.message.editedAt, isNotNull);
    expect(d.pinned?.message.id, first.id);
    // Solo se ve en la ventana de los últimos mensajes si cabe: el fijado sale igual.
    d = (await r.watchChat(f.s, fam, limit: 1).first)!;
    expect(d.lines.single.message.body, 'Traed postre');
    expect(d.pinned?.message.body, 'Comemos a las tres');
    await r.pinMessage(fam, null);
    expect((await r.watchChat(f.s, fam).first)!.pinned, isNull);
    await f.close();
  });
}
