import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../common.dart';

const _emojis = ['👨‍👩‍👧‍👦', '🎉', '🍽️', '⚽', '🎄', '🏖️', '👵', '🧒', '💼', '❤️', '📸', '🎂'];

/// Crear o cambiar un grupo: nombre, icono y quién está.
class GroupFormScreen extends ConsumerStatefulWidget {
  const GroupFormScreen({super.key, this.chat, this.members = const []});
  final Chat? chat;
  final List<Person> members;

  @override
  ConsumerState<GroupFormScreen> createState() => _GroupFormScreenState();
}

class _GroupFormScreenState extends ConsumerState<GroupFormScreen> {
  late final _title = TextEditingController(text: widget.chat?.title);
  late String _emoji = widget.chat?.emoji ?? _emojis.first;
  late final Set<String> _members = {for (final p in widget.members) p.id};

  Future<void> _save() async {
    final s = ref.read(sessionProvider).requireValue!;
    final repo = ref.read(repoProvider);
    final title = _title.text.trim();
    if (widget.chat == null) {
      final id = await repo.createGroup(s, title: title, emoji: _emoji, personIds: _members);
      if (mounted) Navigator.pop(context, id);
    } else {
      await repo.updateGroup(widget.chat!.id, title: title, emoji: _emoji, personIds: {..._members, s.person.id});
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(sessionProvider).requireValue!.person.id;
    final persons = (ref.watch(personsProvider).value ?? const [])
        .where((p) => !p.person.deceased && !p.person.treeOnly && p.person.id != me)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.chat == null ? 'Nuevo grupo' : 'Cambiar el grupo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _title,
            autofocus: widget.chat == null,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nombre del grupo', hintText: 'Los primos'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          const Text('Icono'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final e in _emojis)
                ChoiceChip(
                  label: Text(e, style: const TextStyle(fontSize: 22)),
                  selected: _emoji == e,
                  onSelected: (_) => setState(() => _emoji = e),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Quién está (tú siempre estás)'),
          for (final pv in persons)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              secondary: PersonAvatar(pv.person),
              title: Text(displayName(pv.person)),
              value: _members.contains(pv.person.id),
              onChanged: (on) => setState(() => on == true ? _members.add(pv.person.id) : _members.remove(pv.person.id)),
            ),
          const SizedBox(height: 16),
          const Text(
            'Los grupos sirven para ordenar las conversaciones. Como toda la app, viajan cifrados y solo '
            'entre los dispositivos de la familia.',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _title.text.trim().isEmpty || _members.isEmpty ? null : _save,
            child: Text(widget.chat == null ? 'Crear el grupo' : 'Guardar'),
          ),
        ],
      ),
    );
  }
}
