import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';

/// Crear o editar (antes de que se abra) una cápsula del tiempo.
class CapsuleComposer extends ConsumerStatefulWidget {
  const CapsuleComposer({super.key, this.existing});
  final CapsuleView? existing;

  @override
  ConsumerState<CapsuleComposer> createState() => _CapsuleComposerState();
}

class _CapsuleComposerState extends ConsumerState<CapsuleComposer> {
  late final _title = TextEditingController(text: widget.existing?.capsule.title);
  late final _message = TextEditingController(text: widget.existing?.capsule.message);
  late DateTime _opensAt =
      widget.existing?.capsule.opensAt ?? DateTime(DateTime.now().year + 1, DateTime.now().month, DateTime.now().day);
  late final List<MediaFile> _media = [...?widget.existing?.media];
  late final Set<String> _recipients = {...?widget.existing?.recipients.map((p) => p.id)};
  bool _busy = false;

  bool get _valid => _title.text.trim().isNotEmpty && (_message.text.trim().isNotEmpty || _media.isNotEmpty);

  Future<void> _pick() async {
    final picked = await ImagePicker().pickMultiImage(requestFullMetadata: true);
    if (picked.isEmpty) return;
    setState(() => _busy = true);
    final s = ref.read(sessionProvider).requireValue!;
    final r = await ref.read(repoProvider).importPhotos(s, picked);
    setState(() {
      for (final m in r.media) {
        if (!_media.any((x) => x.id == m.id)) _media.add(m);
      }
      _busy = false;
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final s = ref.read(sessionProvider).requireValue!;
    await ref
        .read(repoProvider)
        .saveCapsule(
          s,
          id: widget.existing?.capsule.id,
          title: _title.text.trim(),
          message: _message.text.trim(),
          opensAt: _opensAt,
          media: _media,
          recipientIds: _recipients,
        );
    if (!mounted) return;
    Navigator.pop(context);
    showMessage(context, 'Cápsula guardada. Se abrirá el ${fmtDay(_opensAt)}.');
  }

  final _changes = FormChanges();

  @override
  Widget build(BuildContext context) => DiscardGuard(
    dirty: _changes.dirty([_title, _message, _opensAt, _media.map((m) => m.id).join(','), _recipients]),
    child: _form(context),
  );

  Widget _form(BuildContext context) {
    final persons = (ref.watch(personsProvider).value ?? const <PersonView>[])
        .where((p) => !p.person.deceased)
        .toList();
    final now = DateTime.now();
    // Atajo: cuando un menor de la familia cumpla 18.
    final eighteens = [
      for (final pv in persons)
        if (pv.person.birthDate != null)
          (pv.person, DateTime(pv.person.birthDate!.year + 18, pv.person.birthDate!.month, pv.person.birthDate!.day)),
    ].where((e) => e.$2.isAfter(now)).toList();
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Nueva cápsula del tiempo' : 'Editar cápsula')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Título', hintText: 'Para Sofi, cuando cumpla 18'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _message,
            minLines: 5,
            maxLines: 14,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Tu mensaje', alignLabelWithHint: true),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: _busy
                ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.add_photo_alternate_outlined),
            label: Text(_media.isEmpty ? 'Añadir fotos (opcional)' : 'Añadir más fotos'),
            onPressed: _busy ? null : _pick,
          ),
          if (_media.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 96,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final m in _media)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(width: 96, height: 96, child: MediaThumb(m)),
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.white),
                              onPressed: () => setState(() => _media.remove(m)),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text('¿Cuándo se abre?', style: t.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final years in [1, 5, 10])
                ChoiceChip(
                  label: Text(years == 1 ? 'En 1 año' : 'En $years años'),
                  selected: DateUtils.isSameDay(_opensAt, DateTime(now.year + years, now.month, now.day)),
                  onSelected: (_) => setState(() => _opensAt = DateTime(now.year + years, now.month, now.day)),
                ),
              for (final (p, d) in eighteens)
                ChoiceChip(
                  avatar: PersonAvatar(p, radius: 10),
                  label: Text('${displayName(p)} cumple 18'),
                  selected: DateUtils.isSameDay(_opensAt, d),
                  onSelected: (_) => setState(() {
                    _opensAt = d;
                    _recipients.add(p.id);
                  }),
                ),
            ],
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: Text('Se abrirá el ${fmtDay(_opensAt)}'),
            trailing: const Text('Cambiar'),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _opensAt,
                firstDate: now.add(const Duration(days: 1)),
                lastDate: DateTime(now.year + 80),
              );
              if (d != null) setState(() => _opensAt = d);
            },
          ),
          const SizedBox(height: 16),
          Text('¿Para quién?', style: t.titleMedium),
          const SizedBox(height: 4),
          Text(_recipients.isEmpty ? 'Para toda la familia' : 'Solo para quien marques', style: t.bodyMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final pv in persons)
                FilterChip(
                  avatar: PersonAvatar(pv.person, radius: 10),
                  label: Text(displayName(pv.person)),
                  selected: _recipients.contains(pv.person.id),
                  onSelected: (v) =>
                      setState(() => v ? _recipients.add(pv.person.id) : _recipients.remove(pv.person.id)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Hasta que se abra, nadie más verá el título, el mensaje, las fotos ni para quién es. '
                'Solo sabrán que hay una cápsula tuya esperando. Podrás editarla o cancelarla antes.',
                style: t.bodyMedium,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.lock_clock),
            label: const Text('Sellar la cápsula'),
            onPressed: _valid && !_busy ? _save : null,
          ),
        ],
      ),
    );
  }
}
