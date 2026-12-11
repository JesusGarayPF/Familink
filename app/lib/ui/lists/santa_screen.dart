import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../../data/santa_draw.dart';
import '../common.dart';
import 'list_screen.dart';

const santaGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF9E3A32), Color(0xFF3F6B4E)],
);

/// Crear un amigo invisible nuevo; con [event], dentro de ese plan y con su
/// fecha como día del intercambio.
Future<void> createSanta(BuildContext context, WidgetRef ref, {FamilyEvent? event}) async {
  final title = TextEditingController(text: 'Amigo invisible ${DateTime.now().year}');
  final budget = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => TextDiscardGuard(
      controllers: [title, budget],
      child: AlertDialog(
        title: const Text('Organizar un amigo invisible'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: budget,
              decoration: const InputDecoration(labelText: 'Presupuesto (opcional)', hintText: 'Unos 20 €'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Crear')),
        ],
      ),
    ),
  );
  if (ok != true || title.text.trim().isEmpty) return;
  final s = ref.read(sessionProvider).requireValue!;
  final id = await ref
      .read(repoProvider)
      .createSanta(
        s,
        title: title.text.trim(),
        budget: budget.text.trim().isEmpty ? null : budget.text.trim(),
        exchangeDate: event?.startsAt,
        eventId: event?.id,
      );
  // Por defecto participan todos los que están vivos.
  for (final pv in ref.read(personsProvider).value ?? const <PersonView>[]) {
    if (!pv.person.deceased) await ref.read(repoProvider).setSantaParticipant(id, pv.person.id, true);
  }
  if (context.mounted) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => SantaScreen(drawId: id)));
  }
}

