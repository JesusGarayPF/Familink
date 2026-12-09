import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../../sync/sync_service.dart';
import '../common.dart';
import '../create_sheet.dart';
import '../components.dart';
import 'story_viewer.dart';

/// Historias de Inicio (componente «Historia» de Figma): primero la tuya,
/// luego las que no has visto (anillo ámbar y nombre en Medium) y después
/// las ya vistas (borde gris). La miniatura enseña lo compartido, no la cara.
class MemberCarousel extends ConsumerWidget {
  const MemberCarousel({super.key});

  /// Lo que no has visto cuenta como «nuevo» durante estos días.
  static const fresh = Duration(days: 7);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reels = ref.watch(reelsProvider).value;
    final seen = ref.watch(storiesSeenProvider).value ?? const <String, DateTime>{};
    if (reels == null) return const SizedBox(height: 104);
    final me = ref.watch(sessionProvider).requireValue!.person.id;
    final sync = ref.watch(syncServiceProvider);
    final now = DateTime.now();
    bool isNew(MemberReel r) {
      final latest = r.latest;
      if (latest == null || now.difference(latest) > fresh) return false;
      final s = seen[r.member.person.id];
      return s == null || latest.isAfter(s);
    }

    final mine = reels.where((r) => r.member.person.id == me).firstOrNull;
    final others = reels.where((r) => r.member.person.id != me && r.posts.isNotEmpty).toList()
      ..sort((a, b) {
        final byNew = (isNew(b) ? 1 : 0) - (isNew(a) ? 1 : 0);
        return byNew != 0 ? byNew : b.latest!.compareTo(a.latest!);
      });
    final hasMine = mine != null && mine.posts.isNotEmpty;
    final withContent = [if (hasMine) mine, ...others];

    void open(MemberReel reel) => Navigator.push(
          context,
          PageRouteBuilder(
            opaque: false,
            transitionDuration: const Duration(milliseconds: 300),
            pageBuilder: (_, _, _) => StoryViewer(reels: withContent, initialPersonId: reel.member.person.id),
            transitionsBuilder: (_, a, _, child) => FadeTransition(
              opacity: a,
              child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(a), child: child),
            ),
          ),
        );

    return SizedBox(
      height: 78 + 6 + MediaQuery.textScalerOf(context).scale(16) + 4,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          // La tuya cambia mientras tus fotos se suben o si falló la subida
          // (solo si lo último tuyo es de hoy: lo antiguo ya está subido).
          ValueListenableBuilder(
            valueListenable: sync.uploadState,
            builder: (context, upload, _) {
              final recent = hasMine && now.difference(mine.latest!) < const Duration(days: 1);
              final state = !hasMine
                  ? StoryState.mineEmpty
                  : recent && upload == UploadState.uploading
                      ? StoryState.uploading
                      : recent && upload == UploadState.failed
                          ? StoryState.error
                          : StoryState.mine;
              return StoryTile(
                state: state,
                label: 'Tu historia',
                thumb: hasMine ? storyThumb(mine) : null,
                onTap: switch (state) {
                  StoryState.mineEmpty => () => showCreateSheet(context, ref),
                  StoryState.error => () => sync.syncFiles(),
                  _ => () => open(mine!),
                },
                onAdd: () => showCreateSheet(context, ref),
              );
            },
          ),
          for (final r in others)
            StoryTile(
              state: isNew(r) ? StoryState.fresh : StoryState.seen,
              label: displayName(r.member.person),
              thumb: storyThumb(r),
              onTap: () => open(r),
            ),
        ],
      ),
    );
  }
}

/// Miniatura de una historia: la última foto o vídeo; si solo hay texto, el
/// degradado de la persona con el principio del texto.
Widget storyThumb(MemberReel reel) {
  if (reel.thumbs.isNotEmpty) return MediaThumb(reel.thumbs.first);
  final person = reel.member.person;
  final text = reel.posts.isEmpty ? '' : reel.posts.first.post.body;
  return DecoratedBox(
    decoration: BoxDecoration(gradient: personGradient(person)),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Center(
        child: text.isEmpty
            ? PersonAvatar(person, radius: 18)
            : Text(text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, height: 1.2, color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    ),
  );
}
