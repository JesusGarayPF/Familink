// Creador de pegatinas de la familia: una foto (la cara del abuelo, el
// perro…) recortada en cuadrado o círculo, con borde blanco y, si se
// quiere, un texto. Se puede ampliar y mover la foto para quedarse con la
// parte que interesa, y elegir la letra y el color del texto, y moverlo,
// agrandarlo, achicarlo y girarlo. Sirven para
// reaccionar a publicaciones y a comentarios.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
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

  // Qué parte de la foto se queda: ampliación (1 = el cuadrado más grande
  // que cabe) y el centro, en proporción de la foto (0..1).
  double _zoom = 1;
  Offset _focus = const Offset(0.5, 0.5);
  double _zoomAtStart = 1;

  StickerFont _font = StickerFont.values.first;
  Color _color = stickerColors.first;

  // Dónde va el texto (centro, en proporción de la pegatina), su tamaño y
  // su giro (radianes).
  Offset _textAt = defaultTextAt;
  double _textScale = 1;
  double _textAngle = 0;
  bool _movingText = false;
  double _textScaleAtStart = 1;
  double _textAngleAtStart = 0;

  Future<void> _pick(ImageSource source) async {
    final picker = ImagePicker();
    if (source == ImageSource.camera && !picker.supportsImageSource(source)) {
      showMessage(context, 'Este dispositivo no tiene cámara.');
      return;
    }
    final file = await picker.pickImage(source: source, maxWidth: 1600, maxHeight: 1600);
    if (file == null) return;
    final codec = await ui.instantiateImageCodec(await file.readAsBytes());
    final frame = await codec.getNextFrame();
    if (mounted) {
      setState(() {
        _image = frame.image;
        _zoom = 1;
        _focus = const Offset(0.5, 0.5);
      });
    }
  }

  StickerStyle get _style => StickerStyle(
    round: _round,
    text: _text.text.trim(),
    font: _font,
    color: _color,
    source: stickerSource(_image!, _zoom, _focus),
    textAt: _textAt,
    textScale: _textScale,
    textAngle: _textAngle,
  );

  Future<List<int>> _render() async {
    const size = stickerSize * 1.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));
    paintSticker(canvas, const Size(size, size), _image!, _style);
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

  /// Mover con el dedo: la foto va con el dedo (el recorte, al revés).
  void _pan(Offset delta, double previewSide) {
    final img = _image!;
    final src = stickerSource(img, _zoom, _focus);
    final perPixel = src.width / previewSide;
    setState(() {
      _focus = Offset(_focus.dx - delta.dx * perPixel / img.width, _focus.dy - delta.dy * perPixel / img.height);
      _focus = clampFocus(img, _zoom, _focus);
    });
  }

  void _setTextScale(double v) => setState(() => _textScale = v.clamp(minTextScale, maxTextScale));

  /// Gira el texto en pasos de 15°.
  void _rotateText(int steps) => setState(() => _textAngle = normalizeAngle(_textAngle + steps * math.pi / 12));

  void _setZoom(double z) => setState(() {
    _zoom = z.clamp(1.0, 6.0);
    _focus = clampFocus(_image!, _zoom, _focus);
  });

  final _changes = FormChanges();

  @override
  Widget build(BuildContext context) => DiscardGuard(
    dirty: _changes.dirty([_text, _round, _zoom, _focus, _color, _textAt, _textScale, _textAngle]),
    child: _form(context),
  );

  Widget _form(BuildContext context) {
    final k = Tokens.of(context);
    final cameraOk = !Platform.isWindows;
    const previewSide = 260.0;
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva pegatina')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: SizedBox.square(
              dimension: previewSide,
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
                  : Semantics(
                      label:
                          'Vista previa. Pellizca para ampliar y arrastra para elegir la parte de la foto. '
                          'Arrastra el texto para moverlo; con dos dedos sobre él, agrándalo o gíralo.',
                      // La vista previa se queda el gesto desde el primer toque: si no,
                      // un arrastre algo vertical movía la pantalla en vez del texto o la foto.
                      child: RawGestureDetector(
                        gestures: {
                          _EagerScale: GestureRecognizerFactoryWithHandlers<_EagerScale>(_EagerScale.new, (r) {
                            r
                              ..onStart = (d) {
                                _zoomAtStart = _zoom;
                                _textScaleAtStart = _textScale;
                                _textAngleAtStart = _textAngle;
                                // Si el dedo empieza sobre el texto, se mueve el texto; si no, la foto.
                                _movingText = hitsStickerText(
                                  const Size.square(previewSide),
                                  _style,
                                  d.localFocalPoint,
                                );
                              }
                              ..onUpdate = (d) {
                                if (_movingText) {
                                  setState(() {
                                    _textAt = clampTextAt(_textAt + d.focalPointDelta / previewSide);
                                    if (d.pointerCount > 1) {
                                      _textScale = (_textScaleAtStart * d.scale).clamp(minTextScale, maxTextScale);
                                      _textAngle = normalizeAngle(_textAngleAtStart + d.rotation);
                                    }
                                  });
                                  return;
                                }
                                if (d.pointerCount > 1) _setZoom(_zoomAtStart * d.scale);
                                _pan(d.focalPointDelta, previewSide);
                              };
                          }),
                        },
                        child: CustomPaint(
                          painter: _StickerPainter(_image!, _style),
                          size: const Size.square(previewSide),
                        ),
                      ),
                    ),
            ),
          ),
          if (_image != null) ...[
            const SizedBox(height: 8),
            Text(
              'Pellizca o usa la barra para ampliar, y arrastra para elegir la parte de la foto.',
              textAlign: TextAlign.center,
              style: TextStyle(color: k.textSoft),
            ),
            Row(
              children: [
                IconButton(
                  tooltip: 'Alejar',
                  icon: const Icon(Icons.zoom_out),
                  onPressed: _zoom <= 1 ? null : () => _setZoom(_zoom - 0.5),
                ),
                Expanded(
                  child: Slider(
                    value: _zoom,
                    min: 1,
                    max: 6,
                    label: 'Ampliación',
                    semanticFormatterCallback: (v) => 'Ampliación ${v.toStringAsFixed(1)} veces',
                    onChanged: _setZoom,
                  ),
                ),
                IconButton(
                  tooltip: 'Ampliar',
                  icon: const Icon(Icons.zoom_in),
                  onPressed: _zoom >= 6 ? null : () => _setZoom(_zoom + 0.5),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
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
          if (_text.text.trim().isNotEmpty && _image != null) ...[
            Text(
              'Arrastra el texto en la pegatina para moverlo; con dos dedos, agrándalo o gíralo.',
              style: TextStyle(color: k.textSoft),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton(
                  tooltip: 'Texto más pequeño',
                  icon: const Icon(Icons.text_decrease),
                  onPressed: _textScale <= minTextScale ? null : () => _setTextScale(_textScale - 0.2),
                ),
                Expanded(
                  child: Slider(
                    value: _textScale,
                    min: minTextScale,
                    max: maxTextScale,
                    semanticFormatterCallback: (v) => 'Tamaño del texto ${(v * 100).round()} %',
                    onChanged: _setTextScale,
                  ),
                ),
                IconButton(
                  tooltip: 'Texto más grande',
                  icon: const Icon(Icons.text_increase),
                  onPressed: _textScale >= maxTextScale ? null : () => _setTextScale(_textScale + 0.2),
                ),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                IconButton(
                  tooltip: 'Girar a la izquierda',
                  icon: const Icon(Icons.rotate_left),
                  onPressed: () => _rotateText(-1),
                ),
                IconButton(
                  tooltip: 'Girar a la derecha',
                  icon: const Icon(Icons.rotate_right),
                  onPressed: () => _rotateText(1),
                ),
                TextButton(
                  onPressed: _textAt == defaultTextAt && _textScale == 1 && _textAngle == 0
                      ? null
                      : () => setState(() {
                          _textAt = defaultTextAt;
                          _textScale = 1;
                          _textAngle = 0;
                        }),
                  child: const Text('Colocar como al principio'),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Text('Letra', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in StickerFont.values)
                ChoiceChip(
                  label: Text(f.label, style: f.style(18, k.text)),
                  selected: _font == f,
                  onSelected: (_) => setState(() => _font = f),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Color del texto', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (i, c) in stickerColors.indexed)
                Semantics(
                  button: true,
                  selected: _color == c,
                  label: stickerColorNames[i],
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(color: _color == c ? k.text : k.textMuted, width: _color == c ? 3 : 1),
                      ),
                      child: _color == c ? Icon(Icons.check, color: outlineFor(c)) : null,
                    ),
                  ),
                ),
            ],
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
          Text(
            'La podrá usar toda la familia para reaccionar a publicaciones y comentarios.',
            textAlign: TextAlign.center,
            style: TextStyle(color: k.textSoft),
          ),
        ],
      ),
    );
  }
}

