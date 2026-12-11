import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/providers.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/main.dart';
import 'package:red_familiar/notify/notifier.dart';
import 'package:red_familiar/sync/sync_store.dart';
import 'package:red_familiar/ui/home_shell.dart';
import 'package:red_familiar/ui/theme.dart';

import 'contrast.dart';

/// Sin avisos del sistema en las pruebas (no hay plugins nativos).
class _NoAlerts extends AlertService {
  _NoAlerts(super.store);
  @override
  bool get supported => false;
}

/// Carga Roboto y los iconos de Material del SDK, para que las capturas se
/// lean (por defecto las pruebas pintan cada letra como un cuadrado).
Future<void> _loadFonts() async {
  // flutter_tester está en <flutter>/bin/cache/artifacts/engine/<plataforma>/.
  final artifacts = p.dirname(p.dirname(p.dirname(Platform.resolvedExecutable)));
  final fonts = Directory(p.join(artifacts, 'material_fonts'));
  if (!fonts.existsSync()) return;
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final file = File(p.join(fonts.path, f));
      if (file.existsSync()) loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
    }
    await loader.load();
  }

  await load('Roboto', ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']);
  await load('MaterialIcons', ['materialicons-regular.otf']);
  // Letras e iconos del diseño, como en la app.
  Future<void> asset(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final f in paths) {
      loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await loader.load();
  }

  await asset('InstrumentSans', [
    for (final w in [400, 500, 600, 700]) 'assets/fonts/InstrumentSans-$w.ttf',
  ]);
  await asset('GeistMono', [
    for (final w in [300, 400, 500]) 'assets/fonts/GeistMono-$w.ttf',
  ]);
  for (final style in ['Regular', 'Fill', 'Bold']) {
    await asset('Phosphor$style', ['assets/fonts/Phosphor-$style.ttf']);
  }
}

