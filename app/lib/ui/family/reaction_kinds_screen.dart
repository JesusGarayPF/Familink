import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart' show stickerPrefix;
import '../common.dart';
import '../feed/reactions.dart';

/// Las reacciones propias de la familia. Las edita quien administra.
class ReactionKindsScreen extends ConsumerWidget {
  const ReactionKindsScreen({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, [ReactionKind? kind]) async {
    final emoji = TextEditingController(text: kind?.emoji);
    final label = TextEditingController(text: kind?.label);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => TextDiscardGuard(
        controllers: [emoji, label],
        child: AlertDialog(
          title: Text(kind == null ? 'Nueva reacción' : 'Editar reacción'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emoji,
                autofocus: true,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 40),
                decoration: const InputDecoration(labelText: 'Emoji', hintText: '🥘'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: label,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Qué significa', hintText: 'Como la de la abuela'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Guardar')),
          ],
        ),
      ),
    );
    if (ok != true || emoji.text.trim().isEmpty || label.text.trim().isEmpty) return;
    final s = ref.read(sessionProvider).requireValue!;
    await ref.read(repoProvider).saveReactionKind(s, id: kind?.id, emoji: emoji.text.trim(), label: label.text.trim());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final stickers = ref.watch(stickersProvider).value ?? const <Sticker>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Reacciones de la familia')),
      floatingActionButton: session.isAdmin
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add_reaction_outlined),
              label: const Text('Añadir'),
              onPressed: () => _edit(context, ref),
            )
          : null,
      body: ref
          .watch(reactionKindsProvider)
          .ui(
            (kinds) => ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Las reacciones que puede usar la familia en las publicaciones. La primera es la del doble '
                    'toque. ${session.isAdmin ? 'Toca una para cambiarla.' : 'Solo quien administra puede cambiarlas.'}',
                  ),
                ),
                for (final (i, k) in kinds.indexed)
                  ListTile(
                    leading: Text(k.emoji, style: const TextStyle(fontSize: 34)),
                    title: Text(k.label),
                    subtitle: i == 0 ? const Text('Principal (doble toque)') : null,
                    onTap: session.isAdmin ? () => _edit(context, ref, k) : null,
                    trailing: session.isAdmin && kinds.length > 1
                        ? IconButton(
                            tooltip: 'Quitar',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              final ok = await confirmAction(
                                context,
                                title: '¿Quitar ${k.emoji}?',
                                message: 'Ya no se podrá elegir. Las reacciones ya dadas se conservan.',
                                action: 'Quitar',
                              );
                              if (ok) await ref.read(repoProvider).deleteReactionKind(session, k.id);
                            },
                          )
                        : null,
                  ),
                const SectionTitle('Pegatinas de la familia'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    stickers.isEmpty
                        ? 'Todavía no hay pegatinas. Se crean desde «Reaccionar» en una publicación.'
                        : 'Quien creó una pegatina o quien administra puede borrarla.',
                  ),
                ),
                for (final st in stickers)
                  ListTile(
                    leading: SizedBox(width: 48, child: ReactionGlyph('$stickerPrefix${st.id}', size: 32)),
                    title: Text(st.name),
                    trailing: ref.read(repoProvider).canDeleteSticker(session, st)
                        ? IconButton(
                            tooltip: 'Borrar la pegatina',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => confirmDeleteSticker(context, ref, st),
                          )
                        : null,
                  ),
              ],
            ),
          ),
    );
  }
}