/// Tarjeta de un amigo invisible (en su plan y en la pantalla de Listas).
class SantaCard extends StatelessWidget {
  const SantaCard(this.view, {super.key, this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 5)});
  final SantaView view;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final d = view.draw;
    return Padding(
      padding: padding,
      child: Material(
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(gradient: santaGradient),
          child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SantaScreen(drawId: d.id))),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.redeem, color: Colors.white, size: 36),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.title,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          [
                            '${view.participants.length} participantes',
                            if (d.budget != null) d.budget!,
                            view.drawn ? 'sorteo hecho' : 'sin sortear',
                          ].join(' · '),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white70),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SantaScreen extends ConsumerWidget {
  const SantaScreen({super.key, required this.drawId});
  final String drawId;

  Future<void> _addExclusion(BuildContext context, WidgetRef ref, SantaView v) async {
    String? a, b;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('No pueden tocarse entre sí'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Por ejemplo, una pareja que ya se hace regalos.'),
              const SizedBox(height: 12),
              for (final (label, value, set) in [
                ('Primera persona', a, (String? x) => setState(() => a = x)),
                ('Segunda persona', b, (String? x) => setState(() => b = x)),
              ]) ...[
                Text(label),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final p in v.participants)
                      ChoiceChip(label: Text(displayName(p)), selected: value == p.id, onSelected: (_) => set(p.id)),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            FilledButton(
              onPressed: a != null && b != null && a != b ? () => Navigator.pop(context, true) : null,
              child: const Text('Añadir'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    // Se comprueba antes de guardar: con pocas personas, una exclusión de
    // más deja a alguien sin nadie a quien regalar.
    if (!santaPossible([for (final p in v.participants) p.id], {...v.exclusions, (a!, b!)})) {
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Así no se podría sortear'),
          content: Text(
            v.participants.length <= 3
                ? 'Con ${v.participants.length} personas, si estas dos no pueden tocarse, alguien acabaría '
                      'regalándose a sí mismo. Añade más participantes o quita otra exclusión.'
                : 'Con las exclusiones que ya hay, esta dejaría a alguien sin nadie a quien regalar. '
                      'Quita alguna antes o añade más participantes.',
          ),
          actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Entendido'))],
        ),
      );
      return;
    }
    await ref.read(repoProvider).addSantaExclusion(drawId, a!, b!);
  }

  Future<void> _draw(BuildContext context, WidgetRef ref, SantaView v) async {
    final s = ref.read(sessionProvider).requireValue!;
    if (v.drawn) {
      final ok = await confirmAction(
        context,
        title: '¿Repetir el sorteo?',
        message: 'A cada persona le puede tocar alguien distinto. Avisa a la familia.',
        action: 'Repetir',
      );
      if (!ok) return;
    }
    final done = await ref.read(repoProvider).runSantaDraw(s, drawId);
    if (!context.mounted) return;
    showMessage(
      context,
      done
          ? '¡Sorteo hecho! Cada uno verá a quién le toca.'
          : 'Con esas parejas excluidas no hay forma de sortear. Quita alguna.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final persons = ref.watch(personsProvider).value ?? const <PersonView>[];
    final lists = ref.watch(listsProvider).value ?? const <ListSummary>[];
    final t = Theme.of(context).textTheme;

    return ref.watch(santaProvider(drawId)).ui((v) {
      if (v == null) return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
      final d = v.draw;
      final organizer = d.createdByMembershipId == session.membership.id || session.isAdmin;
      final myReceiver = v.receiverOf(session.person.id);
      final names = {for (final p in v.participants) p.id: displayName(p)};
      // Personas sin cuenta de las que soy tutor (o admin): les enseño lo suyo.
      final helped = persons.where(
        (pv) =>
            !pv.hasAccount &&
            v.participants.any((p) => p.id == pv.person.id) &&
            (session.isAdmin || pv.guardianIds.contains(session.person.id)),
      );

      return Scaffold(
        appBar: AppBar(
          title: Text(d.title),
          actions: [
            if (organizer)
              IconButton(
                tooltip: 'Borrar',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final ok = await confirmAction(
                    context,
                    title: '¿Borrar el amigo invisible?',
                    message: 'Se borra para todos.',
                  );
                  if (!ok) return;
                  await ref.read(repoProvider).deleteSanta(session, drawId);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (d.budget != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('Presupuesto: ${d.budget}', style: t.titleMedium),
              ),
            if (v.drawn && myReceiver != null) ...[
              _Reveal(receiver: myReceiver),
              const SizedBox(height: 8),
              Builder(
                builder: (context) {
                  final wishes = lists.where((l) => l.isWishes && l.list.ownerPersonId == myReceiver.id).firstOrNull;
                  if (wishes == null)
                    return Text('${displayName(myReceiver)} aún no tiene lista de deseos.', style: t.bodyMedium);
                  return OutlinedButton.icon(
                    icon: const Icon(Icons.card_giftcard),
                    label: Text('Ver la lista de deseos de ${displayName(myReceiver)}'),
                    onPressed: () =>
                        Navigator.push(context, MaterialPageRoute(builder: (_) => ListScreen(listId: wishes.list.id))),
                  );
                },
              ),
              const SizedBox(height: 16),
            ] else if (v.drawn)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('El sorteo ya está hecho, pero tú no participas en este.'),
                ),
              ),
            if (v.drawn && helped.isNotEmpty) ...[
              const SectionTitle('Para quien no tiene la app'),
              for (final pv in helped)
                ListTile(
                  leading: PersonAvatar(pv.person),
                  title: Text(displayName(pv.person)),
                  trailing: TextButton(
                    child: const Text('Ver a quién le toca'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: Text('A ${displayName(pv.person)} le toca…'),
                        content: Text(
                          names[v.assignments[pv.person.id]] ?? '—',
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                        ),
                        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cerrar'))],
                      ),
                    ),
                  ),
                ),
            ],
            const SectionTitle('Participantes'),
            if (!organizer || v.drawn)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in v.participants)
                    Chip(avatar: PersonAvatar(p, radius: 12), label: Text(displayName(p))),
                ],
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final pv in persons.where((p) => !p.person.deceased))
                    FilterChip(
                      avatar: PersonAvatar(pv.person, radius: 12),
                      label: Text(displayName(pv.person)),
                      selected: v.participants.any((p) => p.id == pv.person.id),
                      onSelected: (on) => ref.read(repoProvider).setSantaParticipant(drawId, pv.person.id, on),
                    ),
                ],
              ),
            if (organizer && !v.drawn) ...[
              SectionTitle(
                'Parejas que no pueden tocarse',
                trailing: TextButton.icon(
                  onPressed: v.participants.length >= 2 ? () => _addExclusion(context, ref, v) : null,
                  icon: const Icon(Icons.add),
                  label: const Text('Añadir'),
                ),
              ),
              if (v.exclusions.isEmpty) const Text('Ninguna.'),
              // Al quitar participantes, las exclusiones que ya había pueden
              // dejar el sorteo sin solución: se avisa antes de intentarlo.
              if (v.participants.length >= 2 && !santaPossible([for (final p in v.participants) p.id], v.exclusions))
                Card(
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: const ListTile(
                    leading: Icon(Icons.warning_amber),
                    title: Text('Con estas exclusiones no hay forma de sortear. Quita alguna o añade más personas.'),
                  ),
                ),
              for (final (a, b) in v.exclusions)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.block),
                  title: Text('${names[a] ?? '?'} y ${names[b] ?? '?'}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => ref.read(repoProvider).removeSantaExclusion(drawId, a, b),
                  ),
                ),
            ],
            const SizedBox(height: 24),
            if (organizer)
              FilledButton.icon(
                icon: const Icon(Icons.shuffle),
                label: Text(v.drawn ? 'Repetir el sorteo' : 'Hacer el sorteo'),
                onPressed: v.participants.length >= 3 ? () => _draw(context, ref, v) : null,
              ),
            if (organizer && v.participants.length < 3)
              const Padding(padding: EdgeInsets.only(top: 8), child: Text('Hacen falta al menos 3 participantes.')),
            const SizedBox(height: 16),
            Text('Cada persona solo ve a quién le toca a ella. Nadie más, ni quien organiza.', style: t.bodySmall),
          ],
        ),
      );
    });
  }
}

/// «Te ha tocado regalar a…»: se destapa con un toque, girando la tarjeta.
class _Reveal extends StatefulWidget {
  const _Reveal({required this.receiver});
  final Person receiver;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _shown = !_shown),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 600),
        transitionBuilder: (child, anim) => AnimatedBuilder(
          animation: anim,
          child: child,
          builder: (_, c) {
            final angle = (1 - anim.value) * pi / 2;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              child: c,
            );
          },
        ),
        child: Container(
          key: ValueKey(_shown),
          constraints: const BoxConstraints(minHeight: 190),
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: _shown ? personGradient(widget.receiver) : santaGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 5))],
          ),
          alignment: Alignment.center,
          child: _shown
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Te ha tocado regalar a', style: TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: PersonAvatar(widget.receiver, radius: 34),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      displayName(widget.receiver),
                      style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                  ],
                )
              : const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.redeem, color: Colors.white, size: 56),
                    SizedBox(height: 10),
                    Text(
                      'Toca para descubrir a quién le regalas',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    Text('Que no te vea nadie 🤫', style: TextStyle(color: Colors.white70)),
                  ],
                ),
        ),
      ),
    );
  }
}
