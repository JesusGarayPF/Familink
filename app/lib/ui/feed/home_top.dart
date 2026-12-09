// Zona de arriba de Inicio, según el diseño de Figma («Zona destacada»):
// cabecera, historias, el próximo plan y, en dos columnas, un recuerdo de
// un día como hoy y la pregunta de la semana.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../icons.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../calendar/event_detail_screen.dart';
import '../chat/chats_screen.dart';
import '../common.dart';
import '../design.dart';
import '../inbox/inbox_screen.dart';
import '../memories/photo_viewer.dart';
import '../question/question_screen.dart';

/// «Familink» y, a la derecha, el chat y la campana de novedades.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final family = ref.watch(sessionProvider).requireValue!.family.name;
    final unreadChats = (ref.watch(chatsProvider).value ?? const <ChatSummary>[]).fold<int>(0, (n, c) => n + c.unread);
    final items = ref.watch(activityProvider).value ?? const <ActivityItem>[];
    final seen = ref.watch(inboxSeenProvider).value;
    final unseen = seen == null ? 0 : items.where((a) => a.at.isAfter(seen)).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              label: 'Familink, familia $family',
              excludeSemantics: true,
              child: Text('Familink',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: p.onBackdrop)),
            ),
          ),
          RoundHeaderButton(
            icon: PhosphorIconsRegular.chatCircleDots,
            tooltip: unreadChats > 0 ? 'Chat, tienes mensajes sin leer' : 'Chat',
            alert: unreadChats > 0,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatsScreen())),
          ),
          const SizedBox(width: 4),
          RoundHeaderButton(
            icon: PhosphorIconsRegular.bell,
            tooltip: unseen > 0 ? 'Notificaciones, tienes avisos nuevos' : 'Notificaciones',
            alert: unseen > 0,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InboxScreen())),
          ),
        ],
      ),
    );
  }
}

/// «Jue 24 dic · 21:00».
String planDate(FamilyEvent e) {
  final today = DateUtils.dateOnly(DateTime.now());
  final days = DateUtils.dateOnly(e.startsAt).difference(today).inDays;
  final day = switch (days) {
    0 => 'Hoy',
    1 => 'Mañana',
    _ => '${fmtWeekday(e.startsAt).substring(0, 3)} ${e.startsAt.day} ${fmtMonthShort(e.startsAt).toLowerCase()}',
  };
  return e.allDay ? day : '$day · ${fmtTime(e.startsAt)}';
}

/// El plan más cercano al que estoy invitado (en los próximos 45 días).
FamilyEvent? nextPlan(HomeData data, String personId) {
  for (final c in data.upcoming) {
    final e = c.event;
    if (e != null && isInvited(e, personId)) return e;
  }
  return null;
}

/// Tarjeta de cristal del próximo plan (componente «Evento»): fecha, título,
/// quién lo organiza, quién va y Voy / Quizá / No voy. Si se ha cancelado,
/// sale tachado con la etiqueta «CANCELADO» y sin respuesta; si se ha
/// cambiado hace poco, lleva la etiqueta ámbar «CAMBIADO».
class PlanCard extends ConsumerWidget {
  const PlanCard(this.event, {super.key});
  final FamilyEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider).requireValue!;
    final people = ref.watch(personsProvider).value ?? const <PersonView>[];
    final responses = ref.watch(eventProvider(event.id)).value?.responses ?? const <String, String>{};
    final byId = {for (final v in people) v.person.id: v.person};
    final organizer = people.where((v) => v.membership.id == event.createdByMembershipId).firstOrNull?.person;
    final going = [for (final e in responses.entries) if (e.value == 'yes' && byId[e.key] != null) byId[e.key]!];
    final maybe = responses.values.where((r) => r == 'maybe').length;
    final cancelled = event.cancelledAt != null;
    final changed = !cancelled &&
        event.updatedAt != null &&
        DateTime.now().difference(event.updatedAt!) < const Duration(days: 7);
    final soft = mono(13, p.glassTextSoft);

    Widget tag(String text, Color bg, Color fg) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
          child: Text(text, style: mono(11, fg, weight: FontWeight.w500, letterSpacing: 0.88)),
        );

    return Glass(
      color: p.glass,
      border: p.glassBorder,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: event.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(planDate(event),
                    style: mono(13, p.glassText).copyWith(
                        decoration: cancelled ? TextDecoration.lineThrough : null)),
              ),
              if (cancelled) tag('CANCELADO', const Color(0xFFFBE3E1), const Color(0xFFB3261E)),
              if (changed) tag('CAMBIADO', RoundHeaderButton.amber, Colors.white),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            event.title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.24,
              height: 1.15,
              color: p.glassText,
              decoration: cancelled ? TextDecoration.lineThrough : null,
            ),
          ),
          if (organizer != null) ...[
            const SizedBox(height: 4),
            Text('Organiza ${displayName(organizer)}', style: soft),
          ],
          if (cancelled && (event.notes ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(event.notes!, style: TextStyle(fontSize: 15, color: p.glassText), maxLines: 3, overflow: TextOverflow.ellipsis),
          ],
          if (!cancelled) ...[
            if (going.isNotEmpty || maybe > 0) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  AvatarStack(going),
                  if (going.isNotEmpty) const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      [if (going.isNotEmpty) '${going.length} van', if (maybe > 0) '$maybe quizá'].join(' · '),
                      style: soft,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            RsvpSelector(
              value: responses[session.person.id],
              onChanged: (v) => ref.read(repoProvider).setAttendance(event.id, session.person.id, v),
            ),
          ],
        ],
      ),
    );
  }
}

