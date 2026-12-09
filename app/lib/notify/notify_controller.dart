import 'dart:async';
import 'dart:convert';

import '../data/repository.dart';
import '../ui/common.dart' show displayName;
import 'notifier.dart';
import 'planner.dart';

/// Une datos y avisos: recalcula lo programado y avisa de comentarios.
class NotifyController {
  NotifyController(this.repo, this.notifier);

  final AppRepository repo;
  final AlertService notifier;
  Timer? _debounce;

  /// Recalcula todos los avisos programados (con un pequeño retardo, para
  /// no repetirlo con cada cambio cuando llegan muchos a la vez).
  void scheduleRefresh(Session s) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), () => refresh(s));
  }

  Future<void> refresh(Session s) async {
    final notices = planNotices(
      now: DateTime.now(),
      calendar: await repo.watchCalendar(s.family.id).first,
      capsules: await repo.watchCapsules(s).first,
      answeredEventIds: await repo.answeredEventIds(s.person.id),
      myPersonId: s.person.id,
      reminders: await repo.allEventReminders(),
      prefs: await notifier.prefs(s.person.id),
    );
    await notifier.reschedule(notices);
  }

  /// Tras sincronizar: avisa de lo nuevo que ha llegado de otros
  /// (comentarios, planes, quién se apunta, mensajes). Cada cosa se avisa
  /// una sola vez aunque llegue con retraso (un móvil que estuvo sin
  /// conexión), porque se recuerda qué se ha avisado ya.
  Future<void> checkNews(Session s, {String? openChatId}) async {
    final store = notifier.store;
    final now = DateTime.now();
    final first = await store.setting('notif_avisados') == null;
    final seen = ((jsonDecode(await store.setting('notif_avisados') ?? '[]')) as List).cast<String>().toList();
    final seenSet = seen.toSet();
    final since = now.subtract(const Duration(days: 3));
    final prefs = await notifier.prefs(s.person.id);
    final pending = <(String, String, String, bool)>[]; // clave, título, texto, chat

    for (final a in await repo.loadActivity(s, since)) {
      if (seenSet.contains(a.key)) continue;
      final on = switch (a.kind) {
        ActivityKind.comment => prefs.comments,
        ActivityKind.post => prefs.posts,
        ActivityKind.joined || ActivityKind.tagged => true,
        _ => prefs.plans,
      };
      seen.add(a.key);
      if (!on) continue;
      final detail = a.detail == null ? '' : _short(a.detail!);
      pending.add((a.key, '${displayName(a.who)} ${a.text}', detail, false));
    }
    for (final (chat, line) in await repo.newChatMessages(s, since)) {
      final key = 'chat:${line.message.id}';
      if (seenSet.contains(key)) continue;
      seen.add(key);
      if (!prefs.chat || chat.id == openChatId) continue;
      final title = chat.kind == 'family' ? displayName(line.author) : '${chat.emoji} ${chat.title}';
      final body = chat.kind == 'family' ? line.message.body : '${displayName(line.author)}: ${line.message.body}';
      pending.add((key, title, _short(body.isEmpty ? '📷 Foto' : body), true));
    }

    // Solo se recuerdan las últimas claves; lo más antiguo ya no puede llegar.
    final keep = seen.length > 600 ? seen.sublist(seen.length - 600) : seen;
    await store.setSetting('notif_avisados', jsonEncode(keep));
    // La primera vez no se avisa de lo que ya había.
    if (first || pending.isEmpty) return;
    if (pending.length > 4) {
      await notifier.showNow('resumen:${now.millisecondsSinceEpoch}', '${pending.length} novedades en la familia',
          'Ábrelas en la campana de Inicio');
      return;
    }
    for (final (key, title, body, chat) in pending) {
      await notifier.showNow(key, title, body, chat: chat);
    }
  }

  static String _short(String t) => t.length > 120 ? '${t.substring(0, 120)}…' : t;

  void dispose() => _debounce?.cancel();
}
