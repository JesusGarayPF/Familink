// «Destacados» de Inicio (Figma, Wireframes · Inicio): lo importante de los
// próximos días en una cuadrícula de 2 columnas y 2 filas como máximo.
// Tres tamaños: grande (ancho completo), mediana (½ ancho, 176) y pequeña
// (½ ancho, 80). Sin botón de cerrar: cada cosa desaparece sola.
//
// Prioridad cuando no cabe todo:
//  1. Lo que pide una respuesta tuya: planes sin responder y fechas por votar.
//  2. Lo que solo pasa hoy: cumpleaños de hoy, «Un día como hoy» y cápsula
//     abierta sin ver.
//  3. La pregunta de la semana, si no la has respondido.
//  4. El resto: planes a los que vas (2 días antes), cumpleaños de los
//     próximos 3 días, cápsula que se abre pronto…
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../capsules/capsules_tab.dart';
import '../common.dart';
import '../components.dart';
import '../design.dart';
import '../family/person_screen.dart';
import '../feed/composer_screen.dart';
import '../icons.dart';
import '../calendar/special_date_screen.dart';
import 'home_cards.dart';

enum HighlightSize { large, medium, small }

class Highlight {
  const Highlight(this.size, this.priority, this.child);
  final HighlightSize size;
  final int priority;
  final Widget child;
}

/// Coloca [items] en filas: cada grande ocupa una fila (como mucho
/// [maxRows]); lo demás va en una sola fila que se desliza de lado (un
/// carrusel), en columnas: una mediana o dos pequeñas una encima de otra.
/// Así no se queda nada fuera (antes, con muchas cosas, desaparecía la
/// pregunta de la semana). La fila del carrusel va antes o después de las
/// grandes según lo urgente que sea.
List<List<List<Highlight>>> layoutHighlights(List<Highlight> items, {int maxRows = 2}) {
  final sorted = [...items]..sort((a, b) => a.priority.compareTo(b.priority));
  final larges = sorted.where((h) => h.size == HighlightSize.large).take(maxRows).toList();
  final columns = <List<Highlight>>[];
  for (final h in sorted.where((h) => h.size != HighlightSize.large)) {
    if (h.size == HighlightSize.medium) {
      columns.add([h]);
    } else {
      final open = columns.where((c) => c.length == 1 && c.single.size == HighlightSize.small).firstOrNull;
      open != null ? open.add(h) : columns.add([h]);
    }
  }
  if (columns.isEmpty) {
    return [
      for (final l in larges)
        [
          [l],
        ],
    ];
  }
  final first = columns.expand((c) => c).map((h) => h.priority).reduce((a, b) => a < b ? a : b);
  return [
    for (final l in larges)
      if (l.priority <= first)
        [
          [l],
        ],
    columns,
    for (final l in larges)
      if (l.priority > first)
        [
          [l],
        ],
  ];
}

class Highlights extends ConsumerWidget {
  const Highlights({super.key, required this.plans, required this.onOpenPlan});

  /// Planes próximos a los que estoy invitado, con sus respuestas.
  final List<EventDetail> plans;
  final ValueChanged<String> onOpenPlan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(sessionProvider).requireValue!;
    final me = s.person.id;
    final home = ref.watch(homeProvider).value;
    final memory = ref.watch(memoryPickProvider).value;
    final questions = ref.watch(currentQuestionsProvider).value ?? const <QuestionView>[];
    final capsules = ref.watch(capsulesProvider).value ?? const <CapsuleView>[];
    final seenCapsules = ref.watch(seenCapsulesProvider).value ?? const <String>{};
    final welcomeClosed = ref.watch(welcomeDismissedProvider).value ?? true;
    final today = DateUtils.dateOnly(DateTime.now());
    int daysTo(DateTime d) => DateUtils.dateOnly(d).difference(today).inDays;

    final items = <Highlight>[];
    final noPosts = home != null && !home.entries.any((e) => e is PostEntry);
    if (noPosts && !welcomeClosed) items.add(const Highlight(HighlightSize.large, 0, WelcomeCard()));

