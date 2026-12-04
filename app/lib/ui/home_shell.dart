import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';

import 'calendar/calendar_screen.dart';
import 'family/family_screen.dart';
import 'feed/feed_screen.dart';
import 'lists/lists_screen.dart';
import 'memories/memories_screen.dart';

const _destinations = [
  (Icons.home_outlined, Icons.home, 'Inicio'),
  (Icons.photo_library_outlined, Icons.photo_library, 'Recuerdos'),
  (Icons.calendar_month_outlined, Icons.calendar_month, 'Calendario'),
  (Icons.checklist_outlined, Icons.checklist, 'Listas'),
  (Icons.people_outline, Icons.people, 'Familia'),
];

/// Las pantallas principales. En el móvil, barra inferior; en pantallas
/// anchas (escritorio, tablet), navegación lateral.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _startNotices();
  }

  /// Pide permiso de avisos la primera vez y programa los recordatorios.
  Future<void> _startNotices() async {
    final notifier = ref.read(notifierProvider);
    if (!notifier.supported) return;
    final store = ref.read(syncStoreProvider);
    if (await store.setting('notif_asked') == null) {
      await store.setSetting('notif_asked', '1');
      await notifier.requestPermission();
    }
    final s = ref.read(sessionProvider).value;
    if (s != null) await ref.read(notifyControllerProvider).refresh(s);
  }

  /// Al cambiar de pestaña se cierra cualquier aviso de «Deshacer»: no debe
  /// seguir a la persona por toda la app.
  void _select(int i) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _index = i);
  }

  static const _screens = [FeedScreen(), MemoriesScreen(), CalendarScreen(), ListsScreen(), FamilyScreen()];

  @override
  Widget build(BuildContext context) {
    // Cuando cambian planes, cumpleaños o cápsulas, se reprograman los avisos.
    void reprogram() {
      final s = ref.read(sessionProvider).value;
      if (s != null) ref.read(notifyControllerProvider).scheduleRefresh(s);
    }

    ref.listen(calendarProvider, (_, __) => reprogram());
    ref.listen(capsulesProvider, (_, __) => reprogram());
    final body = IndexedStack(index: _index, children: _screens);
    final wide = MediaQuery.sizeOf(context).width >= 840;
    if (!wide) {
      return Scaffold(
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: [
            for (final (icon, selected, label) in _destinations)
              NavigationDestination(icon: Icon(icon), selectedIcon: Icon(selected), label: label),
          ],
        ),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _index,
            onDestinationSelected: _select,
            extended: MediaQuery.sizeOf(context).width >= 1180,
            minExtendedWidth: 200,
            labelType: MediaQuery.sizeOf(context).width >= 1180 ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [scheme.primary, scheme.tertiary]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.family_restroom, color: Colors.white, size: 28),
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
