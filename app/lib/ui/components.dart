// Componentes de Figma («Componentes») que se usan en varias pantallas:
// Historia y Evento (con sus variantes), y la hoja para votar la fecha.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../data/repository.dart';
import 'common.dart';
import 'design.dart';
import 'icons.dart';

// ---------------------------------------------------------------- Fechas

/// Fecha de un plan como en el diseño: «Hoy», «Mañana», día y número si es
/// en los próximos 6 días («Jue 24») y, si no, la fecha completa
/// («Jue 24 dic», con el año si no es este).
String planDay(DateTime d) {
  final today = DateUtils.dateOnly(DateTime.now());
  final days = DateUtils.dateOnly(d).difference(today).inDays;
  final weekday = fmtWeekday(d).substring(0, 3);
  if (days == 0) return 'Hoy';
  if (days == 1) return 'Mañana';
  if (days > 1 && days <= 6) return '$weekday ${d.day}';
  final month = fmtMonthShort(d).toLowerCase();
  return d.year == today.year ? '$weekday ${d.day} $month' : '$weekday ${d.day} $month ${d.year}';
}

/// «Jue 24 dic · 21:00» (sin hora si es todo el día).
String planWhen(DateTime d, {required bool allDay}) => allDay ? planDay(d) : '${planDay(d)} · ${fmtTime(d)}';

// ---------------------------------------------------------------- Historia

/// Estados del componente «Historia».
enum StoryState {
  /// Mía, sin nada: tarjeta blanca con «+».
  mineEmpty,

  /// Mía, con algo: la miniatura y un «+» pequeño para añadir más.
  mine,

  /// Mía, subiéndose: velo oscuro con un círculo de progreso.
  uploading,

  /// Mía, falló la subida: velo oscuro, icono de reintentar y «Reintentar» en rojo.
  error,

  /// De otra persona, sin ver: anillo ámbar de 2,5 px y nombre en Medium.
  fresh,

  /// De otra persona, ya vista: borde gris de 2 px y nombre en gris.
  seen,
}

/// Tarjeta de 60 × 78 de la fila de historias. La miniatura muestra el
/// contenido, no la cara de la persona.
class StoryTile extends StatelessWidget {
  const StoryTile({super.key, required this.state, required this.label, required this.onTap, this.thumb, this.onAdd});
  final StoryState state;
  final String label;
  final Widget? thumb;
  final VoidCallback onTap;

  /// El «+» pequeño de la tuya, para subir algo nuevo.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final k = Tokens.of(context);
    final mine = const {StoryState.mineEmpty, StoryState.mine, StoryState.uploading, StoryState.error}.contains(state);
    final veiled = state == StoryState.uploading || state == StoryState.error;
    final text = switch (state) {
      StoryState.uploading => 'Subiendo…',
      StoryState.error => 'Reintentar',
      _ => label,
    };
    final labelColor = switch (state) {
      StoryState.error => k.error,
      StoryState.uploading || StoryState.seen => p.onBackdrop == Colors.white ? Colors.white70 : k.textSoft,
      _ => p.onBackdrop,
    };
    final border = switch (state) {
      StoryState.fresh => Border.all(color: k.amber, width: 2.5),
      StoryState.seen => Border.all(color: k.storyBorder, width: 2),
      _ => null,
    };
    final semantic = switch (state) {
      StoryState.mineEmpty => 'Tu historia: subir algo',
      StoryState.mine => 'Tu historia',
      StoryState.uploading => 'Tu historia: subiendo',
      StoryState.error => 'Tu historia: no se pudo subir. Tocar para reintentar',
      StoryState.fresh => '$label, historia nueva',
      StoryState.seen => '$label, historia ya vista',
    };

