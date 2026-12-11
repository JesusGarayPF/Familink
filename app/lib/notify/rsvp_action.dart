// Responder a un plan desde el propio aviso («Voy», «Quizá», «No voy»),
// sin abrir la app. Android lo ejecuta aparte de la app (otro isolate), por
// eso abre su propia conexión a la base de datos; la respuesta viaja a los
// demás en la siguiente sincronización.
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../data/database.dart';
import '../data/file_store.dart';
import '../data/repository.dart';
import '../sync/sync_store.dart';

/// Lo que lleva el aviso para saber de qué plan es.
String rsvpPayload(String eventId) => 'rsvp:$eventId';

/// El plan de una clave de aviso («plan:<id>» o «plan:<id>:antes»).
String? eventOfNoticeKey(String key) {
  if (!key.startsWith('plan:')) return null;
  final parts = key.split(':');
  return parts.length >= 2 && parts[1].isNotEmpty ? parts[1] : null;
}

const rsvpActions = [
  AndroidNotificationAction('yes', 'Voy', cancelNotification: true),
  AndroidNotificationAction('maybe', 'Quizá', cancelNotification: true),
  AndroidNotificationAction('no', 'No voy', cancelNotification: true),
];

/// Guarda la respuesta. Devuelve true si era un botón de plan.
Future<bool> answerFromNotification(NotificationResponse r, {AppRepository? repo}) async {
  final payload = r.payload;
  final answer = r.actionId;
  if (payload == null || !payload.startsWith('rsvp:') || !const {'yes', 'maybe', 'no'}.contains(answer)) {
    return false;
  }
  AppDatabase? own;
  try {
    var useRepo = repo;
    if (useRepo == null) {
      own = AppDatabase();
      final files = FileStore();
      useRepo = AppRepository(own, files, SyncStore(own, files));
    }
    final s = await useRepo.watchSession().first;
    if (s != null) await useRepo.setAttendance(payload.substring(5), s.person.id, answer!);
  } catch (e) {
    debugPrint('Responder desde el aviso: $e');
  } finally {
    await own?.close();
  }
  return true;
}

/// Android lo llama en un proceso aparte, sin la app: hay que registrar los
/// complementos (el que dice dónde está la base de datos, entre otros) y
/// esperar a que se guarde la respuesta antes de terminar.
@pragma('vm:entry-point')
Future<void> notificationBackgroundAction(NotificationResponse r) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  await answerFromNotification(r);
}
