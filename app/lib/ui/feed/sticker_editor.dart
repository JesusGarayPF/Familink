// Creador de pegatinas de la familia: una foto (la cara del abuelo, el
// perro…) recortada en cuadrado, con borde blanco y, si se quiere, un
// texto. Sirven para reaccionar a publicaciones y a comentarios.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/providers.dart';
import '../common.dart';
import '../design.dart';

/// Tamaño de la pegatina guardada (px).
const stickerSize = 320;

class StickerEditorScreen extends ConsumerStatefulWidget {
  const StickerEditorScreen({super.key});

  @override
  ConsumerState<StickerEditorScreen> createState() => _StickerEditorScreenState();
}

class _StickerEditorScreenState extends ConsumerState<StickerEditorScreen> {
  ui.Image? _image;
  final _text = TextEditingController();
  bool _round = true;
  bool _saving = false;

  Future<void> _pick(ImageSource source) async {
    final picker = ImagePicker();
    if (source == ImageSource.camera && !picker.supportsImageSource(source)) {
      showMessage(context, 'Este dispositivo no tiene cámara.');
      return;
    }
    final file = await picker.pickImage(source: source, maxWidth: 1200, maxHeight: 1200);
    if (file == null) return;
    final codec = await ui.instantiateImageCodec(await file.readAsBytes());
    final frame = await codec.getNextFrame();
    if (mounted) setState(() => _image = frame.image);
  }

  /// Dibuja la pegatina: foto recortada en cuadrado (o círculo), borde
  /// blanco y el texto abajo con contorno, para que se lea sobre la foto.
  Future<List<int>> _render() async {
    final img = _image!;
    const size = stickerSize * 1.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));
    const border = 10.0;
    final outer = _round
        ? (Path()..addOval(const Rect.fromLTWH(0, 0, size, size)))
        : (Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, size, size), const Radius.circular(56))));
    canvas.drawPath(outer, Paint()..color = Colors.white);
    final inner = const Rect.fromLTWH(border, border, size - 2 * border, size - 2 * border);
    canvas.save();
    canvas.clipPath(_round
        ? (Path()..addOval(inner))
        : (Path()..addRRect(RRect.fromRectAndRadius(inner, const Radius.circular(48)))));
    final side = math.min(img.width, img.height).toDouble();
    final src = Rect.fromLTWH((img.width - side) / 2, (img.height - side) / 2, side, side);
    canvas.drawImageRect(img, src, inner, Paint()..filterQuality = FilterQuality.high);
    canvas.restore();
    final text = _text.text.trim();
    if (text.isNotEmpty) {
      TextPainter painter(Paint? stroke) => TextPainter(
            text: TextSpan(
              text: text,
              style: TextStyle(
                fontFamily: sansFamily,
                fontSize: text.length > 12 ? 34 : 44,
                fontWeight: FontWeight.w700,
                foreground: stroke,
                color: stroke == null ? Colors.white : null,
              ),
            ),
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            maxLines: 2,
          )..layout(maxWidth: size - 40);
      final outline = painter(Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = const Color(0xFF1C1C1A));
      final fill = painter(null);
      final at = Offset((size - fill.width) / 2, size - fill.height - 30);
      outline.paint(canvas, at);
      fill.paint(canvas, at);
    }
    final picture = recorder.endRecording();
    final out = await picture.toImage(stickerSize, stickerSize);
    final bytes = await out.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }

  Future<void> _save() async {
    if (_image == null || _saving) return;
    setState(() => _saving = true);
    try {
      final png = await _render();
      final s = ref.read(sessionProvider).requireValue!;
      final name = _text.text.trim().isEmpty ? 'Pegatina' : _text.text.trim();
      final id = await ref.read(repoProvider).addSticker(s, name: name, png: png);
      if (mounted) Navigator.pop(context, id);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final cameraOk = !Platform.isWindows;
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva pegatina')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: SizedBox(
              width: 240,
              height: 240,
              child: _image == null
                  ? DecoratedBox(
                      decoration: BoxDecoration(
                        color: k.surface,
                        shape: _round ? BoxShape.circle : BoxShape.rectangle,
                        borderRadius: _round ? null : BorderRadius.circular(42),
                      ),
                      child: Center(
                        child: Text('Elige una foto', style: TextStyle(color: k.textSoft, fontSize: 17)),
                      ),
                    )
                  : _Preview(image: _image!, text: _text.text.trim(), round: _round),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(_image == null ? 'Elegir foto' : 'Otra foto'),
                onPressed: () => _pick(ImageSource.gallery),
              ),
              if (cameraOk)
                OutlinedButton.icon(
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Hacer foto'),
                  onPressed: () => _pick(ImageSource.camera),
                ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _text,
            maxLength: 24,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Texto (opcional)', hintText: '¡Olé!'),
            onChanged: (_) => setState(() {}),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Redonda'),
            subtitle: const Text('Si no, cuadrada con las esquinas redondeadas'),
            value: _round,
            onChanged: (v) => setState(() => _round = v),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _image == null || _saving ? null : _save,
            child: Text(_saving ? 'Guardando…' : 'Guardar y usar'),
          ),
          const SizedBox(height: 8),
          Text('La podrá usar toda la familia para reaccionar a publicaciones y comentarios.',
              textAlign: TextAlign.center, style: TextStyle(color: k.textSoft)),
        ],
      ),
    );
  }
}

/// Vista previa con los mismos recortes que la pegatina final.
class _Preview extends StatelessWidget {
  const _Preview({required this.image, required this.text, required this.round});
  final ui.Image image;
  final String text;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final clip = round ? const ShapeDecoration(color: Colors.white, shape: CircleBorder()) : null;
    final inner = ClipPath(
      clipper: ShapeBorderClipper(
        shape: round ? const CircleBorder() : RoundedRectangleBorder(borderRadius: BorderRadius.circular(36)),
      ),
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: RawImage(image: image),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: clip ??
          BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(42)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          inner,
          if (text.isNotEmpty)
            Positioned(
              left: 12,
              right: 12,
              bottom: 20,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(text,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: text.length > 12 ? 26 : 32,
                        fontWeight: FontWeight.w700,
                        foreground: Paint()
                          ..style = PaintingStyle.stroke
                          ..strokeWidth = 6
                          ..color = const Color(0xFF1C1C1A),
                      )),
                  Text(text,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                          fontSize: text.length > 12 ? 26 : 32, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