/// Cumpleaños cercano, en el mismo cristal que los planes.
class BirthdayGlassCard extends StatelessWidget {
  const BirthdayGlassCard(this.item, {super.key});
  final CalendarItem item;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final person = item.birthdayOf!;
    final days = DateUtils.dateOnly(item.date).difference(DateUtils.dateOnly(DateTime.now())).inDays;
    final when = switch (days) { 0 => 'Hoy', 1 => 'Mañana', _ => 'En $days días' };
    return Glass(
      color: p.glass,
      border: p.glassBorder,
      child: Row(
        children: [
          PersonAvatar(person, radius: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$when · ${fmtDayMonth(item.date)}', style: mono(13, p.glassText)),
                const SizedBox(height: 4),
                Text(
                  item.turningAge == null
                      ? 'Cumpleaños de ${displayName(person)}'
                      : '${displayName(person)} cumple ${item.turningAge}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: p.glassText),
                ),
              ],
            ),
          ),
          Icon(PhosphorIconsRegular.cake, size: 28, color: p.glassText),
        ],
      ),
    );
  }
}

/// «Recuerdo»: una foto de un día como hoy de otro año.
class MemoryTile extends StatelessWidget {
  const MemoryTile(this.media, {super.key});
  final List<MediaFile> media;

  @override
  Widget build(BuildContext context) {
    final first = media.first;
    final years = DateTime.now().year - first.memoryDate.year;
    final title = years <= 0 ? 'Un día como hoy' : (years == 1 ? 'Hace 1 año' : 'Hace $years años');
    return Semantics(
      button: true,
      label: '$title. Ver ${media.length == 1 ? 'la foto' : 'las ${media.length} fotos'}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoViewer(media: media))),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0x47FFFFFF)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MediaThumb(first),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xA6000000)],
                    stops: [0.35, 1],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(
                      '${fmtDayMonth(first.memoryDate)} de ${first.memoryDate.year}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: mono(13, Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Pregunta» de la semana, en cristal.
class QuestionTile extends StatelessWidget {
  const QuestionTile(this.q, {super.key});
  final QuestionView q;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final n = q.answers.length;
    return Glass(
      color: p.questionGlass,
      border: p.glassBorder,
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuestionScreen(questionId: q.question.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('PREGUNTA', style: mono(11, p.glassTextSoft, weight: FontWeight.w500, letterSpacing: 0.88)),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              q.question.body,
              overflow: TextOverflow.fade,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.18, color: p.glassText),
            ),
          ),
          const SizedBox(height: 8),
          if (n > 0) ...[AvatarStack([for (final (_, person) in q.answers) person], max: 3), const SizedBox(height: 6)],
          // Geist Mono no trae la flecha: va como icono.
          Row(
            children: [
              Flexible(
                child: Text(
                  n == 0 ? (q.answeredByMe ? 'Ya has respondido' : 'Sé el primero') : '$n ${n == 1 ? 'respuesta' : 'respuestas'}',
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
  }
}

/// Toda la zona de arriba: plan (o cumpleaños) y, debajo, recuerdo y pregunta.
class HomeHighlights extends ConsumerWidget {
  const HomeHighlights(this.data, {super.key});
  final HomeData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(sessionProvider).requireValue!.person.id;
    final memory = ref.watch(onThisDayProvider).value ?? const <MediaFile>[];
    final question = ref.watch(currentQuestionProvider).value;
    final plan = nextPlan(data, me);
    final today = DateUtils.dateOnly(DateTime.now());
    final birthday = data.upcoming
        .where((c) => c.birthdayOf != null && DateUtils.dateOnly(c.date).difference(today).inDays <= 7)
        .firstOrNull;
    final tiles = [
      if (memory.isNotEmpty) MemoryTile(memory),
      if (question != null) QuestionTile(question),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (plan != null) ...[PlanCard(plan), const SizedBox(height: 20)],
          if (birthday != null) ...[BirthdayGlassCard(birthday), const SizedBox(height: 20)],
          if (tiles.isNotEmpty)
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(176),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, tile) in tiles.indexed) ...[
                    if (i > 0) const SizedBox(width: 16),
                    Expanded(child: tile),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
