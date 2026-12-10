import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../common.dart';
import '../download.dart';
import '../memory_date.dart';

/// Visor a pantalla completa del original, con sus tres fechas.
class PhotoViewer extends ConsumerStatefulWidget {
  const PhotoViewer({super.key, required this.media, this.initial = 0});
  final List<MediaFile> media;
  final int initial;

  @override
  ConsumerState<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends ConsumerState<PhotoViewer> {
  late final PageController _pages = PageController(initialPage: widget.initial);
  late final List<MediaFile> _items = [...widget.media];
  late int _index = widget.initial;

  Future<void> _changeDate() async {
    final m = _items[_index];
    final picked = await pickMemoryDate(context,
        initial: m.memoryDate, precision: DatePrecision.of(m.datePrecision));
    if (picked == null) return;
    final (d, precision) = picked;
    await ref.read(repoProvider).setMediaMemoryDate(m.id, d, precision: precision.stored);
    setState(() => _items[_index] = m.copyWith(memoryDate: d, datePrecision: Value(precision.stored)));
  }

  @override
  Widget build(BuildContext context) {
    final m = _items[_index];
    const white = TextStyle(color: Colors.white, fontSize: 16);
    const dim = TextStyle(color: Colors.white70, fontSize: 15);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_index + 1} de ${_items.length}'),
        actions: [
          IconButton(
            tooltip: 'Descargar esta foto',
            icon: const Icon(Icons.download_outlined),
            onPressed: () => downloadMedia(context, [_items[_index]]),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: _items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => InteractiveViewer(
                maxScale: 5,
                child: Center(child: OriginalImage(_items[i])),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.datePrecision == 'unknown'
                              ? 'Recuerdo sin fecha'
                              : 'Recuerdo de ${fmtMemory(m.memoryDate, m.datePrecision)}',
                          style: white,
                        ),
                      ),
                      TextButton(
                        onPressed: _changeDate,
                        style: TextButton.styleFrom(foregroundColor: Colors.white),
                        child: const Text('Cambiar fecha'),
                      ),
                    ],
                  ),
                  Text(
                    m.capturedAt == null
                        ? 'La foto no trae fecha de captura'
                        : 'Hecha el ${fmtDay(m.capturedAt!)} a las ${fmtTime(m.capturedAt!)}',
                    style: dim,
                  ),
                  Text('Subida el ${fmtDay(m.createdAt)}', style: dim),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// El original de una foto. Si llegó de otro dispositivo y aquí solo está
/// la miniatura, la muestra mientras descarga el original de un servidor.
class OriginalImage extends ConsumerStatefulWidget {
  const OriginalImage(this.media, {super.key});
  final MediaFile media;

  @override
  ConsumerState<OriginalImage> createState() => _OriginalImageState();
}

class _OriginalImageState extends ConsumerState<OriginalImage> {
  late bool _have = File(widget.media.originalPath).existsSync();
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (!_have) _fetch();
  }

  Future<void> _fetch() async {
    final ok = await ref
        .read(syncServiceProvider)
        .fetchFile('originales', p.basename(widget.media.originalPath));
    if (mounted) setState(() => ok ? _have = true : _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_have) return MediaThumb(widget.media, original: true);
    return Stack(
      alignment: Alignment.center,
      children: [
        MediaThumb(widget.media),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
          child: Text(
            _failed ? 'El original está en un servidor apagado' : 'Descargando el original…',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
