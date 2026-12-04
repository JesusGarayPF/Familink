import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import 'list_screen.dart';
import 'santa_screen.dart';

const _templates = ['La compra', 'Maleta del viaje', 'Tareas de casa', 'Cena de Navidad'];

/// Listas compartidas y listas de deseos de cada persona.
class ListsScreen extends ConsumerWidget {
  const ListsScreen({super.key});

  Future<void> _newList(BuildContext context, WidgetRef ref) async {
    final c = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Nueva lista'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: c,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nombre de la lista'),
                onSubmitted: (v) => Navigator.pop(context, v),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in _templates)
                    ActionChip(label: Text(t), onPressed: () => setState(() => c.text = t)),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Crear')),
          ],
        ),
      ),
    );
    if (title == null || title.trim().isEmpty) return;
    final s = ref.read(sessionProvider).requireValue!;
    final id = await ref.read(repoProvider).createList(s, title.trim());
    if (context.mounted) _open(context, id);
  }

  Future<void> _myWishes(BuildContext context, WidgetRef ref, List<ListSummary> lists) async {
    final s = ref.read(sessionProvider).requireValue!;
    final mine = lists.where((l) => l.isWishes && l.list.ownerPersonId == s.person.id).firstOrNull;
    final id = mine?.list.id ??
        await ref.read(repoProvider).createList(s, 'Deseos de ${displayName(s.person)}',
            kind: 'wishes', ownerPersonId: s.person.id);
    if (context.mounted) _open(context, id);
  }

  void _open(BuildContext context, String id) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => ListScreen(listId: id)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    return Scaffold(
      appBar: AppBar(title: const Text('Listas')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'nueva-lista',
        icon: const Icon(Icons.playlist_add),
        label: const Text('Nueva lista'),
        onPressed: () => _newList(context, ref),
      ),
      body: ref.watch(listsProvider).ui((lists) {
        final normal = lists.where((l) => !l.isWishes).toList();
        final wishes = lists.where((l) => l.isWishes).toList();
        final hasMine = wishes.any((l) => l.list.ownerPersonId == session.person.id);
        return ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            const SectionTitle('Listas de la familia'),
            if (normal.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('La compra, la maleta, las tareas… Crea una con «Nueva lista».'),
              ),
            for (final l in normal) _ListCard(l, onTap: () => _open(context, l.list.id)),
            SectionTitle(
              'Listas de deseos',
              trailing: hasMine
                  ? null
                  : TextButton.icon(
                      onPressed: () => _myWishes(context, ref, lists),
                      icon: const Icon(Icons.card_giftcard),
                      label: const Text('Crear la mía'),
                    ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Cada uno apunta lo que le gustaría. Los demás reservan el regalo sin que se entere.'),
            ),
            for (final l in wishes) _WishCard(l, isMine: l.list.ownerPersonId == session.person.id, onTap: () => _open(context, l.list.id)),
            SectionTitle(
              'Amigo invisible',
              trailing: TextButton.icon(
                onPressed: () => createSanta(context, ref),
                icon: const Icon(Icons.redeem),
                label: const Text('Organizar'),
              ),
            ),
            if ((ref.watch(santasProvider).value ?? const []).isEmpty)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text('Sorteo de regalos: cada uno solo ve a quién le toca.'),
              ),
            for (final d in ref.watch(santasProvider).value ?? const <SantaView>[]) SantaCard(d),
          ],
        );
      }),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard(this.s, {required this.onTap});
  final ListSummary s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = s.total == 0 ? 0.0 : s.done / s.total;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [scheme.primary, scheme.tertiary]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.checklist, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.list.title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: progress, minHeight: 6),
                    ),
                    const SizedBox(height: 4),
                    Text(s.total == 0 ? 'Vacía' : '${s.done} de ${s.total} hechos'),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _WishCard extends StatelessWidget {
  const _WishCard(this.s, {required this.isMine, required this.onTap});
  final ListSummary s;
  final bool isMine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final owner = s.owner;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: owner == null ? null : BoxDecoration(gradient: personGradient(owner)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (owner != null)
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: PersonAvatar(owner, radius: 22),
                  ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isMine ? 'Mis deseos' : s.list.title,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                      Text(s.total == 1 ? '1 deseo' : '${s.total} deseos',
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                const Icon(Icons.card_giftcard, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
