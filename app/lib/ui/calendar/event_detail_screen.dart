import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/database.dart';
import '../../data/repository.dart';
import '../../notify/planner.dart';
import '../common.dart';
import '../components.dart';
import '../lists/lists_screen.dart';
import '../lists/santa_screen.dart';
import '../share_text.dart';
import 'event_form_screen.dart';

const _labels = {'yes': 'Voy', 'maybe': 'Quizá', 'no': 'No voy'};

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({super.key, required this.eventId});
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final persons = ref.watch(personsProvider).value ?? const [];
    final t = Theme.of(context).textTheme;

    return ref.watch(eventProvider(eventId)).ui((detail) {
      if (detail == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyState(icon: Icons.event_busy, title: 'Ya no está', message: 'Este plan se ha borrado.'),
        );
      }
      final e = detail.event;
      final canDelete = e.createdByMembershipId == session.membership.id || session.isAdmin;
      // Un plan terminado ya no se cambia: solo se puede borrar.
      final ended = planEnded(e);
      final canEdit = canDelete && !ended;
      final invitees = inviteesOf(e);
      final cancelled = e.cancelledAt != null;
      final living = persons
          .where((p) => !p.person.deceased && (invitees == null || invitees.contains(p.person.id)))
          .toList();

      return Scaffold(
        appBar: AppBar(
          title: const Text('Plan'),
          actions: [
            if (canEdit)
              IconButton(
                tooltip: 'Cambiar el plan',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventFormScreen(event: e))),
              ),
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Compartir por WhatsApp u otra app',
                icon: const Icon(Icons.share_outlined),
                onPressed: () => shareOutside(context, ref, eventShareText(e)),
              ),
            ),
            if (canDelete)
              PopupMenuButton<String>(
                tooltip: 'Más opciones',
                onSelected: (v) async {
                  final repo = ref.read(repoProvider);
                  switch (v) {
                    case 'cancel':
                      final note = await _askCancel(context);
                      if (note != null) await repo.setEventCancelled(session, eventId, true, note: note);
                    case 'restore':
                      await repo.setEventCancelled(session, eventId, false);
                    case 'delete':
                      final ok = await confirmAction(
                        context,
                        title: '¿Borrar el plan?',
                        message: 'Desaparecerá del calendario de todos.',
                      );
                      if (!ok) return;
                      await repo.deleteEvent(session, eventId);
                      if (context.mounted) Navigator.pop(context);
                  }
                },
                itemBuilder: (_) => [
                  if (!ended)
                    cancelled
                        ? const PopupMenuItem(
                            value: 'restore',
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.event_available_outlined),
                              title: Text('Volver a activar el plan'),
                            ),
                          )
                        : const PopupMenuItem(
                            value: 'cancel',
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.event_busy_outlined),
                              title: Text('Cancelar el plan'),
                            ),
                          ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.delete_outline),
                      title: Text('Borrar el plan'),
                    ),
                  ),
                ],
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            EventCard(detail, onBackdrop: false),
            const SizedBox(height: 20),
            if (e.notes?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.notes),
                  const SizedBox(width: 12),
                  Expanded(child: Text(e.notes!, style: t.bodyLarge)),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.group_outlined),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    invitees == null
                        ? 'Invitada toda la familia'
                        : (invitees.length == 1 ? '1 persona invitada' : '${invitees.length} personas invitadas'),
                    style: t.bodyLarge,
                  ),
                ),
              ],
            ),
            if (!cancelled) ...[
              const SizedBox(height: 24),
              _PlanLists(e, ended: ended),
              if (!ended) ...[const SizedBox(height: 24), _Reminders(e)],
            ],
            const SizedBox(height: 24),
            Text('Respuestas', style: t.titleMedium),
            for (final pv in living)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: PersonAvatar(pv.person, radius: 18),
                title: Text(displayName(pv.person)),
                trailing: Text(_labels[detail.responses[pv.person.id]] ?? 'Sin responder', style: t.bodyLarge),
              ),
          ],
        ),
      );
    });
  }
}

