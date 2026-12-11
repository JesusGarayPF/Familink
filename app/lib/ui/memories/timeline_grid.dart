import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../capsules/capsules_tab.dart';
import '../common.dart';
import '../design.dart';
import 'photo_viewer.dart';

/// La línea de tiempo: por años (la cabecera del año se queda arriba al
/// bajar), dentro por meses de más reciente a más antiguo y, al final de
/// cada año, «Sin mes». Una barra de décadas para saltar en el tiempo.
/// Las cápsulas que aún no se han abierto salen dentro, cerradas, en el
/// mes en que se sellaron. Con [onSelect], las fotos se seleccionan en vez
/// de abrirse.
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

/// Valor del filtro que muestra solo las fotos sin fecha.
const _noDate = -1;

/// Una casilla de la cuadrícula: una foto o una cápsula cerrada.
sealed class TimelineCell {
  const TimelineCell(this.date);
  final DateTime date;
}

class MediaCell extends TimelineCell {
  MediaCell(this.media) : super(media.memoryDate);
  final MediaFile media;
}

class CapsuleCell extends TimelineCell {
  CapsuleCell(this.capsule) : super(capsule.capsule.createdAt);
  final CapsuleView capsule;
}

/// Un año de la línea de tiempo: sus meses (12 → 1) y «Sin mes».
class TimelineYear {
  TimelineYear(this.year);
  final int year;
  final Map<int, List<TimelineCell>> months = {};
  final List<TimelineCell> noMonth = [];
}

/// Agrupa por años y meses. Las fotos de las que solo se sabe el año van a
/// «Sin mes»; las de fecha desconocida, aparte (se devuelven en `undated`).
({List<TimelineYear> years, List<MediaFile> undated}) groupTimeline(List<MediaFile> media, List<CapsuleView> capsules) {
  final byYear = <int, TimelineYear>{};
  final undated = <MediaFile>[];
  for (final m in media) {
    if (m.datePrecision == 'unknown') {
      undated.add(m);
      continue;
    }
    final y = byYear.putIfAbsent(m.memoryDate.year, () => TimelineYear(m.memoryDate.year));
    if (m.datePrecision == 'year') {
      y.noMonth.add(MediaCell(m));
    } else {
      y.months.putIfAbsent(m.memoryDate.month, () => []).add(MediaCell(m));
    }
  }
  for (final c in capsules) {
    final d = c.capsule.createdAt;
    byYear.putIfAbsent(d.year, () => TimelineYear(d.year)).months.putIfAbsent(d.month, () => []).add(CapsuleCell(c));
  }
  for (final y in byYear.values) {
    for (final cells in y.months.values) {
      cells.sort((a, b) => b.date.compareTo(a.date));
    }
  }
  final years = byYear.values.toList()..sort((a, b) => b.year.compareTo(a.year));
  return (years: years, undated: undated);
}

class _TimelineGridState extends ConsumerState<TimelineGrid> {
  /// Década elegida (1990, 2000…), [_noDate] o null para todas.
  int? _decade;

  @override
  Widget build(BuildContext context) {
    final multi = ref.watch(multiPhotoMediaProvider).value ?? const <String>{};
    // Las cápsulas cerradas, solo en la línea de tiempo de toda la familia.
    final showCapsules = widget.personId == null && widget.onSelect == null;
    final capsules = showCapsules
        ? (ref.watch(capsulesProvider).value ?? const <CapsuleView>[]).where((c) => !c.isOpen && c.isForMe).toList()
        : const <CapsuleView>[];
    return ref.watch(timelineProvider(widget.personId)).ui((all) {
      if (all.isEmpty && capsules.isEmpty) {
        return CustomScrollView(
          slivers: [
            ...widget.leading,
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.photo_outlined,
                title: 'Sin fotos todavía',
                message: widget.emptyMessage ?? 'Las fotos que se compartan aparecerán aquí, ordenadas por fecha.',
              ),
            ),
          ],
        );
      }
      final grouped = groupTimeline(all, capsules);
      final decades = grouped.years.map((y) => y.year ~/ 10 * 10).toSet().toList()..sort((a, b) => b.compareTo(a));
      final years = switch (_decade) {
        null => grouped.years,
        _noDate => const <TimelineYear>[],
        final d => grouped.years.where((y) => y.year ~/ 10 * 10 == d).toList(),
      };
      final undated = _decade == null || _decade == _noDate ? grouped.undated : const <MediaFile>[];

      // Las fotos en el orden en que se ven, para pasar de una a otra.
      final ordered = <MediaFile>[
        for (final y in years) ...[
          for (final month in y.months.keys.toList()..sort((a, b) => b.compareTo(a)))
            for (final c in y.months[month]!)
              if (c is MediaCell) c.media,
          for (final c in y.noMonth)
            if (c is MediaCell) c.media,
        ],
        ...undated,
      ];

      Widget grid(List<TimelineCell> cells) => SliverGrid.count(
        crossAxisCount: 3,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        children: [
          for (final c in cells)
            switch (c) {
              MediaCell(:final media) => _MediaTile(
                media: media,
                multi: multi.contains(media.id),
                selected: widget.selected?.contains(media.id) ?? false,
                onTap: () {
                  if (widget.onSelect != null) {
                    widget.onSelect!(media);
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PhotoViewer(media: ordered, initial: ordered.indexOf(media)),
                      ),
                    );
                  }
                },
              ),
              CapsuleCell(:final capsule) => _CapsuleTile(capsule),
            },
        ],
      );

      return CustomScrollView(
        slivers: [
          ...widget.leading,
          if (decades.length > 1 || (grouped.undated.isNotEmpty && grouped.years.isNotEmpty))
            SliverToBoxAdapter(
              child: _DecadeBar(
                decades: decades,
                undated: grouped.undated.length,
                selected: _decade,
                onSelect: (d) => setState(() => _decade = d),
              ),
            ),
          for (final y in years)
            SliverMainAxisGroup(
              slivers: [
                SliverPersistentHeader(pinned: true, delegate: _YearHeader('${y.year}')),
                for (final month in y.months.keys.toList()..sort((a, b) => b.compareTo(a))) ...[
                  SliverToBoxAdapter(child: _MonthTitle(fmtMonthOnly(month))),
                  grid(y.months[month]!),
                ],
                if (y.noMonth.isNotEmpty) ...[const SliverToBoxAdapter(child: _MonthTitle('Sin mes')), grid(y.noMonth)],
              ],
            ),
          if (undated.isNotEmpty)
            SliverMainAxisGroup(
              slivers: [
                SliverPersistentHeader(pinned: true, delegate: _YearHeader('Sin fecha')),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 4, 16, 10),
                    child: Text('¿Sabes cuándo es alguna? Ábrela y pulsa «Cambiar fecha» o «Sugerir otra fecha».'),
                  ),
                ),
                grid([for (final m in undated) MediaCell(m)]),
              ],
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      );
    });
  }
}

