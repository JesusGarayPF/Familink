import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme.dart' show Brand;
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import 'list_screen.dart';
import 'santa_screen.dart';

const _templates = ['La compra', 'Maleta del viaje', 'Tareas de casa', 'Cena de Navidad'];
const _eventTemplates = ['Qué lleva cada uno', 'La compra', 'Cosas para llevar', 'Tareas'];

void openList(BuildContext context, String id) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => ListScreen(listId: id)));

/// Pide el nombre y crea una lista; con [eventId], dentro de ese plan.
Future<void> newListDialog(BuildContext context, WidgetRef ref, {String? eventId}) async {
  final templates = eventId == null ? _templates : _eventTemplates;
  final c = TextEditingController(text: eventId == null ? '' : _eventTemplates.first);
  final title = await showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => TextDiscardGuard(
        controllers: [c],
        child: AlertDialog(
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
                  for (final t in templates) ActionChip(label: Text(t), onPressed: () => setState(() => c.text = t)),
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
    ),
  );
  if (title == null || title.trim().isEmpty) return;
  final s = ref.read(sessionProvider).requireValue!;
  final id = await ref.read(repoProvider).createList(s, title.trim(), eventId: eventId);
  if (context.mounted) openList(context, id);
}

/// Abre la lista de deseos de [owner]; si aún no tiene, la crea.
Future<void> openWishes(BuildContext context, WidgetRef ref, Person owner) async {
  final s = ref.read(sessionProvider).requireValue!;
  final lists = ref.read(listsProvider).value ?? const <ListSummary>[];
  final existing = lists.where((l) => l.isWishes && l.list.ownerPersonId == owner.id).firstOrNull;
  final id =
      existing?.list.id ??
      await ref
          .read(repoProvider)
          .createList(s, 'Deseos de ${displayName(owner)}', kind: 'wishes', ownerPersonId: owner.id);
  if (context.mounted) openList(context, id);
}

/// Todas las listas juntas (las de cada plan, las sueltas de antes, los
/// deseos y los amigos invisibles). Se abre desde Calendario.
class ListsScreen extends ConsumerWidget {
  const ListsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    return Scaffold(
      appBar: AppBar(title: const Text('Listas')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'nueva-lista',
        icon: const Icon(Icons.playlist_add),
        label: const Text('Nueva lista'),
        onPressed: () => newListDialog(context, ref),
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
                child: Text('Lo normal es crearlas dentro de un plan («Qué lleva cada uno»). Aquí salen todas juntas.'),
              ),
            for (final l in normal) ListCard(l, onTap: () => openList(context, l.list.id)),
            SectionTitle(
              'Listas de deseos',
              trailing: hasMine
                  ? null
                  : TextButton.icon(
                      onPressed: () => openWishes(context, ref, session.person),
                      icon: const Icon(Icons.card_giftcard),
                      label: const Text('Crear la mía'),
                    ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Cada uno apunta lo que le gustaría. Los demás reservan el regalo sin que se entere.'),
            ),
            for (final l in wishes)
              WishCard(l, isMine: l.list.ownerPersonId == session.person.id, onTap: () => openList(context, l.list.id)),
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

class ListCard extends StatelessWidget {
  const ListCard(
    this.s, {
    super.key,
    required this.onTap,
    this.margin = const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
  });
  final ListSummary s;
  final VoidCallback onTap;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final progress = s.total == 0 ? 0.0 : s.done / s.total;
    return Card(
      margin: margin,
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
                  gradient: const LinearGradient(colors: [Brand.sage, Color(0xFF3F5A4B)]),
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

class WishCard extends StatelessWidget {
  const WishCard(this.s, {super.key, required this.isMine, required this.onTap});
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
                      Text(
                        isMine ? 'Mis deseos' : s.list.title,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        s.total == 1 ? '1 deseo' : '${s.total} deseos',
                        style: const TextStyle(color: Colors.white70),
                      ),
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
