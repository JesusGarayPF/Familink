// «¿Dónde estamos?»: quién comparte su ubicación, hace cuánto y a qué
// distancia, con un mapa dibujado (sin servicios de mapas de fuera: solo
// se abre la app de mapas del móvil si se pulsa «Ver en el mapa»).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../location/locator.dart';
import '../common.dart';
import '../design.dart';

class LocatorScreen extends ConsumerStatefulWidget {
  const LocatorScreen({super.key});

  @override
  ConsumerState<LocatorScreen> createState() => _LocatorScreenState();
}

class _LocatorScreenState extends ConsumerState<LocatorScreen> {
  bool? _sharing;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    isSharingLocation(ref.read(syncStoreProvider)).then((v) {
      if (mounted) setState(() => _sharing = v);
    });
  }

  Future<void> _toggle(bool on) async {
    final s = ref.read(sessionProvider).requireValue!;
    final repo = ref.read(repoProvider), store = ref.read(syncStoreProvider);
    setState(() => _busy = true);
    try {
      if (on) {
        final problem = await startSharing(repo, store, s.person.id);
        if (problem != null) {
          if (mounted) showMessage(context, problem);
          return;
        }
      } else {
        await stopSharing(repo, store, s.person.id);
      }
      if (mounted) setState(() => _sharing = on);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refresh() async {
    final s = ref.read(sessionProvider).requireValue!;
    setState(() => _busy = true);
    await refreshLocation(ref.read(repoProvider), ref.read(syncStoreProvider), s.person.id, force: true);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(sessionProvider).requireValue!;
    final k = Tokens.of(context);
    final list = ref.watch(locationsProvider).value ?? const <(Person, PersonLocation)>[];
    final mine = list.where((e) => e.$1.id == s.person.id).firstOrNull?.$2;
    final others = list.where((e) => e.$1.id != s.person.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('¿Dónde estamos?'),
        actions: [
          if (_sharing == true)
            IconButton(
              tooltip: 'Actualizar mi ubicación',
              icon: const Icon(Icons.my_location),
              onPressed: _busy ? null : _refresh,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (locatorSupported)
            Card(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SwitchListTile(
                secondary: Icon(_sharing == true ? Icons.location_on : Icons.location_off_outlined),
                title: const Text('Compartir mi ubicación con la familia'),
                subtitle: Text(_sharing == true
                    ? (mine == null
                        ? 'Buscando dónde estás…'
                        : 'La familia te ve. Última vez ${fmtRelative(mine.updatedAt)}. '
                            'Se actualiza cuando abres Familink.')
                    : 'Nadie ve dónde estás. Si lo activas, solo lo verá tu familia, '
                        'y puedes apagarlo cuando quieras.'),
                value: _sharing ?? false,
                onChanged: _busy || _sharing == null ? null : _toggle,
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text('Para compartir tu ubicación, actívalo desde Familink en tu móvil.',
                  style: TextStyle(color: k.textSoft)),
            ),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: EmptyState(
                icon: Icons.travel_explore,
                title: 'Nadie comparte su ubicación',
                message: 'Cuando alguien lo active en su móvil, aparecerá aquí.',
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: AspectRatio(aspectRatio: 1.2, child: _PlainMap(list, center: mine)),
            ),
            const SectionTitle('Quién comparte'),
            for (final (person, loc) in [if (mine != null) (s.person, mine), ...others])
              ListTile(
                leading: PersonAvatar(person, radius: 22),
                title: Text(person.id == s.person.id ? 'Tú' : displayName(person)),
                subtitle: Text(
                  [
                    fmtRelative(loc.updatedAt),
                    if (mine != null && person.id != s.person.id)
                      'a ${fmtDistance(distanceMeters(mine.latitude, mine.longitude, loc.latitude, loc.longitude))} de ti',
                    if (loc.accuracy != null && loc.accuracy! > 100) 'aproximada',
                  ].join(' · '),
                  style: mono(13, k.textSoft),
                ),
                trailing: TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse('geo:${loc.latitude},${loc.longitude}?q=${loc.latitude},${loc.longitude}'),
                    mode: LaunchMode.externalApplication,
                  ).catchError((_) => launchUrl(
                        Uri.parse('https://www.openstreetmap.org/?mlat=${loc.latitude}&mlon=${loc.longitude}#map=16/${loc.latitude}/${loc.longitude}'),
                        mode: LaunchMode.externalApplication,
                      )),
                  child: const Text('Ver en el mapa'),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                'Las posiciones solo viajan entre los dispositivos de la familia, cifradas. «Ver en el mapa» '
                'abre la app de mapas de tu móvil con ese punto.',
                style: TextStyle(color: k.textSoft, fontSize: 14),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Mapa dibujado: cada persona como un punto con su cara, colocados según
/// su posición real (sin calles: no se pide nada a servicios de fuera).
class _PlainMap extends StatelessWidget {
  const _PlainMap(this.items, {this.center});
  final List<(Person, PersonLocation)> items;
  final PersonLocation? center;

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final c = center ?? items.first.$2;
      // Coordenadas en metros respecto al centro.
      Offset meters(PersonLocation l) => Offset(
            (l.longitude - c.longitude) * 111320 * math.cos(c.latitude * math.pi / 180),
            -(l.latitude - c.latitude) * 110540,
          );
      final points = [for (final (p, l) in items) (p, meters(l))];
      final far = points.fold<double>(200, (m, e) => math.max(m, e.$2.distance));
      final scale = (math.min(w, h) / 2 - 36) / far;
      return Container(
        decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _Rings(k.storyBorder, far))),
            Positioned(
              left: 12,
              bottom: 10,
              child: Text('Borde: ${fmtDistance(far)}', style: mono(12, k.textSoft)),
            ),
            for (final (person, at) in points)
              Positioned(
                left: w / 2 + at.dx * scale - 22,
                top: h / 2 + at.dy * scale - 22,
                child: Tooltip(
                  message: displayName(person),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: PersonAvatar(person, radius: 20),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

class _Rings extends CustomPainter {
  _Rings(this.color, this.far);
  final Color color;
  final double far;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final c = size.center(Offset.zero);
    final r = math.min(size.width, size.height) / 2 - 36;
    for (final f in const [1 / 3, 2 / 3, 1.0]) {
      canvas.drawCircle(c, r * f, paint);
    }
    canvas.drawLine(Offset(c.dx, 8), Offset(c.dx, size.height - 8), paint);
    canvas.drawLine(Offset(8, c.dy), Offset(size.width - 8, c.dy), paint);
    final n = TextPainter(
      text: TextSpan(text: 'N', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    n.paint(canvas, Offset(c.dx + 4, 6));
  }

  @override
  bool shouldRepaint(_Rings old) => old.color != color || old.far != far;
}