    return Semantics(
      button: true,
      label: semantic,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 70,
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 60,
                    height: 78,
                    decoration: BoxDecoration(
                      color: state == StoryState.mineEmpty ? k.storyEmpty : null,
                      borderRadius: BorderRadius.circular(30),
                      border: border,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(border == null ? 30 : 28),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (state == StoryState.mineEmpty)
                            const Icon(PhosphorIconsRegular.plus, size: 24, color: Color(0xFF1C1C1A))
                          else if (thumb != null)
                            thumb!,
                          if (veiled) const ColoredBox(color: Color(0x73000000)),
                          if (state == StoryState.uploading)
                            const Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                              ),
                            ),
                          if (state == StoryState.error)
                            const Center(child: Icon(PhosphorIconsBold.arrowClockwise, size: 24, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                  if (state == StoryState.mine && onAdd != null)
                    Positioned(
                      left: 18,
                      top: 52,
                      child: GestureDetector(
                        onTap: onAdd,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: k.page, width: 2),
                          ),
                          child: const Icon(PhosphorIconsRegular.plus, size: 14, color: Color(0xFF1C1C1A)),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                mine && state != StoryState.uploading && state != StoryState.error ? 'Tu historia' : text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: labelColor,
                  fontWeight: state == StoryState.fresh ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Evento

/// Cuánto tiempo se enseña un cambio (lo de antes tachado) tras hacerlo.
const changeShownFor = Duration(days: 14);

/// Tarjeta de evento (componente «Evento»). Variantes:
/// - fecha fija o por votar («● Fecha por decidir», «Votar fecha»);
/// - sin aviso, modificado («HA CAMBIADO», lo nuevo y detrás lo de antes tachado) o
///   cancelado («CANCELADO», tachado, nota de quien lo cancela y sin RSVP);
/// - grande o pequeña (solo recordatorio de «Voy» los 2 días previos).
/// Se usa en Inicio (sobre el fondo, en cristal) y en Calendario.
class EventCard extends ConsumerWidget {
  const EventCard(this.detail, {super.key, this.small = false, this.onTap, this.onBackdrop = true});
  final EventDetail detail;
  final bool small;
  final VoidCallback? onTap;

  /// En Inicio va en cristal sobre el fondo; en otras pantallas, en blanco.
  final bool onBackdrop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final k = Tokens.of(context);
    final e = detail.event;
    final session = ref.watch(sessionProvider).requireValue!;
    final people = ref.watch(personsProvider).value ?? const <PersonView>[];
    final byId = {for (final v in people) v.person.id: v.person};
    final organizer = people.where((v) => v.membership.id == e.createdByMembershipId).firstOrNull?.person;
    final color = onBackdrop ? p.glass : k.elevated;
    final border = onBackdrop ? p.glassBorder : null;
    final text = onBackdrop ? p.glassText : k.text;
    final soft = onBackdrop ? p.glassTextSoft : k.textSoft;

    if (small) {
      return Glass(
        color: color,
        border: border,
        radius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(PhosphorIconsRegular.check, size: 14, color: text),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(planWhen(e.startsAt, allDay: e.allDay), style: mono(13, text)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              e.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: text),
            ),
          ],
        ),
      );
    }

