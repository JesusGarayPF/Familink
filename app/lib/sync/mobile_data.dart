// Descargas con datos móviles: lo de cada día (unas pocas fotos nuevas)
// baja siempre; una descarga grande (al unirse, o tras mucho tiempo sin
// abrir la app) espera al wifi, salvo que la persona diga que sí.
import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';

import 'sync_service.dart';
import 'sync_store.dart';

/// A partir de cuántas fotos se pregunta antes de gastar datos móviles.
const bulkDownload = 30;

/// Lo que pesa más o menos una miniatura, para avisar de cuánto se gastará.
const thumbBytes = 60 * 1024;

/// Ajuste «Descargar fotos con datos móviles» (si no, se pregunta).
const mobileDataSetting = 'datos_moviles';

/// ¿El móvil está solo con datos móviles (sin wifi ni cable)?
Future<bool> onMobileDataOnly() async {
  if (!Platform.isAndroid && !Platform.isIOS) return false;
  try {
    final c = await Connectivity().checkConnectivity();
    return c.contains(ConnectivityResult.mobile) &&
        !c.contains(ConnectivityResult.wifi) &&
        !c.contains(ConnectivityResult.ethernet);
  } catch (_) {
    return false;
  }
}

/// Engancha la regla al servicio de sincronización. Devuelve la escucha de
/// cambios de red (al volver el wifi, sigue con las fotos).
StreamSubscription<List<ConnectivityResult>>? watchMobileData(SyncService sync, SyncStore store) {
  if (!Platform.isAndroid && !Platform.isIOS) return null;
  sync.mayDownload = (count) async {
    if (count <= bulkDownload) return true;
    if (await store.setting(mobileDataSetting) == 'si') return true;
    return !await onMobileDataOnly();
  };
  return Connectivity().onConnectivityChanged.listen((c) {
    if (c.contains(ConnectivityResult.wifi) || c.contains(ConnectivityResult.ethernet)) sync.syncFiles();
  });
}
