import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/providers.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/sync/sync_store.dart';
import 'package:red_familiar/ui/theme.dart';
import 'package:red_familiar/ui/tree/tree_screen.dart';

/// El árbol une a cada persona con sus padres: abuelos con padres y tíos,
/// padres con la persona y sus hermanos, tíos con primos, y la persona y su
/// pareja con sus hijos. Con `FAMILINK_CAPTURAS=<carpeta>` guarda la imagen.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('líneas del árbol entre padres e hijos', (tester) async {
    tester.view.physicalSize = const Size(1900, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tmp = await tester.runAsync(() => Directory.systemTemp.createTemp('arbol'));
    final db = AppDatabase(NativeDatabase.memory());
    final files = FileStore(p.join(tmp!.path, 'archivo'));
    final repo = AppRepository(db, files, SyncStore(db, files));
    late Session s;
    await tester.runAsync(() async {
      await repo.createFamily(familyName: 'Robles', personName: 'Daniel Robles');
      s = (await repo.watchSession().first)!;
      Future<String> person(String name) => repo.addTreePerson(s, name: name);
      final abuelo = await person('Abuelo Robles');
      final abuela = await person('Abuela Robles');
      final padre = await person('Padre Robles');
      final madre = await person('Madre Robles');
      final tio = await person('Tío Robles');
      final primo = await person('Primo Robles');
      final hermana = await person('Hermana Robles');
      final pareja = await person('Pareja Robles');
      final hijo = await person('Hijo Robles');
      final abueloM = await person('Abuelo Pla');
      final tiaM = await person('Tía Pla');
      final tioPolitico = await person('Tío Soler');
      final primaM1 = await person('Prima Soler');
      final primaM2 = await person('Primo Soler');
      final nieto = await person('Nieto Robles');
      await repo.addRelationship(s, abueloM, madre, 'parent');
      await repo.addRelationship(s, abueloM, tiaM, 'parent');
      await repo.addRelationship(s, tiaM, tioPolitico, 'partner');
      for (final c in [primaM1, primaM2]) {
        await repo.addRelationship(s, tiaM, c, 'parent');
        await repo.addRelationship(s, tioPolitico, c, 'parent');
      }
      await repo.addRelationship(s, hijo, nieto, 'parent');
      for (final g in [abuelo, abuela]) {
        await repo.addRelationship(s, g, padre, 'parent');
        await repo.addRelationship(s, g, tio, 'parent');
      }
      for (final x in [padre, madre]) {
        await repo.addRelationship(s, x, s.person.id, 'parent');
        await repo.addRelationship(s, x, hermana, 'parent');
      }
      await repo.addRelationship(s, tio, primo, 'parent');
      await repo.addRelationship(s, s.person.id, pareja, 'partner');
      await repo.addRelationship(s, s.person.id, hijo, 'parent');
      await repo.addRelationship(s, pareja, hijo, 'parent');
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          fileStoreProvider.overrideWithValue(files),
          isNodeProvider.overrideWithValue(false),
        ],
        child: RepaintBoundary(
          key: const ValueKey('captura'),
          child: MaterialApp(
            theme: buildTheme(Brightness.light),
            home: Consumer(
              builder: (context, ref, _) =>
                  ref.watch(sessionProvider).value == null ? const SizedBox() : const TreeScreen(),
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Primo Robles'), findsOneWidget);
    final shots = Platform.environment['FAMILINK_CAPTURAS'];
    if (shots != null) {
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('captura')));
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File(p.join(shots, 'arbol_lineas.png'))
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });
}
