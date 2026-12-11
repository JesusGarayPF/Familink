// Pantalla «Administradores y dispositivos» (#80): un dispositivo
// confirmado, otro por confirmar y el aviso de un solo admin. Con
// `FAMILINK_CAPTURAS=<carpeta>` guarda la imagen.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/providers.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/sync/sync_store.dart';
import 'package:red_familiar/ui/family/admin_devices_screen.dart';
import 'package:red_familiar/ui/settings_screen.dart';
import 'package:red_familiar/ui/theme.dart';

Future<void> _loadFonts() async {
  final artifacts = p.dirname(p.dirname(p.dirname(Platform.resolvedExecutable)));
  final fonts = Directory(p.join(artifacts, 'material_fonts'));
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      if (File(f).existsSync()) loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await loader.load();
  }

  await load('Roboto', [
    for (final f in ['roboto-regular.ttf', 'roboto-medium.ttf']) p.join(fonts.path, f),
  ]);
  await load('MaterialIcons', [p.join(fonts.path, 'materialicons-regular.otf')]);
  await load('InstrumentSans', [
    for (final w in [400, 500, 600, 700]) 'assets/fonts/InstrumentSans-$w.ttf',
  ]);
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('dispositivos de los admins', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(_loadFonts);
    await initializeDateFormatting('es');
    final tmp = await tester.runAsync(() => Directory.systemTemp.createTemp('dispositivos'));
    final db = AppDatabase(NativeDatabase.memory());
    final files = FileStore(p.join(tmp!.path, 'archivo'));
    final repo = AppRepository(db, files, SyncStore(db, files));
    await tester.runAsync(() async {
      await repo.createFamily(familyName: 'Robles', personName: 'Daniel Robles');
      await db.customStatement("UPDATE device_keys SET device_name = 'Móvil'");
      final m = (await repo.watchSession().first)!.membership.id;
      // Otro dispositivo suyo, aún sin confirmar.
      await db.customStatement(
        "INSERT INTO device_keys (id, membership_id, device_name, created_at) VALUES ('otra', ?, 'Ordenador SALON', ?)",
        [m, DateTime(2026, 12, 10).millisecondsSinceEpoch],
      );
    });

    Widget app(Widget home) => ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        fileStoreProvider.overrideWithValue(files),
        isNodeProvider.overrideWithValue(false),
      ],
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        home: RepaintBoundary(
          key: const ValueKey('captura'),
          child: Consumer(
            builder: (context, ref, _) => ref.watch(sessionProvider).value == null ? const SizedBox() : home,
          ),
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.pumpWidget(app(const SettingsScreen()));
    await settle();
    expect(find.text('Administradores y dispositivos'), findsOneWidget);
    expect(find.text('Hay 1 dispositivo por confirmar'), findsOneWidget);

    await tester.pumpWidget(app(const AdminDevicesScreen()));
    await settle();
    expect(find.text(singleAdminWarning), findsOneWidget);
    expect(find.text('Móvil (este)'), findsOneWidget);
    expect(find.text('Confirmado'), findsOneWidget);
    expect(find.text('Ordenador SALON'), findsOneWidget);
    expect(find.textContaining('Por confirmar'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Confirmar'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final shots = Platform.environment['FAMILINK_CAPTURAS'];
    if (shots != null) {
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('captura')));
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File(p.join(shots, 'admin_dispositivos.png'))
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    // Confirmar desde aquí (en las pruebas no hay huella que pedir).
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmar'));
    await settle();
    expect(find.text('¿«Ordenador SALON» es tuyo?'), findsOneWidget);
    await tester.tap(find.text('Sí, confirmar'));
    await settle();
    expect(find.text('Confirmado'), findsNWidgets(2));
  });
}
