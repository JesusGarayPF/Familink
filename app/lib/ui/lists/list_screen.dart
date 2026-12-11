import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';

class ListScreen extends ConsumerStatefulWidget {
  const ListScreen({super.key, required this.listId});
  final String listId;

  @override
  ConsumerState<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends ConsumerState<ListScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  Future<void> _add() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final s = ref.read(sessionProvider).requireValue!;
    await ref.read(repoProvider).addItem(s, widget.listId, text);
    _input.clear();
    _focus.requestFocus(); // para seguir apuntando seguido
  }

  Future<void> _rename(FamilyList l) async {
    final c = TextEditingController(text: l.title);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => TextDiscardGuard(
        controllers: [c],
        child: AlertDialog(
          title: const Text('Cambiar nombre'),
          content: TextField(controller: c, autofocus: true),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Guardar')),
          ],
        ),
      ),
    );
    if (ok == true && c.text.trim().isNotEmpty) await ref.read(repoProvider).renameList(l.id, c.text.trim());
  }

  /// Editar texto y nota de un elemento, o borrarlo.
  Future<void> _editItem(ListItem item, {required bool wishes}) async {
    final body = TextEditingController(text: item.body);
    final note = TextEditingController(text: item.note);
    final repo = ref.read(repoProvider);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => TextDiscardGuard(
        controllers: [body, note],
        child: AlertDialog(
          title: Text(wishes ? 'Editar deseo' : 'Editar'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: body,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: wishes ? 'Qué te gustaría' : 'Texto'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: note,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: wishes ? 'Detalles (talla, color, dónde comprarlo…)' : 'Nota (opcional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () => Navigator.pop(context, 'delete'),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Borrar'),
              style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            ),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(context, 'save'), child: const Text('Guardar')),
          ],
        ),
      ),
    );
    if (result == 'save' && body.text.trim().isNotEmpty) {
      await repo.updateItem(
        item.copyWith(body: body.text.trim(), note: Value(note.text.trim().isEmpty ? null : note.text.trim())),
      );
    } else if (result == 'delete') {
      await repo.deleteItem(item.id);
      if (mounted) showMessage(context, 'Borrado', onUndo: () => repo.restoreItem(item.id));
    }
  }

  Future<void> _pickAssignee(ListItem item) async {
    final persons = ref.read(personsProvider).value ?? const <PersonView>[];
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('¿Quién se encarga?')),
            for (final pv in persons.where((p) => !p.person.deceased))
              ListTile(
                leading: PersonAvatar(pv.person),
                title: Text(displayName(pv.person)),
                selected: pv.person.id == item.assigneePersonId,
                onTap: () => Navigator.pop(sheet, pv.person.id),
              ),
            ListTile(
              leading: const Icon(Icons.person_off_outlined),
              title: const Text('Nadie'),
              onTap: () => Navigator.pop(sheet, ''),
            ),
          ],
        ),
      ),
    );
    if (chosen == null) return;
    await ref.read(repoProvider).updateItem(item.copyWith(assigneePersonId: Value(chosen.isEmpty ? null : chosen)));
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).requireValue!;
    final persons = {
      for (final pv in ref.watch(personsProvider).value ?? const <PersonView>[]) pv.person.id: pv.person,
    };
    final repo = ref.read(repoProvider);

    return ref.watch(listProvider(widget.listId)).ui((detail) {
      if (detail == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Ya no está',
            message: 'Esta lista se ha borrado.',
          ),
        );
      }
      final l = detail.list;
      final wishes = detail.isWishes;
      final iAmOwner = wishes && l.ownerPersonId == session.person.id;
      final canDelete = l.authorMembershipId == session.membership.id || session.isAdmin;
      final hasDone = detail.items.any((i) => i.done);

      return Scaffold(
        appBar: AppBar(
          title: Text(iAmOwner ? 'Mis deseos' : l.title),
          actions: [
            PopupMenuButton<String>(
              onSelected: (v) async {
                switch (v) {
                  case 'rename':
                    await _rename(l);
                  case 'clear':
                    await repo.clearDone(l.id);
                  case 'delete':
                    final ok = await confirmAction(
                      context,
                      title: '¿Borrar la lista?',
                      message: 'Desaparecerá para toda la familia.',
                    );
                    if (!ok || !context.mounted) return;
                    await repo.deleteList(session, l.id);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    showMessage(context, 'Lista borrada', onUndo: () => repo.restoreList(l.id));
                }
              },
              itemBuilder: (_) => [
                if (!wishes) const PopupMenuItem(value: 'rename', child: Text('Cambiar nombre')),
                if (!wishes && hasDone) const PopupMenuItem(value: 'clear', child: Text('Quitar lo ya hecho')),
                if (canDelete) const PopupMenuItem(value: 'delete', child: Text('Borrar la lista')),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            if (wishes)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: detail.owner == null ? null : personGradient(detail.owner!),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  iAmOwner
                      ? 'Apunta lo que te gustaría. Los demás verán tu lista y reservarán regalos; tú no verás qué está reservado.'
                      : 'Pulsa «Lo regalo yo» para reservar un deseo. ${detail.owner == null ? '' : displayName(detail.owner!)} no lo verá.',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            Expanded(
              child: detail.items.isEmpty
                  ? EmptyState(
                      icon: wishes ? Icons.card_giftcard : Icons.checklist,
                      title: wishes ? 'Sin deseos todavía' : 'Lista vacía',
                      message: 'Escribe abajo para añadir.',
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 16),
                      children: [
                        for (final item in detail.items)
                          Dismissible(
                            key: ValueKey(item.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Theme.of(context).colorScheme.errorContainer,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              child: const Icon(Icons.delete_outline),
                            ),
                            onDismissed: (_) {
                              repo.deleteItem(item.id);
                              showMessage(context, 'Quitado', onUndo: () => repo.restoreItem(item.id));
                            },
                            child: wishes
                                ? _WishTile(
                                    item: item,
                                    iAmOwner: iAmOwner,
                                    reservedBy: persons[item.reservedByPersonId],
                                    mine: item.reservedByPersonId == session.person.id,
                                    onReserve: (v) => repo.updateItem(
                                      item.copyWith(reservedByPersonId: Value(v ? session.person.id : null)),
                                    ),
                                    onEdit: iAmOwner || item.createdByMembershipId == session.membership.id
                                        ? () => _editItem(item, wishes: true)
                                        : null,
                                  )
                                : _ItemTile(
                                    item: item,
                                    assignee: persons[item.assigneePersonId],
                                    onToggle: () => repo.updateItem(item.copyWith(done: !item.done)),
                                    onAssign: () => _pickAssignee(item),
                                    onEdit: () => _editItem(item, wishes: false),
                                  ),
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
                        controller: _input,
                        focusNode: _focus,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: wishes ? 'Añadir un deseo' : 'Añadir a la lista',
                          prefixIcon: const Icon(Icons.add),
                        ),
                        onSubmitted: (_) => _add(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(tooltip: 'Añadir', icon: const Icon(Icons.arrow_upward), onPressed: _add),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.item,
    required this.assignee,
    required this.onToggle,
    required this.onAssign,
    required this.onEdit,
  });
  final ListItem item;
  final Person? assignee;
  final VoidCallback onToggle;
  final VoidCallback onAssign;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onToggle,
      onLongPress: onEdit,
      leading: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: item.done ? scheme.primary : Colors.transparent,
          border: Border.all(color: item.done ? scheme.primary : scheme.outline, width: 2),
        ),
        child: item.done ? Icon(Icons.check, color: scheme.onPrimary, size: 20) : null,
      ),
      title: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
          decoration: item.done ? TextDecoration.lineThrough : null,
          color: item.done ? scheme.onSurfaceVariant : null,
        ),
        child: Text(item.body),
      ),
      subtitle: item.note == null ? null : Text(item.note!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onAssign,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: assignee == null
                  ? Icon(Icons.person_add_alt, color: scheme.onSurfaceVariant)
                  : PersonAvatar(assignee!, radius: 16),
            ),
          ),
          IconButton(tooltip: 'Editar o borrar', icon: const Icon(Icons.more_vert), onPressed: onEdit),
        ],
      ),
    );
  }
}

