import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/providers.dart';
import 'ui/home_shell.dart';
import 'ui/onboarding_screen.dart';
import 'ui/sync/join_screens.dart';
import 'ui/theme.dart';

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
  @override
  void initState() {
    super.initState();
    _startSync();
  }

  /// Sincroniza en segundo plano mientras la app está abierta. En
  /// escritorio, además, arranca el servidor del nodo familiar.
  Future<void> _startSync() async {
    final repo = ref.read(repoProvider);
    final sync = ref.read(syncServiceProvider);
    sync.afterSync = () async {
      await repo.finishJoinIfReady();
      final s = ref.read(sessionProvider).value;
      if (s != null) await ref.read(notifyControllerProvider).checkNews(s, openChatId: currentOpenChatId);
    };
    if (ref.read(isNodeProvider)) {
      try {
        await ref.read(nodeServerProvider).start();
      } catch (e) {
        debugPrint('No se pudo arrancar el servidor: $e');
      }
    }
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

    return MaterialApp(
      title: 'Familink',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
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
        final factor = (mq.textScaler.scale(1) * 1.1).clamp(1.0, maxTextScale);
        final scaled = MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(factor)),
          child: child!,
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
            ? const HomeShell()
            : (joining != null ? JoinWaitingScreen(familyName: joining) : const OnboardingScreen()),
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) => Scaffold(body: Center(child: Text('No se pudo abrir el archivo: $e'))),
      ),
    );
  }
}
