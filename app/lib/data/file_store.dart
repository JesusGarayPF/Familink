// Guarda los originales sin recomprimir y genera una miniatura.
// Los archivos se nombran por su hash SHA-256, así un duplicado nunca
// ocupa espacio dos veces.
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'package:crypto/crypto.dart';
import 'package:exif/exif.dart';
import 'package:fc_native_video_thumbnail/fc_native_video_thumbnail.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class StoredFile {
  const StoredFile({
    required this.hash,
    required this.originalPath,
    required this.thumbPath,
    required this.mimeType,
    required this.sizeBytes,
    required this.capturedAt,
  });

  final String hash;
  final String originalPath;
  final String thumbPath;
  final String mimeType;
  final int sizeBytes;
  final DateTime? capturedAt;
}

/// Carpetas del archivo: 'originales' y 'miniaturas'.
const fileKinds = {'originales', 'miniaturas'};

class FileStore {
  FileStore([this._base]);

  String? _base;

  /// Carpeta raíz del archivo en este dispositivo.
  Future<String> baseDir() async {
    if (_base != null) return _base!;
    final docs = await getApplicationDocumentsDirectory();
    // En escritorio, «Documentos» es del usuario: usamos una subcarpeta propia.
    final root = Platform.isAndroid || Platform.isIOS ? docs.path : p.join(docs.path, 'Familia');
    return _base = p.join(root, 'archivo');
  }

  Future<Directory> _dir(String name) async {
    final dir = Directory(p.join(await baseDir(), name));
    await dir.create(recursive: true);
    return dir;
  }

  /// Ruta local de un archivo del archivo familiar, exista o no.
  Future<File> local(String kind, String name) async {
    assert(fileKinds.contains(kind));
    return File(p.join((await _dir(kind)).path, p.basename(name)));
  }

  /// Guarda bytes recibidos de otro dispositivo. Los originales se
  /// comprueban contra su hash, que es su nombre.
  Future<bool> saveIncoming(String kind, String name, List<int> bytes) async {
    if (kind == 'originales' && sha256.convert(bytes).toString() != p.basenameWithoutExtension(name)) {
      return false;
    }
    final f = await local(kind, name);
    await f.writeAsBytes(bytes, flush: true);
    return true;
  }

  /// Copia un documento al archivo, nombrado por su huella (con su
  /// extensión, para que el móvil sepa con qué abrirlo). Devuelve la ruta.
  Future<String> storeDocument(String sourcePath) async {
    final bytes = await File(sourcePath).readAsBytes();
    final hash = sha256.convert(bytes).toString();
    final dest = File(p.join((await _dir('originales')).path, '$hash${p.extension(sourcePath).toLowerCase()}'));
    if (!await dest.exists()) await dest.writeAsBytes(bytes, flush: true);
    return dest.path;
  }

  /// Guarda una grabación de voz (la mueve al archivo, nombrada por su
  /// huella). Devuelve (huella, ruta).
  Future<(String, String)> storeAudio(String recordedPath) async {
    final src = File(recordedPath);
    final bytes = await src.readAsBytes();
    final hash = sha256.convert(bytes).toString();
    final dest = File(
      p.join(
        (await _dir('originales')).path,
        '$hash${p.extension(recordedPath).isEmpty ? '.m4a' : p.extension(recordedPath)}',
      ),
    );
    if (!await dest.exists()) await dest.writeAsBytes(bytes, flush: true);
    try {
      await src.delete();
    } catch (_) {}
    return (hash, dest.path);
  }

  /// Pegatina (PNG pequeño): va con las miniaturas, que bajan a todos.
  Future<String> storeSticker(List<int> png) async {
    final hash = sha256.convert(png).toString();
    final dest = File(p.join((await _dir('miniaturas')).path, 'pegatina-$hash.png'));
    if (!await dest.exists()) await dest.writeAsBytes(png, flush: true);
    return dest.path;
  }

