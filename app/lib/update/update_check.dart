// ¿Hay una versión nueva de Familink? Se mira la última publicación del
// repositorio en GitHub (al abrir la app y, al volver a ella, como mucho cada
// 10 minutos). No se envía nada de la
// familia: es la misma consulta que haría cualquiera desde el navegador.
//
// La versión sale del nombre de la publicación («Familink 0.2.0»): al subir
// un APK nuevo hay que poner su versión en el nombre. Cada publicación lleva
// el APK (móvil) y el instalador .exe (PC); cada dispositivo busca el suyo.
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../sync/sync_store.dart';
import '../version.dart';

const _releasesUrl = 'https://api.github.com/repos/JesusGarayPF/Familink/releases?per_page=5';

/// Página de descarga si no se encuentra el APK.
const releasesPage = 'https://github.com/JesusGarayPF/Familink/releases';

class AppUpdate {
  const AppUpdate(this.version, this.url);
  final String version;

  /// Enlace directo al APK o al instalador (o a la página de publicaciones).
  final String url;
}

/// «Familink 0.2» → [0, 2, 0]. Null si no hay número de versión.
List<int>? parseVersion(String text) {
  final m = RegExp(r'(\d+)\.(\d+)(?:\.(\d+))?').firstMatch(text);
  if (m == null) return null;
  return [int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3] ?? '0')];
}

/// Si [a] es más nueva que [b].
bool isNewer(List<int> a, List<int> b) {
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}

/// La versión publicada más nueva, si es más nueva que esta. [force] mira
/// aunque ya se haya mirado hoy.
Future<AppUpdate?> checkForUpdate(SyncStore store,
    {bool force = false, http.Client? client, String fileType = '.apk'}) async {
  final now = DateTime.now();
  final last = DateTime.tryParse(await store.setting('version_mirada') ?? '');
  final cached = await store.setting('version_nueva');
  // Al abrir la app se mira siempre (force); al volver a ella, como mucho
  // cada 10 minutos.
  if (!force && last != null && now.difference(last).inMinutes < 10) return _fromCache(cached);
  try {
    final c = client ?? http.Client();
    final res = await c
        .get(Uri.parse(_releasesUrl), headers: {'accept': 'application/vnd.github+json'})
        .timeout(const Duration(seconds: 15));
    if (client == null) c.close();
    if (res.statusCode != 200) return _fromCache(cached);
    AppUpdate? found;
    for (final r in (jsonDecode(res.body) as List).cast<Map<String, dynamic>>()) {
      if (r['draft'] == true) continue;
      final v = parseVersion('${r['name'] ?? ''}') ?? parseVersion('${r['tag_name'] ?? ''}');
      if (v == null) continue;
      final assets = (r['assets'] as List? ?? const []).cast<Map<String, dynamic>>();
      final apk = assets.where((a) => '${a['name']}'.toLowerCase().endsWith(fileType)).firstOrNull;
      if (apk == null) continue;
      if (found == null || isNewer(v, parseVersion(found.version)!)) {
        found = AppUpdate(v.join('.'), '${apk['browser_download_url'] ?? releasesPage}');
      }
    }
    final mine = parseVersion(appVersion)!;
    final update = found != null && isNewer(parseVersion(found.version)!, mine) ? found : null;
    await store.setSetting('version_mirada', now.toIso8601String());
    await store.setSetting('version_nueva', update == null ? '' : jsonEncode({'v': update.version, 'u': update.url}));
    return update;
  } catch (_) {
    return _fromCache(cached);
  }
}

AppUpdate? _fromCache(String? cached) {
  if (cached == null || cached.isEmpty) return null;
  final j = jsonDecode(cached) as Map<String, dynamic>;
  final v = parseVersion('${j['v']}');
  // Si ya se ha instalado esa versión (o una más nueva), no hay nada que avisar.
  if (v == null || !isNewer(v, parseVersion(appVersion)!)) return null;
  return AppUpdate('${j['v']}', '${j['u']}');
}