    final cancelled = e.cancelledAt != null;
    final voting = e.dateOpen && !cancelled;
    final ended = !cancelled && planEnded(e);
    final recent = e.updatedAt != null && DateTime.now().difference(e.updatedAt!) < changeShownFor;
    final newDate = !cancelled && !voting && recent && e.previousStartsAt != null && e.previousStartsAt != e.startsAt;
    final newPlace = !cancelled && recent && e.previousLocation != null && e.previousLocation != (e.location ?? '');
    final struck = TextDecoration.lineThrough;
    final title = TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.24,
      height: 1.15,
      color: cancelled ? k.textSoft : text,
      decoration: cancelled ? struck : null,
    );

    Widget place() {
      final now = e.location ?? '';
      if (now.isEmpty && !newPlace) return const SizedBox.shrink();
      return Row(
        children: [
          Icon(PhosphorIconsRegular.mapPin, size: 16, color: soft),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              now.isEmpty ? 'Sin sitio' : now,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: newPlace ? mono(13, text, weight: FontWeight.w500) : mono(13, soft),
            ),
          ),
          if (newPlace && e.previousLocation!.isNotEmpty) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                e.previousLocation!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mono(13, k.textMuted).copyWith(decoration: struck),
              ),
            ),
          ],
        ],
      );
    }

    final going = [
      for (final r in detail.responses.entries)
        if (r.value == 'yes' && byId[r.key] != null) byId[r.key]!,
    ];
    final maybe = detail.responses.values.where((r) => r == 'maybe').length;
    final voters = {for (final o in detail.dateOptions) ...o.voters};

    return Glass(
      color: color,
      border: border,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Encabezado: fecha, título y sitio.
          if (cancelled) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: k.chip, borderRadius: BorderRadius.circular(12)),
                child: Text('CANCELADO', style: mono(11, k.onChip, weight: FontWeight.w500, letterSpacing: 0.44)),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              planWhen(e.startsAt, allDay: e.allDay),
              style: mono(13, k.textMuted).copyWith(decoration: struck),
            ),
            const SizedBox(height: 6),
            Text(e.title, style: title),
          ] else if (voting) ...[
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '● Fecha por decidir ',
                    style: mono(13, k.voting, weight: FontWeight.w500),
                  ),
                  TextSpan(
                    text:
                        '· ${detail.dateOptions.length} ${detail.dateOptions.length == 1 ? 'fecha posible' : 'fechas posibles'}',
                    style: mono(13, soft),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(e.title, style: title),
            const SizedBox(height: 4),
            place(),
          ] else if (newDate || newPlace) ...[
            // «Ha cambiado» (Figma, Evento · Modificado): lo nuevo primero y,
            // detrás, lo de antes tachado; la fecha y el sitio por separado.
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: k.amberSoft, borderRadius: BorderRadius.circular(999)),
                child: Text(
                  '● HA CAMBIADO',
                  style: mono(10, k.onAmberSoft, weight: FontWeight.w500, letterSpacing: 0.4),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  planWhen(e.startsAt, allDay: e.allDay),
                  style: newDate ? mono(13, text, weight: FontWeight.w500) : mono(13, text),
                ),
                if (newDate)
                  Text(
                    planWhen(e.previousStartsAt!, allDay: e.allDay),
                    style: mono(13, k.textMuted).copyWith(decoration: struck),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(e.title, style: title),
            const SizedBox(height: 4),
            place(),
          ] else ...[
            Text(planWhen(e.startsAt, allDay: e.allDay), style: mono(13, text)),
            const SizedBox(height: 4),
            Text(e.title, style: title),
            const SizedBox(height: 4),
            place(),
          ],
          if (!cancelled && organizer != null) ...[
            const SizedBox(height: 8),
            Text('Organiza ${displayName(organizer)}', style: mono(13, soft)),
          ],
          // Cancelado: la nota de quien lo cancela, sin respuestas.
          if (cancelled) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: k.note, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    organizer == null ? 'Quien lo organiza' : displayName(organizer),
                    style: mono(13, k.text, weight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    (e.cancelNote ?? '').isEmpty ? 'Este plan se ha cancelado.' : e.cancelNote!,
                    style: TextStyle(fontSize: 15, color: k.text),
                  ),
                ],
              ),
            ),
          ] else if (voting) ...[
            const SizedBox(height: 16),
            if (voters.isNotEmpty) ...[
              Row(
                children: [
                  AvatarStack([
                    for (final id in voters)
                      if (byId[id] != null) byId[id]!,
                  ]),
                  const SizedBox(width: 10),
                  Text(voters.length == 1 ? '1 ha votado' : '${voters.length} han votado', style: mono(13, soft)),
                ],
              ),
              const SizedBox(height: 4),
            ],
            SizedBox(
              height: 48,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: k.primaryButton,
                  foregroundColor: k.onPrimaryButton,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(fontFamily: sansFamily, fontSize: 16, fontWeight: FontWeight.w500),
                ),
                onPressed: () => showDateVote(context, ref, detail),
                child: Text(
                  detail.dateOptions.any((o) => o.voters.contains(session.person.id))
                      ? 'Cambiar mi voto'
                      : 'Votar fecha',
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 16),
            if (going.isNotEmpty || maybe > 0) ...[
              Row(
                children: [
                  AvatarStack(going),
                  if (going.isNotEmpty) const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      [if (going.isNotEmpty) '${going.length} van', if (maybe > 0) '$maybe quizá'].join(' · '),
                      style: mono(13, soft),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            if (ended)
              // Ya pasó: no se puede responder ni cambiar la respuesta.
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(switch (detail.responses[session.person.id]) {
                  'yes' => 'Este plan ya ha terminado · Fuiste',
                  'maybe' => 'Este plan ya ha terminado · Dijiste «Quizá»',
                  'no' => 'Este plan ya ha terminado · No fuiste',
                  _ => 'Este plan ya ha terminado',
                }, style: TextStyle(fontSize: 15, color: soft)),
              )
            else
              RsvpSelector(
                value: detail.responses[session.person.id],
                onChanged: (v) async {
                  final repo = ref.read(repoProvider);
                  final before = detail.responses[session.person.id];
                  // Al contestar desde «Pendiente de tu respuesta» la tarjeta se
                  // va: se confirma (antes, mientras sigue en pantalla) y se
                  // puede deshacer.
                  showMessage(
                    context,
                    'Respuesta enviada',
                    onUndo: () => repo.undoAttendance(e.id, session.person.id, before),
                  );
                  await repo.setAttendance(e.id, session.person.id, v);
                },
              ),
          ],
        ],
      ),
    );
  }
}

