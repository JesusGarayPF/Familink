import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/providers.dart';
import 'location/locator.dart';
import 'sync/background.dart';
import 'sync/live_service.dart';
import 'sync/keep_awake.dart';
import 'sync/mobile_data.dart';
import 'ui/app_lock.dart';
import 'ui/home_shell.dart';
import 'ui/onboarding_screen.dart';
import 'ui/sync/join_screens.dart';
import 'ui/design.dart' show Look;
import 'ui/theme.dart';
import 'version.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  runApp(const ProviderScope(child: FamiliaApp()));
}

/// Tope del tamaño de letra (1 = normal).
const maxTextScale = 1.6;

class FamiliaApp extends ConsumerStatefulWidget {
  const FamiliaApp({super.key});

  @override
  ConsumerState<FamiliaApp> createState() => _FamiliaAppState();
}

class _FamiliaAppState extends ConsumerState<FamiliaApp> {
  AppLifecycleListener? _life;

  @override
  void initState() {
    super.initState();
    _startSync();
    // Al volver a la app se pone al día enseguida; en segundo plano deja de
    // esperar mensajes al instante (ahorra batería y peticiones).
    _life = AppLifecycleListener(
      onResume: () {
        _foreground(true);
        final sync = ref.read(syncServiceProvider);
        if (ref.read(isNodeProvider)) ref.read(nodeServerProvider).nudgeRelay();
        sync.watch(true);
        sync.kick();
      },
      // En el PC se sigue esperando a los otros PC aunque esté minimizado.
      onPause: () {
        _foreground(false);
        if (!ref.read(isNodeProvider)) ref.read(syncServiceProvider).watch(false);
      },
    );
    _foreground(true);
    scheduleBackgroundSync();
    applyLiveService(ref.read(syncStoreProvider));
    ref.read(repoProvider).refreshVideoThumbs();
    ref.read(repoProvider).prepareRoleGuard();
  }

  Timer? _beat;

  /// Mientras la app está a la vista lo apunta cada minuto: así la
  /// sincronización de fondo del móvil no se pisa con la de la app.
  void _foreground(bool on) {
    _beat?.cancel();
    final store = ref.read(syncStoreProvider);
    void mark() {
      store.setSetting(foregroundSetting, DateTime.now().toIso8601String());
      final s = ref.read(sessionProvider).value;
      if (s != null) refreshLocation(ref.read(repoProvider), store, s.person.id);
    }

    if (on) {
      mark();
      _beat = Timer.periodic(const Duration(minutes: 1), (_) => mark());
    } else {
      store.setSetting(foregroundSetting, '');
    }
  }

  StreamSubscription<Object?>? _network;

  @override
  void dispose() {
    _network?.cancel();
    _beat?.cancel();
    _life?.dispose();
    super.dispose();
  }

  /// Sincroniza en segundo plano mientras la app está abierta. En
  /// escritorio, además, arranca el servidor del nodo familiar.
  Future<void> _startSync() async {
    final repo = ref.read(repoProvider);
    final sync = ref.read(syncServiceProvider);
    // Quien se une entra en cuanto llegan los datos, sin esperar a las fotos.
    sync.afterReceive = () async {
      await repo.finishJoinIfReady();
    };
    sync.afterSync = () async {
      await repo.finishJoinIfReady();
      final s = ref.read(sessionProvider).value;
      if (s != null) await ref.read(notifyControllerProvider).checkNews(s, openChatId: currentOpenChatId);
    };
    if (ref.read(isNodeProvider)) {
      try {
        await ref.read(nodeServerProvider).start();
        if (await ref.read(syncStoreProvider).setting(awakeSetting) != 'no') keepSystemAwake(true);
      } catch (e) {
        debugPrint('No se pudo arrancar el servidor: $e');
      }
    }
    _network = watchMobileData(sync, ref.read(syncStoreProvider));
    sync.start();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final joining = ref.watch(pendingJoinProvider).value;
    // Al tener sesión, las familias antiguas reciben su clave y el nodo
    // anuncia sus direcciones.
    ref.listen(sessionProvider, (_, next) async {
      final s = next.value;
      if (s == null) return;
      await ref.read(repoProvider).ensureFamilyKey(s);
      if (ref.read(isNodeProvider)) await ref.read(nodeServerProvider).publishAddresses();
    });

    final look = ref.watch(lookProvider).value ?? Look.auto;
    return MaterialApp(
      title: 'Familink',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light, colorful: look == Look.colorful),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: switch (look) {
        Look.auto => ThemeMode.system,
        Look.dark => ThemeMode.dark,
        Look.light || Look.colorful => ThemeMode.light,
      },
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Letra un 10 % más grande que la del sistema, pensando en los mayores,
      // pero con tope: con la letra del móvil al máximo (hasta 2×) las
      // pantallas pierden la estructura y se lee peor, no mejor.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        var scaled = AppTextScale(child: child!) as Widget;
        // Android dibuja la app también debajo de su barra de botones: los
        // botones al final de una pantalla («Crear el grupo», «Guardar»)
        // quedaban debajo. La app termina justo encima de esa barra (con el
        // teclado abierto no hace falta: el teclado ya va por encima).
        // Siempre la misma estructura (si cambiara al abrir el teclado, se
        // perdería lo que hay en pantalla).
        final systemBar = mq.viewInsets.bottom > 0 ? 0.0 : mq.viewPadding.bottom;
        scaled = ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Padding(
            padding: EdgeInsets.only(bottom: systemBar),
            child: MediaQuery(
              data: systemBar > 0 ? mq.removePadding(removeBottom: true).removeViewPadding(removeBottom: true) : mq,
              child: scaled,
            ),
          ),
        );
        // En pantallas muy anchas (escritorio) la app no se estira: queda
        // centrada con un ancho máximo, como una ventana de móvil grande.
        if (mq.size.width <= 1100) return scaled;
        return ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Material(elevation: 2, child: scaled),
            ),
          ),
        );
      },
      home: session.when(
        data: (s) => s != null
            ? (s.removed ? RemovedScreen(familyName: s.family.name) : const AppLock(child: HomeShell()))
            : (joining != null ? JoinWaitingScreen(familyName: joining) : const OnboardingScreen()),
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 48),
                const Text(
                  'No se ha podido abrir el archivo de la familia',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tus datos siguen guardados. Prueba otra vez; si vuelve a pasar, '
                  'manda una captura de esta pantalla.',
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    ref.invalidate(databaseProvider);
                    ref.invalidate(sessionProvider);
                  },
                  child: const Text('Reintentar'),
                ),
                const SizedBox(height: 24),
                SelectableText('Versión $appVersion\n$e', style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Letra un 10 % más grande que la del sistema y, encima, el tamaño elegido
/// en Ajustes (Normal, Grande, Muy grande), siempre con tope.
class AppTextScale extends ConsumerWidget {
  const AppTextScale({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mq = MediaQuery.of(context);
    final chosen = ref.watch(textSizeProvider).value ?? 1.0;
    final factor = (mq.textScaler.scale(1) * 1.1 * chosen).clamp(1.0, maxTextScale);
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(factor)),
      child: child,
    );
  }
}

/// Lo que ve quien ha sido quitado de la familia por un admin.
class RemovedScreen extends StatelessWidget {
  const RemovedScreen({super.key, required this.familyName});
  final String familyName;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.door_front_door_outlined, size: 72),
                const SizedBox(height: 16),
                Text('Ya no estás en «$familyName»', style: t.headlineSmall, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(
                  'Un administrador de la familia te ha quitado de la app. Si crees que es un error, '
                  'habla con él: puede volver a invitarte.',
                  style: t.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
