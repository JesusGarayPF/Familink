import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../family/person_screen.dart';
import '../memories/photo_viewer.dart';
import '../memory_date.dart';
import '../share_text.dart';
import 'post_detail_screen.dart';
import 'reactions.dart';

class PostCard extends ConsumerWidget {
  const PostCard(this.view, {super.key});
  final PostView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = view.post;
    final session = ref.watch(sessionProvider).requireValue!;
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    void openDetail() =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => PostDetailScreen(postId: p.id)));
    void openAuthor() => Navigator.push(
        context, MaterialPageRoute(builder: (_) => PersonScreen(personId: view.author.id)));
    final old = isOldMemory(p.memoryDate, p.publishedAt, p.datePrecision);
    final sameDay = DateUtils.isSameDay(p.memoryDate, p.publishedAt);
    final saved = ref.watch(savedIdsProvider).value?.contains(p.id) ?? false;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: openAuthor,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: Row(
                children: [
                  PersonAvatar(view.author, radius: 22, ring: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(displayName(view.author),
                            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        Text(
                          old
                              ? (p.datePrecision == 'unknown'
                                  ? 'Ha subido un recuerdo antiguo · ${fmtRelative(p.publishedAt)}'
                                  : 'Ha subido un recuerdo de ${fmtMemory(p.memoryDate, p.datePrecision)} · ${fmtRelative(p.publishedAt)}')
                              : sameDay
                                  ? fmtRelative(p.publishedAt)
                                  : '${fmtRelative(p.publishedAt)} · del ${fmtShort(p.memoryDate)}',
                          style: t.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (view.media.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: DoubleTapLike(
                  onLike: () => ref.read(repoProvider).like(p.id, session.membership.id, kind: mainReaction(ref)),
                  child: PhotoGrid(view.media),
                ),
              ),
            ),
          if (p.body.isNotEmpty)
            InkWell(
              onTap: openDetail,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                  p.body,
                  style: view.media.isEmpty ? t.titleLarge?.copyWith(height: 1.35) : t.bodyLarge?.copyWith(height: 1.35),
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          if (view.tagged.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final person in view.tagged)
                    ActionChip(
                      avatar: PersonAvatar(person, radius: 11),
                      label: Text(displayName(person)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.push(
                          context, MaterialPageRoute(builder: (_) => PersonScreen(personId: person.id))),
                    ),
                ],
              ),
            ),
          if (view.reactionCounts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Align(alignment: Alignment.centerLeft, child: ReactionSummary(view)),
            ),
          // Reaccionar · Comentar · Compartir · Guardar. La letra de esta fila
          // no pasa de un tamaño para que quepan los cuatro en el móvil.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
              child: Row(
                children: [
                  Expanded(child: ReactionButton(view)),
                  Expanded(
                    child: PostAction(
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: view.comments == 0 ? 'Comentar' : '${view.comments} coment.',
                      tooltip: view.comments == 0 ? null : '${view.comments} comentarios',
                      onTap: openDetail,
                    ),
                  ),
                  Expanded(
                    child: Builder(
                      builder: (context) => PostAction(
                        icon: const Icon(Icons.share_outlined),
                        label: 'Compartir',
                        tooltip: 'Contarlo por WhatsApp u otra app (sin las fotos)',
                        onTap: () => shareOutside(context, ref, postShareText(view)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PostAction(
                      icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                      label: saved ? 'Guardada' : 'Guardar',
                      tooltip: saved ? 'Quitar de mis guardadas' : 'Guardar en mi perfil para verla luego',
                      selected: saved,
                      onTap: () async {
                        await ref.read(repoProvider).setSaved(session.person.id, p.id, !saved);
                        if (context.mounted && !saved) {
                          showMessage(context, 'Guardada en tu perfil, en «Guardadas»');
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Una foto a lo ancho; varias, en mosaico con «+N».
class PhotoGrid extends StatelessWidget {
  const PhotoGrid(this.media, {super.key});
  final List<MediaFile> media;

  @override
  Widget build(BuildContext context) {
    if (media.isEmpty) return const SizedBox.shrink();
    void open(int i) => Navigator.push(
        context, MaterialPageRoute(builder: (_) => PhotoViewer(media: media, initial: i)));
    Widget tile(int i, {bool more = false}) => GestureDetector(
          onTap: () => open(i),
          child: Stack(
            fit: StackFit.expand,
            children: [
              MediaThumb(media[i]),
              if (more)
                Container(
                  color: Colors.black54,
                  alignment: Alignment.center,
                  child: Text('+${media.length - 3}',
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        );

    if (media.length == 1) return AspectRatio(aspectRatio: 4 / 3, child: tile(0));
    if (media.length == 2) {
      return AspectRatio(
        aspectRatio: 2,
        child: Row(children: [
          Expanded(child: tile(0)),
          const SizedBox(width: 3),
          Expanded(child: tile(1)),
        ]),
      );
    }
    // Tres o más: una grande a la izquierda y dos apiladas a la derecha.
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Row(
        children: [
          Expanded(flex: 2, child: tile(0)),
          const SizedBox(width: 3),
          Expanded(
            child: Column(children: [
              Expanded(child: tile(1)),
              const SizedBox(height: 3),
              Expanded(child: tile(2, more: media.length > 3)),
            ]),
          ),
        ],
      ),
    );
  }
}
