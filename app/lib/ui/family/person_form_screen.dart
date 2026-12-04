import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';

/// Alta o edición de una persona. Puede no tener cuenta: bebés, abuelos
/// sin móvil o familiares que ya no están.
class PersonFormScreen extends ConsumerStatefulWidget {
  const PersonFormScreen({super.key, this.existing});
  final PersonView? existing;

  @override
  ConsumerState<PersonFormScreen> createState() => _PersonFormScreenState();
}

class _PersonFormScreenState extends ConsumerState<PersonFormScreen> {
  late final _name = TextEditingController(text: widget.existing?.person.name);
  late final _nickname = TextEditingController(text: widget.existing?.person.nickname);
  late DateTime? _birth = widget.existing?.person.birthDate;
  late bool _deceased = widget.existing?.person.deceased ?? false;
  late bool _guardian;

  @override
  void initState() {
    super.initState();
    final me = ref.read(sessionProvider).requireValue!.person.id;
    _guardian = widget.existing?.guardianIds.contains(me) ?? false;
  }

  Future<void> _save() async {
    final s = ref.read(sessionProvider).requireValue!;
    final repo = ref.read(repoProvider);
    final nickname = _nickname.text.trim().isEmpty ? null : _nickname.text.trim();
    final existing = widget.existing;
    if (existing == null) {
      await repo.addPerson(s,
          name: _name.text.trim(), nickname: nickname, birthDate: _birth, deceased: _deceased, iAmGuardian: _guardian);
    } else {
      await repo.updatePerson(
        s,
        existing.person.copyWith(
          name: _name.text.trim(),
          nickname: Value(nickname),
          birthDate: Value(_birth),
          deceased: _deceased,
        ),
        iAmGuardian: _guardian,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isMe = widget.existing?.person.id == ref.watch(sessionProvider).requireValue!.person.id;
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Añadir persona' : 'Editar ficha')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            autofocus: widget.existing == null,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nombre y apellidos'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nickname,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Cómo la llamáis (opcional)', hintText: 'Abuela Carmen, Sofi…'),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.cake_outlined),
            label: Text(_birth == null ? 'Fecha de nacimiento (opcional)' : 'Nació el ${fmtDay(_birth!)}'),
            onPressed: () async {
              final d = await pickDate(context, _birth ?? DateTime(1990), help: 'Fecha de nacimiento');
              if (d != null) setState(() => _birth = d);
            },
          ),
          const SizedBox(height: 8),
          if (!isMe) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Es menor y soy su tutor/a'),
              value: _guardian,
              onChanged: (v) => setState(() => _guardian = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ya no está con nosotros'),
              subtitle: const Text('Su ficha se conserva como recuerdo, sin avisos de cumpleaños.'),
              value: _deceased,
              onChanged: (v) => setState(() => _deceased = v),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: _name.text.trim().isEmpty ? null : _save, child: const Text('Guardar')),
        ],
      ),
    );
  }
}
