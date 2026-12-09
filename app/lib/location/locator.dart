// Localizador: cada persona decide en su móvil si comparte dónde está con
// la familia. La posición viaja como todo lo demás (cifrada, entre los
// dispositivos de la familia) y no se manda a ningún servicio de mapas.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../data/repository.dart';
import '../sync/sync_store.dart';

/// Ajuste de este dispositivo: 'si' si comparte la ubicación.
const locationSetting = 'ubicacion_compartir';

/// Cada cuánto se actualiza como mucho mientras la app está abierta.
const locationEvery = Duration(minutes: 5);

bool get locatorSupported => Platform.isAndroid || Platform.isIOS;

Future<bool> isSharingLocation(SyncStore store) async => await store.setting(locationSetting) == 'si';

/// Activa el compartir: pide permiso y guarda la primera posición. Devuelve
/// un texto con el problema si no se puede, o null si todo ha ido bien.
Future<String?> startSharing(AppRepository repo, SyncStore store, String personId) async {
  if (!locatorSupported) return 'Solo se puede compartir la ubicación desde el móvil.';
  if (!await Geolocator.isLocationServiceEnabled()) {
    return 'La ubicación del móvil está apagada. Enciéndela en los ajustes rápidos y vuelve a probar.';
  }
  var perm = await Geolocator.checkPermission();
  if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
  if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
    return 'Hace falta permiso para saber dónde estás. Puedes darlo en los ajustes del móvil → Aplicaciones → Familink.';
  }
  await store.setSetting(locationSetting, 'si');
  await store.setSetting('ubicacion_ultima', '');
  await refreshLocation(repo, store, personId, force: true);
  return null;
}

Future<void> stopSharing(AppRepository repo, SyncStore store, String personId) async {
  await store.setSetting(locationSetting, 'no');
  await repo.forgetMyLocation(personId);
}

/// Si se comparte y toca (cada [locationEvery]), guarda la posición actual.
/// En segundo plano solo funciona si el móvil ha dado permiso «siempre».
Future<void> refreshLocation(AppRepository repo, SyncStore store, String personId,
    {bool force = false, bool background = false}) async {
  if (!locatorSupported || !await isSharingLocation(store)) return;
  final last = DateTime.tryParse(await store.setting('ubicacion_ultima') ?? '');
  if (!force && last != null && DateTime.now().difference(last) < locationEvery) return;
  try {
    final perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;
    if (background && perm != LocationPermission.always) return;
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 25)),
    );
    await repo.saveMyLocation(personId, pos.latitude, pos.longitude, pos.accuracy);
    await store.setSetting('ubicacion_ultima', DateTime.now().toIso8601String());
  } catch (e) {
    debugPrint('Ubicación: $e');
  }
}

/// Distancia en metros entre dos puntos (fórmula del haversine).
double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371000.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLng = rad(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.sin(dLng / 2) * math.sin(dLng / 2);
  return 2 * r * math.asin(math.sqrt(a));
}

/// «350 m», «3,2 km», «120 km».
String fmtDistance(double m) {
  if (m < 1000) return '${(m / 10).round() * 10} m';
  if (m < 10000) return '${(m / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
  return '${(m / 1000).round()} km';
}
