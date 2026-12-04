import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../common.dart';
import 'post_card.dart';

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
                  for (final c in comments)
                    ListTile(
                      leading: PersonAvatar(c.author, radius: 18),
                      title: Text(displayName(c.author), style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(c.comment.body, style: Theme.of(context).textTheme.bodyLarge),
                      trailing: c.comment.authorMembershipId == session.membership.id || session.isAdmin
                          ? IconButton(
                              tooltip: 'Borrar comentario',
                              icon: const Icon(Icons.close),
                              onPressed: () async {
                                final ok = await confirmAction(context,
                                    title: '¿Borrar el comentario?', message: 'No se podrá recuperar.');
                                if (ok) await ref.read(repoProvider).deleteComment(c.comment.id);
                              },
                            )
                          : null,
                    ),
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
                    const SizedBox(width: 8),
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
