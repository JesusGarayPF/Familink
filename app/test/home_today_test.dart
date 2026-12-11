import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/providers.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/notify/notifier.dart';
import 'package:red_familiar/sync/sync_store.dart';
import 'package:red_familiar/ui/home_shell.dart';
import 'package:red_familiar/ui/theme.dart';

class _NoAlerts extends AlertService {
  _NoAlerts(super.store);
  @override
  bool get supported => false;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Inicio se dibuja con alguien que nació hoy y una fecha señalada de este año', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tmp = await tester.runAsync(() => Directory.systemTemp.createTemp('inicio_hoy'));
    final db = AppDatabase(NativeDatabase.memory());
    final files = FileStore(p.join(tmp!.path, 'archivo'));
    final store = SyncStore(db, files);
    final repo = AppRepository(db, files, store);
    final now = DateTime.now();
    await tester.runAsync(() async {
      await repo.createFamily(familyName: 'Robles', personName: 'Daniel');
      final s = (await repo.watchSession().first)!;
      await repo.addPerson(
        s,
        name: 'Bebé Robles',
        birthDate: DateTime(now.year, now.month, now.day),
        showBirthday: true,
      );
      await repo.saveSpecialDate(s, title: 'Boda', icon: 'otra', month: now.month, day: now.day, year: now.year);
      await repo.createPost(s, body: 'Hola', memoryDate: now, media: [], taggedPersonIds: {});
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          fileStoreProvider.overrideWithValue(files),
          isNodeProvider.overrideWithValue(false),
          notifierProvider.overrideWithValue(_NoAlerts(store)),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          locale: const Locale('es'),
          supportedLocales: const [Locale('es')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Consumer(
            builder: (context, ref, _) =>
                ref.watch(sessionProvider).value == null ? const SizedBox() : const HomeShell(),
          ),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Hola'), findsWidgets);
  });
}