  Future<List<int>> _thumbnail(Uint8List bytes) async {
    if (Platform.isAndroid || Platform.isIOS) {
      return FlutterImageCompress.compressWithList(bytes, minWidth: 480, minHeight: 480, quality: 80);
    }
    // En escritorio no hay compresor nativo: lo hacemos en Dart, en otro hilo.
    return Isolate.run(() {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) throw const FormatException('imagen no reconocida');
      final oriented = img.bakeOrientation(decoded);
      final small = oriented.width < oriented.height
          ? img.copyResize(oriented, width: 480)
          : img.copyResize(oriented, height: 480);
      return img.encodeJpg(small, quality: 80);
    });
  }

  Future<StoredFile> store(XFile source) async {
    final bytes = await source.readAsBytes();
    final hash = sha256.convert(bytes).toString();
    var ext = p.extension(source.name).toLowerCase();
    if (ext.isEmpty) ext = '.jpg';

    final original = File(p.join((await _dir('originales')).path, '$hash$ext'));
    if (!await original.exists()) {
      await original.writeAsBytes(bytes, flush: true);
    }

    final thumb = File(p.join((await _dir('miniaturas')).path, '$hash.jpg'));
    var thumbPath = thumb.path;
    final video = isVideoExtension(ext);
    // De un vídeo, su primer fotograma (si el móvil o el PC sabe sacarlo).
    final frame = video ? await videoFrame(original.path, hash) : null;
    if (frame != null) {
      thumbPath = frame;
    } else if (!await thumb.exists()) {
      try {
        // De un vídeo, una miniatura oscura (la app le pone el botón de
        // reproducir); el vídeo se descarga al verlo.
        await thumb.writeAsBytes(video ? await videoPlaceholder() : await _thumbnail(bytes), flush: true);
      } catch (_) {
        // Formato que el compresor no entiende: usamos el original.
        thumbPath = original.path;
      }
    }

    return StoredFile(
      hash: hash,
      originalPath: original.path,
      thumbPath: thumbPath,
      mimeType: _mimeFor(ext),
      sizeBytes: bytes.length,
      capturedAt: video ? null : await _captureDate(bytes),
    );
  }

  /// Miniatura de un vídeo con su primer fotograma, como `<hash>-v.jpg`
  /// (otro nombre que el rectángulo oscuro de antes, para que los demás la
  /// descarguen). Null si no se puede (las pruebas, formatos raros…).
  Future<String?> videoFrame(String videoPath, String hash) async {
    if (!(Platform.isAndroid || Platform.isIOS || Platform.isWindows || Platform.isMacOS)) return null;
    final dest = File(p.join((await _dir('miniaturas')).path, '$hash-v.jpg'));
    if (await dest.exists()) return dest.path;
    try {
      final ok = await FcNativeVideoThumbnail().saveThumbnailToFile(
        srcFile: videoPath,
        destFile: dest.path,
        width: 480,
        height: 480,
        format: 'jpeg',
        quality: 80,
      );
      return ok && await dest.exists() ? dest.path : null;
    } catch (_) {
      return null;
    }
  }

  Future<DateTime?> _captureDate(Uint8List bytes) async {
    try {
      final tags = await readExifFromBytes(bytes);
      final raw = (tags['EXIF DateTimeOriginal'] ?? tags['Image DateTime'])?.printable;
      if (raw == null) return null;
      final m = RegExp(r'^(\d{4}):(\d{2}):(\d{2}) (\d{2}):(\d{2}):(\d{2})').firstMatch(raw.trim());
      if (m == null) return null;
      final v = List.generate(6, (i) => int.parse(m.group(i + 1)!));
      if (v[0] < 1900) return null;
      return DateTime(v[0], v[1], v[2], v[3], v[4], v[5]);
    } catch (_) {
      return null;
    }
  }

  String _mimeFor(String ext) => switch (ext) {
    '.mp4' || '.m4v' => 'video/mp4',
    '.mov' => 'video/quicktime',
    '.3gp' => 'video/3gpp',
    '.webm' => 'video/webm',
    '.mkv' => 'video/x-matroska',
    '.avi' => 'video/x-msvideo',
    '.png' => 'image/png',
    '.heic' || '.heif' => 'image/heic',
    '.webp' => 'image/webp',
    '.gif' => 'image/gif',
    _ => 'image/jpeg',
  };
}

bool isVideoExtension(String ext) => const {'.mp4', '.mov', '.m4v', '.3gp', '.webm', '.mkv', '.avi'}.contains(ext);

/// Miniatura de un vídeo: un rectángulo oscuro de 16:9.
Future<List<int>> videoPlaceholder() => Isolate.run(() {
  final image = img.Image(width: 480, height: 270);
  img.fill(image, color: img.ColorRgb8(0x1C, 0x1C, 0x1A));
  return img.encodeJpg(image, quality: 70);
});
