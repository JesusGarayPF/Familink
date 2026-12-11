import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/providers.dart';
import '../common.dart';
import 'album_qr.dart';
import 'photo_viewer.dart';
import 'timeline_grid.dart';

class AlbumScreen extends ConsumerWidget {
  const AlbumScreen({super.key, required this.albumId});
  final String albumId;

  Future<void> _addFromPhone(BuildContext context, WidgetRef ref) async {
    final picked = await ImagePicker().pickMultiImage(requestFullMetadata: true);
    if (picked.isEmpty) return;
    final session = ref.read(sessionProvider).requireValue!;
    final repo = ref.read(repoProvider);
    final result = await repo.importPhotos(session, picked);
    await repo.addToAlbum(session, albumId, result.media.map((m) => m.id));
  }

  Future<void> _addFromArchive(BuildContext context, WidgetRef ref) async {
    final ids = await Navigator.push<Set<String>>(
      context,
      MaterialPageRoute(builder: (_) => const _SelectFromArchive()),
    );
    if (ids == null || ids.isEmpty) return;
    final session = ref.read(sessionProvider).requireValue!;
    await ref.read(repoProvider).addToAlbum(session, albumId, ids);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    return ref.watch(albumProvider(albumId)).ui((detail) {
      if (detail == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Ya no está',
            message: 'Este álbum se ha borrado.',
          ),
        );
      }
      final a = detail.album;
      final isOwner = a.authorMembershipId == session.membership.id;
      final canAdd = a.collaborative || isOwner;
      return Scaffold(
        appBar: AppBar(
          title: Text(a.title),
          actions: [
            IconButton(
              tooltip: 'Código QR del álbum',
              icon: const Icon(Icons.qr_code_2),
              onPressed: () => showAlbumQr(context, session.family.id, a.id, a.title),
            ),
            if (isOwner || session.isAdmin)
              IconButton(
                tooltip: 'Borrar álbum',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final ok = await confirmAction(
                    context,
                    title: '¿Borrar el álbum?',
                    message: 'Solo se borra el álbum. Las fotos siguen en Recuerdos.',
                  );
                  if (!ok) return;
                  await ref.read(repoProvider).deleteAlbum(session, albumId);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
          ],
        ),
        floatingActionButton: canAdd
            ? FloatingActionButton.extended(
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Añadir fotos'),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (sheet) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.smartphone),
                          title: const Text('Desde el móvil'),
                          onTap: () {
                            Navigator.pop(sheet);
                            _addFromPhone(context, ref);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.photo_library_outlined),
                          title: const Text('Del archivo familiar'),
                          onTap: () {
                            Navigator.pop(sheet);
                            _addFromArchive(context, ref);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : null,
        body: detail.media.isEmpty
            ? EmptyState(
                icon: Icons.photo_album_outlined,
                title: 'Álbum vacío',
                message: canAdd ? 'Pulsa «Añadir fotos» para empezar.' : 'Todavía no hay fotos.',
              )
            : GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  for (final (i, m) in detail.media.indexed)
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PhotoViewer(media: detail.media, initial: i),
                        ),
                      ),
                      onLongPress: m.authorMembershipId == session.membership.id || isOwner || session.isAdmin
                          ? () async {
                              final ok = await confirmAction(
                                context,
                                title: '¿Quitar del álbum?',
                                message: 'La foto sigue en Recuerdos.',
                                action: 'Quitar',
                              );
                              if (ok) await ref.read(repoProvider).removeFromAlbum(albumId, m.id);
                            }
                          : null,
                      child: MediaThumb(m),
                    ),
                ],
              ),
      );
    });
  }
}

class _SelectFromArchive extends StatefulWidget {
  const _SelectFromArchive();

  @override
  State<_SelectFromArchive> createState() => _SelectFromArchiveState();
}

class _SelectFromArchiveState extends State<_SelectFromArchive> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selected.isEmpty ? 'Elige fotos' : '${_selected.length} elegidas'),
        actions: [
          TextButton(
            onPressed: _selected.isEmpty ? null : () => Navigator.pop(context, _selected),
            child: const Text('Añadir'),
          ),
        ],
      ),
      body: TimelineGrid(
        selected: _selected,
        onSelect: (m) => setState(() => _selected.contains(m.id) ? _selected.remove(m.id) : _selected.add(m.id)),
      ),
    );
  }
}
