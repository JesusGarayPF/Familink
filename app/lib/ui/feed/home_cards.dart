// Tarjetas de Inicio por tipo de contenido (recuerdos, preguntas,
// cumpleaños, recordatorios): una por tipo, en una fila que se desplaza de
// lado. Si una tarjeta tiene varias cosas, van pasando solas dentro de
// ella; al tocarla se abren a pantalla completa, como las historias.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../components.dart';
import '../design.dart';
import '../family/person_screen.dart';
import '../icons.dart';
import '../question/question_screen.dart';

// ---------------------------------------------------------------- Piezas

/// Fila que se desplaza de lado si no cabe: [width] es el ancho de cada
/// elemento. Con uno solo, ocupa todo el ancho.
class SideRow extends StatelessWidget {
  const SideRow({super.key, required this.children, required this.itemWidth, this.height, this.gap = 16});
  final List<Widget> children;
  final double itemWidth;
  final double? height;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0) SizedBox(width: gap),
          SizedBox(width: itemWidth, child: c),
        ],
      ],
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.none,
      child: height != null ? SizedBox(height: height, child: row) : IntrinsicHeight(child: row),
    );
  }
}

/// Va pasando solo de un contenido a otro cada pocos segundos (con un
/// fundido), y enseña puntitos arriba. Con uno solo, no se mueve. Si el
/// sistema pide quitar animaciones, tampoco.
class Cycler extends StatefulWidget {
  const Cycler({
    super.key,
    required this.count,
    required this.builder,
    this.every = const Duration(seconds: 4),
    this.onTap,
  });
  final int count;
  final Widget Function(BuildContext context, int index) builder;
  final Duration every;

  /// Al tocar: recibe el contenido que se estaba viendo.
  final ValueChanged<int>? onTap;

  @override
  State<Cycler> createState() => CyclerState();
}

class CyclerState extends State<Cycler> {
  int index = 0;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (widget.count > 1 && !MediaQuery.of(context).disableAnimations) {
      _timer = Timer.periodic(widget.every, (_) {
        if (mounted) setState(() => index = (index + 1) % widget.count);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.count == 0 ? 0 : index % widget.count;
    final stack = Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: KeyedSubtree(key: ValueKey(i), child: widget.builder(context, i)),
        ),
        if (widget.count > 1)
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var k = 0; k < widget.count && k < 8; k++)
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: k == i ? Colors.white : Colors.white.withValues(alpha: 0.45),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 2)],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
    if (widget.onTap == null) return stack;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => widget.onTap!(i), child: stack);
  }
}

/// Vista a pantalla completa «como las historias»: barras de progreso
/// arriba, toque a la derecha = siguiente, a la izquierda = anterior,
/// deslizar hacia abajo = cerrar. Avanza sola si se le da [auto].
class StoryPager extends StatefulWidget {
  const StoryPager({super.key, required this.count, required this.page, this.initial = 0, this.auto, this.title});
  final int count;
  final int initial;
  final Widget Function(BuildContext context, int index) page;
  final Duration? auto;
  final String? title;

  static Future<void> open(BuildContext context, StoryPager pager) => Navigator.push(
    context,
    PageRouteBuilder(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, _, _) => pager,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
    ),
  );

  @override
  State<StoryPager> createState() => _StoryPagerState();
}

