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
        Widget option(String kind, Widget glyph, String label, {VoidCallback? onLongPress}) => InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.pop(sheet, kind),
              onLongPress: onLongPress,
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
                  if (stickers.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('Mantén pulsada una pegatina tuya para borrarla.',
                          textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
                    ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final st in stickers)
                        option('$stickerPrefix${st.id}', ReactionGlyph('$stickerPrefix${st.id}', size: 40), st.name,
                            onLongPress: () => confirmDeleteSticker(sheet, ref, st)),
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

/// Elegir reacción para una publicación: la bandeja flotante encima del
/// botón (o la hoja si no hay botón al que anclarla).
Future<void> pickReaction(BuildContext context, WidgetRef ref, PostView view) async {
  final session = ref.read(sessionProvider).requireValue!;
  final chosen = await showReactionTray(context, ref, current: view.myReaction);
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


/// Pregunta y borra una pegatina, con «Deshacer». Solo quien la creó o un
/// administrador; a los demás se les dice quién puede.
Future<void> confirmDeleteSticker(BuildContext context, WidgetRef ref, Sticker st) async {
  final session = ref.read(sessionProvider).requireValue!;
  final repo = ref.read(repoProvider);
  if (!repo.canDeleteSticker(session, st)) {
    showMessage(context, 'Solo quien creó esta pegatina o un administrador puede borrarla');
    return;
  }
  final ok = await confirmAction(context,
      title: '¿Borrar la pegatina «${st.name}»?',
      message: 'Ya no se podrá elegir. Las reacciones ya dadas con ella se quedan.',
      action: 'Borrar');
  if (!ok) return;
  await repo.deleteSticker(session, st.id);
  if (context.mounted) showMessage(context, 'Pegatina borrada', onUndo: () => repo.restoreSticker(st.id));
}


/// «Bandeja de reacciones» (Figma): una tarjeta flotante encima del botón
/// con dos pestañas, «Emojis» (las de la familia) y «Familia» (pegatinas).
/// Tocar la que ya tienes la quita. Devuelve la elegida.
Future<String?> showReactionTray(BuildContext context, WidgetRef ref, {String? current}) {
  final box = context.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) return chooseReaction(context, ref, current: current);
  final anchor = box.localToGlobal(Offset.zero) & box.size;
  return Navigator.of(context).push(_TrayRoute(anchor: anchor, current: current));
}

class _TrayRoute extends PopupRoute<String> {
  _TrayRoute({required this.anchor, this.current});
  final Rect anchor;
  final String? current;

  @override
  Color? get barrierColor => Colors.black12;
  @override
  bool get barrierDismissible => true;
  @override
  String? get barrierLabel => 'Cerrar las reacciones';
  @override
  Duration get transitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    final screen = MediaQuery.sizeOf(context);
    const width = 340.0;
    final w = width.clamp(0.0, screen.width - 24);
    final left = (anchor.center.dx - w / 2).clamp(12.0, screen.width - w - 12);
    // Encima del botón; si no cabe, debajo.
    final above = anchor.top > 200;
    return Stack(
      children: [
        Positioned(
          left: left,
          width: w,
          bottom: above ? screen.height - anchor.top + 8 : null,
          top: above ? null : anchor.bottom + 8,
          child: FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              alignment: above ? Alignment.bottomCenter : Alignment.topCenter,
              scale: Tween(begin: 0.9, end: 1.0).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutBack)),
              child: _Tray(current: current),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tray extends ConsumerStatefulWidget {
  const _Tray({this.current});
  final String? current;

  @override
  ConsumerState<_Tray> createState() => _TrayState();
}

class _TrayState extends ConsumerState<_Tray> {
  late bool _family = widget.current?.startsWith(stickerPrefix) ?? false;

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final scheme = Theme.of(context).colorScheme;
    final kinds = ref.watch(reactionKindsProvider).value ?? const <ReactionKind>[];
    final stickers = ref.watch(stickersProvider).value ?? const <Sticker>[];
    Widget tab(String label, bool on, VoidCallback tap) => Semantics(
          selected: on,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: tap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: on ? k.chip : null, borderRadius: BorderRadius.circular(999)),
              child: Text(label, style: TextStyle(fontSize: 16, color: on ? k.onChip : k.textSoft)),
            ),
          ),
        );
    Widget option(String kind, Widget glyph, String label, {VoidCallback? onLongPress}) => Tooltip(
          message: label,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.pop(context, kind),
            onLongPress: onLongPress,
            child: Container(
              width: 48,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: widget.current == kind ? scheme.primaryContainer : null,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Semantics(label: label, child: glyph),
            ),
          ),
        );
    return Material(
      color: scheme.surface,
      elevation: 6,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              tab('Emojis', !_family, () => setState(() => _family = false)),
              tab('Familia', _family, () => setState(() => _family = true)),
            ]),
            const SizedBox(height: 6),
            if (!_family)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  for (final kd in kinds) option(kd.emoji, Text(kd.emoji, style: const TextStyle(fontSize: 30)), kd.label),
                ],
              )
            else
              Wrap(
                children: [
                  for (final st in stickers)
                    option('$stickerPrefix${st.id}', ReactionGlyph('$stickerPrefix${st.id}', size: 30), st.name,
                        onLongPress: () => confirmDeleteSticker(context, ref, st)),
                  Tooltip(
                    message: 'Crear una pegatina',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () async {
                        final id = await Navigator.push<String>(
                            context, MaterialPageRoute(builder: (_) => const StickerEditorScreen()));
                        if (id != null && context.mounted) Navigator.pop(context, '$stickerPrefix$id');
                      },
                      child: const SizedBox(width: 48, height: 52, child: Icon(Icons.add_photo_alternate_outlined)),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