/// «Marzo», sin el año (el año ya está en la cabecera fija).
String fmtMonthOnly(int month) {
  final s = fmtMonthYear(DateTime(2000, month));
  return s.substring(0, s.lastIndexOf(' '));
}

class _DecadeBar extends StatelessWidget {
  const _DecadeBar({required this.decades, required this.undated, required this.selected, required this.onSelect});
  final List<int> decades;
  final int undated;
  final int? selected;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    String label(int d) => d >= 2000 ? 'Años ${d.toString()}' : 'Años ${(d % 100).toString().padLeft(2, '0')}';
    return SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Todas'),
              selected: selected == null,
              onSelected: (_) => onSelect(null),
            ),
          ),
          for (final d in decades)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(label: Text(label(d)), selected: selected == d, onSelected: (_) => onSelect(d)),
            ),
          if (undated > 0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: const Icon(Icons.help_outline),
                label: Text('Sin fecha ($undated)'),
                selected: selected == _noDate,
                onSelected: (_) => onSelect(_noDate),
              ),
            ),
        ],
      ),
    );
  }
}

/// Cabecera del año, que se queda arriba mientras se recorre ese año.
class _YearHeader extends SliverPersistentHeaderDelegate {
  _YearHeader(this.label);
  final String label;

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final k = Tokens.of(context);
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.centerLeft,
      // La altura es fija: con la letra muy grande, el año se encoge.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: k.text, letterSpacing: -0.3),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_YearHeader old) => old.label != label;
}

class _MonthTitle extends StatelessWidget {
  const _MonthTitle(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
    child: Text(label, style: mono(14, Tokens.of(context).textSoft, weight: FontWeight.w500)),
  );
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.media, required this.multi, required this.selected, required this.onTap});
  final MediaFile media;
  final bool multi;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final video = media.mimeType.startsWith('video/');
    return Semantics(
      button: true,
      selected: selected,
      label: [video ? 'Vídeo' : 'Foto', if (multi) 'de una publicación con varias'].join(' '),
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MediaThumb(media),
            if (multi)
              Positioned(
                top: 4,
                right: 4,
                child: Icon(
                  Icons.collections,
                  color: Colors.white,
                  size: 22,
                  shadows: const [Shadow(blurRadius: 4, color: Colors.black54)],
                ),
              ),
            if (selected)
              Container(
                color: Colors.black38,
                alignment: Alignment.topRight,
                padding: const EdgeInsets.all(6),
                child: const Icon(Icons.check_circle, color: Colors.white, size: 30),
              ),
          ],
        ),
      ),
    );
  }
}

/// Una cápsula sellada que aún no se ha abierto: candado y cuándo se abre.
class _CapsuleTile extends StatelessWidget {
  const _CapsuleTile(this.c);
  final CapsuleView c;

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final opens = c.capsule.opensAt;
    return Semantics(
      button: true,
      label: 'Cápsula de ${displayName(c.author)}, cerrada hasta el ${fmtDay(opens)}',
      excludeSemantics: true,
      child: Material(
        color: k.amberSoft,
        child: InkWell(
          onTap: () => openCapsule(context, c.capsule.id),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline, size: 28, color: k.onAmberSoft),
                  const SizedBox(height: 4),
                  Text(
                    'Cápsula',
                    style: TextStyle(fontWeight: FontWeight.w600, color: k.onAmberSoft),
                  ),
                  Text('Se abre el\n${fmtShort(opens)}', textAlign: TextAlign.center, style: mono(12, k.onAmberSoft)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
