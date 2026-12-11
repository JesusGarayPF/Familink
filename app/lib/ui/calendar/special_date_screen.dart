// Fechas señaladas (aniversario de boda, el santo de la abuela, el día que
// llegó el perro…): solo un aviso que se repite cada año. Un formulario
// único: icono, título, fecha, nota y quién la ve.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../design.dart';
import '../people_picker.dart';

/// Iconos de las fechas señaladas: clave guardada → (icono, nombre).
const specialDateIcons = <String, (IconData, String)>{
  'aniversario': (Icons.favorite_outline, 'Aniversario'),
  'santo': (Icons.star_outline, 'Santo'),
  'fiesta': (Icons.celebration_outlined, 'Fiesta'),
  'flor': (Icons.local_florist_outlined, 'Flor'),
  'casa': (Icons.home_outlined, 'Casa'),
  'mascota': (Icons.pets_outlined, 'Mascota'),
  'viaje': (Icons.flight_outlined, 'Viaje'),
  'otra': (Icons.bookmark_outline, 'Otra'),
};

IconData specialIcon(String key) => (specialDateIcons[key] ?? specialDateIcons['otra']!).$1;

/// «Hace 40 años» (o nada si no se sabe el año).
String? specialYearsText(CalendarItem item) {
  final n = item.turningAge;
  if (n == null || n <= 0) return null;
  return 'Hace $n ${n == 1 ? 'año' : 'años'}';
}

/// Abre una fecha señalada: sus datos y, a quien la creó o a un admin,
/// «Cambiar» y «Borrar».
Future<void> showSpecialDate(BuildContext context, CalendarItem item) {
  final d = item.special!;
  final ref = ProviderScope.containerOf(context, listen: false);
  final s = ref.read(sessionProvider).requireValue!;
  final canEdit = d.createdByMembershipId == s.membership.id || s.isAdmin;
  final who = specialVisibleTo(d);
  final years = specialYearsText(item);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) {
      final k = Tokens.of(sheet);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(specialIcon(d.icon), size: 28, color: k.text),
                  const SizedBox(width: 12),
                  Expanded(child: Text(d.title, style: Theme.of(sheet).textTheme.titleLarge)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ['${fmtWeekday(item.date)}, ${fmtDayMonth(item.date)}', if (years != null) years].join(' · '),
                style: mono(14, k.textSoft),
              ),
              if (d.note?.isNotEmpty ?? false) ...[
                const SizedBox(height: 12),
                Text(d.note!, style: const TextStyle(fontSize: 17)),
              ],
              const SizedBox(height: 12),
              Text(
                who == null
                    ? 'La ve toda la familia'
                    : (who.length == 1 ? 'Solo la ves tú' : 'La ven ${who.length} personas'),
                style: TextStyle(color: k.textSoft),
              ),
              if (canEdit) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Borrar'),
                        onPressed: () async {
                          final ok = await confirmAction(
                            sheet,
                            title: '¿Borrar la fecha?',
                            message: 'Desaparecerá del calendario de todos.',
                          );
                          if (!ok) return;
                          await ref.read(repoProvider).deleteSpecialDate(s, d.id);
                          if (sheet.mounted) Navigator.pop(sheet);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Cambiar'),
                        onPressed: () {
                          Navigator.pop(sheet);
                          Navigator.push(context, MaterialPageRoute(builder: (_) => SpecialDateFormScreen(date: d)));
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class SpecialDateFormScreen extends ConsumerStatefulWidget {
  const SpecialDateFormScreen({super.key, this.date, this.initialDay});

  /// Si se pasa, se cambia esta fecha en vez de crear una.
  final SpecialDate? date;
  final DateTime? initialDay;

  @override
  ConsumerState<SpecialDateFormScreen> createState() => _SpecialDateFormScreenState();
}

class _SpecialDateFormScreenState extends ConsumerState<SpecialDateFormScreen> {
  late final _title = TextEditingController(text: widget.date?.title);
  late final _note = TextEditingController(text: widget.date?.note);
  late String _icon = widget.date?.icon ?? 'aniversario';
  late DateTime _day = widget.date == null
      ? DateUtils.dateOnly(widget.initialDay ?? DateTime.now())
      : DateTime(widget.date!.year ?? DateTime.now().year, widget.date!.month, widget.date!.day);
  late bool _knowYear = widget.date == null ? false : widget.date!.year != null;
  late Set<String>? _who = widget.date == null ? null : specialVisibleTo(widget.date!);
  bool _saving = false;

  Future<void> _pickDay() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(1900),
      lastDate: DateTime(DateTime.now().year + 5, 12, 31),
      helpText: '¿Qué día?',
    );
    if (d != null) {
      setState(() {
        _day = d;
        // Si se elige un año pasado, seguramente cuenta («Hace 40 años»).
        if (d.year < DateTime.now().year) _knowYear = true;
      });
    }
  }

  Future<void> _pickWho() async {
    final r = await pickPeople(context, ref, title: '¿Quién la ve?', allLabel: 'Toda la familia', current: _who);
    if (r != null) setState(() => _who = r.who);
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) {
      showMessage(context, 'Escribe qué se celebra o se recuerda');
      return;
    }
    setState(() => _saving = true);
    try {
      final s = ref.read(sessionProvider).requireValue!;
      await ref
          .read(repoProvider)
          .saveSpecialDate(
            s,
            id: widget.date?.id,
            title: _title.text,
            icon: _icon,
            month: _day.month,
            day: _day.day,
            year: _knowYear ? _day.year : null,
            note: _note.text,
            visibleTo: _who,
          );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final d = widget.date;
    final dirty = d == null
        ? _title.text.trim().isNotEmpty || _note.text.trim().isNotEmpty
        : _title.text.trim() != d.title || _note.text.trim() != (d.note ?? '');
    return DiscardGuard(
      dirty: dirty && !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.date == null ? 'Nueva fecha señalada' : 'Cambiar la fecha')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Se repite cada año y solo es un aviso: nadie tiene que responder.',
              style: TextStyle(color: k.textSoft, fontSize: 15),
            ),
            const SizedBox(height: 16),
            Text('Icono', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in specialDateIcons.entries)
                  ChoiceChip(
                    avatar: Icon(e.value.$1),
                    label: Text(e.value.$2),
                    selected: _icon == e.key,
                    onSelected: (_) => setState(() => _icon = e.key),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: '¿Qué es?', hintText: 'Aniversario de los abuelos'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(_knowYear ? fmtDay(_day) : fmtDayMonth(_day)),
              subtitle: const Text('Toca para cambiar el día'),
              onTap: _pickDay,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Contar los años desde ${_day.year}'),
              subtitle: const Text('Para decir «Hace 40 años»'),
              value: _knowYear,
              onChanged: (v) => setState(() => _knowYear = v),
            ),
            TextField(
              controller: _note,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nota (opcional)',
                hintText: 'Se casaron en la ermita del pueblo',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.group_outlined),
              title: const Text('¿Quién la ve?'),
              subtitle: Text(
                _who == null ? 'Toda la familia' : (_who!.length == 1 ? 'Solo tú' : '${_who!.length} personas'),
              ),
              onTap: _pickWho,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Guardando…' : 'Guardar')),
          ],
        ),
      ),
    );
  }
}