/// Las letras de la app que se pueden usar en una pegatina.
enum StickerFont {
  bold('Gruesa'),
  normal('Normal'),
  mono('Máquina');

  const StickerFont(this.label);
  final String label;

  TextStyle style(double size, Color color) => switch (this) {
    StickerFont.bold => TextStyle(fontFamily: sansFamily, fontSize: size, fontWeight: FontWeight.w700, color: color),
    StickerFont.normal => TextStyle(fontFamily: sansFamily, fontSize: size, fontWeight: FontWeight.w500, color: color),
    StickerFont.mono => TextStyle(fontFamily: monoFamily, fontSize: size, fontWeight: FontWeight.w500, color: color),
  };
}

const stickerColors = <Color>[
  Colors.white,
  Color(0xFF1C1C1A),
  Color(0xFFFFD23F),
  Color(0xFFE0832F),
  Color(0xFFD64545),
  Color(0xFFE88BB0),
  Color(0xFF6FB38A),
  Color(0xFF5A8BD6),
];
const stickerColorNames = ['Blanco', 'Negro', 'Amarillo', 'Naranja', 'Rojo', 'Rosa', 'Verde', 'Azul'];

/// Contorno que hace legible el texto: oscuro para colores claros y al revés.
Color outlineFor(Color c) => c.computeLuminance() > 0.4 ? const Color(0xFF1C1C1A) : Colors.white;

