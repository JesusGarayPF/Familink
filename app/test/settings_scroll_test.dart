import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/providers.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/sync/sync_store.dart';
import 'package:red_familiar/ui/settings_screen.dart';
import 'package:red_familiar/ui/theme.dart';

/// Ajustes: bajar del todo, subir y volver a bajar no rompe la lista (en el
/// móvil se quedaba en gris por debajo de «Usar Familink en otro dispositivo»).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Ajustes se puede recorrer varias veces', (tester) async {
    tester.view.physicalSize = const Size(450, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tmp = await tester.runAsync(() => Directory.systemTemp.createTemp('ajustes'));
    final db = AppDatabase(NativeDatabase.memory());
    final files = FileStore(p.join(tmp!.path, 'archivo'));
    final repo = AppRepository(db, files, SyncStore(db, files));
    await tester.runAsync(() => repo.createFamily(familyName: 'Robles', personName: 'Daniel Robles'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          fileStoreProvider.overrideWithValue(files),
          isNodeProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.dark),
          home: Consumer(
            builder: (context, ref, _) =>
                ref.watch(sessionProvider).value == null ? const SizedBox() : const SettingsScreen(),
          ),
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    final list = find.byType(Scrollable).first;
    for (var round = 0; round < 3; round++) {
      for (var i = 0; i < 6; i++) {
        await tester.drag(list, const Offset(0, -600));
        await settle();
      }
      expect(tester.takeException(), isNull, reason: 'bajando, vuelta $round');
      for (var i = 0; i < 6; i++) {
        await tester.drag(list, const Offset(0, 600));
        await settle();
      }
      expect(tester.takeException(), isNull, reason: 'subiendo, vuelta $round');
    }
    expect(find.text('Tamaño de letra'), findsOneWidget);
  });
}
