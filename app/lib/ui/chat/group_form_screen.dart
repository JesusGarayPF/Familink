import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../common.dart';
import '../photo_crop.dart';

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
  XFile? _newPhoto;
  late String? _photo = widget.chat?.photoPath;

  Future<void> _pickPhoto() async {
    final f = await pickAndCropPhoto(context, title: 'Foto del grupo');
    if (f != null && mounted)
      setState(() {
        _newPhoto = f;
        _photo = f.path;
      });
  }

  Future<void> _save() async {
    final s = ref.read(sessionProvider).requireValue!;
    final repo = ref.read(repoProvider);
    final title = _title.text.trim();
    if (widget.chat == null) {
      final id = await repo.createGroup(s, title: title, emoji: _emoji, personIds: _members);
      if (_newPhoto != null) await repo.setChatPhoto(id, _newPhoto);
      if (mounted) Navigator.pop(context, id);
    } else {
      final id = widget.chat!.id;
      await repo.updateGroup(id, title: title, emoji: _emoji, personIds: {..._members, s.person.id});
      if (_newPhoto != null) {
        await repo.setChatPhoto(id, _newPhoto);
      } else if (_photo == null && widget.chat!.photoPath != null) {
        await repo.setChatPhoto(id, null);
      }
      if (mounted) Navigator.pop(context);
    }
  }

  final _changes = FormChanges();

  @override
  Widget build(BuildContext context) =>
      DiscardGuard(dirty: _changes.dirty([_title, _emoji, _members, _photo]), child: _form(context));

  Widget _form(BuildContext context) {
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
          Row(
            children: [
              EditableAvatar(
                onTap: _pickPhoto,
                tooltip: _photo == null ? 'Poner una foto' : 'Cambiar la foto',
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                  backgroundImage: _photo == null ? null : FileImage(File(_photo!)),
                  child: _photo == null ? Text(_emoji, style: const TextStyle(fontSize: 38)) : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.tonalIcon(
                      icon: const Icon(Icons.photo_outlined),
                      label: Text(_photo == null ? 'Poner una foto' : 'Cambiar la foto'),
                      onPressed: _pickPhoto,
                    ),
                    if (_photo != null)
                      TextButton.icon(
                        icon: const Icon(Icons.close),
                        label: const Text('Quitar la foto'),
                        onPressed: () => setState(() {
                          _newPhoto = null;
                          _photo = null;
                        }),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(_photo == null ? 'Icono' : 'Icono (se ve si quitas la foto)'),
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
              onChanged: (on) =>
                  setState(() => on == true ? _members.add(pv.person.id) : _members.remove(pv.person.id)),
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
