import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import 'locator_screen.dart';
import '../design.dart';
import '../settings_screen.dart';
import '../sync/invite_sheet.dart';
import '../tree/tree_screen.dart';
import 'person_form_screen.dart';
import 'person_screen.dart';

class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  /// Elegir a quién invitar: personas con ficha pero sin cuenta.
  void _invite(BuildContext context, WidgetRef ref, List<PersonView> persons) {
    final candidates = persons.where((p) => !p.hasAccount && !p.person.deceased).toList();
    final isAdmin = ref.read(sessionProvider).requireValue!.isAdmin;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text('¿A quién invitas?', style: Theme.of(sheet).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Entrará en la app con su propia ficha, que ya tienes preparada.'),
            const SizedBox(height: 8),
            for (final pv in candidates)
              ListTile(
                leading: PersonAvatar(pv.person),
                title: Text(pv.person.name),
                trailing: const Icon(Icons.qr_code_2),
                onTap: () {
                  Navigator.pop(sheet);
                  showInviteSheet(context, ref, pv.person);
                },
              ),
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_add_alt_1)),
              title: const Text('Otra persona'),
              subtitle: const Text('Primero crea su ficha'),
              onTap: () {
                Navigator.pop(sheet);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const PersonFormScreen()));
              },
            ),
            if (isAdmin) ...[
              const Divider(height: 24),
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.link)),
                title: const Text('Enlace para toda la familia'),
                subtitle: const Text('Para mandarlo al grupo: cada uno se busca en el árbol. Caduca en 7 días'),
                onTap: () {
                  Navigator.pop(sheet);
                  showGeneralInviteSheet(context, ref);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Session s) async {
    final c = TextEditingController(text: s.family.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => TextDiscardGuard(
        controllers: [c],
        child: AlertDialog(
          title: const Text('Nombre de la familia'),
          content: TextField(controller: c, autofocus: true, textCapitalization: TextCapitalization.words),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Guardar')),
          ],
        ),
      ),
    );
    if (ok == true && c.text.trim().isNotEmpty) {
      await ref.read(repoProvider).renameFamily(s, c.text.trim());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    return Scaffold(
      appBar: AppBar(
        title: Text(session.family.name),
        actions: [
          if (session.isAdmin)
            IconButton(
              tooltip: 'Cambiar nombre',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _rename(context, ref, session),
            ),
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      floatingActionButton: AboveNav(
        child: FloatingActionButton.extended(
          heroTag: 'nueva-persona',
          icon: const Icon(Icons.person_add_alt_1_outlined),
          label: const Text('Añadir persona'),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PersonFormScreen())),
        ),
      ),
      body: ref.watch(personsProvider).ui((persons) {
        final admins = persons.where((p) => p.isAdmin).length;
        final me = session.person;
        return ListView(
          padding: EdgeInsets.only(bottom: NavClearance.listBottom(context)),
          children: [
            // Mi perfil, destacado arriba.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Card(
                margin: EdgeInsets.zero,
                child: InkWell(
                  onTap: () =>
                      Navigator.push(context, MaterialPageRoute(builder: (_) => PersonScreen(personId: me.id))),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        PersonAvatar(me, radius: 32),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                me.name,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.2),
                              ),
                              const SizedBox(height: 2),
                              Text('Ver mi perfil y mi muro', style: mono(13, Tokens.of(context).textSoft)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: Tokens.of(context).textMuted),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.qr_code_2),
                label: const Text('Invitar a alguien'),
                onPressed: () => _invite(context, ref, persons),
              ),
            ),
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('¿Dónde estamos?'),
              subtitle: const Text('Quién comparte su ubicación con la familia'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LocatorScreen())),
            ),
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              leading: const Icon(Icons.account_tree_outlined),
              title: const Text('Árbol genealógico'),
              subtitle: const Text('Padres, abuelos, hijos… e importar un GEDCOM'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TreeScreen())),
            ),
            if (admins < 2)
              Card(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                color: Tokens.of(context).amberSoft,
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Conviene que haya al menos dos personas administradoras: si una pierde el '
                    'móvil, la otra puede devolverle el acceso a los recuerdos.',
                  ),
                ),
              ),
            SectionTitle(persons.length == 1 ? '1 persona' : '${persons.length} personas'),
            for (final pv in persons.where((p) => p.person.id != me.id)) _PersonTile(pv, isMe: false),
          ],
        );
      }),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile(this.pv, {required this.isMe});
  final PersonView pv;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final p = pv.person;
    final age = ageOf(p);
    final details = [
      if (isMe) 'Tú',
      if (pv.isAdmin) 'Admin',
      if (p.deceased) 'En el recuerdo',
      if (!pv.hasAccount && !p.deceased) 'Sin cuenta',
      if (age != null && !p.deceased) '$age años',
    ];
    return ListTile(
      leading: PersonAvatar(p),
      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: details.isEmpty ? null : Text(details.join(' · ')),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PersonScreen(personId: p.id))),
    );
  }
}
