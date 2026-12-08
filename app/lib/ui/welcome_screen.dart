import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'common.dart';
import 'tree/tree_screen.dart';

/// «Tu sitio en la familia»: lo primero que ve quien acaba de entrar con
/// una invitación. Le saluda, le enseña dónde está en el árbol y le explica
/// en tres líneas cómo va la app.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(sessionProvider).requireValue!;
    final members = ref.watch(personsProvider).value?.length;
    final t = Theme.of(context).textTheme;
    Widget tip(IconData icon, String title, String text) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(child: Icon(icon)),
          title: Text(title, style: t.titleMedium),
          subtitle: Text(text),
        );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            Center(child: PersonAvatar(s.person, radius: 48, ring: true)),
            const SizedBox(height: 16),
            Text('¡Hola, ${displayName(s.person)}!', style: t.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(
              members == null || members < 2
                  ? 'Ya estás en ${s.family.name}'
                  : 'Ya estás en ${s.family.name}, con $members personas más de la familia',
              style: t.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.account_tree_outlined),
              label: const Text('Ver mi sitio en el árbol'),
              onPressed: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => TreeScreen(centerId: s.person.id))),
            ),
            const SizedBox(height: 24),
            tip(Icons.home_outlined, 'Inicio', 'Lo último que comparte la familia y lo que se acerca.'),
            tip(Icons.add, 'El «+» de abajo', 'Para subir fotos (de hoy o de hace años), proponer un plan o grabar una historia.'),
            tip(Icons.people_outline, 'Familia', 'Los perfiles, el árbol y los ajustes.'),
            const SizedBox(height: 8),
            Text('Todo lo que se comparte se queda en la familia: no va a ninguna red social.', style: t.bodyMedium),
            const SizedBox(height: 24),
            FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Empezar')),
          ],
        ),
      ),
    );
  }
}

/// Antes de que el móvil pida permiso para los avisos, se explica para qué
/// son. Devuelve true si la persona quiere avisos.
Future<bool> askForNotices(BuildContext context) async {
  final t = Theme.of(context).textTheme;
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialog) => AlertDialog(
      icon: const Icon(Icons.notifications_active_outlined, size: 40),
      title: const Text('¿Te avisamos?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Familink puede avisarte de:', style: t.bodyLarge),
          const SizedBox(height: 8),
          for (final line in const [
            '🎂 Los cumpleaños de la familia',
            '🗓️ Los planes y quién se apunta',
            '💬 Los mensajes y comentarios',
          ])
            Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(line, style: t.bodyLarge)),
          const SizedBox(height: 8),
          Text('Ahora el móvil te preguntará si lo permites. Puedes cambiarlo cuando quieras en Ajustes.',
              style: t.bodyMedium),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Ahora no')),
        FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Sí, avisadme')),
      ],
    ),
  );
  return ok ?? false;
}
