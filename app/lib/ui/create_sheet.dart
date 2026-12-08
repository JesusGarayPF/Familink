import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'calendar/event_form_screen.dart';
import 'feed/composer_screen.dart';
import 'question/question_screen.dart';
import 'stories/stories.dart';

enum _Create { post, plan, question, voice }

const _options = [
  (_Create.post, Icons.add_a_photo_outlined, 'Publicación', 'Fotos o texto, de hoy o de hace años'),
  (_Create.plan, Icons.event_outlined, 'Plan', 'Una comida, un viaje, una visita…'),
  (_Create.question, Icons.forum_outlined, 'Pregunta', 'Una pregunta para que responda la familia'),
  (_Create.voice, Icons.mic_none, 'Voz', 'Graba a alguien contando una historia'),
];

/// El «+» de la barra: todo lo que se puede crear, desde cualquier pantalla.
Future<void> showCreateSheet(BuildContext context, WidgetRef ref) async {
  final choice = await showModalBottomSheet<_Create>(
    context: context,
    showDragHandle: false,
    isScrollControlled: true,
    builder: (sheet) {
      final t = Theme.of(sheet).textTheme;
      final scheme = Theme.of(sheet).colorScheme;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text('¿Qué quieres crear?', style: t.titleLarge)),
                  IconButton(
                    tooltip: 'Cerrar',
                    iconSize: 28,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(sheet),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final (value, icon, title, subtitle) in _options)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Material(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      minVerticalPadding: 14,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
                        child: Icon(icon),
                      ),
                      title: Text(title, style: t.titleMedium),
                      subtitle: Text(subtitle),
                      onTap: () => Navigator.pop(sheet, value),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case _Create.post:
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const ComposerScreen()));
    case _Create.plan:
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const EventFormScreen()));
    case _Create.question:
      await proposeQuestion(context, ref);
    case _Create.voice:
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const RecordStoryScreen()));
  }
}

/// Botón redondo del «+», con su etiqueta debajo en la barra: círculo
/// claro con borde salvia, como en el diseño.
class CreateIcon extends StatelessWidget {
  const CreateIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.primary, width: 2),
      ),
      child: Icon(Icons.add, color: scheme.primary, size: 28),
    );
  }
}

/// El hueco del «+» en la barra inferior. No es una pantalla: abre el menú
/// de crear. Va pegado abajo para que «Crear» quede a la altura de las
/// demás etiquetas aunque el círculo sea más grande que los iconos.
class CreateSlot extends StatelessWidget {
  const CreateSlot({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = NavigationBarTheme.of(context).labelTextStyle?.resolve(const {});
    // La barra ya lo anuncia como una pestaña más; el toque lo da InkResponse.
    return Tooltip(
      message: 'Crear algo nuevo',
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const CreateIcon(),
              const SizedBox(height: 2),
              Text('Crear', style: label, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }
}
