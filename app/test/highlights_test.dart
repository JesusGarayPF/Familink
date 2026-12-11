import 'package:red_familiar/ui/feed/highlights.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Highlight h(HighlightSize s, int p, String id) => Highlight(s, p, SizedBox(key: ValueKey(id)));
String id(Highlight x) => ((x.child as SizedBox).key! as ValueKey).value as String;

void main() {
  test('Destacados: lo urgente arriba, dos pequeñas en una columna y nada se queda fuera', () {
    final rows = layoutHighlights([
      h(HighlightSize.medium, 4, 'recuerdo'),
      h(HighlightSize.large, 1, 'plan'),
      h(HighlightSize.small, 2, 'cumple'),
      h(HighlightSize.small, 4, 'evento'),
      h(HighlightSize.medium, 3, 'pregunta'),
    ]);
    expect(rows.length, 2);
    expect(id(rows[0].single.single), 'plan');
    // Todo entra: lo que no cabe en dos columnas se ve deslizando.
    expect(
      [
        for (final c in rows[1]) [for (final x in c) id(x)],
      ],
      [
        ['cumple', 'evento'],
        ['pregunta'],
        ['recuerdo'],
      ],
    );
  });

  test('Destacados: sin nada urgente, las grandes van detrás', () {
    final rows = layoutHighlights([h(HighlightSize.large, 4, 'bienvenida'), h(HighlightSize.medium, 2, 'recuerdo')]);
    expect(id(rows[0][0].single), 'recuerdo');
    expect(id(rows[1].single.single), 'bienvenida');
  });
}
