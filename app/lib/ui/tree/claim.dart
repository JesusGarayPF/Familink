import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../common.dart';

/// «Soy yo, reclamar ficha»: para quien sale en el árbol con otra ficha
/// (p. ej. importada de Gramps). Un admin la une al momento; los demás
/// esperan a que un admin lo apruebe.
Future<void> askClaim(BuildContext context, WidgetRef ref, Person p) async {
  final s = ref.read(sessionProvider).requireValue!;
  final ok = await confirmAction(
    context,
    title: '¿Eres «${p.name}»?',
    message: s.isAdmin
        ? 'Se unirá esta ficha con la tuya: sus parentescos, fechas e historia pasan a tu ficha y '
              'lo que ya tienes no cambia. No se pierde nada.'
        : 'Lo revisará quien creó la ficha o un administrador. Cuando lo aprueben, esta ficha se unirá con la tuya: sus '
              'parentescos, fechas e historia pasan a tu ficha y lo que ya tienes no cambia.',
    action: s.isAdmin ? 'Sí, unir' : 'Sí, soy yo',
  );
  if (!ok || !context.mounted) return;
  final merged = await ref.read(repoProvider).claimPerson(s, p.id);
  if (!context.mounted) return;
  showMessage(context, merged ? 'Listo: ahora es tu ficha' : 'Hecho. Te avisaremos cuando lo aprueben');
}

/// Un admin decide un «Soy yo».
Future<void> decideClaim(BuildContext context, WidgetRef ref, PersonClaim c) async {
  final repo = ref.read(repoProvider);
  final tree = await ref.read(treeProvider.future);
  final who = tree.persons[c.claimantId];
  final ficha = tree.persons[c.personId];
  if (!context.mounted) return;
  if (who == null || ficha == null) {
    showMessage(context, 'Esta petición ya no está pendiente');
    return;
  }
  final approve = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text('${displayName(who)} dice que es «${ficha.name}»'),
      content: Text(
        'Si lo apruebas, las dos fichas se unen en la de ${displayName(who)}: pasan sus parentescos, '
        'fechas, notas e historia, y lo que ya tenía no cambia. No se pierde nada.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: const Text('Ahora no')),
        TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('No es así')),
        FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Aprobar y unir')),
      ],
    ),
  );
  if (approve == null || !context.mounted) return;
  await repo.decideClaim(ref.read(sessionProvider).requireValue!, c, approve: approve);
  if (context.mounted) showMessage(context, approve ? 'Fichas unidas' : 'Petición rechazada');
}

/// Un admin une dos fichas que son la misma persona (duplicados al
/// importar). Queda la que tiene cuenta en la app; si ninguna la tiene, la
/// que se elige aquí desaparece dentro de [p].
Future<void> mergeWithPicker(BuildContext context, WidgetRef ref, Person p) async {
  final tree = await ref.read(treeProvider.future);
  final members = (ref.read(personsProvider).value ?? const [])
      .where((v) => v.hasAccount)
      .map((v) => v.person.id)
      .toSet();
  if (!context.mounted) return;
  final others = tree.persons.values.where((o) => o.id != p.id).toList()
    ..sort((a, b) => searchKey(a.name).compareTo(searchKey(b.name)));
  final other = await showDialog<Person>(
    context: context,
    builder: (d) => _PersonPicker(others: others, title: '¿Con quién es la misma persona que «${p.name}»?'),
  );
  if (other == null || !context.mounted) return;
  if (members.contains(p.id) && members.contains(other.id)) {
    showMessage(context, 'Las dos fichas tienen cuenta en la app: no se pueden unir');
    return;
  }
  // Queda la que tiene cuenta; si ninguna, la que está en la familia de la
  // app (y no solo en el árbol); si no, la que se mantuvo pulsada.
  final keep = members.contains(other.id) || (!members.contains(p.id) && p.treeOnly && !other.treeOnly) ? other : p;
  final gone = keep == p ? other : p;
  final ok = await confirmAction(
    context,
    title: 'Unir las dos fichas',
    message:
        'Queda «${keep.name}» con todo lo de «${gone.name}»: parentescos, fechas, notas e historia. '
        'Lo que ya tenía no cambia. No se pierde nada.',
    action: 'Unir',
  );
  if (!ok || !context.mounted) return;
  await ref.read(repoProvider).mergePersons(ref.read(sessionProvider).requireValue!, keepId: keep.id, goneId: gone.id);
  if (context.mounted) showMessage(context, 'Fichas unidas');
}

class _PersonPicker extends StatefulWidget {
  const _PersonPicker({required this.others, required this.title});
  final List<Person> others;
  final String title;

  @override
  State<_PersonPicker> createState() => _PersonPickerState();
}

class _PersonPickerState extends State<_PersonPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = widget.others.where((o) => personMatches(o, _q)).take(60).toList();
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar por nombre'),
              onChanged: (v) => setState(() => _q = v),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final o in list)
                    ListTile(
                      leading: PersonAvatar(o, radius: 20),
                      title: Text(o.name),
                      subtitle: o.birthDate == null ? null : Text('n. ${o.birthDate!.year}'),
                      onTap: () => Navigator.pop(context, o),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar'))],
    );
  }
}
