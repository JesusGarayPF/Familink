import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../components.dart';
import '../design.dart';
import '../family/person_screen.dart';
import '../lists/lists_screen.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';
import 'special_date_screen.dart';

const _birthdayColor = Color(0xFFCF7210);

/// Calendario del mes con los días marcados (punto: plan; tarta:
/// cumpleaños; icono: fecha señalada; círculo discontinuo: fecha en
/// votación); al tocar un día se ve lo que hay. Debajo, lo que se acerca,
/// que asoma sin tener que bajar.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  late DateTime _selected = DateUtils.dateOnly(DateTime.now());

  void _moveMonth(int delta) => setState(() => _month = DateTime(_month.year, _month.month + delta));

  /// «Añadir»: un plan (quedar) o una fecha señalada (solo un aviso).
  Future<void> _add() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.event_available_outlined, size: 32),
              title: const Text('Un plan'),
              subtitle: const Text('Quedar: una comida, un viaje… Cada uno dice si va.'),
              onTap: () => Navigator.pop(sheet, 'plan'),
            ),
            ListTile(
              leading: const Icon(Icons.star_outline, size: 32),
              title: const Text('Una fecha señalada'),
              subtitle: const Text('Un aniversario, un santo… Se repite cada año, solo avisa.'),
              onTap: () => Navigator.pop(sheet, 'fecha'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            choice == 'plan' ? EventFormScreen(initialDate: _selected) : SpecialDateFormScreen(initialDay: _selected),
      ),
    );
  }

  void _goToday() {
    final now = DateTime.now();
    setState(() {
      _month = DateTime(now.year, now.month);
      _selected = DateUtils.dateOnly(now);
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(monthProvider(_month)).value ?? const <CalendarItem>[];
    final voting = ref.watch(votingDaysProvider(_month)).value ?? const <DateTime>{};
    final upcoming = ref.watch(calendarProvider).value ?? const <CalendarItem>[];
    final ofDay = items.where((i) => DateUtils.isSameDay(i.date, _selected)).toList();
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario'),
        actions: [
          // Las listas viven dentro de los planes; aquí se ven todas juntas.
          TextButton.icon(
            icon: const Icon(Icons.checklist),
            label: const Text('Listas'),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ListsScreen())),
          ),
          TextButton(onPressed: _goToday, child: const Text('Hoy')),
        ],
      ),
      floatingActionButton: AboveNav(
        child: FloatingActionButton.extended(
          heroTag: 'nuevo-evento',
          icon: const Icon(Icons.add),
          label: const Text('Añadir'),
          onPressed: _add,
        ),
      ),
      body: ListView(
        padding: EdgeInsets.only(bottom: NavClearance.listBottom(context)),
        children: [
          _MonthGrid(
            month: _month,
            selected: _selected,
            items: items,
            voting: voting,
            onSelect: (d) => setState(() => _selected = d),
            onMove: _moveMonth,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              '${fmtWeekday(_selected)}, ${fmtDay(_selected)}',
              style: mono(14, Tokens.of(context).textSoft, weight: FontWeight.w500),
            ),
          ),
          if (ofDay.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Nada este día.', style: t.bodyLarge),
            ),
          if (voting.contains(_selected))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('Es una de las fechas que se están votando.', style: t.bodyLarge),
            ),
          for (final item in ofDay) CalendarTile(item),
          if (upcoming.isNotEmpty) ...[
            const SectionTitle('Próximamente'),
            for (final item in upcoming.take(8)) CalendarTile(item),
          ],
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.items,
    required this.voting,
    required this.onSelect,
    required this.onMove,
  });
  final DateTime month;
  final DateTime selected;
  final List<CalendarItem> items;
  final Set<DateTime> voting;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final first = DateTime(month.year, month.month);
    final leading = first.weekday - 1; // la semana empieza en lunes
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final cells = ((leading + days) / 7).ceil() * 7;
    final weekdays = [for (var i = 0; i < 7; i++) DateFormat.E('es').format(DateTime(2024, 1, 1 + i))[0].toUpperCase()];

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(tooltip: 'Mes anterior', icon: const Icon(Icons.chevron_left), onPressed: () => onMove(-1)),
                Expanded(
                  child: Text(
                    fmtMonthYear(month),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(tooltip: 'Mes siguiente', icon: const Icon(Icons.chevron_right), onPressed: () => onMove(1)),
              ],
            ),
            Row(
              children: [
                for (final w in weekdays)
                  Expanded(
                    child: Center(
                      child: Text(w, style: mono(12, k.textMuted, weight: FontWeight.w500)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            GridView.count(
              crossAxisCount: 7,
              // Algo más anchas que altas: así «Próximamente» asoma sin bajar.
              childAspectRatio: 1.2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 0; i < cells; i++)
                  if (i < leading || i >= leading + days)
                    const SizedBox.shrink()
                  else
                    _DayCell(
                      day: DateTime(month.year, month.month, i - leading + 1),
                      today: today,
                      selected: selected,
                      items: items,
                      voting: voting.contains(DateTime(month.year, month.month, i - leading + 1)),
                      onTap: onSelect,
                    ),
              ],
            ),
            const SizedBox(height: 6),
            const _Legend(),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.today,
    required this.selected,
    required this.items,
    required this.voting,
    required this.onTap,
  });
  final DateTime day;
  final DateTime today;
  final DateTime selected;
  final List<CalendarItem> items;
  final bool voting;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final mine = items.where((i) => DateUtils.isSameDay(i.date, day)).toList();
    final isSelected = DateUtils.isSameDay(day, selected);
    final isToday = DateUtils.isSameDay(day, today);
    final names = [
      for (final i in mine)
        i.isBirthday
            ? 'cumpleaños'
            : i.isSpecial
            ? i.title
            : 'plan',
      if (voting) 'fecha en votación',
    ];
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${day.day}${names.isEmpty ? '' : ': ${names.join(', ')}'}',
      excludeSemantics: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => onTap(day),
        child: CustomPaint(
          foregroundPainter: voting && !isSelected ? DashedCirclePainter(k.voting) : null,
          child: Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? k.primaryButton : null,
              border: isToday && !isSelected ? Border.all(color: k.text, width: 1.5) : null,
            ),
            // Todo el contenido se encoge para caber en la celda, por grande
            // que sea la letra.
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      child: Text(
                        '${day.day}',
                        style: mono(
                          16,
                          isSelected ? k.onPrimaryButton : k.text,
                          weight: isToday || isSelected ? FontWeight.w500 : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (mine.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final item in mine.take(3))
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 1),
                              child: DayMark(item, color: isSelected ? k.onPrimaryButton : null),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La marca de un día: punto para un plan, tarta para un cumpleaños y el
/// icono de la fecha señalada. Distintas por forma, no solo por color.
class DayMark extends StatelessWidget {
  const DayMark(this.item, {super.key, this.color});
  final CalendarItem item;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    if (item.isBirthday) return Icon(Icons.cake, size: 10, color: color ?? _birthdayColor);
    if (item.isSpecial) return Icon(specialIcon(item.special!.icon), size: 10, color: color ?? k.text);
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color ?? k.text),
    );
  }
}

