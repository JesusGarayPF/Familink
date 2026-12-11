// Qué avisar y cuándo. Función pura: recibe los datos y devuelve la lista
// de avisos, sin tocar el sistema. Así se puede probar.
import '../data/repository.dart';
import '../ui/common.dart' show displayName;

class NotifyPrefs {
  const NotifyPrefs({
    this.birthdays = true,
    this.events = true,
    this.capsules = true,
    this.comments = true,
    this.plans = true,
    this.posts = false,
    this.chat = true,
  });
  final bool birthdays;
  final bool events; // recordatorios de planes
  final bool capsules;
  final bool comments;
  final bool plans; // planes nuevos, cambios y quién se apunta a los míos
  final bool posts; // publicaciones nuevas (desactivado: serían muchos)
  final bool chat;
}

/// Recordatorios posibles de un plan (los elige cada persona en su móvil).
const reminderOptions = {
  'semana': 'Una semana antes',
  'vispera': 'La víspera, a las 19:00',
  'dia': 'Ese día a las 9:00',
  '2h': 'Dos horas antes',
  '1h': 'Una hora antes',
  '15m': 'Quince minutos antes',
};

Set<String> defaultReminders(bool allDay) => allDay ? {'vispera', 'dia'} : {'vispera', '2h'};

class PlannedNotice {
  const PlannedNotice(this.key, this.at, this.title, this.body);

  /// Clave estable: el mismo aviso conserva el mismo id al reprogramar.
  final String key;
  final DateTime at;
  final String title;
  final String body;

  int get id => key.codeUnits.fold<int>(17, (h, c) => (h * 31 + c) & 0x7fffffff);

  @override
  String toString() => '$at $title — $body';
}

/// Hora de los avisos «del día» (cumpleaños, planes de todo el día…).
const morningHour = 9;

/// Avisos de los próximos [horizonDays] días, como mucho [max].
List<PlannedNotice> planNotices({
  required DateTime now,
  required List<CalendarItem> calendar,
  required List<CapsuleView> capsules,
  required Set<String> answeredEventIds,
  required String myPersonId,
  Map<String, Set<String>> reminders = const {},
  NotifyPrefs prefs = const NotifyPrefs(),
  int horizonDays = 60,
  int max = 60,
}) {
  final until = now.add(Duration(days: horizonDays));
  final out = <PlannedNotice>[];
  void add(String key, DateTime at, String title, String body) {
    if (at.isAfter(now) && at.isBefore(until)) out.add(PlannedNotice(key, at, title, body));
  }

  DateTime morning(DateTime d) => DateTime(d.year, d.month, d.day, morningHour);

  for (final item in calendar) {
    final p = item.birthdayOf;
    if (p != null) {
      if (!prefs.birthdays || p.id == myPersonId) continue;
      add(
        'cumple:${p.id}:${item.date.year}',
        morning(item.date),
        'Hoy cumple ${displayName(p)}',
        '${item.turningAge} años. ¡Felicítale!',
      );
      continue;
    }
    final sp = item.special;
    if (sp != null) {
      if (!prefs.birthdays) continue;
      final note = (sp.note?.isNotEmpty ?? false)
          ? sp.note!
          : (item.turningAge != null && item.turningAge! > 0
                ? 'Hace ${item.turningAge} ${item.turningAge == 1 ? 'año' : 'años'}.'
                : 'Una fecha señalada de la familia.');
      add('senalada:${sp.id}:${item.date.year}', morning(item.date), 'Hoy: ${sp.title}', note);
      continue;
    }
    final e = item.event;
    if (e == null || !prefs.events) continue;
    // Ni recordatorios de un plan cancelado ni de uno al que no me invitan.
    if (e.cancelledAt != null || !isInvited(e, myPersonId)) continue;
    final answered = answeredEventIds.contains(e.id);
    final when = e.allDay ? 'todo el día' : 'a las ${_hhmm(e.startsAt)}';
    final where = (e.location?.isNotEmpty ?? false) ? ' · ${e.location}' : '';
    final ask = answered ? '' : ' ¿Vas a ir? Responde en la app.';
    for (final r in reminders[e.id] ?? defaultReminders(e.allDay)) {
      switch (r) {
        case 'semana':
          add(
            'plan:${e.id}:semana',
            morning(e.startsAt).subtract(const Duration(days: 7)),
            'Dentro de una semana: ${e.title}',
            '${_cap(fmtWeekdayLong(e.startsAt))} ${e.startsAt.day}, $when$where.$ask',
          );
        case 'vispera':
          add(
            'plan:${e.id}:antes',
            morning(e.startsAt).subtract(const Duration(days: 1)).add(const Duration(hours: 10)),
            'Mañana: ${e.title}',
            '${_cap(when)}$where.$ask',
          );
        case 'dia':
          add('plan:${e.id}:dia', morning(e.startsAt), 'Hoy: ${e.title}', '${_cap(when)}$where');
        case '2h' || '1h' || '15m':
          if (e.allDay) continue;
          final (d, txt) = switch (r) {
            '2h' => (const Duration(hours: 2), 'dos horas'),
            '1h' => (const Duration(hours: 1), 'una hora'),
            _ => (const Duration(minutes: 15), 'quince minutos'),
          };
          add(
            'plan:${e.id}:$r',
            e.startsAt.subtract(d),
            '${e.title} a las ${_hhmm(e.startsAt)}',
            'Empieza dentro de $txt$where',
          );
      }
    }
  }

  if (prefs.capsules) {
    for (final c in capsules) {
      if (c.isOpen || !c.isForMe) continue;
      final opens = c.capsule.opensAt;
      final at = opens.hour == 0 && opens.minute == 0 ? morning(opens) : opens;
      // El título no va en el aviso: el sistema lo guardaría antes de tiempo.
      add(
        'capsula:${c.capsule.id}',
        at,
        'Se ha abierto una cápsula del tiempo',
        c.isMine
            ? 'La que sellaste el ${fmtDate(c.capsule.createdAt)}.'
            : 'De ${displayName(c.author)}. Ábrela en la app.',
      );
    }
  }

  out.sort((a, b) => a.at.compareTo(b.at));
  return out.take(max).toList();
}

String _hhmm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
String fmtWeekdayLong(DateTime d) =>
    const ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'][d.weekday - 1];
String fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
