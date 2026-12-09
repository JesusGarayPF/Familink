import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../components.dart';
import '../design.dart';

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

  /// Plan nuevo con la fecha por decidir: se proponen varias y se vota.
  bool _poll = false;
  final List<DateTime> _options = [];

  Future<void> _addOption() async {
    final d = await pickDate(context, _options.isEmpty ? _date : _options.last.add(const Duration(days: 1)));
    if (d == null || !mounted) return;
    var at = DateTime(d.year, d.month, d.day);
    if (!_allDay) {
      final t = await showTimePicker(context: context, initialTime: _time);
      if (t == null) return;
      _time = t;
      at = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    }
    if (_options.contains(at)) return;
    setState(() => _options
      ..add(at)
      ..sort());
  }

  /// Invitados; null: toda la familia (lo normal).
  late Set<String>? _invitees = widget.event == null ? null : inviteesOf(widget.event!);

  Future<void> _pickInvitees() async {
    final s = ref.read(sessionProvider).requireValue!;
    final persons = (ref.read(personsProvider).value ?? const <PersonView>[])
        .where((p) => !p.person.deceased && !p.person.treeOnly)
        .toList();
    var all = _invitees == null;
    final chosen = {...?_invitees, s.person.id};
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setState) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * 0.85),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                  child: Row(children: [
                    Expanded(child: Text('¿A quién invitas?', style: Theme.of(sheet).textTheme.titleLarge)),
                    IconButton(
                      tooltip: 'Cerrar',
                      iconSize: 28,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(sheet),
                    ),
                  ]),
                ),
                SwitchListTile(
                  title: const Text('A toda la familia'),
                  subtitle: const Text('Los demás también ven el plan, pero solo los invitados reciben avisos'),
                  value: all,
                  onChanged: (v) => setState(() => all = v),
                ),
                if (!all)
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final pv in persons)
                          CheckboxListTile(
                            secondary: PersonAvatar(pv.person, radius: 18),
                            title: Text(pv.person.id == s.person.id ? '${displayName(pv.person)} (tú)' : displayName(pv.person)),
                            value: chosen.contains(pv.person.id),
                            onChanged: pv.person.id == s.person.id
                                ? null
                                : (v) => setState(() => v! ? chosen.add(pv.person.id) : chosen.remove(pv.person.id)),
                          ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(onPressed: () => Navigator.pop(sheet, true), child: const Text('Listo')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok == true) setState(() => _invitees = all ? null : chosen);
  }

  Future<void> _save() async {
    final s = ref.read(sessionProvider).requireValue!;
    final startsAt = _allDay
        ? DateTime(_date.year, _date.month, _date.day)
        : DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    String? opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    final repo = ref.read(repoProvider);
    if (widget.event == null && _poll) {
      await repo.createDatePoll(s,
          title: _title.text.trim(),
          location: opt(_location),
          notes: opt(_notes),
          options: _options,
          allDay: _allDay,
          invitees: _invitees);
    } else if (widget.event == null) {
      await repo.createEvent(s,
          title: _title.text.trim(),
          location: opt(_location),
          notes: opt(_notes),
          startsAt: startsAt,
          allDay: _allDay,
          invitees: _invitees);
    } else {
      await repo.updateEvent(s, widget.event!.id,
          title: _title.text.trim(),
          location: opt(_location),
          notes: opt(_notes),
          startsAt: startsAt,
          allDay: _allDay,
          invitees: _invitees);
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
          if (widget.event == null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Aún no sé el día'),
              subtitle: const Text('Propón varias fechas y que la familia vote'),
              value: _poll,
              onChanged: (v) => setState(() => _poll = v),
            ),
          if (_poll) ...[
            for (final o in _options)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: Text(planWhen(o, allDay: _allDay), style: mono(16, Tokens.of(context).text)),
                trailing: IconButton(
                  tooltip: 'Quitar esta fecha',
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _options.remove(o)),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: Text(_options.isEmpty ? 'Añadir una fecha posible' : 'Añadir otra fecha'),
                onPressed: _addOption,
              ),
            ),
            if (_options.length < 2)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Hacen falta al menos dos fechas.', style: TextStyle(color: Tokens.of(context).textSoft)),
              ),
          ] else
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
            onChanged: (v) => setState(() {
              _allDay = v;
              if (v) {
                for (var i = 0; i < _options.length; i++) {
                  _options[i] = DateUtils.dateOnly(_options[i]);
                }
                final unique = _options.toSet().toList()..sort();
                _options
                  ..clear()
                  ..addAll(unique);
              }
            }),
          ),
          if (!_allDay && !_poll)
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
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.group_outlined),
            title: const Text('¿A quién invitas?'),
            subtitle: Text(_invitees == null
                ? 'A toda la familia'
                : (_invitees!.length == 1 ? 'Solo a ti' : 'A ${_invitees!.length} personas')),
            trailing: const Text('Cambiar'),
            onTap: _pickInvitees,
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
            const Text('Al guardar, se avisará del cambio a los invitados.'),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _title.text.trim().isEmpty || (_poll && _options.length < 2) ? null : _save,
            child: Text(_poll ? 'Proponer las fechas' : 'Guardar'),
          ),
        ],
      ),
    );
  }
}
