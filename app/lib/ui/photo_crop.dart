// Elegir una foto y la parte que se quiere usar (para fotos de perfil y de
// grupo). Funciona igual en el móvil y en el PC: se arrastra para mover y
// se pellizca, se usa la rueda del ratón o los botones + y − para acercar.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

/// Abre la galería y, si se elige una foto, la pantalla de recorte.
/// Devuelve la parte elegida (cuadrada) o null si se cancela.
Future<XFile?> pickAndCropPhoto(BuildContext context, {String title = 'Elige la parte de la foto'}) async {
  final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2400);
  if (picked == null || !context.mounted) return null;
  return Navigator.push<XFile>(
    context,
    MaterialPageRoute(fullscreenDialog: true, builder: (_) => PhotoCropScreen(path: picked.path, title: title)),
  );
}

class PhotoCropScreen extends StatefulWidget {
  const PhotoCropScreen({super.key, required this.path, required this.title});
  final String path;
  final String title;

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  final _ctrl = TransformationController();
  Size? _image; // tamaño real de la foto, en píxeles
  double _side = 0; // lado del recuadro en pantalla
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _readSize();
  }

  Future<void> _readSize() async {
    final bytes = await File(widget.path).readAsBytes();
    final decoded = await decodeImageFromList(bytes);
    if (!mounted) return;
    setState(() => _image = Size(decoded.width.toDouble(), decoded.height.toDouble()));
    decoded.dispose();
  }

  /// Escala con la que la foto cubre justo el recuadro.
  double get _cover => _side / math.min(_image!.width, _image!.height);
  Size get _child => _image! * _cover;

  void _center() {
    final c = _child;
    _ctrl.value = Matrix4.translationValues((_side - c.width) / 2, (_side - c.height) / 2, 0);
  }

  /// Acerca o aleja desde el centro del recuadro, sin dejar huecos.
  void _zoom(double factor) {
    final m = _ctrl.value;
    final s = m.getMaxScaleOnAxis();
    final next = (s * factor).clamp(1.0, 6.0);
    final k = next / s;
    final t = m.getTranslation();
    final half = _side / 2;
    _setClamped(next, (t.x - half) * k + half, (t.y - half) * k + half);
  }

  void _setClamped(double s, double tx, double ty) {
    final c = _child;
    final x = tx.clamp(_side - c.width * s, 0.0);
    final y = ty.clamp(_side - c.height * s, 0.0);
    _ctrl.value = Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(s, s, 1, 1);
  }

  Future<void> _use() async {
    setState(() => _saving = true);
    final m = _ctrl.value;
    final s = m.getMaxScaleOnAxis();
    final t = m.getTranslation();
    // Recuadro visible, pasado a píxeles de la foto original.
    final px = 1 / (_cover * s);
    final rect = (
      x: (-t.x * px).round(),
      y: (-t.y * px).round(),
      side: (_side * px).round(),
    );
    final out = p.join(Directory.systemTemp.path, 'recorte-${DateTime.now().millisecondsSinceEpoch}.jpg');
    try {
      await compute(_cropToFile, (widget.path, rect.x, rect.y, rect.side, out));
      if (mounted) Navigator.pop(context, XFile(out));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se ha podido recortar esta foto.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title),
      ),
      body: _image == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: Text(
                      'Arrastra la foto para moverla y acércala con los dedos, la rueda del ratón o los botones. '
                      'Se usará lo que queda dentro del círculo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 17),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(builder: (context, box) {
                      final side = (math.min(box.maxWidth, box.maxHeight) - 32).clamp(120.0, 640.0);
                      if (side != _side) {
                        _side = side;
                        // Se coloca centrada al acabar de dibujar (no se puede
                        // mover mientras se está dibujando).
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) _center();
                        });
                      }
                      final c = _child;
                      return Center(
                        child: SizedBox.square(
                          dimension: side,
                          child: Stack(
                            children: [
                              ClipRect(
                                child: InteractiveViewer(
                                  transformationController: _ctrl,
                                  constrained: false,
                                  minScale: 1,
                                  maxScale: 6,
                                  child: SizedBox(
                                    width: c.width,
                                    height: c.height,
                                    child: Image.file(File(widget.path), fit: BoxFit.fill),
                                  ),
                                ),
                              ),
                              const IgnorePointer(child: CustomPaint(size: Size.infinite, painter: _CircleMask())),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Alejar',
                          iconSize: 30,
                          icon: const Icon(Icons.zoom_out),
                          onPressed: () => _zoom(1 / 1.25),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Acercar',
                          iconSize: 30,
                          icon: const Icon(Icons.zoom_in),
                          onPressed: () => _zoom(1.25),
                        ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                          onPressed: _saving ? null : () => Navigator.pop(context),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: scheme.primary),
                          icon: _saving
                              ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.check),
                          label: const Text('Usar esta parte'),
                          onPressed: _saving ? null : _use,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Oscurece todo menos el círculo central.
class _CircleMask extends CustomPainter {
  const _CircleMask();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circle = Path()..addOval(rect.deflate(2));
    final shade = Path.combine(PathOperation.difference, Path()..addRect(rect), circle);
    canvas.drawPath(shade, Paint()..color = Colors.black.withValues(alpha: 0.6));
    canvas.drawPath(
        circle,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white70);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Recorta (en segundo plano) y guarda un cuadrado de como mucho 1000 px.
Future<void> _cropToFile((String, int, int, int, String) a) async {
  final (src, x, y, side, out) = a;
  final decoded = img.decodeImage(await File(src).readAsBytes());
  if (decoded == null) throw Exception('Foto no válida');
  final image = img.bakeOrientation(decoded);
  final s = side.clamp(1, math.min(image.width, image.height)).toInt();
  final cx = x.clamp(0, image.width - s).toInt();
  final cy = y.clamp(0, image.height - s).toInt();
  var crop = img.copyCrop(image, x: cx, y: cy, width: s, height: s);
  if (s > 1000) crop = img.copyResize(crop, width: 1000, height: 1000, interpolation: img.Interpolation.average);
  await File(out).writeAsBytes(img.encodeJpg(crop, quality: 88));
}

/// Una foto redonda que se puede tocar para cambiarla: lleva una cámara
/// pequeña en la esquina para que se note.
class EditableAvatar extends StatelessWidget {
  const EditableAvatar({super.key, required this.child, required this.onTap, this.tooltip = 'Cambiar la foto'});
  final Widget child;
  final VoidCallback? onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return child;
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              child,
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 2),
                  ),
                  child: Icon(Icons.photo_camera, color: scheme.onPrimary, size: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