/// Las listas del plan («Qué lleva cada uno») y su amigo invisible.
class _PlanLists extends ConsumerWidget {
  const _PlanLists(this.event, {this.ended = false});
  final FamilyEvent event;
  final bool ended;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final lists = (ref.watch(listsProvider).value ?? const <ListSummary>[])
        .where((l) => l.list.eventId == event.id)
        .toList();
    final santas = (ref.watch(santasProvider).value ?? const <SantaView>[])
        .where((d) => d.draw.eventId == event.id)
        .toList();
    if (ended && lists.isEmpty && santas.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Listas del plan', style: t.titleMedium),
        const SizedBox(height: 4),
        if (lists.isEmpty && santas.isEmpty && !ended)
          Text('Qué lleva cada uno, la compra, el amigo invisible…', style: t.bodyMedium),
        // Sin margen lateral propio: aquí ya lo pone la pantalla.
        for (final l in lists)
          ListCard(l, margin: const EdgeInsets.symmetric(vertical: 5), onTap: () => openList(context, l.list.id)),
        for (final d in santas) SantaCard(d, padding: const EdgeInsets.symmetric(vertical: 5)),
        if (!ended) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.playlist_add),
                label: const Text('Añadir una lista'),
                onPressed: () => newListDialog(context, ref, eventId: event.id),
              ),
              if (santas.isEmpty)
                OutlinedButton.icon(
                  icon: const Icon(Icons.redeem),
                  label: const Text('Amigo invisible'),
                  onPressed: () => createSanta(context, ref, event: event),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Recordatorios de este plan, solo para quien los pone y en este
/// dispositivo: cada uno elige cuándo quiere que se lo recuerden.
class _Reminders extends ConsumerWidget {
  const _Reminders(this.event);
  final FamilyEvent event;

  Future<void> _set(WidgetRef ref, Set<String>? kinds) async {
    await ref.read(repoProvider).setEventReminders(event.id, kinds);
    final s = ref.read(sessionProvider).value;
    if (s != null) await ref.read(notifyControllerProvider).refresh(s);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final custom = ref.watch(eventRemindersProvider(event.id)).value;
    final chosen = custom ?? defaultReminders(event.allDay);
    final options = {
      for (final e in reminderOptions.entries)
        if (!event.allDay || !{'2h', '1h', '15m'}.contains(e.key)) e.key: e.value,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recordármelo', style: t.titleMedium),
        const SizedBox(height: 4),
        Text(
          chosen.isEmpty ? 'Sin recordatorios para este plan.' : 'Te avisaremos en este dispositivo.',
          style: t.bodyMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final o in options.entries)
              FilterChip(
                label: Text(o.value),
                selected: chosen.contains(o.key),
                onSelected: (on) => _set(ref, on ? {...chosen, o.key} : ({...chosen}..remove(o.key))),
              ),
          ],
        ),
        if (custom != null) TextButton(onPressed: () => _set(ref, null), child: const Text('Volver a los de siempre')),
      ],
    );
  }
}

/// Pregunta si se cancela el plan y, opcionalmente, una nota para los
/// invitados («Se ha puesto mala la abuela, lo dejamos para enero»).
/// Devuelve null si no se cancela.
Future<String?> _askCancel(BuildContext context) {
  final note = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (dialog) => TextDiscardGuard(
      controllers: [note],
      child: AlertDialog(
        title: const Text('¿Cancelar el plan?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Seguirá en el calendario, tachado, y se avisará a los invitados. Podrás volver a activarlo.'),
            const SizedBox(height: 16),
            TextField(
              controller: note,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Unas palabras para la familia (opcional)',
                hintText: 'Lo dejamos para la semana que viene',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('No, dejarlo')),
          FilledButton(onPressed: () => Navigator.pop(dialog, note.text), child: const Text('Sí, cancelarlo')),
        ],
      ),
    ),
  );
}
