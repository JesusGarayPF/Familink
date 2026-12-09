import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../chat/voice_note.dart';
import '../common.dart';
import '../design.dart';
import '../download.dart';
import '../stories/stories.dart' show AudioPlayerBar;
import 'post_card.dart';
import 'reactions.dart';

class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.postId});
  final String postId;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  final _comment = TextEditingController();

  Future<void> _send() async {
    final text = _comment.text.trim();
    if (text.isEmpty) return;
    final session = ref.read(sessionProvider).requireValue!;
    await ref.read(repoProvider).addComment(session, widget.postId, text);
    _comment.clear();
  }

  Future<void> _voice() async {
    final note = await recordVoiceNote(context);
    if (note == null || !mounted) return;
    final session = ref.read(sessionProvider).requireValue!;
    await ref.read(repoProvider).addVoiceComment(session, widget.postId, recordedPath: note.$1, seconds: note.$2);
  }

  Future<void> _delete() async {
    final ok = await confirmAction(
      context,
      title: '¿Borrar la publicación?',
      message: 'Las fotos no se borran: siguen en Recuerdos.',
    );
    if (!ok || !mounted) return;
    final session = ref.read(sessionProvider).requireValue!;
    final repo = ref.read(repoProvider);
    await repo.deletePost(session, widget.postId);
    if (!mounted) return;
    Navigator.pop(context);
    showMessage(context, 'Publicación borrada', onUndo: () => repo.restorePost(session, widget.postId));
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).requireValue!;
    final post = ref.watch(postProvider(widget.postId));
    final comments = ref.watch(commentsProvider(widget.postId)).value ?? const [];
    final canDelete = post.value != null &&
        (post.value!.post.authorMembershipId == session.membership.id || session.isAdmin);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Publicación'),
        actions: [
          if (post.value?.media.isNotEmpty ?? false)
            IconButton(
              tooltip: post.value!.media.length == 1 ? 'Descargar la foto' : 'Descargar las fotos',
              icon: const Icon(Icons.download_outlined),
              onPressed: () => downloadMedia(context, post.value!.media),
            ),
          if (canDelete)
            IconButton(tooltip: 'Borrar', icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: post.ui((view) {
        if (view == null) {
          return const EmptyState(
              icon: Icons.inventory_2_outlined, title: 'Ya no está', message: 'Esta publicación se ha borrado.');
        }
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  PostCard(view),
                  // Si me han etiquetado: puedo llevarla a mi muro (y a mis historias).
                  if (view.tagged.any((p) => p.id == session.person.id) &&
                      view.post.authorMembershipId != session.membership.id)
                    _AddToWall(view),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Publicado el ${fmtDay(view.post.publishedAt)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  if (view.post.body.length > 200)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(view.post.body, style: Theme.of(context).textTheme.bodyLarge),
                    ),
                  const SectionTitle('Comentarios'),
                  if (comments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Nadie ha comentado todavía.'),
                    ),
                  for (final c in comments) _CommentTile(c),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _comment,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(hintText: 'Escribe un comentario'),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(tooltip: 'Comentario de voz', icon: const Icon(Icons.mic_none), onPressed: _voice),
                    IconButton.filled(tooltip: 'Enviar', icon: const Icon(Icons.send), onPressed: _send),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

/// «Sales en esta publicación»: añadirla (o quitarla) de mi muro.
class _AddToWall extends ConsumerWidget {
  const _AddToWall(this.view);
  final PostView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final on = ref.watch(onMyWallProvider(view.post.id)).value ?? false;
    final k = Tokens.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(on ? 'Está en tu muro' : '${displayName(view.author)} te ha etiquetado',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              on
                  ? 'La ven en tu muro y en tus historias, aunque la publicó ${displayName(view.author)}.'
                  : 'Si la añades, saldrá también en tu muro y en tus historias.',
              style: TextStyle(color: k.textSoft),
            ),
            const SizedBox(height: 12),
            on
                ? OutlinedButton(
                    onPressed: () => ref.read(repoProvider).setOnMyWall(view.post.id, session.person.id, false),
                    child: const Text('Quitar de mi muro'),
                  )
                : FilledButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Añadir a mi muro'),
                    onPressed: () => ref.read(repoProvider).setOnMyWall(view.post.id, session.person.id, true),
                  ),
          ],
        ),
      ),
    );
  }
}

/// Un comentario: de texto o de voz, con sus reacciones (emojis o
/// pegatinas). Tocar la carita para reaccionar.
class _CommentTile extends ConsumerWidget {
  const _CommentTile(this.c);
  final CommentView c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final k = Tokens.of(context);
    final mine = c.comment.authorMembershipId == session.membership.id;
    Future<void> react() async {
      final kind = await chooseReaction(context, ref, current: c.myReaction);
      if (kind != null) await ref.read(repoProvider).reactComment(c.comment.id, session.membership.id, kind);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PersonAvatar(c.author, radius: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(displayName(c.author),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    ),
                    const SizedBox(width: 8),
                    Text(fmtRelative(c.comment.createdAt), style: mono(12, k.textSoft)),
                  ],
                ),
                const SizedBox(height: 4),
                if (c.isVoice)
                  AudioPlayerBar(path: c.comment.audioPath!, seconds: c.comment.audioSeconds ?? 0, light: false)
                else
                  Text(c.comment.body, style: Theme.of(context).textTheme.bodyLarge),
                if (c.reactions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final e in c.reactions.entries)
                          InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => ref.read(repoProvider).reactComment(c.comment.id, session.membership.id, e.key),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: c.myReaction == e.key ? k.chip : k.surface,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ReactionGlyph(e.key, size: 18),
                                  const SizedBox(width: 4),
                                  Text('${e.value}', style: mono(13, k.text)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Reaccionar al comentario',
            icon: c.myReaction == null
                ? const Icon(Icons.add_reaction_outlined, size: 22)
                : ReactionGlyph(c.myReaction!, size: 20),
            onPressed: react,
          ),
          if (mine || session.isAdmin)
            IconButton(
              tooltip: 'Borrar comentario',
              icon: const Icon(Icons.close, size: 20),
              onPressed: () async {
                final ok = await confirmAction(context, title: '¿Borrar el comentario?', message: 'No se podrá recuperar.');
                if (ok) await ref.read(repoProvider).deleteComment(c.comment.id);
              },
            ),
        ],
      ),
    );
  }
}
