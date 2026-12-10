import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../common.dart';
import '../feed/post_card.dart';
import 'capsule_composer.dart';
import 'capsules_tab.dart';

/// Una cápsula abierta (o la propia, antes de abrirse).
class CapsuleViewer extends ConsumerStatefulWidget {
  const CapsuleViewer({super.key, required this.capsuleId});
  final String capsuleId;

  @override
  ConsumerState<CapsuleViewer> createState() => _CapsuleViewerState();
}

class _CapsuleViewerState extends ConsumerState<CapsuleViewer> with SingleTickerProviderStateMixin {
  bool _marked = false;
  late final _reveal = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).requireValue!;
    return ref.watch(capsuleProvider(widget.capsuleId)).ui((c) {
      if (c == null || !c.canSeeContent) {
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyState(icon: Icons.lock, title: 'Cápsula cerrada', message: 'Todavía no se puede abrir.'),
        );
      }
      final cap = c.capsule;
      if (c.isOpen && !_marked) {
        _marked = true;
        ref.read(repoProvider).markCapsuleSeen(cap.id);
      }
      final t = Theme.of(context).textTheme;
      return Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 230,
              foregroundColor: Colors.white,
              backgroundColor: const Color(0xFF34312D),
              actions: [
                if (c.isMine && !c.isOpen) ...[
                  IconButton(
                    tooltip: 'Editar',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => CapsuleComposer(existing: c))),
                  ),
                  IconButton(
                    tooltip: 'Cancelar cápsula',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final ok = await confirmAction(context,
                          title: '¿Cancelar la cápsula?', message: 'No se abrirá nunca. Las fotos siguen en tu archivo.');
                      if (!ok) return;
                      await ref.read(repoProvider).cancelCapsule(session, cap.id);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ],
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(gradient: capsuleGradient),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Icon(c.isOpen ? Icons.lock_open : Icons.lock_clock, color: Colors.white70),
                              const SizedBox(width: 6),
                              Text(c.isOpen ? 'Cápsula del tiempo' : fmtUntil(cap.opensAt),
                                  style: const TextStyle(color: Colors.white70, fontSize: 15)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(cap.title,
                              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _reveal,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
                      .animate(CurvedAnimation(parent: _reveal, curve: Curves.easeOutCubic)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            PersonAvatar(c.author, radius: 22, ring: true),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'De ${displayName(c.author)}, escrita el ${fmtDay(cap.createdAt)}',
                                style: t.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          c.recipients.isEmpty
                              ? 'Para toda la familia'
                              : 'Para ${c.recipients.map(displayName).join(', ')}',
                          style: t.bodyMedium,
                        ),
                        if (!c.isOpen)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text('Solo tú puedes verla. Se abrirá para los demás el ${fmtDay(cap.opensAt)}.'),
                              ),
                            ),
                          ),
                        const SizedBox(height: 20),
                        if (cap.message.isNotEmpty)
                          Text(cap.message, style: t.titleLarge?.copyWith(height: 1.45, fontWeight: FontWeight.w400)),
                        const SizedBox(height: 20),
                        if (c.media.isNotEmpty)
                          ClipRRect(borderRadius: BorderRadius.circular(18), child: PhotoGrid(c.media)),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