    for (final d in plans) {
      final e = d.event;
      if (e.cancelledAt != null) continue;
      if (e.dateOpen) {
        final voted = d.dateOptions.any((o) => o.voters.contains(me));
        if (!voted) items.add(Highlight(HighlightSize.large, 1, EventCard(d, onTap: () => onOpenPlan(e.id))));
        continue;
      }
      final answer = d.responses[me];
      if (answer == null) {
        items.add(Highlight(HighlightSize.large, 1, EventCard(d, onTap: () => onOpenPlan(e.id))));
      } else if (answer != 'no' && daysTo(e.startsAt) <= 2 && daysTo(e.startsAt) >= 0) {
        items.add(Highlight(HighlightSize.small, 4, SmallTile.event(d, onTap: () => onOpenPlan(e.id))));
      }
    }

    for (final c in home?.upcoming ?? const <CalendarItem>[]) {
      if (c.birthdayOf == null && c.special == null) continue;
      final days = daysTo(c.date);
      if (days < 0 || days > 3) continue;
      items.add(
        Highlight(HighlightSize.small, days == 0 ? 2 : 4, c.isSpecial ? SmallTile.special(c) : SmallTile.birthday(c)),
      );
    }

    if (memory != null && memory.items.isNotEmpty) {
      final anniversary = memory.label.toUpperCase().contains('COMO HOY');
      items.add(Highlight(HighlightSize.medium, anniversary ? 2 : 4, MemoryTile(memory)));
    }

    for (final c in capsules.where((c) => c.isAddressedToMe && !c.isMine)) {
      if (c.isOpen) {
        if (!seenCapsules.contains(c.capsule.id) && daysTo(c.capsule.opensAt) >= -30) {
          items.add(Highlight(HighlightSize.medium, 2, CapsuleOpenTile(c)));
        }
      } else if (daysTo(c.capsule.opensAt) <= 3) {
        items.add(Highlight(HighlightSize.small, 4, SmallTile.capsule(c)));
      }
    }

    if (questions.isNotEmpty) {
      final pending = questions.any((q) => !q.answeredByMe);
      items.add(Highlight(HighlightSize.medium, pending ? 3 : 4, QuestionTile(questions)));
    }

    if (items.isEmpty) return const SizedBox.shrink();
    final rows = layoutHighlights(items);
    final scale = MediaQuery.textScalerOf(context);
    final medium = scale.scale(176);
    final small = (medium - 16) / 2;
    const gap = 16.0;

