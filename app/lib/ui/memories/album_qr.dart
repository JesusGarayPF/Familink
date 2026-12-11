// QR de un álbum: para abrirlo en un encuentro (una boda, una comida) y que
// cada cual añada sus fotos sin buscarlo. Solo lo abre quien es de la
// familia: el código lleva el álbum, no la clave.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../data/providers.dart';
import '../common.dart';
import '../sync/join_screens.dart' show QrScanScreen;
import 'album_screen.dart';

const _prefix = 'familink:album:';

String albumQrCode(String familyId, String albumId) => '$_prefix$familyId:$albumId';

/// (familia, álbum) de un código, o null si no es de un álbum.
({String familyId, String albumId})? parseAlbumQr(String code) {
  if (!code.startsWith(_prefix)) return null;
  final parts = code.substring(_prefix.length).split(':');
  if (parts.length != 2 || parts.any((p) => p.isEmpty)) return null;
  return (familyId: parts[0], albumId: parts[1]);
}

/// La cámara solo está en el móvil.
bool get canScanQr => Platform.isAndroid || Platform.isIOS;

Future<void> showAlbumQr(BuildContext context, String familyId, String albumId, String title) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(12),
          child: QrImageView(data: albumQrCode(familyId, albumId), size: 220),
        ),
        const SizedBox(height: 16),
        const Text(
          'Quien sea de la familia puede abrir este álbum desde Recuerdos, '
          'con el botón de escanear de arriba, y añadir sus fotos.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
    actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
  ),
);

Future<void> scanAlbumQr(BuildContext context, WidgetRef ref) async {
  final code = await Navigator.push<String>(
    context,
    MaterialPageRoute(
      builder: (_) =>
          QrScanScreen(accept: (c) => parseAlbumQr(c) != null, hint: 'Apunta al QR del álbum que te enseñan'),
    ),
  );
  if (code == null || !context.mounted) return;
  final qr = parseAlbumQr(code)!;
  final session = ref.read(sessionProvider).requireValue!;
  if (qr.familyId != session.family.id) {
    showMessage(context, 'Ese álbum es de otra familia.');
    return;
  }
  final album = await ref.read(repoProvider).watchAlbum(qr.albumId).first;
  if (!context.mounted) return;
  if (album == null) {
    showMessage(context, 'Ese álbum aún no ha llegado a este móvil. Prueba de nuevo en un momento.');
    return;
  }
  await Navigator.push(context, MaterialPageRoute(builder: (_) => AlbumScreen(albumId: qr.albumId)));
}