/// Dónde va el texto al empezar: centrado, abajo.
const defaultTextAt = Offset(0.5, 0.82);
const minTextScale = 0.4;
const maxTextScale = 3.0;

/// El centro del texto no se sale de la pegatina.
Offset clampTextAt(Offset o) => Offset(o.dx.clamp(0.0, 1.0), o.dy.clamp(0.0, 1.0));

/// Ángulo entre −π y π.
double normalizeAngle(double a) {
  var r = a % (2 * math.pi);
  if (r > math.pi) r -= 2 * math.pi;
  // Casi recto se queda recto (los pasos de 15° no acumulan error).
  return r.abs() < 1e-9 ? 0 : r;
}

class StickerStyle {
  const StickerStyle({
    required this.round,
    required this.text,
    required this.font,
    required this.color,
    required this.source,
    this.textAt = defaultTextAt,
    this.textScale = 1,
    this.textAngle = 0,
  });
  final bool round;
  final String text;
  final StickerFont font;
  final Color color;

  /// Centro del texto en proporción de la pegatina (0..1), tamaño (1 = el
  /// normal) y giro en radianes.
  final Offset textAt;
  final double textScale;
  final double textAngle;

  /// La parte de la foto que se ve (en píxeles de la foto).
  final Rect source;
}

/// Lado y centro del cuadrado de la foto que se queda, sin salirse de ella.
Rect stickerSource(ui.Image img, double zoom, Offset focus) {
  final side = math.min(img.width, img.height) / zoom;
  final f = clampFocus(img, zoom, focus);
  return Rect.fromCenter(center: Offset(f.dx * img.width, f.dy * img.height), width: side, height: side);
}

