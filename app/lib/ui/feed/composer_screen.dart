import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../common.dart';
import '../memory_date.dart';

/// Publicar rápido, organizar después: solo las fotos son necesarias.
/// La fecha sale de la propia foto; texto y personas son opcionales.
class ComposerScreen extends ConsumerStatefulWidget {
  const ComposerScreen({super.key});

  @override
  ConsumerState<ComposerScreen> createState() => _ComposerScreenState();
}

class _ComposerScreenState extends ConsumerState<ComposerScreen> {
  final _body = TextEditingController();
  final List<MediaFile> _media = [];
  final Set<String> _tagged = {};
  DateTime _memoryDate = DateTime.now();
  DatePrecision _precision = DatePrecision.day;
  bool _dateChosen = false;

  /// La fecha sale de la foto (EXIF) mientras no se cambie a mano.
  bool get _fromPhoto => !_dateChosen && _media.any((m) => m.capturedAt != null);
  bool _busy = false;

  bool get _canPublish => !_busy && (_media.isNotEmpty || _body.text.trim().isNotEmpty);

  Future<void> _pickPhotos() async {
    final picked = await ImagePicker().pickMultiImage(requestFullMetadata: true);
    if (picked.isEmpty) return;
    setState(() => _busy = true);
    try {
      final session = ref.read(sessionProvider).requireValue!;
      final result = await ref.read(repoProvider).importPhotos(session, picked);
      setState(() {
        for (final m in result.media) {
          if (!_media.any((x) => x.id == m.id)) _media.add(m);
        }
        if (!_dateChosen) {
          final dates = _media.map((m) => m.capturedAt).whereType<DateTime>().toList()..sort();
          if (dates.isNotEmpty) _memoryDate = dates.first;
        }
      });
      if (result.duplicates > 0 && mounted) {
        showMessage(
          context,
          result.duplicates == 1
              ? '1 foto ya estaba en el archivo; no se ha duplicado.'
              : '${result.duplicates} fotos ya estaban en el archivo; no se han duplicado.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _publish() async {
    setState(() => _busy = true);
    final session = ref.read(sessionProvider).requireValue!;
    await ref.read(repoProvider).createPost(
          session,
          body: _body.text.trim(),
          memoryDate: _memoryDate,
          datePrecision: _precision.stored,
          media: _media,
          taggedPersonIds: _tagged,
        );
    if (!mounted) return;
    Navigator.pop(context);
    // Un recuerdo antiguo también queda en su sitio de la línea de tiempo.
    final old = _memoryDate.year < DateTime.now().year;
    showMessage(context, old ? 'Publicado · Lo encontrarás también en ${_memoryDate.year}' : 'Publicado');
  }

  @override
  Widget build(BuildContext context) {
    final persons = ref.watch(personsProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Compartir')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.tonalIcon(
            icon: _busy
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 3))
                : const Icon(Icons.photo_library_outlined),
            label: Text(_media.isEmpty ? 'Elegir fotos' : 'Añadir más fotos'),
            onPressed: _busy ? null : _pickPhotos,
          ),
          if (_media.isNotEmpty) ...[
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: [
                for (final m in _media)
                  Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(borderRadius: BorderRadius.circular(8), child: MediaThumb(m)),
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton.filledTonal(
                          tooltip: 'Quitar',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _media.remove(m)),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _body,
            minLines: 2,
            maxLines: 8,
            maxLength: 2000,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: '¿Quieres contar algo? (opcional)'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          // Por defecto, la fecha de la foto; «Hoy» solo si no la trae.
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: const Text('¿Cuándo fue?'),
            subtitle: Text(switch (_precision) {
              DatePrecision.unknown => 'No se sabe: irá a «Sin fecha»',
              DatePrecision.day when !_dateChosen && !_fromPhoto && DateUtils.isSameDay(_memoryDate, DateTime.now()) =>
                'Hoy',
              DatePrecision.day when _fromPhoto => '${fmtDay(_memoryDate)} (fecha de la foto)',
              _ => fmtMemory(_memoryDate, _precision.stored),
            }),
            trailing: const Text('Cambiar'),
            onTap: () async {
              final picked = await pickMemoryDate(context, initial: _memoryDate, precision: _precision);
              if (picked == null) return;
              setState(() {
                _memoryDate = picked.$1;
                _precision = picked.$2;
                _dateChosen = true;
              });
            },
          ),
          if (persons.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('¿Quién sale? (opcional)', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final pv in persons)
                  FilterChip(
                    label: Text(displayName(pv.person)),
                    selected: _tagged.contains(pv.person.id),
                    onSelected: (v) =>
                        setState(() => v ? _tagged.add(pv.person.id) : _tagged.remove(pv.person.id)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(onPressed: _canPublish ? _publish : null, child: const Text('Publicar')),
        ],
      ),
    );
  }
}
