import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../common.dart';
import 'photo_viewer.dart';

/// Fotos agrupadas por mes, con un filtro de años para saltar en el tiempo.
/// Con [onSelect], las fotos se seleccionan en vez de abrirse.
class TimelineGrid extends ConsumerStatefulWidget {
  const TimelineGrid({
    super.key,
    this.personId,
    this.selected,
    this.onSelect,
    this.emptyMessage,
    this.leading = const [],
  });
  final String? personId;

  /// Slivers que van antes de las fotos (p. ej. dentro de un perfil).
  final List<Widget> leading;
  final Set<String>? selected;
  final ValueChanged<MediaFile>? onSelect;
  final String? emptyMessage;

  @override
  ConsumerState<TimelineGrid> createState() => _TimelineGridState();
}

/// Valor del filtro de años que muestra solo las fotos sin fecha.
const _noDate = 0;

class _TimelineGridState extends ConsumerState<TimelineGrid> {
  int? _year;

  @override
  Widget build(BuildContext context) {
    return ref.watch(timelineProvider(widget.personId)).ui((all) {
      if (all.isEmpty) {
        return CustomScrollView(slivers: [
          ...widget.leading,
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.photo_outlined,
              title: 'Sin fotos todavía',
              message: widget.emptyMessage ?? 'Las fotos que se compartan aparecerán aquí, ordenadas por fecha.',
            ),
          ),
        ]);
      }
      // Las fotos de fecha desconocida van aparte, en «Sin fecha» (al final,
      // y con su propio botón arriba).
      bool undated(MediaFile m) => m.datePrecision == 'unknown';
      final dated = all.where((m) => !undated(m)).toList();
      final noDate = all.where(undated).toList();
      final years = dated.map((m) => m.memoryDate.year).toSet().toList()..sort((a, b) => b.compareTo(a));
      final media = switch (_year) {
        null => [...dated, ...noDate],
        _noDate => noDate,
        final y => dated.where((m) => m.memoryDate.year == y).toList(),
      };
      final groups = <String, List<MediaFile>>{};
      for (final m in media) {
        final label = switch (m.datePrecision) {
          'unknown' => 'Sin fecha',
          'year' => '${m.memoryDate.year} (sin saber el mes)',
          _ => fmtMonthYear(DateTime(m.memoryDate.year, m.memoryDate.month)),
        };
        groups.putIfAbsent(label, () => []).add(m);
      }

      return CustomScrollView(
        slivers: [
          ...widget.leading,
          if (years.length > 1 || noDate.isNotEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 64,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('Todos'),
                        selected: _year == null,
                        onSelected: (_) => setState(() => _year = null),
                      ),
                    ),
                    for (final y in years)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('$y'),
                          selected: _year == y,
                          onSelected: (_) => setState(() => _year = y),
                        ),
                      ),
                    if (noDate.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: const Icon(Icons.help_outline),
                          label: Text('Sin fecha (${noDate.length})'),
                          selected: _year == _noDate,
                          onSelected: (_) => setState(() => _year = _noDate),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          for (final entry in groups.entries) ...[
            SliverToBoxAdapter(child: SectionTitle(entry.key)),
            if (entry.key == 'Sin fecha')
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Text('¿Sabes cuándo es alguna? Ábrela y pulsa «Cambiar fecha».'),
                ),
              ),
            SliverGrid.count(
              crossAxisCount: 3,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
              children: [
                for (final m in entry.value)
                  GestureDetector(
                    onTap: () {
                      if (widget.onSelect != null) {
                        widget.onSelect!(m);
                      } else {
                        Navigator.push(context,
                            MaterialPageRoute(builder: (_) => PhotoViewer(media: media, initial: media.indexOf(m))));
                      }
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        MediaThumb(m),
                        if (widget.selected?.contains(m.id) ?? false)
                          Container(
                            color: Colors.black38,
                            alignment: Alignment.topRight,
                            padding: const EdgeInsets.all(6),
                            child: const Icon(Icons.check_circle, color: Colors.white, size: 30),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      );
    });
  }
}
