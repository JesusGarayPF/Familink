import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../notify_settings_screen.dart';
import '../sync/backup_screen.dart';
import '../sync/devices_screen.dart';
import '../sync/invite_sheet.dart';
import '../tree/tree_screen.dart';
import 'person_form_screen.dart';
import 'reaction_kinds_screen.dart';
import 'person_screen.dart';

class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  /// Elegir a quién invitar: personas con ficha pero sin cuenta.
  void _invite(BuildContext context, WidgetRef ref, List<PersonView> persons) {
    final candidates = persons.where((p) => !p.hasAccount && !p.person.deceased).toList();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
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
          ],
        ),
      ),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Session s) async {
    final c = TextEditingController(text: s.family.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nombre de la familia'),
        content: TextField(controller: c, autofocus: true, textCapitalization: TextCapitalization.words),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Guardar')),
        ],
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
            IconButton(tooltip: 'Cambiar nombre', icon: const Icon(Icons.edit_outlined), onPressed: () => _rename(context, ref, session)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'nueva-persona',
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Añadir persona'),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PersonFormScreen())),
      ),
      body: ref.watch(personsProvider).ui((persons) {
        final admins = persons.where((p) => p.isAdmin).length;
        final me = session.person;
        return ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            // Mi perfil, destacado arriba.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Material(
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: Ink(
                  decoration: BoxDecoration(gradient: personGradient(me)),
                  child: InkWell(
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => PersonScreen(personId: me.id))),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                            child: PersonAvatar(me, radius: 32),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(me.name,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                                const Text('Ver mi perfil y mi muro',
                                    style: TextStyle(color: Colors.white70, fontSize: 15)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.white),
                        ],
                      ),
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
              leading: const Icon(Icons.account_tree_outlined),
              title: const Text('Árbol genealógico'),
              subtitle: const Text('Padres, abuelos, hijos… e importar un GEDCOM'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TreeScreen())),
            ),
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              leading: const Icon(Icons.devices),
              title: const Text('Dispositivos y servidores'),
              subtitle: ValueListenableBuilder(
                valueListenable: ref.watch(syncServiceProvider).status,
                builder: (_, s, __) => Text(s.peers == 0
                    ? 'Solo en este dispositivo'
                    : (s.lastError ?? (s.lastOk != null ? 'Sincronizado ${fmtRelative(s.lastOk!)}' : 'Conectando…'))),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DevicesScreen())),
            ),
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Copias de seguridad'),
              subtitle: const Text('Exportar la familia y comprobar los archivos'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BackupScreen())),
            ),
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              leading: const Icon(Icons.notifications_outlined),
              title: const Text('Avisos'),
              subtitle: const Text('Cumpleaños, planes, cápsulas y comentarios'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotifySettingsScreen())),
            ),
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              leading: const Icon(Icons.emoji_emotions_outlined),
              title: const Text('Reacciones de la familia'),
              subtitle: Text((ref.watch(reactionKindsProvider).value ?? const []).map((k) => k.emoji).join(' ')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReactionKindsScreen())),
            ),
            if (admins < 2)
              Card(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                color: Theme.of(context).colorScheme.secondaryContainer,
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
