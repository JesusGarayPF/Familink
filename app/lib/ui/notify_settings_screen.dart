import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../notify/planner.dart';
import 'common.dart';

/// Qué avisos quiere recibir una persona (la de la sesión, o [person] si un
/// admin está ajustando los de otro). Valen en todos sus dispositivos.
class NotifySettingsScreen extends ConsumerStatefulWidget {
  const NotifySettingsScreen({super.key, this.person});
  final Person? person;

  @override
  ConsumerState<NotifySettingsScreen> createState() => _NotifySettingsScreenState();
}

class _NotifySettingsScreenState extends ConsumerState<NotifySettingsScreen> {
  NotifyPrefs? _prefs;

  late final String _personId = widget.person?.id ?? ref.read(sessionProvider).requireValue!.person.id;
  bool get _isMine => _personId == ref.read(sessionProvider).requireValue!.person.id;

  @override
  void initState() {
    super.initState();
    ref.read(notifierProvider).prefs(_personId).then((p) {
      if (mounted) setState(() => _prefs = p);
    });
  }

  Future<void> _set(String key, bool value) async {
    final notifier = ref.read(notifierProvider);
    await notifier.setPref(_personId, key, value);
    final p = await notifier.prefs(_personId);
    if (mounted) setState(() => _prefs = p);
    final s = ref.read(sessionProvider).value;
    if (s != null && _isMine) await ref.read(notifyControllerProvider).refresh(s);
  }

  @override
  Widget build(BuildContext context) {
    final p = _prefs;
    final notifier = ref.watch(notifierProvider);
    return Scaffold(
      appBar: AppBar(title: Text(_isMine ? 'Avisos' : 'Avisos de ${displayName(widget.person!)}')),
      body: p == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Text(
                    _isMine
                        ? 'La app solo avisa de lo importante. No hay avisos para que publiques ni recordatorios '
                              'para entrar: aquí nadie tiene que estar pendiente del móvil. Lo que elijas vale en '
                              'todos tus dispositivos.'
                        : 'Lo que elijas aquí le llegará a todos sus dispositivos en cuanto se sincronicen.',
                  ),
                ),
                if (!notifier.supported)
                  const Card(
                    margin: EdgeInsets.all(16),
                    child: Padding(padding: EdgeInsets.all(12), child: Text('Este dispositivo no admite avisos.')),
                  ),
                SwitchListTile(
                  secondary: const Icon(Icons.cake_outlined),
                  title: const Text('Cumpleaños y fechas señaladas'),
                  subtitle: const Text('El mismo día, a las 9 de la mañana'),
                  value: p.birthdays,
                  onChanged: (v) => _set('notif_birthdays', v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.event_outlined),
                  title: const Text('Recordatorios de planes'),
                  subtitle: const Text(
                    'Por defecto, la tarde anterior y dos horas antes. En cada plan puedes elegir otros.',
                  ),
                  value: p.events,
                  onChanged: (v) => _set('notif_events', v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.hourglass_bottom),
                  title: const Text('Cápsulas del tiempo'),
                  subtitle: const Text('Cuando se abre una que es para ti'),
                  value: p.capsules,
                  onChanged: (v) => _set('notif_capsules', v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.chat_bubble_outline),
                  title: const Text('Comentarios en lo que publicas'),
                  subtitle: const Text('Cuando alguien comenta una publicación tuya'),
                  value: p.comments,
                  onChanged: (v) => _set('notif_comments', v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.event_available_outlined),
                  title: const Text('Planes nuevos y respuestas'),
                  subtitle: const Text('Cuando alguien propone o cambia un plan, y quién se apunta a los tuyos'),
                  value: p.plans,
                  onChanged: (v) => _set('notif_plans', v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.forum_outlined),
                  title: const Text('Mensajes del chat'),
                  subtitle: const Text('De la familia y de tus grupos'),
                  value: p.chat,
                  onChanged: (v) => _set('notif_chat', v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.photo_outlined),
                  title: const Text('Cada publicación nueva'),
                  subtitle: const Text('Desactivado al principio: en una familia grande serían muchos'),
                  value: p.posts,
                  onChanged: (v) => _set('notif_posts', v),
                ),
                const SizedBox(height: 16),
                if (_isMine)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: const Text('Probar: enviarme un aviso ahora'),
                      onPressed: notifier.supported
                          ? () async {
                              final ok = await notifier.requestPermission();
                              if (!ok) {
                                if (context.mounted) {
                                  showMessage(context, 'Los avisos están desactivados en los ajustes del móvil.');
                                }
                                return;
                              }
                              await notifier.showNow(
                                'prueba',
                                'Así se verán los avisos',
                                'Todo funciona correctamente.',
                              );
                            }
                          : null,
                    ),
                  ),
                if (_isMine)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.alarm_outlined),
                      label: const Text('Probar un recordatorio dentro de 1 minuto'),
                      onPressed: notifier.supported
                          ? () async {
                              if (!await notifier.requestPermission()) {
                                if (context.mounted) {
                                  showMessage(context, 'Los avisos están desactivados en los ajustes del móvil.');
                                }
                                return;
                              }
                              await notifier.testReminder();
                              if (context.mounted) {
                                showMessage(
                                  context,
                                  notifier.closesWithApp
                                      ? 'Listo. En un minuto te llegará un recordatorio de prueba (deja la app abierta).'
                                      : 'Listo. En un minuto te llegará un recordatorio de prueba, aunque cierres la app o bloquees el móvil.',
                                );
                              }
                            }
                          : null,
                    ),
                  ),
              ],
            ),
    );
  }
}
