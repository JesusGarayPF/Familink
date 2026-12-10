import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../icons.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../design.dart';
import 'sticker_editor.dart';

/// La reacción principal de la familia (la primera de su lista).
String mainReaction(WidgetRef ref) =>
    ref.watch(reactionKindsProvider).value?.firstOrNull?.emoji ?? defaultReaction;

/// Dibuja una reacción: un emoji o una pegatina de la familia.
class ReactionGlyph extends ConsumerWidget {
  const ReactionGlyph(this.kind, {super.key, this.size = 24});
  final String kind;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kind.startsWith(stickerPrefix)) {
      final id = kind.substring(stickerPrefix.length);
      final sticker = (ref.watch(stickersProvider).value ?? const <Sticker>[]).where((x) => x.id == id).firstOrNull;
      return SizedBox(
        width: size * 1.25,
        height: size * 1.25,
        child: sticker == null
            ? Icon(Icons.sticky_note_2_outlined, size: size)
            : Semantics(
                label: 'Pegatina ${sticker.name}',
                child: Image.file(File(sticker.photoPath), fit: BoxFit.contain, errorBuilder: (_, _, _) => Icon(Icons.sticky_note_2_outlined, size: size)),
              ),
      );
    }
    return Text(kind, style: TextStyle(fontSize: size, height: 1.1));
  }
}

/// Hoja para elegir reacción: las de la familia (emojis) y sus pegatinas,
/// con la opción de crear una nueva. Devuelve la elegida.
Future<String?> chooseReaction(BuildContext context, WidgetRef ref, {String? current}) async {
  final kinds = ref.read(reactionKindsProvider).value ?? await ref.read(reactionKindsProvider.future) ?? const <ReactionKind>[];
  if (!context.mounted) return null;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => Consumer(
      builder: (sheet, ref, _) {
        final stickers = ref.watch(stickersProvider).value ?? const <Sticker>[];
        final scheme = Theme.of(sheet).colorScheme;
        Widget option(String kind, Widget glyph, String label) => InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.pop(sheet, kind),
              child: Container(
                width: 96,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: current == kind ? scheme.primaryContainer : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    SizedBox(height: 52, child: Center(child: glyph)),
                    const SizedBox(height: 4),
                    Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            );
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * 0.8),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in kinds) option(k.emoji, Text(k.emoji, style: const TextStyle(fontSize: 36)), k.label),
                    ],
                  ),
                  const SectionTitle('Pegatinas de la familia'),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final st in stickers)
                        option('$stickerPrefix${st.id}', ReactionGlyph('$stickerPrefix${st.id}', size: 40), st.name),
                      InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () async {
                          final id = await Navigator.push<String>(
                              sheet, MaterialPageRoute(builder: (_) => const StickerEditorScreen()));
                          if (id != null && sheet.mounted) Navigator.pop(sheet, '$stickerPrefix$id');
                        },
                        child: Container(
                          width: 96,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: scheme.outlineVariant),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Column(
                            children: [
                              SizedBox(height: 52, child: Icon(Icons.add_photo_alternate_outlined, size: 36)),
                              SizedBox(height: 4),
                              Text('Crear una pegatina', textAlign: TextAlign.center, maxLines: 2),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Elegir reacción para una publicación.
Future<void> pickReaction(BuildContext context, WidgetRef ref, PostView view) async {
  final session = ref.read(sessionProvider).requireValue!;
  final chosen = await chooseReaction(context, ref, current: view.myReaction);
  if (chosen != null) await ref.read(repoProvider).react(view.post.id, session.membership.id, chosen);
}

/// Quién ha reaccionado y con qué.
Future<void> showReactors(BuildContext context, WidgetRef ref, String postId) async {
  final list = await ref.read(repoProvider).reactionsOf(postId);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    builder: (sheet) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final (person, kind) in list)
            ListTile(
              leading: PersonAvatar(person),
              title: Text(displayName(person)),
              trailing: ReactionGlyph(kind, size: 26),
            ),
        ],
      ),
    ),
  );
}

/// Botón de reacción (Figma, «Botón reaccionar»): tocar abre la bandeja
/// con las reacciones de la familia; con una puesta, el botón dice cuál
/// («Me encanta»). Mantener pulsado da (o quita) la principal. Icono arriba y texto debajo, como los demás
/// botones de la publicación.
class ReactionButton extends ConsumerWidget {
  const ReactionButton(this.view, {super.key});
  final PostView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final mine = view.myReaction;
    final main = mainReaction(ref);
    final kinds = ref.watch(reactionKindsProvider).value ?? const <ReactionKind>[];
    final name = mine == null ? null : kinds.where((k) => k.emoji == mine).firstOrNull?.label;
    return PostAction(
      tooltip: mine == null ? 'Elegir reacción' : 'Cambiar o quitar tu reacción',
      label: mine == null ? 'Reaccionar' : (name ?? 'Tu reacción'),
      selected: mine != null,
      count: view.reactionCounts.values.fold<int>(0, (a, b) => a + b),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (c, a) =>
            ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: c),
        child: mine == null
            ? const Icon(PhosphorIconsRegular.smiley, key: ValueKey('none'))
            : ReactionGlyph(mine, key: ValueKey(mine)),
      ),
      onTap: () => pickReaction(context, ref, view),
      onLongPress: () => ref.read(repoProvider).react(view.post.id, session.membership.id, mine ?? main),
    );
  }
}

/// Un botón de la fila de acciones de una publicación: icono grande con su
/// nombre debajo, para que se entienda sin adivinar.
class PostAction extends StatelessWidget {
  const PostAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.tooltip,
    this.selected = false,
    this.count = 0,
  });
  final Widget icon;

  /// Número junto al icono (reacciones, comentarios); 0 no se muestra.
  final int count;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final String? tooltip;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pal = Palette.of(context);
    final color = selected ? scheme.primary : pal.actionIcon;
    final button = InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 28,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconTheme.merge(data: IconThemeData(color: color, size: 24), child: icon),
                  if (count > 0) ...[
                    const SizedBox(width: 4),
                    Text('$count', style: mono(14, pal.actionCount)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 13, color: selected ? scheme.primary : pal.actionLabel, fontWeight: selected ? FontWeight.w600 : FontWeight.w500),
            ),
          ],
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: tooltip == null ? button : Tooltip(message: tooltip!, child: button),
    );
  }
}

/// Resumen: «❤️ 3  😂 1». Al tocarlo se ve quién.
class ReactionSummary extends ConsumerWidget {
  const ReactionSummary(this.view, {super.key, this.light = false});
  final PostView view;
  final bool light;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (view.reactionCounts.isEmpty) return const SizedBox.shrink();
    final sorted = view.reactionCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => showReactors(context, ref, view.post.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: light ? Colors.white24 : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final e in sorted)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ReactionGlyph(e.key, size: 18),
                  const SizedBox(width: 4),
                  Text('${e.value}',
                      style: TextStyle(fontSize: 15, color: light ? Colors.white : null, fontWeight: FontWeight.w600)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
