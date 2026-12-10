import 'package:flutter_test/flutter_test.dart';


import 'chat_activity_test.dart' show sessionOf;
import 'features_test.dart' show Fam;

void main() {
  test('Ticks: enviado, entregado a todos y visto por todos', () async {
    final f = await Fam.create();
    final r = f.repo;
    final ana = await sessionOf(f, await f.addPerson('Ana'));
    final luis = await sessionOf(f, await f.addPerson('Luis'));
    final g = await r.createGroup(f.s, title: 'Primos', emoji: '🎉', personIds: {ana.person.id, luis.person.id});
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
}