    Widget column(List<Highlight> col) {
      // Una columna es una mediana o hasta dos pequeñas, una encima de otra.
      if (col.first.size == HighlightSize.medium) return SizedBox(height: medium, child: col.first.child);
      return Column(
        children: [
          for (final (i, h) in col.indexed) ...[
            if (i > 0) const SizedBox(height: gap),
            SizedBox(height: small, child: h.child),
          ],
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (r, row) in rows.indexed) ...[
            if (r > 0) const SizedBox(height: gap),
            if (row.length == 1 && row.single.first.size == HighlightSize.large)
              row.single.first.child
            else if (row.length == 1)
              // Sola en su fila: ocupa todo el ancho para no dejar un hueco.
              column(row.single)
            else if (row.length == 2)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: column(row[0])),
                  const SizedBox(width: gap),
                  Expanded(child: column(row[1])),
                ],
              )
            else
              // Más de dos: un carrusel. Se ve un trozo de la siguiente para
              // que se note que hay más deslizando.
              LayoutBuilder(
                builder: (context, c) {
                  final width = (c.maxWidth - gap) / 2 * 0.9;
                  return SizedBox(
                    height: medium,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: row.length,
                      separatorBuilder: (_, _) => const SizedBox(width: gap),
                      itemBuilder: (_, i) => SizedBox(width: width, child: column(row[i])),
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}

/// Tarjeta pequeña (½ ancho · 80): etiqueta en mono con icono y fecha
/// («CUMPLE · Hoy», «EVENTO · Mañana») y, debajo, de quién o qué.
class SmallTile extends StatelessWidget {
  const SmallTile({
    super.key,
    required this.icon,
    required this.tag,
    required this.when,
    required this.title,
    this.avatar,
    this.today = false,
    this.onTap,
    this.semantics,
  });

  factory SmallTile.birthday(CalendarItem c) => SmallTile(
    icon: PhosphorIconsRegular.cake,
    tag: 'CUMPLE',
    when: planDay(c.date),
    title: displayName(c.birthdayOf!),
    avatar: c.birthdayOf,
    today: DateUtils.isSameDay(c.date, DateTime.now()),
    onTap: (context) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => PersonScreen(personId: c.birthdayOf!.id))),
    semantics: 'Cumpleaños de ${displayName(c.birthdayOf!)}, ${planDay(c.date)}',
  );

  factory SmallTile.special(CalendarItem c) => SmallTile(
    icon: specialIcon(c.special!.icon),
    tag: 'FECHA',
    when: planDay(c.date),
    title: c.title,
    today: DateUtils.isSameDay(c.date, DateTime.now()),
    onTap: (context) => showSpecialDate(context, c),
    semantics: 'Fecha señalada: ${c.title}, ${planDay(c.date)}',
  );

  factory SmallTile.event(EventDetail d, {required VoidCallback onTap}) => SmallTile(
    icon: PhosphorIconsRegular.calendarCheck,
    tag: 'EVENTO',
    when: planDay(d.event.startsAt),
    title: d.event.title,
    onTap: (_) => onTap(),
    semantics: 'Evento ${d.event.title}, ${planDay(d.event.startsAt)}',
  );

  factory SmallTile.capsule(CapsuleView c) {
    final days = DateUtils.dateOnly(c.capsule.opensAt).difference(DateUtils.dateOnly(DateTime.now())).inDays;
    final when = days <= 0 ? 'Hoy' : (days == 1 ? 'Mañana' : 'En $days días');
    return SmallTile(
      icon: PhosphorIconsRegular.hourglassSimple,
      tag: 'SE ABRE',
      when: when,
      title: 'Cápsula de ${displayName(c.author)}',
      onTap: (context) => openCapsule(context, c.capsule.id),
      semantics: 'La cápsula de ${displayName(c.author)} se abre ${when.toLowerCase()}',
    );
  }

  final IconData icon;
  final String tag;
  final String when;
  final String title;
  final Person? avatar;
  final bool today;
  final void Function(BuildContext context)? onTap;
  final String? semantics;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    // feature/calendar/accent (blue 400) para lo que es hoy; en oscuro, uno más claro.
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = today ? (dark ? const Color(0xFF9DB4CC) : const Color(0xFF5B7A99)) : p.glassTextSoft;
    return Semantics(
      button: onTap != null,
      label: semantics,
      excludeSemantics: semantics != null,
      child: Glass(
        color: p.glass,
        border: p.glassBorder,
        radius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        onTap: onTap == null ? null : () => onTap!(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: accent),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '$tag · $when',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mono(12, accent, letterSpacing: 0.6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (avatar != null) ...[PersonAvatar(avatar!, radius: 10), const SizedBox(width: 6)],
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: p.glassText),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Cápsula abierta sin ver (mediana): «Ya puedes abrir la cápsula de…».
class CapsuleOpenTile extends StatelessWidget {
  const CapsuleOpenTile(this.c, {super.key});
  final CapsuleView c;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Glass(
      color: p.glass,
      border: p.glassBorder,
      padding: const EdgeInsets.all(16),
      onTap: () => openCapsule(context, c.capsule.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: cardTag('CÁPSULA', p.glassTextSoft)),
              Icon(PhosphorIconsRegular.hourglassSimple, size: 20, color: p.glassText),
            ],
          ),
          const Spacer(),
          Text(
            'Ya puedes abrir la cápsula de ${displayName(c.author)}',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.2, color: p.glassText),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 36,
            child: FilledButton(onPressed: () => openCapsule(context, c.capsule.id), child: const Text('Abrir')),
          ),
        ],
      ),
    );
  }
}

/// Primer día: ocupa arriba hasta que la persona publica algo o toca
/// «Más tarde».
class WelcomeCard extends ConsumerWidget {
  const WelcomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    return Glass(
      color: p.glass,
      border: p.glassBorder,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Te damos la bienvenida a Familink',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, height: 1.2, color: p.glassText),
          ),
          const SizedBox(height: 8),
          Text(
            'Aquí verás lo que comparte la familia: fotos, planes y recuerdos. ¿Empiezas tú?',
            style: TextStyle(fontSize: 16, height: 1.35, color: p.glassTextSoft),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ComposerScreen())),
            child: const Text('Subir la primera foto'),
          ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48), foregroundColor: p.glassText),
            onPressed: () => ref.read(repoProvider).dismissWelcome(),
            child: const Text('Más tarde'),
          ),
        ],
      ),
    );
  }
}