class _StoryPagerState extends State<StoryPager> with SingleTickerProviderStateMixin {
  late int _i = widget.initial.clamp(0, widget.count - 1);
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: widget.auto ?? const Duration(days: 1),
  );
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _progress.addStatusListener((s) {
      if (s == AnimationStatus.completed) _go(1);
    });
    if (widget.auto != null) _progress.forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _go(int d) {
    final next = _i + d;
    if (next < 0) {
      _progress.forward(from: 0);
      return;
    }
    if (next >= widget.count) {
      Navigator.maybePop(context);
      return;
    }
    setState(() => _i = next);
    if (widget.auto != null) _progress.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onVerticalDragUpdate: (d) => setState(() => _drag = (_drag + d.delta.dy).clamp(0, 400)),
        onVerticalDragEnd: (d) {
          if (_drag > 120 || (d.primaryVelocity ?? 0) > 700) {
            Navigator.pop(context);
          } else {
            setState(() => _drag = 0);
          }
        },
        // Mantener pulsado pausa.
        onLongPressStart: (_) => _progress.stop(),
        onLongPressEnd: (_) {
          if (widget.auto != null) _progress.forward();
        },
        child: Transform.translate(
          offset: Offset(0, _drag),
          child: Stack(
            fit: StackFit.expand,
            children: [
              KeyedSubtree(key: ValueKey(_i), child: widget.page(context, _i)),
              // Zonas de toque (dejan libre la parte de abajo, donde van los botones).
              Positioned.fill(
                top: 90,
                bottom: 140,
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: 'Anterior',
                        child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: () => _go(-1)),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Semantics(
                        button: true,
                        label: 'Siguiente',
                        child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: () => _go(1)),
                      ),
                    ),
                  ],
                ),
              ),
              // Flechas siempre visibles a los lados (para quien no sepa que
              // se puede tocar la foto), con fondo para verse sobre cualquier foto.
              if (widget.count > 1)
                for (final (forward, align) in [(false, Alignment.centerLeft), (true, Alignment.centerRight)])
                  if (forward ? _i < widget.count - 1 : _i > 0)
                    Align(
                      alignment: align,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: IconButton.filled(
                          tooltip: forward ? 'Siguiente' : 'Anterior',
                          iconSize: 30,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(56, 56),
                          ),
                          icon: Icon(forward ? PhosphorIconsRegular.caretRight : PhosphorIconsRegular.caretLeft),
                          onPressed: () => _go(forward ? 1 : -1),
                        ),
                      ),
                    ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          for (var k = 0; k < widget.count; k++) ...[
                            if (k > 0) const SizedBox(width: 4),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: AnimatedBuilder(
                                  animation: _progress,
                                  builder: (_, _) => LinearProgressIndicator(
                                    minHeight: 3,
                                    value: k < _i ? 1 : (k > _i ? 0 : (widget.auto == null ? 1 : _progress.value)),
                                    backgroundColor: Colors.white30,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Row(
                        children: [
                          if (widget.title != null)
                            Expanded(
                              child: Text(
                                widget.title!,
                                style: mono(13, Colors.white, weight: FontWeight.w500, letterSpacing: 0.5),
                              ),
                            )
                          else
                            const Spacer(),
                          IconButton(
                            tooltip: 'Cerrar',
                            iconSize: 28,
                            color: Colors.white,
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Etiqueta pequeña de las tarjetas («RECUERDO», «PREGUNTA»…).
Widget cardTag(String text, Color color) =>
    Text(text, style: mono(11, color, weight: FontWeight.w500, letterSpacing: 0.88));

String yearsAgo(DateTime d) {
  final years = DateTime.now().year - d.year;
  return years <= 0 ? 'Un día como hoy' : (years == 1 ? 'Hace 1 año' : 'Hace $years años');
}

// ---------------------------------------------------------------- Recuerdos

/// «Recuerdo» (componente «Card · Recuerdo» de Figma): foto que va
/// pasando sola, encima la etiqueta en mono («UN DÍA COMO HOY · 2019»), el
/// título y el punto ámbar. Al tocarla se ven a pantalla completa.
class MemoryTile extends StatelessWidget {
  const MemoryTile(this.pick, {super.key});
  final MemoryPick pick;

  List<MemoryItem> get items => pick.items;

  void _open(BuildContext context, int start) => StoryPager.open(
    context,
    StoryPager(
      count: items.length,
      initial: start,
      auto: const Duration(seconds: 6),
      title: pick.label,
      page: (context, i) => _MemoryPage(items[i]),
    ),
  );

  static String title(MemoryItem it) => it.caption ?? memorySubtitle(it.media);

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final pal = Palette.of(context);
    return Semantics(
      button: true,
      label:
          '${pick.label.toLowerCase()}: ${title(items.first)}. '
          'Ver ${items.length == 1 ? 'la foto' : 'las ${items.length} fotos'}',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(color: pal.card, borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Cycler(
          count: items.length,
          onTap: (i) => _open(context, i),
          builder: (context, i) {
            final it = items[i];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: ClipRRect(borderRadius: BorderRadius.circular(14), child: MediaThumb(it.media)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 10, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${pick.label} · ${it.media.memoryDate.year}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: mono(11, k.textSoft),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              title(it),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.text),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 6, top: 4),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: k.amber, shape: BoxShape.circle),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// «Hace 3 años · 12 de agosto» (o «Esta semana» si es de este año).
String memorySubtitle(MediaFile m) {
  final years = DateTime.now().year - m.memoryDate.year;
  final when = m.datePrecision == 'month' ? DateFormat('MMMM', 'es').format(m.memoryDate) : fmtDayMonth(m.memoryDate);
  if (years <= 0) return when[0].toUpperCase() + when.substring(1);
  return '${years == 1 ? 'Hace 1 año' : 'Hace $years años'} · $when';
}

class _MemoryPage extends StatelessWidget {
  const _MemoryPage(this.it);
  final MemoryItem it;

  @override
  Widget build(BuildContext context) {
    final m = it.media;
    return Stack(
      fit: StackFit.expand,
      children: [
        // El original si está en este dispositivo; si no, la miniatura.
        Center(
          child: Image.file(
            File(File(m.originalPath).existsSync() ? m.originalPath : m.thumbPath),
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported_outlined, color: Colors.white54, size: 48),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 40,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  it.caption ?? yearsAgo(m.memoryDate),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                Text(memorySubtitle(m), style: mono(14, Colors.white70)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Preguntas

/// «Pregunta» (o preguntas) de la semana, en cristal, pasando solas.
class QuestionTile extends StatelessWidget {
  const QuestionTile(this.questions, {super.key});
  final List<QuestionView> questions;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Glass(
      color: p.questionGlass,
      border: p.glassBorder,
      padding: EdgeInsets.zero,
      child: Cycler(
        onTap: (i) => openQuestions(context, questions, i),
        count: questions.length,
        every: const Duration(seconds: 5),
        builder: (context, i) {
          final q = questions[i];
          final n = q.answers.length;
          return Padding(
            padding: EdgeInsets.fromLTRB(16, questions.length > 1 ? 20 : 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                cardTag(
                  questions.length > 1 ? 'PREGUNTA ${i + 1} DE ${questions.length}' : 'PREGUNTA',
                  p.glassTextSoft,
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(
                    q.question.body,
                    overflow: TextOverflow.fade,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.18, color: p.glassText),
                  ),
                ),
                const SizedBox(height: 8),
                if (n > 0) ...[
                  AvatarStack([for (final (_, person) in q.answers) person], max: 3),
                  const SizedBox(height: 6),
                ],
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        n == 0
                            ? (q.answeredByMe ? 'Ya has respondido' : 'Sé el primero')
                            : '$n ${n == 1 ? 'respuesta' : 'respuestas'}',
                        style: mono(12, p.glassText),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward, size: 14, color: p.glassText),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Abre las preguntas a pantalla completa, una tras otra.
Future<void> openQuestions(BuildContext context, List<QuestionView> questions, int start) {
  if (questions.length == 1) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QuestionScreen(questionId: questions.first.question.id)),
    );
  }
  return StoryPager.open(
    context,
    StoryPager(
      count: questions.length,
      initial: start,
      title: 'PREGUNTAS DE LA SEMANA',
      page: (context, i) => _QuestionPage(questions[i]),
    ),
  );
}

class _QuestionPage extends StatelessWidget {
  const _QuestionPage(this.q);
  final QuestionView q;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2F3A33), Color(0xFF557564)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 90, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                q.question.body,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, height: 1.2, color: Colors.white),
              ),
              if (q.proposer != null) ...[
                const SizedBox(height: 8),
                Text('Propuesta por ${displayName(q.proposer!)}', style: mono(13, Colors.white70)),
              ],
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: [
                    for (final (a, person) in q.answers.take(6))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PersonAvatar(person, radius: 16),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${displayName(person)}  ',
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    TextSpan(text: a.body.isEmpty && a.mediaId != null ? '📷 Una foto' : a.body),
                                  ],
                                ),
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 17, color: Colors.white, height: 1.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (q.answers.isEmpty)
                      const Text('Nadie ha respondido todavía.', style: TextStyle(fontSize: 17, color: Colors.white70)),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF1C1C1A)),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => QuestionScreen(questionId: q.question.id)),
                ),
                child: Text(
                  q.answeredByMe
                      ? 'Ver todas las respuestas'
                      : (q.answers.isEmpty ? 'Responder' : 'Responder y ver todas'),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.history),
                label: const Text('Preguntas de semanas anteriores'),
                onPressed: () =>
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const PastQuestionsScreen())),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Cumpleaños

/// Cumpleaños cercanos (los próximos 7 días), pasando solos.
class BirthdayTile extends StatelessWidget {
  const BirthdayTile(this.items, {super.key});
  final List<CalendarItem> items;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Glass(
      color: p.glass,
      border: p.glassBorder,
      padding: EdgeInsets.zero,
      child: Cycler(
        onTap: (i) =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => PersonScreen(personId: items[i].birthdayOf!.id))),
        count: items.length,
        builder: (context, i) {
          final item = items[i];
          final person = item.birthdayOf!;
          final days = DateUtils.dateOnly(item.date).difference(DateUtils.dateOnly(DateTime.now())).inDays;
          final when = switch (days) {
            0 => 'Hoy',
            1 => 'Mañana',
            _ => 'En $days días',
          };
          return Padding(
            padding: EdgeInsets.fromLTRB(16, items.length > 1 ? 20 : 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: cardTag('CUMPLEAÑOS', p.glassTextSoft)),
                    Icon(PhosphorIconsRegular.cake, size: 20, color: p.glassText),
                  ],
                ),
                const Spacer(),
                PersonAvatar(person, radius: 22),
                const SizedBox(height: 8),
                Text(
                  item.turningAge == null ? displayName(person) : '${displayName(person)} cumple ${item.turningAge}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.2, color: p.glassText),
                ),
                const SizedBox(height: 2),
                Text('$when · ${fmtDayMonth(item.date)}', style: mono(12, p.glassTextSoft)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- Recordatorios

/// Lo que tienes en 2 días y has dicho «Voy», en pequeño (componente
/// «Evento» pequeño); si hay varios, pasan solos.
class ReminderTile extends StatelessWidget {
  const ReminderTile(this.plans, {super.key, required this.onOpen});
  final List<EventDetail> plans;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Glass(
      color: p.glass,
      border: p.glassBorder,
      padding: EdgeInsets.zero,
      child: Cycler(
        onTap: (i) => onOpen(plans[i].event.id),
        count: plans.length,
        builder: (context, i) {
          final e = plans[i].event;
          return Padding(
            padding: EdgeInsets.fromLTRB(16, plans.length > 1 ? 20 : 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                cardTag('TE ESPERAN', p.glassTextSoft),
                const Spacer(),
                Row(
                  children: [
                    Icon(PhosphorIconsRegular.check, size: 14, color: p.glassText),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(planWhen(e.startsAt, allDay: e.allDay), style: mono(13, p.glassText)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  e.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.2, color: p.glassText),
                ),
                if (e.location?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 4),
                  Text(e.location!, maxLines: 1, overflow: TextOverflow.ellipsis, style: mono(12, p.glassTextSoft)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Las dos filas de arriba de Inicio: los planes y, debajo, una tarjeta
/// por tipo de contenido. Las dos se desplazan de lado si no caben.
class HomeRows extends ConsumerWidget {
  const HomeRows({super.key, required this.plans, required this.reminders, required this.onOpenPlan});
  final List<EventDetail> plans;
  final List<EventDetail> reminders;
  final ValueChanged<String> onOpenPlan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider).value;
    final memory = ref.watch(memoryPickProvider).value;
    final questions = ref.watch(currentQuestionsProvider).value ?? const <QuestionView>[];
    final today = DateUtils.dateOnly(DateTime.now());
    final birthdays = [
      for (final c in home?.upcoming ?? const <CalendarItem>[])
        if (c.birthdayOf != null && DateUtils.dateOnly(c.date).difference(today).inDays <= 7) c,
    ];
    final width = MediaQuery.sizeOf(context).width.clamp(0, 600).toDouble();
    final full = width - 32;
    final tiles = <Widget>[
      if (reminders.isNotEmpty) ReminderTile(reminders, onOpen: onOpenPlan),
      if (birthdays.isNotEmpty) BirthdayTile(birthdays),
      if (memory != null && memory.items.isNotEmpty) MemoryTile(memory),
      if (questions.isNotEmpty) QuestionTile(questions),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (plans.isNotEmpty) ...[
          SideRow(
            itemWidth: plans.length == 1 ? full : full - 36,
            children: [for (final d in plans) EventCard(d, onTap: () => onOpenPlan(d.event.id))],
          ),
          const SizedBox(height: 20),
        ],
        if (tiles.isNotEmpty)
          SideRow(
            itemWidth: tiles.length == 1 ? full : (full - 16) / 2,
            height: MediaQuery.textScalerOf(context).scale(176),
            children: tiles,
          ),
      ],
    );
  }
}
