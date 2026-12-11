import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';

/// Género, para que el árbol diga «tía» o «tío», «abuela» o «abuelo».
/// Con «Prefiero no decirlo», formas neutras («familiar», «pariente»).
class GenderChoice extends StatelessWidget {
  const GenderChoice({super.key, required this.value, required this.onChanged});
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Género', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (v, label) in const [('M', 'Masculino'), ('F', 'Femenino'), (null, 'Prefiero no decirlo')])
              ChoiceChip(label: Text(label), selected: value == v, onSelected: (_) => onChanged(v)),
          ],
        ),
      ],
    );
  }
}

/// Alta o edición de una persona. Puede no tener cuenta: bebés, abuelos
/// sin móvil o familiares que ya no están.
class PersonFormScreen extends ConsumerStatefulWidget {
  const PersonFormScreen({super.key, this.existing});
  final PersonView? existing;

  @override
  ConsumerState<PersonFormScreen> createState() => _PersonFormScreenState();
}

class _PersonFormScreenState extends ConsumerState<PersonFormScreen> {
  // Nombre y apellidos por separado; si la ficha solo tiene el nombre
  // completo, la primera palabra se toma como nombre.
  late final _given = TextEditingController(text: _splitName.$1);
  late final _name = TextEditingController(text: _splitName.$2);
  late final _gender = widget.existing?.person.gender;
  late String? _genderChoice = _gender;

  (String, String) get _splitName {
    final p = widget.existing?.person;
    if (p == null) return ('', '');
    final given = p.givenName;
    if (given != null && given.isNotEmpty && p.name.startsWith(given)) {
      return (given, p.name.substring(given.length).trim());
    }
    final i = p.name.indexOf(' ');
    return i < 0 ? (p.name, '') : (p.name.substring(0, i), p.name.substring(i + 1).trim());
  }

  String get _fullName => '${_given.text.trim()} ${_name.text.trim()}'.trim();
  late final _nickname = TextEditingController(text: widget.existing?.person.nickname);
  late DateTime? _birth = widget.existing?.person.birthDate;
  late bool _deceased = widget.existing?.person.deceased ?? false;
  late bool _guardian;

  /// Solo al añadir: una persona nueva aún no tiene cuenta, así que su
  /// cumpleaños no sale en el calendario si no se enciende.
  bool _showBirthday = false;

  final _changes = FormChanges();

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
      await repo.addPerson(
        s,
        name: _fullName,
        givenName: _given.text.trim(),
        gender: _genderChoice,
        nickname: nickname,
        birthDate: _birth,
        deceased: _deceased,
        showBirthday: _showBirthday,
        iAmGuardian: _guardian,
      );
    } else {
      await repo.updatePerson(
        s,
        existing.person.copyWith(
          name: _fullName,
          givenName: Value(_given.text.trim()),
          gender: Value(_genderChoice),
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
    final dirty = _changes.dirty([
      _given,
      _name,
      _genderChoice,
      _nickname,
      _birth,
      _guardian,
      _showBirthday,
      _deceased,
    ]);
    return DiscardGuard(
      dirty: dirty,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.existing == null ? 'Añadir persona' : 'Editar ficha')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _given,
              autofocus: widget.existing == null,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nombre'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Apellidos (opcional)'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            GenderChoice(value: _genderChoice, onChanged: (g) => setState(() => _genderChoice = g)),
            const SizedBox(height: 16),
            TextField(
              controller: _nickname,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Cómo le llamáis (opcional)',
                hintText: 'Abuela Carmen, Sofi…',
              ),
              onChanged: (_) => setState(() {}),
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
              if (widget.existing == null && !_deceased)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Su cumpleaños en el calendario'),
                  subtitle: const Text('Avisará a la familia ese día'),
                  value: _showBirthday,
                  onChanged: (v) => setState(() => _showBirthday = v),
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
            FilledButton(onPressed: _given.text.trim().isEmpty ? null : _save, child: const Text('Guardar')),
          ],
        ),
      ),
    );
  }
}
