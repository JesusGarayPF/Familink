// Instala la versión nueva desde la propia app: la descarga (con su
// progreso) y abre el instalador. En Android, el del sistema (la primera vez
// pide permitir instalar desde Familink); en el PC, el instalador de
// Familink, que cierra la app, la actualiza y la vuelve a abrir.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'update_check.dart';

/// Se puede instalar desde la app en este dispositivo.
bool get canInstallInApp => Platform.isAndroid || Platform.isWindows;

/// Descarga la versión [update] a una carpeta temporal. [onProgress] recibe
/// de 0 a 1 (o null si no se sabe el tamaño). Devuelve el archivo.
Future<File> downloadUpdateFile(
  AppUpdate update, {
  void Function(double? progress)? onProgress,
  http.Client? client,
  Directory? into,
}) async {
  final c = client ?? http.Client();
  try {
    final res = await c.send(http.Request('GET', Uri.parse(update.url))).timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
    final dir = Directory(p.join((into ?? await getTemporaryDirectory()).path, 'actualizacion'));
    if (await dir.exists()) await dir.delete(recursive: true);
    await dir.create(recursive: true);
    final name = Platform.isWindows ? 'familink-instalador-${update.version}.exe' : 'familink-${update.version}.apk';
    final file = File(p.join(dir.path, name));
    final sink = file.openWrite();
    final total = res.contentLength;
    var got = 0;
    try {
      await for (final chunk in res.stream.timeout(const Duration(seconds: 60))) {
        sink.add(chunk);
        got += chunk.length;
        onProgress?.call(total == null || total == 0 ? null : got / total);
      }
    } finally {
      await sink.close();
    }
    if (total != null && got != total) throw const HttpException('La descarga se ha cortado');
    return file;
  } finally {
    if (client == null) c.close();
  }
}

/// Abre el instalador. En el PC, el instalador cierra esta app al empezar.
Future<bool> launchInstaller(File file) async {
  if (Platform.isWindows) {
    await Process.start(file.path, const [], mode: ProcessStartMode.detached);
    return true;
  }
  final r = await OpenFilex.open(file.path, type: 'application/vnd.android.package-archive');
  if (r.type != ResultType.done) return false;
  // El instalador va en su propia tarea. Esta versión se cierra y sale de
  // las apps recientes: si no, al pulsar «Abrir» quedaban la vieja (ya
  // parada) y la nueva una al lado de la otra.
  await Future<void>.delayed(const Duration(milliseconds: 1500));
  try {
    await const MethodChannel('familink/app').invokeMethod<void>('closeTask');
  } catch (_) {}
  return true;
}
