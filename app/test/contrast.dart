// Comprobación de que ningún texto ni icono queda del mismo color que su
// fondo: se pinta la pantalla de verdad y, dentro del recuadro de cada
// texto o icono visible, se compara el color más común (el fondo) con el
// que más se aleja de él (la letra). Así cuentan el cristal, los degradados
// y las transparencias tal y como se ven.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Contraste mínimo para que algo se distinga. WCAG pide 3:1 para texto
/// grande; aquí se busca lo que no se ve en absoluto, así que se exige
/// menos para no saltar con textos atenuados a propósito.
const minVisibleContrast = 1.6;

double _lum(int r, int g, int b) {
  double c(int v) {
    final s = v / 255;
    return s <= 0.03928 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * c(r) + 0.7152 * c(g) + 0.0722 * c(b);
}

double contrastRatio(double a, double b) => (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);

/// Devuelve los textos e iconos que no se distinguen de su fondo.
Future<List<String>> invisibleTexts(WidgetTester tester, RenderRepaintBoundary boundary) async {
  final size = boundary.size;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!;
  });
  final w = size.width.floor(), h = size.height.floor();
  final px = bytes!.buffer.asUint8List();
  final problems = <String>[];

  void visit(RenderObject o) {
    if (o is RenderParagraph) _check(o, boundary, tester, px, w, h, problems);
    o.visitChildren(visit);
  }

  boundary.visitChildren(visit);
  return problems;
}

void _check(RenderParagraph p, RenderRepaintBoundary root, WidgetTester tester, Uint8List px, int w, int h,
    List<String> problems) {
  final text = p.text.toPlainText().trim();
  if (text.isEmpty || !p.hasSize || p.size.width < 4 || p.size.height < 6) return;
  final box = MatrixUtils.transformRect(p.getTransformTo(root), Offset.zero & p.size);
  if (box.left < 0 || box.top < 0 || box.right > w || box.bottom > h) return;
  // Solo lo que está encima: si otra cosa lo tapa, no cuenta.
  final result = HitTestResult();
  WidgetsBinding.instance.hitTestInView(result, box.center, tester.view.viewId);
  if (!result.path.any((e) => identical(e.target, p))) return;

  final counts = <int, int>{};
  final x0 = box.left.floor(), x1 = box.right.ceil().clamp(0, w), y0 = box.top.floor(), y1 = box.bottom.ceil().clamp(0, h);
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final i = (y * w + x) * 4;
      final key = (px[i] << 16) | (px[i + 1] << 8) | px[i + 2];
      counts[key] = (counts[key] ?? 0) + 1;
    }
  }
  if (counts.isEmpty) return;
  final bg = counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  final bgLum = _lum(bg >> 16, (bg >> 8) & 0xff, bg & 0xff);
  var best = 1.0;
  for (final k in counts.keys) {
    best = math.max(best, contrastRatio(bgLum, _lum(k >> 16, (k >> 8) & 0xff, k & 0xff)));
  }
  if (best < minVisibleContrast) {
    problems.add('«${text.length > 30 ? '${text.substring(0, 30)}…' : text}» (contraste ${best.toStringAsFixed(2)})');
  }
}