/// Círculo discontinuo de los días en votación.
class DashedCirclePainter extends CustomPainter {
  DashedCirclePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final r = (size.shortestSide / 2) - 3;
    final c = size.center(Offset.zero);
    const dashes = 14;
    const step = 2 * 3.141592653589793 / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), i * step, step * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(DashedCirclePainter old) => old.color != color;
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final style = mono(12, k.textSoft);
    Widget entry(Widget mark, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 4),
        Text(label, style: style),
      ],
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 4,
      children: [
        entry(
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: k.text),
          ),
          'Plan',
        ),
        entry(const Icon(Icons.cake, size: 12, color: _birthdayColor), 'Cumpleaños'),
        entry(Icon(Icons.star_outline, size: 12, color: k.text), 'Fecha señalada'),
        entry(
          SizedBox.square(dimension: 14, child: CustomPaint(painter: DashedCirclePainter(k.voting))),
          'En votación',
        ),
      ],
    );
  }
}

class CalendarTile extends StatelessWidget {
  const CalendarTile(this.item, {super.key});
  final CalendarItem item;

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final e = item.event;
    final years = item.isSpecial ? specialYearsText(item) : null;
    final subtitle = item.isBirthday
        ? 'Cumple ${item.turningAge} años · ${fmtWeekday(item.date)}'
        : item.isSpecial
        ? ['Fecha señalada', fmtWeekday(item.date), if (years != null) years].join(' · ')
        : [
            if (e?.cancelledAt != null) 'Cancelado',
            fmtWeekday(item.date),
            if (e != null && !e.allDay) fmtTime(e.startsAt),
            if (e?.location?.isNotEmpty ?? false) e!.location!,
          ].join(' · ');
    return ListTile(
      leading: Container(
        width: 56,
        height: 56,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: item.isBirthday || item.isSpecial ? k.amberSoft : k.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        // FittedBox: con letra grande del sistema nunca se sale de la caja.
        child: FittedBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${item.date.day}', style: mono(20, k.text, weight: FontWeight.w500)),
              Text(fmtMonthShort(item.date), style: mono(12, k.textSoft)),
            ],
          ),
        ),
      ),
      title: Row(
        children: [
          if (item.isBirthday)
            const Padding(
              padding: EdgeInsets.only(right: 6),
              child: Icon(Icons.cake_outlined, size: 20, color: _birthdayColor),
            ),
          if (item.isSpecial)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Icon(specialIcon(item.special!.icon), size: 20, color: k.text),
            ),
          Expanded(
            child: Text(
              item.title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                decoration: e?.cancelledAt != null ? TextDecoration.lineThrough : null,
                color: e?.cancelledAt != null ? k.textSoft : k.text,
              ),
            ),
          ),
        ],
      ),
      subtitle: Text(subtitle, style: mono(13, k.textSoft)),
      onTap: () {
        if (e != null) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: e.id)));
        } else if (item.birthdayOf != null) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => PersonScreen(personId: item.birthdayOf!.id)));
        } else if (item.isSpecial) {
          showSpecialDate(context, item);
        }
      },
    );
  }
}
