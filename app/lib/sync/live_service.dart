// «Avisos al instante» en Android: un servicio que mantiene la app despierta
// en segundo plano (con su aviso fijo, como piden las normas de Android) y
// se pone al día con la familia cada minuto. Sin él, Android solo despierta
// la app cada ~15 minutos y los avisos llegan con mucho retraso.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../data/database.dart';
import '../data/file_store.dart';
import '../sync/sync_store.dart';
import 'background.dart';

const liveSetting = 'avisos_al_instante';

/// Encendido salvo que se apague en Ajustes. Android obliga a dejar un aviso
/// fijo mientras está encendido: va con la prioridad mínima (plegado, sin
/// icono arriba ni sonido) y se puede ocultar desde los ajustes del móvil sin
/// perder la rapidez. Apagado, los avisos llegan igual, con hasta un cuarto
/// de hora de retraso.
Future<bool> liveWanted(SyncStore store) async => await store.setting(liveSetting) != 'no';

Future<void> applyLiveService(SyncStore store) async {
  if (!Platform.isAndroid) return;
  try {
    if (!await liveWanted(store)) {
      if (await FlutterForegroundTask.isRunningService) await FlutterForegroundTask.stopService();
      return;
    }
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'familink_conectado',
        channelName: 'Familink conectado',
        channelDescription: 'Aviso fijo mientras Familink está pendiente de los mensajes',
        channelImportance: NotificationChannelImportance.MIN,
        priority: NotificationPriority.MIN,
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(showNotification: false, playSound: false),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(60 * 1000),
        autoRunOnBoot: false,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
    if (await FlutterForegroundTask.isRunningService) return;
    await FlutterForegroundTask.startService(
      serviceId: 4780,
      serviceTypes: [ForegroundServiceTypes.remoteMessaging],
      notificationTitle: 'Familink está pendiente de la familia',
      notificationText: 'Para que los mensajes y avisos lleguen al momento',
      callback: liveServiceStart,
    );
  } catch (e) {
    debugPrint('Avisos al instante: $e');
  }
}

@pragma('vm:entry-point')
void liveServiceStart() {
  FlutterForegroundTask.setTaskHandler(_LiveHandler());
}

class _LiveHandler extends TaskHandler {
  bool _busy = false;
  AppDatabase? _db;
  FileStore? _files;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    _db = AppDatabase();
    _files = FileStore();
  }

  @override
  void onRepeatEvent(DateTime timestamp) async {
    if (_busy || _db == null) return;
    _busy = true;
    try {
      // Si la app está a la vista no hace nada: ya sincroniza ella.
      await backgroundSync(database: _db, fileStore: _files);
    } catch (e) {
      debugPrint('Avisos al instante: $e');
    } finally {
      _busy = false;
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    await _db?.close();
  }
}
