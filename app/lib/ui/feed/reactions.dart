import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../icons.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../design.dart';

/// La reacción principal de la familia (la primera de su lista).
String mainReaction(WidgetRef ref) =>
    ref.watch(reactionKindsProvider).value?.firstOrNull?.emoji ?? defaultReaction;

/// Elegir reacción: hoja con las de la familia, en grande.
Future<void> pickReaction(BuildContext context, WidgetRef ref, PostView view) async {
  final kinds = ref.read(reactionKindsProvider).value ?? await ref.read(reactionKindsProvider.future) ?? const <ReactionKind>[];
  if (!context.mounted) return;
  final session = ref.read(sessionProvider).requireValue!;
  final chosen = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in kinds)
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.pop(sheet, k.emoji),
                child: Container(
                  width: 96,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: view.myReaction == k.emoji ? Theme.of(sheet).colorScheme.primaryContainer : null,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(k.emoji, style: const TextStyle(fontSize: 36)),
                      const SizedBox(height: 4),
                      Text(k.label, textAlign: TextAlign.center, maxLines: 2),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
  if (chosen != null) await ref.read(repoProvider).react(view.post.id, session.membership.id, chosen);
}

/// Quién ha reaccionado y con qué.
Future<void> showReactors(BuildContext context, WidgetRef ref, String postId) async {
  final list = await ref.read(repoProvider).reactionsOf(postId);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final (person, kind) in list)
            ListTile(
              leading: PersonAvatar(person),
              title: Text(displayName(person)),
              trailing: Text(kind, style: const TextStyle(fontSize: 26)),
            ),
        ],
      ),
    ),
  );
}

/// Botón de reacción: tocar da (o quita) la principal; mantener pulsado
/// abre las de la familia. Icono arriba y texto debajo, como los demás
/// botones de la publicación.
class ReactionButton extends ConsumerWidget {
  const ReactionButton(this.view, {super.key});
  final PostView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final mine = view.myReaction;
    final main = mainReaction(ref);
    return PostAction(
      tooltip: 'Mantén pulsado para elegir reacción',
      label: mine == null ? 'Reaccionar' : 'Tu reacción',
      selected: mine != null,
      count: view.reactionCounts.values.fold<int>(0, (a, b) => a + b),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (c, a) =>
            ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.elasticOut), child: c),
        child: mine == null
            ? const Icon(PhosphorIconsRegular.smiley, key: ValueKey('none'))
            : Text(mine, key: ValueKey(mine), style: const TextStyle(fontSize: 24, height: 1.1)),
      ),
      onTap: () => ref.read(repoProvider).react(view.post.id, session.membership.id, mine ?? main),
      onLongPress: () => pickReaction(context, ref, view),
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
        child: Text(
          sorted.map((e) => '${e.key} ${e.value}').join('   '),
          style: TextStyle(fontSize: 15, color: light ? Colors.white : null, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