/// Pantallas principales con la letra al máximo que admite la app: nada
/// debe desbordarse. Con `FAMILINK_CAPTURAS=<carpeta>` guarda una captura de
/// cada una.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final shots = Platform.environment['FAMILINK_CAPTURAS'];

  Future<void> capture(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('captura')));
    // Nada del mismo color que su fondo (botones, textos, iconos).
    final hidden = await invisibleTexts(tester, boundary);
    expect(hidden, isEmpty, reason: 'En «$name» no se ve: ${hidden.join(', ')}');
    if (shots == null) return;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File(p.join(shots, '$name.png'))
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  for (final (scale, look) in [(1.1, 'claro'), (1.6, 'claro'), (1.1, 'oscuro'), (1.1, 'colorido')]) {
    testWidgets('barra, crear y pantallas con letra ×$scale, tema $look', (tester) async {
      // Con la letra de pruebas (cuadrados anchos) todo «desborda»: se mide con Roboto.
      await tester.runAsync(_loadFonts);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final tmp = await tester.runAsync(() => Directory.systemTemp.createTemp('pantallas'));
      final db = AppDatabase(NativeDatabase.memory());
      final files = FileStore(p.join(tmp!.path, 'archivo'));
      final store = SyncStore(db, files);
      final repo = AppRepository(db, files, store);
      late Session s;
      await tester.runAsync(() async {
        await repo.createFamily(familyName: 'Robles', personName: 'Daniel');
        s = (await repo.watchSession().first)!;
        await repo.addPerson(s, name: 'María Luisa');
        await repo.createEvent(
          s,
          title: 'Cena de Nochebuena',
          startsAt: DateTime.now().add(const Duration(days: 3)),
          allDay: false,
        );
        await repo.createPost(
          s,
          body: 'La primera foto de la familia en Familink',
          memoryDate: DateTime.now(),
          media: [],
          taggedPersonIds: {},
        );
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            fileStoreProvider.overrideWithValue(files),
            isNodeProvider.overrideWithValue(false),
            notifierProvider.overrideWithValue(_NoAlerts(store)),
          ],
          child: RepaintBoundary(
            key: const ValueKey('captura'),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: look == 'oscuro'
                  ? buildTheme(Brightness.dark)
                  : buildTheme(Brightness.light, colorful: look == 'colorido'),
              locale: const Locale('es'),
              supportedLocales: const [Locale('es')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              // Como en la app: la letra del sistema (aquí, la que da [scale]
              // tras el 10 % de la app) y el tamaño de Ajustes encima.
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale / 1.1)),
                child: AppTextScale(child: child!),
              ),
              home: Consumer(
                builder: (context, ref, _) =>
                    ref.watch(sessionProvider).value == null ? const SizedBox() : const HomeShell(),
              ),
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

      await settle();
      expect(find.byType(HomeShell), findsOneWidget);
      final tag = '${scale == 1.1 ? 'normal' : 'grande'}${look == 'claro' ? '' : '_$look'}';
      await capture(tester, 'inicio_$tag');

      // El próximo plan, con Voy / Quizá / No voy; y la fila de acciones
      // de la publicación.
      final feed = find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('No voy'), 200, scrollable: feed);
      await settle();
      expect(find.text('Cena de Nochebuena'), findsWidgets);
      expect(find.text('Voy'), findsOneWidget);
      expect(find.text('No voy'), findsOneWidget);
      await capture(tester, 'destacados_$tag');
      await tester.scrollUntilVisible(find.text('Guardar'), 200, scrollable: feed);
      await settle();
      for (final action in ['Reaccionar', 'Comentar', 'Compartir', 'Guardar']) {
        expect(find.text(action), findsOneWidget);
      }
      await capture(tester, 'publicacion_$tag');
      await tester.tap(find.text('Guardar'));
      await settle();
      expect(find.text('Guardada'), findsOneWidget);
      await tester.drag(feed, const Offset(0, 3000));
      await settle();

      // Una nota de voz en el chat y una historia en Voces: el botón de
      // escuchar tiene que verse en todos los temas.
      await tester.runAsync(() async {
        String audio(String name) => (File(p.join(tmp.path, name))..writeAsBytesSync(List.filled(64, 1))).path;
        await repo.sendVoiceMessage(s, repo.familyChatId(s), recordedPath: audio('nota.m4a'), seconds: 5);
        await repo.saveStory(
          s,
          narratorId: s.person.id,
          prompt: '¿Cómo os conocisteis?',
          recordedPath: audio('voz.m4a'),
          durationSeconds: 8,
        );
      });
      await tester.tap(find.byTooltip('Chat').first);
      await settle();
      await capture(tester, 'chats_$tag');
      await tester.tap(find.byType(ListTile).first);
      await settle();
      expect(find.byTooltip('Escuchar'), findsWidgets);
      await capture(tester, 'chat_$tag');
      await tester.tap(find.byType(BackButton).last);
      await settle();
      await tester.tap(find.byType(BackButton).last);
      await settle();

      // Notificaciones (vacía: lo mío no se avisa).
      await tester.tap(find.byTooltip('Notificaciones').first);
      await settle();
      await capture(tester, 'notificaciones_$tag');
      await tester.tap(find.byType(BackButton).last);
      await settle();

      for (final tab in ['Recuerdos', 'Eventos', 'Familia', 'Inicio']) {
        await tester.tap(find.text(tab).last);
        await settle();
        await capture(tester, '${tab.toLowerCase()}_$tag');
      }

      // Pestañas de Recuerdos: su botón «Nuevo…» tiene que quedar encima de la barra.
      await tester.tap(find.text('Recuerdos').last);
      await settle();
      for (final tab in ['Álbumes', 'Voces', 'Cápsulas']) {
        await tester.tap(find.text(tab).last);
        await settle();
        await capture(tester, 'recuerdos_${tab.toLowerCase()}_$tag');
      }
      await tester.tap(find.text('Fotos').last);
      await settle();

      // Ajustes, desde el engranaje de Familia.
      await tester.tap(find.text('Familia').last);
      await settle();
      await tester.tap(find.byTooltip('Ajustes'));
      await settle();
      expect(find.text('Tamaño de letra'), findsOneWidget);
      await capture(tester, 'ajustes_$tag');
      await tester.tap(find.text('Muy grande'));
      await settle();
      Navigator.of(tester.element(find.text('Tamaño de letra'))).pop();
      await settle();
      await tester.tap(find.text('Inicio').last);
      await settle();

      // El «+» abre el menú de crear, sin cambiar de pantalla.
      await tester.tap(find.text('Crear').last);
      await settle();
      expect(find.text('¿Qué quieres crear?'), findsOneWidget);
      for (final option in ['Publicación', 'Plan', 'Pregunta', 'Voz']) {
        expect(find.text(option), findsOneWidget);
      }
      await capture(tester, 'crear_$tag');
      await tester.tap(find.byTooltip('Cerrar'));
      await settle();
      expect(find.text('¿Qué quieres crear?'), findsNothing);

      // Pantallas de planes: el plan abierto y el formulario de uno nuevo.
      await tester.tap(find.text('Eventos').last);
      await settle();
      await tester.ensureVisible(find.text('Cena de Nochebuena').first);
      await settle();
      await tester.tap(find.text('Cena de Nochebuena').first);
      await settle();
      tester.view.physicalSize = const Size(390, 1900);
      await settle();
      await capture(tester, 'plan_$tag');
      tester.view.physicalSize = const Size(390, 844);
      await settle();
      await tester.tap(find.byType(BackButton).last);
      await settle();
      await tester.tap(find.text('Inicio').last);
      await settle();
      await tester.tap(find.text('Crear').last);
      await settle();
      await tester.tap(find.text('Plan'));
      await settle();
      tester.view.physicalSize = const Size(390, 1900);
      await settle();
      await capture(tester, 'plan_nuevo_$tag');
      if (find.text('Aún no sé el día').evaluate().isNotEmpty) {
        await tester.tap(find.text('Aún no sé el día'));
        await settle();
        await capture(tester, 'plan_votar_$tag');
      }
      tester.view.physicalSize = const Size(390, 844);
      await settle();

      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await db.close();
        await tmp.delete(recursive: true);
      });
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
