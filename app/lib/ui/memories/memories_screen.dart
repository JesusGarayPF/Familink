import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../common.dart';
import '../design.dart';
import '../capsules/capsules_tab.dart';
import '../stories/stories.dart';
import 'album_qr.dart';
import 'album_screen.dart';
import 'search_screen.dart';
import 'timeline_grid.dart';

/// Recuerdos: todas las fotos por fecha, y los álbumes.
class MemoriesScreen extends ConsumerWidget {
  const MemoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Recuerdos'),
          actions: [
            if (canScanQr)
              IconButton(
                tooltip: 'Escanear el QR de un álbum',
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: () => scanAlbumQr(context, ref),
              ),
            IconButton(
              tooltip: 'Buscar',
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            tabs: [
              Tab(text: 'Fotos'),
              Tab(text: 'Álbumes'),
              Tab(text: 'Voces'),
              Tab(text: 'Cápsulas'),
            ],
          ),
        ),
        body: const TabBarView(children: [TimelineGrid(), _AlbumsTab(), StoriesTab(), CapsulesTab()]),
      ),
    );
  }
}

class _AlbumsTab extends ConsumerWidget {
  const _AlbumsTab();

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final title = TextEditingController();
    var collaborative = true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Nuevo álbum'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nombre', hintText: 'Navidad 2026'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Todos pueden añadir fotos'),
                value: collaborative,
                onChanged: (v) => setState(() => collaborative = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Crear')),
          ],
        ),
      ),
    );
    if (ok != true || title.text.trim().isEmpty) return;
    final session = ref.read(sessionProvider).requireValue!;
    final id = await ref.read(repoProvider).createAlbum(session, title.text.trim(), collaborative: collaborative);
    if (context.mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => AlbumScreen(albumId: id)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      floatingActionButton: AboveNav(
        child: FloatingActionButton.extended(
          heroTag: 'nuevo-album',
          icon: const Icon(Icons.add),
          label: const Text('Nuevo álbum'),
          onPressed: () => _create(context, ref),
        ),
      ),
      body: ref.watch(albumsProvider).ui((albums) {
        if (albums.isEmpty) {
          return const EmptyState(
            icon: Icons.collections_bookmark_outlined,
            title: 'Sin álbumes',
            message: 'Agrupa las fotos de un viaje, una boda o una Navidad en un álbum.',
          );
        }
        return GridView.builder(
          padding: EdgeInsets.fromLTRB(12, 12, 12, NavClearance.listBottom(context)),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.82,
          ),
          itemCount: albums.length,
          itemBuilder: (context, i) {
            final a = albums[i];
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AlbumScreen(albumId: a.album.id))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: a.cover == null
                          ? Container(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              alignment: Alignment.center,
                              child: const Icon(Icons.photo_album_outlined, size: 48),
                            )
                          : SizedBox.expand(child: MediaThumb(a.cover!)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    a.album.title,
                    style: Theme.of(context).textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(a.count == 1 ? '1 foto' : '${a.count} fotos'),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
