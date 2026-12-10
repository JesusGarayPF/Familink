// Hoja «Comentarios y reacciones» (Figma, Componentes · Hoja Comentarios,
// estados Leyendo y Escribiendo): arriba, en fila, quién ha reaccionado y
// con qué (tú primero); debajo, los comentarios; abajo, tu foto y el campo
// para escribir, con @menciones y comentario de voz.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../chat/voice_note.dart';
import '../common.dart';
import '../design.dart';
import '../icons.dart';
import '../mention_bar.dart';
import 'post_detail_screen.dart' show CommentTile;
import 'reactions.dart';

Future<void> showCommentsSheet(BuildContext context, String postId, {bool write = false}) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => CommentsSheet(postId: postId, autofocus: write),
    );

class CommentsSheet extends ConsumerStatefulWidget {
  const CommentsSheet({super.key, required this.postId, this.autofocus = false});
  final String postId;
  final bool autofocus;

  @override
  ConsumerState<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends ConsumerState<CommentsSheet> {
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.isEmpty) return;
    final s = ref.read(sessionProvider).requireValue!;
    await ref.read(repoProvider).addComment(s, widget.postId, body);
    _text.clear();
  }

  Future<void> _voice() async {
    final note = await recordVoiceNote(context);
    if (note == null || !mounted) return;
    final s = ref.read(sessionProvider).requireValue!;
    await ref.read(repoProvider).addVoiceComment(s, widget.postId, recordedPath: note.$1, seconds: note.$2);
  }

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final s = ref.watch(sessionProvider).requireValue!;
    final reactors = [...ref.watch(reactorsProvider(widget.postId)).value ?? const <(Person, String)>[]]
      // Tú primero, como en el diseño.
      ..sort((a, b) => (a.$1.id == s.person.id ? 0 : 1).compareTo(b.$1.id == s.person.id ? 0 : 1));
    final comments = ref.watch(commentsProvider(widget.postId)).value ?? const [];
    final canSend = _text.text.trim().isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Comentarios y reacciones',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: k.text)),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            if (reactors.isNotEmpty)
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: reactors.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (context, i) {
                    final (person, kind) = reactors[i];
                    final me = person.id == s.person.id;
                    return Semantics(
                      label: '${me ? 'Tú' : displayName(person)}: reacción',
                      child: SizedBox(
                        width: 64,
                        child: Column(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                PersonAvatar(person, radius: 24),
                                Positioned(
                                  right: -4,
                                  bottom: -4,
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.surface, shape: BoxShape.circle),
                                    child: ReactionGlyph(kind, size: 14),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(me ? 'Tú' : displayName(person),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 13, color: k.textSoft)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            const Divider(height: 1, indent: 20, endIndent: 20),
            Expanded(
              child: comments.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text('Nadie ha comentado todavía. ¿Empiezas tú?',
                            textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: k.textSoft)),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      children: [for (final c in comments) CommentTile(c)],
                    ),
            ),
            MentionBar(controller: _text),
            const Divider(height: 1),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                child: Row(
                  children: [
                    PersonAvatar(s.person, radius: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _text,
                        autofocus: widget.autofocus,
                        maxLength: 2000,
                        minLines: 1,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(hintText: 'Escribe un comentario…', counterText: ''),
                      ),
                    ),
                    if (!canSend)
                      IconButton(tooltip: 'Comentario de voz', icon: const Icon(Icons.mic_none), onPressed: _voice),
                    IconButton.filled(
                      tooltip: 'Enviar',
                      icon: const Icon(PhosphorIconsRegular.paperPlaneTilt),
                      onPressed: canSend ? _send : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
