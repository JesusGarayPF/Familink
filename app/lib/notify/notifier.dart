// Habla con el sistema de avisos de Android / Windows: programa los avisos
// que calcula el planificador y muestra los inmediatos (comentarios).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../sync/sync_store.dart';
import 'planner.dart';
import 'rsvp_action.dart';

class AlertService {
  AlertService(this.store);

  final SyncStore store;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  // Importancia alta: el aviso asoma por arriba de la pantalla en vez de
  // quedarse solo como icono en la barra de estado. (Android fija la
  // importancia al crear el canal, por eso es un canal nuevo.)
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'familia_v2',
      'Avisos de la familia',
      channelDescription: 'Cumpleaños, planes, cápsulas y comentarios',
      importance: Importance.high,
      priority: Priority.high,
    ),
    windows: WindowsNotificationDetails(),
  );

  static const _chatDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'chat',
      'Mensajes del chat',
      channelDescription: 'Mensajes de la familia y de los grupos',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.message,
    ),
    windows: WindowsNotificationDetails(),
  );

  /// Avisos de un plan con los botones «Voy», «Quizá», «No voy».
  static const _planDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'familia_v2',
      'Avisos de la familia',
      channelDescription: 'Cumpleaños, planes, cápsulas y comentarios',
      importance: Importance.high,
      priority: Priority.high,
      actions: rsvpActions,
    ),
    windows: WindowsNotificationDetails(),
  );

  /// Lo que hace la app (abierta) cuando se pulsa un botón de un aviso.
  void Function(NotificationResponse)? onResponse;

  bool get supported => Platform.isAndroid || Platform.isIOS || Platform.isWindows || Platform.isMacOS;

  Future<void> init() async {
    if (_ready || !supported) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Europe/Madrid'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        windows: WindowsInitializationSettings(
          appName: 'Familink',
          appUserModelId: 'es.familia.app',
          guid: '6a9a3c1e-2b7d-4f5e-9c1a-8d3e2f4b5a60',
        ),
      ),
      onDidReceiveNotificationResponse: (r) => onResponse != null ? onResponse!(r) : answerFromNotification(r),
      onDidReceiveBackgroundNotificationResponse: notificationBackgroundAction,
    );
    _ready = true;
  }

  /// Android 13+ pide permiso para mostrar avisos.
  Future<bool> requestPermission() async {
    await init();
    if (!Platform.isAndroid) return true;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  /// Avisos que quiere [personId]. Se guardan por persona (se sincronizan
  /// entre sus dispositivos); si aún no los ha tocado, valen los que tuviera
  /// este dispositivo de antes, y si no, los de siempre.
  Future<NotifyPrefs> prefs(String personId) async {
    final rows = await store.db.customSelect(
      "SELECT name, content FROM person_settings WHERE person_id = ? AND name LIKE 'notif_%'",
      variables: [Variable.withString(personId)],
    ).get();
    final mine = {for (final r in rows) r.read<String>('name'): r.read<String>('content')};
    Future<String?> get(String k) async => mine[k] ?? await store.setting(k);
    Future<bool> on(String k) async => (await get(k)) != '0';
    return NotifyPrefs(
      birthdays: await on('notif_birthdays'),
      events: await on('notif_events'),
      capsules: await on('notif_capsules'),
      comments: await on('notif_comments'),
      plans: await on('notif_plans'),
      chat: await on('notif_chat'),
      posts: (await get('notif_posts')) == '1',
    );
  }

  Future<void> setPref(String personId, String key, bool value) => store.db.customStatement(
        'INSERT OR REPLACE INTO person_settings (person_id, name, content) VALUES (?, ?, ?)',
        [personId, key, value ? '1' : '0'],
      );

  /// En Windows los recordatorios los lanza la propia app con temporizadores:
  /// es el PC de la familia y está casi siempre abierto, y así no dependemos
  /// de los avisos programados del sistema, que con apps sin instalador no
  /// siempre saltan.
  final _timers = <int, Timer>{};

  /// Los recordatorios solo saltan con la app abierta (Windows).
  bool get closesWithApp => Platform.isWindows;

  /// Sustituye los avisos programados por [notices]. Solo toca los que
  /// programó la app (guarda sus ids), nunca los ya mostrados.
  Future<void> reschedule(List<PlannedNotice> notices) async {
    if (!supported) return;
    await init();
    final previous = ((jsonDecode(await store.setting('notif_ids') ?? '[]')) as List).cast<int>();
    final next = {for (final n in notices) n.id};
    for (final id in previous) {
      if (!next.contains(id) || Platform.isWindows) await _plugin.cancel(id: id);
    }
    for (final t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
    final mode = await _androidMode();
    for (final n in notices) {
      try {
        if (Platform.isWindows) {
          final wait = n.at.difference(DateTime.now());
          if (wait.isNegative) continue;
          _timers[n.id] = Timer(wait, () {
            _timers.remove(n.id);
            _plugin.show(id: n.id, title: n.title, body: n.body, notificationDetails: _details);
          });
          continue;
        }
        await _plugin.zonedSchedule(
          id: n.id,
          title: n.title,
          body: n.body,
          scheduledDate: tz.TZDateTime.from(n.at, tz.local),
          notificationDetails: _details,
          androidScheduleMode: mode,
        );
      } catch (e) {
        debugPrint('No se pudo programar el aviso ${n.key}: $e');
      }
    }
    await store.setSetting('notif_ids', jsonEncode(next.toList()));
  }

  /// Con alarma exacta el recordatorio llega en su minuto; sin ella, Android
  /// puede retrasarlo bastante (sobre todo con el móvil en reposo).
  Future<AndroidScheduleMode> _androidMode() async {
    if (!Platform.isAndroid) return AndroidScheduleMode.inexactAllowWhileIdle;
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final exact = await android?.canScheduleExactNotifications() ?? false;
    return exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  /// Programa un aviso de prueba dentro de [after], por el mismo camino que
  /// los recordatorios de verdad.
  Future<void> testReminder({Duration after = const Duration(minutes: 1)}) async {
    if (!supported) return;
    await init();
    final n = PlannedNotice('prueba-recordatorio', DateTime.now().add(after), 'Recordatorio de prueba',
        'Si ves esto, los recordatorios de planes funcionan en este dispositivo.');
    if (Platform.isWindows) {
      _timers[n.id]?.cancel();
      _timers[n.id] = Timer(after, () => _plugin.show(id: n.id, title: n.title, body: n.body, notificationDetails: _details));
      return;
    }
    await _plugin.zonedSchedule(
      id: n.id,
      title: n.title,
      body: n.body,
      scheduledDate: tz.TZDateTime.from(n.at, tz.local),
      notificationDetails: eventOfNoticeKey(n.key) != null ? _planDetails : _details,
      payload: eventOfNoticeKey(n.key) == null ? null : rsvpPayload(eventOfNoticeKey(n.key)!),
      androidScheduleMode: await _androidMode(),
    );
  }

  /// [rsvpEventId]: es un plan nuevo y se puede responder desde el aviso.
  Future<void> showNow(String key, String title, String body, {bool chat = false, String? rsvpEventId}) async {
    if (!supported) return;
    await init();
    await _plugin.show(
        id: PlannedNotice(key, DateTime.now(), title, body).id,
        title: title,
        body: body,
        notificationDetails: chat ? _chatDetails : (rsvpEventId != null ? _planDetails : _details),
        payload: rsvpEventId == null ? null : rsvpPayload(rsvpEventId));
  }
}
