// Habla con el sistema de avisos de Android / Windows: programa los avisos
// que calcula el planificador y muestra los inmediatos (comentarios).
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

  /// Sustituye los avisos programados por [notices]. Solo toca los que
  /// programó la app (guarda sus ids), nunca los ya mostrados.
  Future<void> reschedule(List<PlannedNotice> notices) async {
    if (!supported) return;
    await init();
    final previous = ((jsonDecode(await store.setting('notif_ids') ?? '[]')) as List).cast<int>();
    final next = {for (final n in notices) n.id};
    for (final id in previous) {
      if (!next.contains(id)) await _plugin.cancel(id: id);
    }
    for (final n in notices) {
      try {
        await _plugin.zonedSchedule(
          id: n.id,
          title: n.title,
          body: n.body,
          scheduledDate: tz.TZDateTime.from(n.at, tz.local),
          notificationDetails: _details,
          // Sin alarma exacta: no hace falta un permiso especial y el aviso
          // llega con un margen de pocos minutos.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (e) {
        debugPrint('No se pudo programar el aviso ${n.key}: $e');
      }
    }
    await store.setSetting('notif_ids', jsonEncode(next.toList()));
  }

  Future<void> showNow(String key, String title, String body, {bool chat = false}) async {
    if (!supported) return;
    await init();
    await _plugin.show(
        id: PlannedNotice(key, DateTime.now(), title, body).id,
        title: title,
        body: body,
        notificationDetails: chat ? _chatDetails : _details);
  }
}
