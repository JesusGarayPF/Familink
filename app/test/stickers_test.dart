import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/ui/feed/sticker_editor.dart';

import 'chat_activity_test.dart' show sessionOf;
import 'features_test.dart' show Fam;

void main() {
  test('Pegatinas: las borra quien las creó o un administrador, y se puede deshacer', () async {
    final f = await Fam.create();
    final ana = await sessionOf(f, await f.addPerson('Ana'));
    final luis = await sessionOf(f, await f.addPerson('Luis'));
    final png = List<int>.filled(16, 1);
    final deAna = await f.repo.addSticker(ana, name: 'Abuela', png: png);
    final deLuis = await f.repo.addSticker(luis, name: 'Perro', png: png);
    Future<Set<String>> names() async => {for (final s in await f.repo.watchStickers(f.s.family.id).first) s.name};

    // Luis no puede borrar la de Ana.
    expect(() => f.repo.deleteSticker(luis, deAna), throwsStateError);
    expect(await names(), {'Abuela', 'Perro'});
    // Ana borra la suya; el admin, la de Luis.
    await f.repo.deleteSticker(ana, deAna);
    await f.repo.deleteSticker(f.s, deLuis);
    expect(await names(), isEmpty);
    await f.repo.restoreSticker(deAna);
    expect(await names(), {'Abuela'});
    await f.close();
  });

  testWidgets('Editor de pegatinas: ampliar y mover nunca se sale de la foto', (tester) async {
    final img = await tester.runAsync(() => createTestImage(width: 400, height: 200));
    // Sin ampliar: el cuadrado más grande, centrado.
    expect(stickerSource(img!, 1, const Offset(0.5, 0.5)), const Rect.fromLTWH(100, 0, 200, 200));
    // Ampliado ×2 y llevado a la esquina: se queda dentro.
    expect(stickerSource(img, 2, Offset.zero), const Rect.fromLTWH(0, 0, 100, 100));
    expect(stickerSource(img, 4, const Offset(1, 1)), const Rect.fromLTWH(350, 150, 50, 50));
    // El contorno del texto contrasta con su color.
    expect(outlineFor(const Color(0xFFFFFFFF)), isNot(const Color(0xFFFFFFFF)));
    expect(outlineFor(const Color(0xFF1C1C1A)), const Color(0xFFFFFFFF));
  });
}
