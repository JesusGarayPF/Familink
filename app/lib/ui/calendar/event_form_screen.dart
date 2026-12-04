import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../common.dart';

class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key, this.initialDate, this.event});
  final DateTime? initialDate;

  /// Si se pasa, se edita este plan en vez de crear uno.
  final FamilyEvent? event;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  late final _title = TextEditingController(text: widget.event?.title);
  late final _location = TextEditingController(text: widget.event?.location);
  late final _notes = TextEditingController(text: widget.event?.notes);
  late DateTime _date = widget.event?.startsAt ??
      (widget.initialDate != null && !widget.initialDate!.isBefore(DateUtils.dateOnly(DateTime.now()))
          ? widget.initialDate!
          : DateTime.now().add(const Duration(days: 1)));
  late TimeOfDay _time =
      widget.event == null ? const TimeOfDay(hour: 14, minute: 0) : TimeOfDay.fromDateTime(widget.event!.startsAt);
  late bool _allDay = widget.event?.allDay ?? false;

  Future<void> _save() async {
    final s = ref.read(sessionProvider).requireValue!;
    final startsAt = _allDay
        ? DateTime(_date.year, _date.month, _date.day)
        : DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    String? opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final repo = ref.read(repoProvider);
    if (widget.event == null) {
      await repo.createEvent(s,
          title: _title.text.trim(), location: opt(_location), notes: opt(_notes), startsAt: startsAt, allDay: _allDay);
    } else {
      await repo.updateEvent(s, widget.event!.id,
          title: _title.text.trim(), location: opt(_location), notes: opt(_notes), startsAt: startsAt, allDay: _allDay);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.event == null ? 'Nuevo plan' : 'Cambiar el plan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: '¿Qué plan es?', hintText: 'Comida en casa de la abuela'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: const Text('Día'),
            subtitle: Text('${fmtWeekday(_date)}, ${fmtDay(_date)}'),
            onTap: () async {
              final d = await pickDate(context, _date);
              if (d != null) setState(() => _date = d);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Todo el día'),
            value: _allDay,
            onChanged: (v) => setState(() => _allDay = v),
          ),
          if (!_allDay)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: const Text('Hora'),
              subtitle: Text(_time.format(context)),
              onTap: () async {
                final t = await showTimePicker(context: context, initialTime: _time);
                if (t != null) setState(() => _time = t);
              },
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _location,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Dónde (opcional)'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Detalles (opcional)',
              hintText: 'Qué llevar, quién trae el postre, cómo llegar…',
            ),
          ),
          if (widget.event != null) ...[
            const SizedBox(height: 12),
            const Text('Al guardar, se avisará a la familia del cambio.'),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: _title.text.trim().isEmpty ? null : _save, child: const Text('Guardar')),
        ],
      ),
    );
  }
}
