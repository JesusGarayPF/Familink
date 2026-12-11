import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart' show PersonView;
import '../common.dart';
import '../memory_date.dart';
import '../people_picker.dart';

/// Publicar rápido, organizar después: solo las fotos son necesarias.
/// La fecha sale de la propia foto; texto y personas son opcionales.
///
/// Nunca se pierde lo escrito: se guarda como borrador mientras se escribe
/// (si se cierra la app, al volver sigue ahí), al salir se pregunta
/// «¿Descartar?» y, si algo falla al publicar, se puede reintentar.
/// Vídeos de las publicaciones: hasta un minuto.
const maxPostVideo = Duration(minutes: 1);
const maxPostVideoBytes = 150 * 1024 * 1024;

/// Cuánto dura un vídeo (null si no se puede saber).
Future<Duration?> videoLength(String path) async {
  final c = VideoPlayerController.file(File(path));
  try {
    await c.initialize();
    return c.value.duration;
  } catch (_) {
    return null;
  } finally {
    await c.dispose();
  }
}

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

  /// Preparando fotos: cuántas van de cuántas.
  (int, int)? _progress;

  /// Las que no se pudieron preparar, para reintentar.
  final List<XFile> _failed = [];

  /// Las fotos preparadas aquí (no las que ya estaban en el archivo): si se
  /// descarta, se quitan.
  final Set<String> _fresh = {};

  static const _draftKey = 'publicacion';

  bool get _canPublish => !_busy && (_media.isNotEmpty || _body.text.trim().isNotEmpty);
  bool get _hasContent => _media.isNotEmpty || _body.text.trim().isNotEmpty || _tagged.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final repo = ref.read(repoProvider);
    final raw = await repo.draft(_draftKey);
    if (raw == null || !mounted) return;
    try {
      final d = jsonDecode(raw) as Map<String, dynamic>;
      final media = <MediaFile>[for (final id in (d['media'] as List).cast<String>()) ?(await repo.mediaById(id))]
          .where((m) => m.deletedAt == null)
          .toList();
      if (!mounted) return;
      setState(() {
        _body.text = d['body'] as String? ?? '';
        _media.addAll(media);
        _fresh.addAll((d['fresh'] as List? ?? const []).cast<String>());
        _tagged.addAll((d['tagged'] as List? ?? const []).cast<String>());
        _dateChosen = d['dateChosen'] == true;
        if (d['date'] != null) _memoryDate = DateTime.parse(d['date'] as String);
        _precision = DatePrecision.of(d['precision'] as String?);
      });
      if (_hasContent) showMessage(context, 'Hemos recuperado tu borrador');
    } catch (_) {
      await repo.clearDraft(_draftKey);
    }
  }

  /// Guarda lo que hay como borrador en este dispositivo.
  Future<void> _saveDraft() async {
    final repo = ref.read(repoProvider);
    if (!_hasContent) {
      await repo.clearDraft(_draftKey);
      return;
    }
    await repo.saveDraft(
      _draftKey,
      jsonEncode({
        'body': _body.text,
        'media': [for (final m in _media) m.id],
        'fresh': _fresh.toList(),
        'tagged': _tagged.toList(),
        'dateChosen': _dateChosen,
        'date': _memoryDate.toIso8601String(),
        'precision': _precision.stored,
      }),
    );
  }

  void _changed(VoidCallback f) {
    setState(f);
    _saveDraft();
  }

  /// Un vídeo de hasta un minuto. Se guarda tal cual (el original intacto);
  /// los demás lo descargan al verlo.
  Future<void> _pickVideo([ImageSource source = ImageSource.gallery]) async {
    final x = await ImagePicker().pickVideo(source: source, maxDuration: maxPostVideo);
    if (x == null || !mounted) return;
    final length = await videoLength(x.path);
    if (!mounted) return;
    if (length != null && length > maxPostVideo + const Duration(seconds: 1)) {
      showMessage(context, 'Ese vídeo dura más de un minuto. Recórtalo en el móvil y vuelve a probar.');
      return;
    }
    if (await x.length() > maxPostVideoBytes) {
      if (mounted) showMessage(context, 'Ese vídeo es demasiado grande (más de 150 MB).');
      return;
    }
    await _import([x]);
  }

  /// Hacer la foto en el momento, con la cámara del móvil.
  Future<void> _takePhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.camera, requestFullMetadata: true);
    if (x == null || !mounted) return;
    await _import([x]);
  }

  Future<void> _pickPhotos() async {
    final picked = await ImagePicker().pickMultiImage(requestFullMetadata: true);
    if (picked.isEmpty) return;
    await _import(picked);
  }

  /// Prepara las fotos una a una, con el progreso a la vista; las que
  /// fallen quedan para «Reintentar».
  Future<void> _import(List<XFile> picked) async {
    setState(() {
      _busy = true;
      _progress = (0, picked.length);
      _failed.removeWhere(picked.contains);
    });
    var duplicates = 0;
    try {
      final session = ref.read(sessionProvider).requireValue!;
      for (final (i, x) in picked.indexed) {
        try {
          final result = await ref.read(repoProvider).importPhotos(session, [x]);
          duplicates += result.duplicates;
          if (!mounted) return;
          setState(() {
            for (final m in result.media) {
              if (!_media.any((y) => y.id == m.id)) _media.add(m);
              if (result.duplicates == 0) _fresh.add(m.id);
            }
          });
        } catch (e) {
          _failed.add(x);
        }
        if (mounted) setState(() => _progress = (i + 1, picked.length));
      }
      if (!mounted) return;
      setState(() {
        if (!_dateChosen) {
          final dates = _media.map((m) => m.capturedAt).whereType<DateTime>().toList()..sort();
          if (dates.isNotEmpty) _memoryDate = dates.first;
        }
      });
      await _saveDraft();
      if (duplicates > 0 && mounted) {
        showMessage(
          context,
          duplicates == 1
              ? '1 foto ya estaba en el archivo; no se ha duplicado.'
              : '$duplicates fotos ya estaban en el archivo; no se han duplicado.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _progress = null;
        });
      }
    }
  }

  Future<void> _publish() async {
    setState(() => _busy = true);
    final session = ref.read(sessionProvider).requireValue!;
    final repo = ref.read(repoProvider);
    try {
      await repo.createPost(
        session,
        body: _body.text.trim(),
        memoryDate: _memoryDate,
        datePrecision: _precision.stored,
        media: _media,
        taggedPersonIds: _tagged,
      );
    } catch (e) {
      // Lo escrito sigue aquí y en el borrador.
      await _saveDraft();
      if (mounted) {
        setState(() => _busy = false);
        showMessage(
          context,
          'No se ha podido publicar. No se ha perdido nada.',
          undoLabel: 'Reintentar',
          onUndo: _publish,
        );
      }
      return;
    }
    await repo.clearDraft(_draftKey);
    if (!mounted) return;
    Navigator.pop(context);
    // Un recuerdo antiguo también queda en su sitio de la línea de tiempo.
    final old = _memoryDate.year < DateTime.now().year;
    showMessage(context, old ? 'Publicado · Lo encontrarás también en ${_memoryDate.year}' : 'Publicado');
  }

  /// Al salir con algo preparado: seguir, guardarlo para luego o descartarlo.
  Future<void> _confirmLeave() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('¿Descartar la publicación?'),
        content: const Text('Si la guardas para luego, la encontrarás aquí la próxima vez que vayas a compartir.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, 'descartar'), child: const Text('Descartar')),
          TextButton(onPressed: () => Navigator.pop(dialog, 'guardar'), child: const Text('Guardar para luego')),
          FilledButton(onPressed: () => Navigator.pop(dialog), child: const Text('Seguir')),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    final repo = ref.read(repoProvider);
    if (choice == 'descartar') {
      await repo.clearDraft(_draftKey);
      await repo.discardUnusedMedia(_fresh);
    } else {
      await _saveDraft();
    }
    if (mounted) Navigator.pop(context);
  }

  /// Quién se ofrece en «¿Quién sale?»: quien está en la familia de la app
  /// y, además, quien ya se haya marcado (aunque sea solo del árbol).
  List<Person> _tagChoices(List<PersonView> persons) {
    final tree = ref.read(treeProvider).value?.persons ?? const <String, Person>{};
    final shown = [
      for (final pv in persons)
        if (_tagged.contains(pv.person.id) || (!pv.person.treeOnly && !pv.person.deceased)) pv.person,
    ];
    final ids = {for (final p in shown) p.id};
    return [
      ...shown,
      for (final id in _tagged)
        if (!ids.contains(id) && tree[id] != null) tree[id]!,
    ];
  }

  /// «Añadir desde el árbol»: alguien que no está en la familia de la app
  /// (un bisabuelo, un primo lejano…), buscándolo por su nombre.
  Future<void> _tagFromTree() async {
    final tree = ref.read(treeProvider).value;
    if (tree == null) return;
    final candidates = tree.persons.values.where((p) => !_tagged.contains(p.id)).toList()
      ..sort((a, b) => searchKey(a.name).compareTo(searchKey(b.name)));
    final id = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PersonSearchSheet(title: '¿Quién sale?', candidates: candidates),
    );
    if (id != null && mounted) _changed(() => _tagged.add(id));
  }

  @override
  Widget build(BuildContext context) {
    final persons = ref.watch(personsProvider).value ?? const <PersonView>[];
    ref.watch(treeProvider);
    final progress = _progress;
    return PopScope(
      canPop: !_hasContent,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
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
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.videocam_outlined),
              label: const Text('Añadir un vídeo (hasta 1 minuto)'),
              onPressed: _busy ? null : _pickVideo,
            ),
            // En el móvil, también en el momento con la cámara.
            if (ImagePicker().supportsImageSource(ImageSource.camera)) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Hacer una foto'),
                      onPressed: _busy ? null : _takePhoto,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.videocam_outlined),
                      label: const Text('Grabar un vídeo'),
                      onPressed: _busy ? null : () => _pickVideo(ImageSource.camera),
                    ),
                  ),
                ],
              ),
            ],
            if (progress != null && progress.$2 > 1) ...[
              const SizedBox(height: 12),
              Text('Preparando ${progress.$1} de ${progress.$2} fotos…'),
              const SizedBox(height: 6),
              LinearProgressIndicator(value: progress.$1 / progress.$2),
            ],
            if (_failed.isNotEmpty && !_busy) ...[
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.error_outline),
                  title: Text(
                    _failed.length == 1
                        ? '1 foto no se ha podido preparar'
                        : '${_failed.length} fotos no se han podido preparar',
                  ),
                  trailing: TextButton(onPressed: () => _import([..._failed]), child: const Text('Reintentar')),
                ),
              ),
            ],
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
                            onPressed: () => _changed(() => _media.remove(m)),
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
              onChanged: (_) => _changed(() {}),
            ),
            const SizedBox(height: 8),
            // Por defecto, la fecha de la foto; «Hoy» solo si no la trae.
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: const Text('¿Cuándo fue?'),
              subtitle: Text(switch (_precision) {
                DatePrecision.unknown => 'No se sabe: irá a «Sin fecha»',
                DatePrecision.day
                    when !_dateChosen && !_fromPhoto && DateUtils.isSameDay(_memoryDate, DateTime.now()) =>
                  'Hoy',
                DatePrecision.day when _fromPhoto => '${fmtDay(_memoryDate)} (fecha de la foto)',
                _ => fmtMemory(_memoryDate, _precision.stored),
              }),
              trailing: const Text('Cambiar'),
              onTap: () async {
                final picked = await pickMemoryDate(context, initial: _memoryDate, precision: _precision);
                if (picked == null) return;
                _changed(() {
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
              // Primero la familia de la app; los demás del árbol, buscándolos.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in _tagChoices(persons))
                    FilterChip(
                      label: Text(displayName(p)),
                      selected: _tagged.contains(p.id),
                      onSelected: (v) => _changed(() => v ? _tagged.add(p.id) : _tagged.remove(p.id)),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.account_tree_outlined),
                    label: const Text('Añadir desde el árbol'),
                    onPressed: _tagFromTree,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: _canPublish ? _publish : null, child: const Text('Publicar')),
          ],
        ),
      ),
    );
  }
}