/// Hoja para votar la fecha de un plan: cada fecha posible con quién la ha
/// votado. Se pueden marcar varias. Quien organiza (o quien administra)
/// puede elegir la definitiva.
Future<void> showDateVote(BuildContext context, WidgetRef ref, EventDetail detail) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _DateVoteSheet(detail.event.id),
  );
}

class _DateVoteSheet extends ConsumerWidget {
  const _DateVoteSheet(this.eventId);
  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = Tokens.of(context);
    final session = ref.watch(sessionProvider).requireValue!;
    final people = {for (final v in ref.watch(personsProvider).value ?? const <PersonView>[]) v.person.id: v.person};
    final detail = ref.watch(eventProvider(eventId)).value;
    if (detail == null) return const SizedBox(height: 200);
    final e = detail.event;
    final canChoose = e.createdByMembershipId == session.membership.id || session.isAdmin;
    final most = detail.dateOptions.fold<int>(0, (m, o) => o.voters.length > m ? o.voters.length : m);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('¿Qué fechas te vienen bien?', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(e.title, style: mono(13, k.textSoft)),
            const SizedBox(height: 4),
            Text('Puedes marcar varias.', style: TextStyle(fontSize: 15, color: k.textSoft)),
            const SizedBox(height: 12),
            if (!e.dateOpen)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Ya se ha elegido la fecha: ${planWhen(e.startsAt, allDay: e.allDay)}.',
                  style: TextStyle(fontSize: 16, color: k.text),
                ),
              )
            else
              for (final o in detail.dateOptions)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: k.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: o.voters.length == most && most > 0 ? Border.all(color: k.amber, width: 1.5) : null,
                  ),
                  child: Column(
                    children: [
                      CheckboxListTile(
                        value: o.voters.contains(session.person.id),
                        onChanged: (on) => ref.read(repoProvider).voteDate(o.option.id, session.person.id, on ?? false),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        title: Text(
                          planWhen(o.option.startsAt, allDay: e.allDay),
                          style: mono(15, k.text, weight: FontWeight.w500),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              AvatarStack([
                                for (final id in o.voters)
                                  if (people[id] != null) people[id]!,
                              ]),
                              if (o.voters.isNotEmpty) const SizedBox(width: 8),
                              Text(
                                o.voters.isEmpty ? 'Nadie todavía' : '${o.voters.length}',
                                style: mono(13, k.textSoft),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (canChoose)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                            child: TextButton(
                              onPressed: () async {
                                final ok = await confirmAction(
                                  context,
                                  title: '¿Elegir esta fecha?',
                                  message:
                                      '${planWhen(o.option.startsAt, allDay: e.allDay)}. '
                                      'Se cierra la votación y el plan queda con esta fecha.',
                                  action: 'Elegirla',
                                );
                                if (!ok) return;
                                await ref.read(repoProvider).chooseDate(session, e.id, o.option.id);
                                if (context.mounted) Navigator.pop(context);
                              },
                              child: const Text('Elegir esta fecha'),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
