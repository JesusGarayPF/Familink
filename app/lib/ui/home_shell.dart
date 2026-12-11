import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'icons.dart';

import '../data/providers.dart';

import 'calendar/calendar_screen.dart';
import 'common.dart';
import 'create_sheet.dart';
import 'design.dart';
import 'family/family_screen.dart';
import 'feed/feed_screen.dart';
import 'memories/memories_screen.dart';
import 'settings_screen.dart' show offerUpdate;
import 'welcome_screen.dart';

/// Las cuatro pantallas. El «+» va en medio de la barra y no es pantalla:
/// abre el menú de crear.
const _destinations = <(IconData, IconData, String)>[
  (PhosphorIconsRegular.house, PhosphorIconsFill.house, 'Inicio'),
  (PhosphorIconsRegular.brain, PhosphorIconsFill.brain, 'Recuerdos'),
  (PhosphorIconsRegular.calendarBlank, PhosphorIconsFill.calendarBlank, 'Eventos'),
  (PhosphorIconsRegular.treeStructure, PhosphorIconsFill.treeStructure, 'Familia'),
];

/// Las pantallas principales. En el móvil, barra inferior con el «+» en
/// medio; en pantallas anchas (escritorio, tablet), navegación lateral con
/// el botón «Crear» arriba.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  // Al volver a la app, también se mira si hay versión nueva.
  late final _life = AppLifecycleListener(
    onResume: () {
      if (mounted) offerUpdate(context, ref);
    },
  );

  @override
  void initState() {
    super.initState();
    _life;
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _life.dispose();
    for (final c in _scrolls) {
      c.dispose();
    }
    super.dispose();
  }

  /// Al entrar: la bienvenida si se acaba de unir a la familia y, después,
  /// los avisos.
  Future<void> _start() async {
    final store = ref.read(syncStoreProvider);
    if (await store.setting('bienvenida') == '1' && mounted) {
      await store.setSetting('bienvenida', '');
      if (!mounted) return;
      await Navigator.push(context, MaterialPageRoute(fullscreenDialog: true, builder: (_) => const WelcomeScreen()));
    }
    await _startNotices();
    if (mounted) await offerUpdate(context, ref, opening: true);
  }

  /// Pide permiso de avisos la primera vez (explicando antes para qué) y
  /// programa los recordatorios.
  Future<void> _startNotices() async {
    final notifier = ref.read(notifierProvider);
    if (!notifier.supported) return;
    final store = ref.read(syncStoreProvider);
    if (await store.setting('notif_asked') == null && mounted) {
      await store.setSetting('notif_asked', '1');
      if (mounted && await askForNotices(context)) await notifier.requestPermission();
    }
    final s = ref.read(sessionProvider).value;
    if (s != null) await ref.read(notifyControllerProvider).refresh(s);
  }

  /// Al cambiar de pestaña se cierra cualquier aviso de «Deshacer»: no debe
  /// seguir a la persona por toda la app.
  void _select(int i) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (i == _index) {
      // Tocar la pestaña en la que ya se está sube al principio.
      for (final p in _scrolls[i].positions.toList()) {
        if (p.pixels > 0) p.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
      }
      return;
    }
    setState(() => _index = i);
  }

  static const _screens = [FeedScreen(), MemoriesScreen(), CalendarScreen(), FamilyScreen()];

  /// Cada pantalla, con su propio desplazamiento principal (para poder
  /// subirla al principio sin mover las demás).
  final _scrolls = List.generate(_screens.length, (_) => ScrollController());

  @override
  Widget build(BuildContext context) {
    // Cuando cambian planes, cumpleaños o cápsulas, se reprograman los avisos.
    void reprogram() {
      final s = ref.read(sessionProvider).value;
      if (s != null) ref.read(notifyControllerProvider).scheduleRefresh(s);
    }

    ref.listen(calendarProvider, (_, __) => reprogram());
    ref.listen(capsulesProvider, (_, __) => reprogram());
    final body = IndexedStack(
      index: _index,
      children: [
        for (var i = 0; i < _screens.length; i++) PrimaryScrollController(controller: _scrolls[i], child: _screens[i]),
      ],
    );
    final wide = MediaQuery.sizeOf(context).width >= 840;
    if (!wide) {
      // Barra flotante: el contenido pasa por debajo, visto a través del
      // cristal. Con la letra del móvil muy grande, «Eventos» no cabría:
      // la barra se queda en el tamaño normal de la app.
      return Scaffold(
        extendBody: true,
        // La barra mide unos 80 más su margen de abajo (el de los gestos del
        // móvil, o 8 como mínimo); se deja además un poco de aire.
        body: NavClearance(height: 80 + math.max(MediaQuery.viewPaddingOf(context).bottom, 8) + 8, child: body),
        bottomNavigationBar: FloatingNav(
          items: _destinations,
          selected: _index,
          onSelect: _select,
          onCreate: () => showCreateSheet(context, ref),
        ),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    final extended = MediaQuery.sizeOf(context).width >= 1180;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _index,
            onDestinationSelected: _select,
            extended: extended,
            minExtendedWidth: 200,
            labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  extended
                      ? const FamilinkLogo(size: 22)
                      : CircleAvatar(
                          radius: 22,
                          backgroundColor: scheme.primary,
                          foregroundColor: scheme.onPrimary,
                          child: const Text('Fa', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                        ),
                  const SizedBox(height: 20),
                  extended
                      ? FloatingActionButton.extended(
                          heroTag: 'crear',
                          elevation: 0,
                          icon: const Icon(Icons.add),
                          label: const Text('Crear'),
                          onPressed: () => showCreateSheet(context, ref),
                        )
                      : Column(
                          children: [
                            FloatingActionButton(
                              heroTag: 'crear',
                              elevation: 0,
                              tooltip: 'Crear algo nuevo',
                              onPressed: () => showCreateSheet(context, ref),
                              child: const Icon(Icons.add),
                            ),
                            const SizedBox(height: 4),
                            const Text('Crear'),
                          ],
                        ),
                ],
              ),
            ),
            destinations: [
              for (final (icon, selected, label) in _destinations)
                NavigationRailDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: Text(label)),
            ],
          ),
          const VerticalDivider(width: 1),
          // El contenido se centra con un ancho cómodo de leer, como en el móvil.
          Expanded(
            child: Center(
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: body),
            ),
          ),
        ],
      ),
    );
  }
}
