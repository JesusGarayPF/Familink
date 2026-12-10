// Sincronización del móvil con la app cerrada: Android despierta la app
// cada ~15 minutos (cuando hay conexión), se pone al día con el PC de la
// familia y avisa de lo nuevo. Así los avisos llegan sin tener que abrirla.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:workmanager/workmanager.dart';

import '../data/database.dart';
import '../data/file_store.dart';
import '../data/repository.dart';
import '../location/locator.dart';
import '../notify/notifier.dart';
import '../notify/notify_controller.dart';
import 'sync_service.dart';
import 'sync_store.dart';

const _task = 'familink-sincronizar';

/// Ajuste local con la hora a la que la app estaba a la vista por última
/// vez: mientras se usa, la tarea de fondo no hace nada (ya sincroniza ella).
const foregroundSetting = 'primer_plano';

/// Programa la tarea periódica (solo en Android; en el PC la app está abierta).
Future<void> scheduleBackgroundSync() async {
  if (!Platform.isAndroid) return;
  try {
    await Workmanager().initialize(backgroundDispatcher);
    await Workmanager().registerPeriodicTask(
      _task,
      _task,
      frequency: const Duration(minutes: 15),
      // Que no arranque a la vez que la app al abrirla.
      initialDelay: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  } catch (e) {
    debugPrint('No se pudo programar la sincronización de fondo: $e');
  }
}

@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, _) async {
    try {
      await backgroundSync();
    } catch (e) {
      debugPrint('Sincronización de fondo: $e');
    }
    // Siempre «bien»: si falla, ya se intentará en la próxima vuelta.
    return true;
  });
}

/// Una vuelta: sincroniza datos, avisa de lo nuevo y descarga las fotos que
/// falten (con un tope de tiempo: Android corta las tareas largas).
Future<void> backgroundSync({AppDatabase? database, FileStore? fileStore}) async {
  await initializeDateFormatting('es');
  final db = database ?? AppDatabase();
  final files = fileStore ?? FileStore();
  final store = SyncStore(db, files);
  try {
    final last = DateTime.tryParse(await store.setting(foregroundSetting) ?? '');
    if (last != null && DateTime.now().difference(last) < const Duration(minutes: 3)) return;
    final repo = AppRepository(db, files, store);
    final session = await repo.watchSession().first;
    if (session == null) return;
    final sync = SyncService(store, files, isNode: false);
    final notify = NotifyController(repo, AlertService(store));
    sync.afterSync = () => notify.checkNews(session);
    await refreshLocation(repo, store, session.person.id, background: true);
    await sync.syncNow().timeout(const Duration(minutes: 2));
    // Los recordatorios de planes que hayan llegado.
    await notify.refresh(session);
    await sync.syncFiles().timeout(const Duration(minutes: 4), onTimeout: () {});
    sync.dispose();
  } finally {
    if (database == null) await db.close();
  }
}
