import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/database.dart';
import '../../notify/planner.dart';
import '../common.dart';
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
      final mine = detail.responses[session.person.id];
      final canDelete = e.createdByMembershipId == session.membership.id || session.isAdmin;
      final living = persons.where((p) => !p.person.deceased).toList();

      return Scaffold(
        appBar: AppBar(
          title: const Text('Plan'),
          actions: [
            if (canDelete)
              IconButton(
                tooltip: 'Cambiar el plan',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => EventFormScreen(event: e))),
              ),
            if (canDelete)
              IconButton(
                tooltip: 'Borrar plan',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final ok = await confirmAction(context, title: '¿Borrar el plan?', message: 'Desaparecerá del calendario de todos.');
                  if (!ok) return;
                  await ref.read(repoProvider).deleteEvent(session, eventId);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(e.title, style: t.headlineSmall),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.event_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${fmtWeekday(e.startsAt)}, ${fmtDay(e.startsAt)}${e.allDay ? '' : ' a las ${fmtTime(e.startsAt)}'}',
                  style: t.bodyLarge,
                ),
              ),
            ]),
            if (e.location?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.place_outlined),
                const SizedBox(width: 12),
                Expanded(child: Text(e.location!, style: t.bodyLarge)),
              ]),
            ],
            if (e.notes?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.notes),
                const SizedBox(width: 12),
                Expanded(child: Text(e.notes!, style: t.bodyLarge)),
              ]),
            ],
            const SizedBox(height: 24),
            Text('¿Vas a ir?', style: t.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              emptySelectionAllowed: true,
              segments: [for (final k in _labels.keys) ButtonSegment(value: k, label: Text(_labels[k]!))],
              selected: {if (mine != null) mine},
              onSelectionChanged: (sel) {
                if (sel.isEmpty) return;
                ref.read(repoProvider).setAttendance(eventId, session.person.id, sel.first);
              },
            ),
            const SizedBox(height: 24),
            _Reminders(e),
            const SizedBox(height: 24),
            Text('Respuestas', style: t.titleMedium),
            for (final pv in living)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: PersonAvatar(pv.person, radius: 18),
                title: Text(displayName(pv.person)),
                trailing: Text(
                  _labels[detail.responses[pv.person.id]] ?? 'Sin responder',
                  style: t.bodyLarge,
                ),
              ),
          ],
        ),
      );
    });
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
        if (custom != null)
          TextButton(onPressed: () => _set(ref, null), child: const Text('Volver a los de siempre')),
      ],
    );
  }
}
