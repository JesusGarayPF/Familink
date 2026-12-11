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
import 'package:red_familiar/sync/sync_store.dart';
import 'package:red_familiar/ui/calendar/event_detail_screen.dart';
import 'package:red_familiar/ui/calendar/event_form_screen.dart';
import 'package:red_familiar/ui/theme.dart';

/// Plan: cambiar solo la hora también pregunta «¿Descartar?» al salir.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('cambiar solo los invitados de un plan ya creado pregunta al salir', (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tmp = await tester.runAsync(() => Directory.systemTemp.createTemp('plan'));
    final db = AppDatabase(NativeDatabase.memory());
    final files = FileStore(p.join(tmp!.path, 'archivo'));
    final repo = AppRepository(db, files, SyncStore(db, files));
    late FamilyEvent event;
    await tester.runAsync(() async {
      await repo.createFamily(familyName: 'Robles', personName: 'Daniel Robles');
      final s = (await repo.watchSession().first)!;
      await repo.createEvent(s, title: 'Comida', startsAt: DateTime.now().add(const Duration(days: 3)), allDay: false);
      event = (await db.select(db.events).get()).single;
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          fileStoreProvider.overrideWithValue(files),
          isNodeProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          locale: const Locale('es'),
          supportedLocales: const [Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Consumer(
            builder: (context, ref, _) => ref.watch(sessionProvider).value == null
                ? const SizedBox()
                : TextButton(
                    onPressed: () =>
                        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => EventFormScreen(event: event))),
                    child: const Text('abrir'),
                  ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    // Invitados: solo yo.
    await tester.tap(find.text('¿A quién invitas?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A toda la familia').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.text('Solo a ti'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Descartar'), findsOneWidget, reason: 'tiene que preguntar');
  });

  testWidgets('cambiar el título de un plan desde su ficha pregunta al salir (flecha de arriba)', (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tmp = await tester.runAsync(() => Directory.systemTemp.createTemp('plan'));
    final db = AppDatabase(NativeDatabase.memory());
    final files = FileStore(p.join(tmp!.path, 'archivo'));
    final repo = AppRepository(db, files, SyncStore(db, files));
    late FamilyEvent event;
    await tester.runAsync(() async {
      await repo.createFamily(familyName: 'Robles', personName: 'Daniel Robles');
      final s = (await repo.watchSession().first)!;
      await repo.createEvent(s, title: 'Comida', startsAt: DateTime.now().add(const Duration(days: 3)), allDay: false);
      event = (await db.select(db.events).get()).single;
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          fileStoreProvider.overrideWithValue(files),
          isNodeProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          locale: const Locale('es'),
          supportedLocales: const [Locale('es')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Consumer(
            builder: (context, ref, _) => ref.watch(sessionProvider).value == null
                ? const SizedBox()
                : TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => EventDetailScreen(eventId: event.id)),
                    ),
                    child: const Text('abrir'),
                  ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cambiar el plan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Comida en casa');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Descartar'), findsOneWidget, reason: 'tiene que preguntar');
  });

  testWidgets('un plan ya creado sin cambios se cierra sin preguntar', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final tmp = await tester.runAsync(() => Directory.systemTemp.createTemp('plan'));
    final files = FileStore(p.join(tmp!.path, 'archivo'));
    final repo = AppRepository(db, files, SyncStore(db, files));
    late FamilyEvent event;
    await tester.runAsync(() async {
      await repo.createFamily(familyName: 'Robles', personName: 'Daniel Robles');
      final s = (await repo.watchSession().first)!;
      await repo.createEvent(s, title: 'Comida', startsAt: DateTime.now().add(const Duration(days: 3)), allDay: false);
      event = (await db.select(db.events).get()).single;
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          fileStoreProvider.overrideWithValue(files),
          isNodeProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, _) => ref.watch(sessionProvider).value == null
                ? const SizedBox()
                : TextButton(
                    onPressed: () =>
                        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => EventFormScreen(event: event))),
                    child: const Text('abrir'),
                  ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Descartar'), findsNothing);
    expect(find.text('abrir'), findsOneWidget, reason: 'sale directamente');
  });
}