Offset clampFocus(ui.Image img, double zoom, Offset focus) {
  final side = math.min(img.width, img.height) / zoom;
  final hx = side / 2 / img.width, hy = side / 2 / img.height;
  return Offset(focus.dx.clamp(hx, 1 - hx), focus.dy.clamp(hy, 1 - hy));
}

/// Dibuja la pegatina en [size]: la misma función para la vista previa y
/// para el archivo, así se guarda exactamente lo que se ve.
void paintSticker(Canvas canvas, Size size, ui.Image img, StickerStyle st) {
  final k = size.width / stickerSize;
  final full = Offset.zero & size;
  final border = 10.0 * k;
  final outer = st.round
      ? (Path()..addOval(full))
      : (Path()..addRRect(RRect.fromRectAndRadius(full, Radius.circular(56 * k))));
  canvas.drawPath(outer, Paint()..color = Colors.white);
  final inner = full.deflate(border);
  canvas.save();
  canvas.clipPath(
    st.round ? (Path()..addOval(inner)) : (Path()..addRRect(RRect.fromRectAndRadius(inner, Radius.circular(48 * k)))),
  );
  canvas.drawImageRect(img, st.source, inner, Paint()..filterQuality = FilterQuality.high);
  canvas.restore();
  if (st.text.isEmpty) return;
  final (outline, fill) = _textPainters(size, st);
  canvas.save();
  canvas.translate(st.textAt.dx * size.width, st.textAt.dy * size.height);
  canvas.rotate(st.textAngle);
  final at = Offset(-fill.width / 2, -fill.height / 2);
  outline.paint(canvas, at);
  fill.paint(canvas, at);
  canvas.restore();
}

/// Si [point] (en coordenadas de una pegatina de [size]) cae sobre el texto,
/// con un margen para el dedo.
bool hitsStickerText(Size size, StickerStyle st, Offset point) {
  if (st.text.isEmpty) return false;
  final (_, fill) = _textPainters(size, st);
  final center = Offset(st.textAt.dx * size.width, st.textAt.dy * size.height);
  // El punto, en el sistema del texto (sin giro).
  final d = point - center;
  final c = math.cos(-st.textAngle), s = math.sin(-st.textAngle);
  final local = Offset(d.dx * c - d.dy * s, d.dx * s + d.dy * c);
  final slop = 16.0 * size.width / 260;
  return local.dx.abs() <= fill.width / 2 + slop && local.dy.abs() <= fill.height / 2 + slop;
}

(TextPainter, TextPainter) _textPainters(Size size, StickerStyle st) {
  final k = size.width / stickerSize;
  final fontSize = (st.text.length > 12 ? 34.0 : 44.0) * k * st.textScale;
  TextPainter painter(Paint? stroke) {
    final base = st.font.style(fontSize, st.color);
    return TextPainter(
      text: TextSpan(
        text: st.text,
        style: stroke == null ? base : base.copyWith(color: null, foreground: stroke),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 2,
    )..layout(maxWidth: (size.width - 40 * k) * math.max(1.0, st.textScale));
  }

  final outline = painter(
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8 * k * math.max(0.6, st.textScale)
      ..color = outlineFor(st.color),
  );
  return (outline, painter(null));
}

class _StickerPainter extends CustomPainter {
  _StickerPainter(this.image, this.style);
  final ui.Image image;
  final StickerStyle style;

  @override
  void paint(Canvas canvas, Size size) => paintSticker(canvas, size, image, style);

  @override
  bool shouldRepaint(_StickerPainter old) => true;
}

/// Pellizcar y arrastrar que gana enseguida a la lista de la pantalla.
class _EagerScale extends ScaleGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolvePointer(event.pointer, GestureDisposition.accepted);
  }
}