class _WishTile extends StatelessWidget {
  const _WishTile({
    required this.item,
    required this.iAmOwner,
    required this.reservedBy,
    required this.mine,
    required this.onReserve,
    required this.onEdit,
  });
  final ListItem item;
  final bool iAmOwner;
  final Person? reservedBy;
  final bool mine;
  final ValueChanged<bool> onReserve;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final reserved = item.reservedByPersonId != null;
    final lines = [
      if (item.note != null) item.note!,
      if (!iAmOwner && reserved)
        mine ? 'Lo regalas tú' : 'Lo regala ${reservedBy == null ? 'alguien' : displayName(reservedBy!)}',
    ];
    return ListTile(
      leading: const Icon(Icons.card_giftcard, size: 30),
      title: Text(item.body, style: Theme.of(context).textTheme.bodyLarge),
      onTap: onEdit,
      // El dueño de la lista nunca ve si algo está reservado.
      subtitle: lines.isEmpty ? null : Text(lines.join(' · ')),
      trailing: iAmOwner
          ? IconButton(tooltip: 'Editar o borrar', icon: const Icon(Icons.edit_outlined), onPressed: onEdit)
          : (!reserved
                ? FilledButton.tonal(onPressed: () => onReserve(true), child: const Text('Lo regalo yo'))
                : (mine
                      ? TextButton(onPressed: () => onReserve(false), child: const Text('Liberar'))
                      : const Icon(Icons.lock_outline))),
    );
  }
}
