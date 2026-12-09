// «Descargar»: guarda fotos y vídeos de la familia fuera de la app (en la
// galería del móvil, álbum «Familink», o en Descargas\Familink del PC).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/database.dart';
import 'common.dart';

/// El original si está en este dispositivo; si no, la miniatura.
String bestPath(MediaFile m) => File(m.originalPath).existsSync() ? m.originalPath : m.thumbPath;

Future<void> downloadMedia(BuildContext context, List<MediaFile> media) async {
  if (media.isEmpty) return;
  var saved = 0;
  var onlySmall = false;
  String? folder;
  try {
    if (Platform.isAndroid || Platform.isIOS) {
      if (!await Gal.hasPermission(toAlbum: true) && !await Gal.requestPermission(toAlbum: true)) {
        if (context.mounted) showMessage(context, 'Hace falta permiso para guardar en la galería.');
        return;
      }
      for (final m in media) {
        final path = bestPath(m);
        if (path != m.originalPath) onlySmall = true;
        if (m.mimeType.startsWith('video/')) {
          await Gal.putVideo(path, album: 'Familink');
        } else {
          await Gal.putImage(path, album: 'Familink');
        }
        saved++;
      }
    } else {
      final downloads = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(downloads.path, 'Familink'));
      await dir.create(recursive: true);
      folder = dir.path;
      for (final m in media) {
        final path = bestPath(m);
        if (path != m.originalPath) onlySmall = true;
        final date = m.memoryDate;
        final stamp = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        final dest = File(p.join(dir.path, '$stamp ${p.basename(path)}'));
        if (!await dest.exists()) await File(path).copy(dest.path);
        saved++;
      }
    }
  } catch (e) {
    if (context.mounted) showMessage(context, 'No se ha podido guardar: $e');
    return;
  }
  if (!context.mounted) return;
  final what = saved == 1 ? 'Foto guardada' : '$saved fotos guardadas';
  final where = folder == null ? 'en la galería (álbum Familink)' : 'en Descargas\Familink';
  showMessage(context,
      onlySmall ? '$what $where. Alguna en tamaño reducido: el original está en el PC de la familia.' : '$what $where.');
}
