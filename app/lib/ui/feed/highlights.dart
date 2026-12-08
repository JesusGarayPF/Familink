import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../calendar/event_detail_screen.dart';
import '../common.dart';
import '../family/person_screen.dart';
import '../memories/photo_viewer.dart';
import '../theme.dart';

/// Como mucho, dos tarjetas a la vez: lo importante, sin abrumar.
const _maxCards = 2;

const _birthdayColor = Color(0xFFB0643F);

/// Una tarjeta posible de «Destacados». La clave sirve para quitarla (solo
/// en este dispositivo) sin que vuelva a salir.
typedef _Candidate = ({String key, IconData icon, String label, Color color, Widget child});

/// «Destacados» de Inicio: lo que pide atención ahora mismo. Por orden: un
/// plan al que no has contestado, un cumpleaños de esta semana, las fotos de
/// un día como hoy y el próximo plan al que vas. Cada tarjeta se puede
/// quitar con la ✕ (con «Deshacer»).
class Highlights extends ConsumerWidget {
  const Highlights(this.data, {super.key});
  final HomeData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dismissed = ref.watch(dismissedHighlightsProvider).value;
    if (dismissed == null) return const SizedBox.shrink();
    final session = ref.watch(sessionProvider).requireValue!;
    final onThisDay = ref.watch(onThisDayProvider).value ?? const <MediaFile>[];
    final today = DateUtils.dateOnly(DateTime.now());
    int daysTo(DateTime d) => DateUtils.dateOnly(d).difference(today).inDays;
    // Solo planes activos a los que me invitan.
    bool forMe(FamilyEvent? e) => e != null && e.cancelledAt == null && isInvited(e, session.person.id);

    final all = <_Candidate>[
      for (final c in data.upcoming)
        if (forMe(c.event) && !data.myResponses.containsKey(c.event!.id) && daysTo(c.date) <= 30)
          (
            key: 'plan:${c.event!.id}',
            icon: Icons.event_outlined,
            label: '¿Vas a ir?',
            color: Brand.slate,
            child: _PlanContent(c.event!, response: null),
          ),
      for (final c in data.upcoming)
        if (c.birthdayOf != null && daysTo(c.date) <= 7)
          (
            key: 'cumple:${c.birthdayOf!.id}:${c.date.year}',
            icon: Icons.cake_outlined,
            label: 'Cumpleaños',
            color: _birthdayColor,
            child: _BirthdayContent(c, isMe: c.birthdayOf!.id == session.person.id),
          ),
      if (onThisDay.isNotEmpty)
        (
          key: 'undia:${today.year}-${today.month}-${today.day}',
          icon: Icons.history,
          label: 'Un día como hoy',
          color: Brand.sage,
          child: _OnThisDayContent(onThisDay),
        ),
      for (final c in data.upcoming)
        if (forMe(c.event) &&
            const {'yes', 'maybe'}.contains(data.myResponses[c.event!.id]) &&
            daysTo(c.date) <= 7)
          (
            key: 'proximo:${c.event!.id}',
            icon: Icons.event_available_outlined,
            label: 'Tu próximo plan',
            color: Brand.slate,
            child: _PlanContent(c.event!, response: data.myResponses[c.event!.id]),
          ),
    ];
    final cards = all.where((c) => !dismissed.contains(c.key)).take(_maxCards).toList();
    if (cards.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Destacados'),
        for (final c in cards)
          _Frame(
            key: ValueKey(c.key),
            candidate: c,
            onClose: () async {
              final repo = ref.read(repoProvider);
              await repo.dismissHighlight(c.key);
              if (context.mounted) {
                showMessage(context, 'Quitado de Destacados', onUndo: () => repo.restoreHighlight(c.key));
              }
            },
          ),
      ],
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({super.key, required this.candidate, required this.onClose});
  final _Candidate candidate;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 4, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(candidate.icon, color: candidate.color, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    candidate.label,
                    style: t.labelLarge?.copyWith(color: candidate.color, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Quitar de Destacados',
                  icon: const Icon(Icons.close),
                  onPressed: onClose,
                ),
              ],
            ),
            Padding(padding: const EdgeInsets.only(right: 12), child: candidate.child),
          ],
        ),
      ),
    );
  }
}

String _whenText(FamilyEvent e) {
  final today = DateUtils.dateOnly(DateTime.now());
  final days = DateUtils.dateOnly(e.startsAt).difference(today).inDays;
  final day = switch (days) {
    0 => 'Hoy',
    1 => 'Mañana',
    _ => '${fmtWeekday(e.startsAt)} ${fmtDayMonth(e.startsAt)}',
  };
  return e.allDay ? day : '$day, a las ${fmtTime(e.startsAt)}';
}

/// Un plan: a qué hora y dónde, y para contestar sin entrar.
class _PlanContent extends ConsumerWidget {
  const _PlanContent(this.event, {required this.response});
  final FamilyEvent event;
  final String? response;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final session = ref.watch(sessionProvider).requireValue!;
    Future<void> answer(String value, String text) async {
      await ref.read(repoProvider).setAttendance(event.id, session.person.id, value);
      if (context.mounted) showMessage(context, 'Apuntado: $text');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: event.id))),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: t.titleLarge),
                const SizedBox(height: 4),
                Text(_whenText(event), style: t.bodyLarge),
                if (event.location?.isNotEmpty ?? false)
                  Text('📍 ${event.location}', style: t.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                if (response != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      response == 'yes' ? 'Has dicho que vas.' : 'Has dicho que quizá.',
                      style: t.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (response == null) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => answer('yes', 'vas'),
                icon: const Icon(Icons.check),
                label: const Text('Voy'),
              ),
              FilledButton.tonal(onPressed: () => answer('maybe', 'quizá'), child: const Text('Quizá')),
              OutlinedButton(onPressed: () => answer('no', 'no vas'), child: const Text('No voy')),
            ],
          ),
        ],
      ],
    );
  }
}

class _BirthdayContent extends StatelessWidget {
  const _BirthdayContent(this.item, {required this.isMe});
  final CalendarItem item;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final p = item.birthdayOf!;
    final days = DateUtils.dateOnly(item.date).difference(DateUtils.dateOnly(DateTime.now())).inDays;
    final when = switch (days) {
      0 => 'hoy',
      1 => 'mañana',
      _ => 'el ${fmtWeekday(item.date).toLowerCase()} ${fmtDayMonth(item.date)}',
    };
    final age = item.turningAge;
    final text = isMe
        ? (days == 0 ? '¡Feliz cumpleaños!' : 'Tu cumpleaños es $when')
        : '${displayName(p)} cumple${age != null && age > 0 ? ' $age años' : ' años'} $when';
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PersonScreen(personId: p.id))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            PersonAvatar(p, radius: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: t.titleMedium),
                  if (!isMe)
                    Text('Toca para ver su ficha y su lista de deseos',
                        style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fotos de un día como hoy de otros años.
class _OnThisDayContent extends StatelessWidget {
  const _OnThisDayContent(this.media);
  final List<MediaFile> media;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final oldest = media.map((m) => m.memoryDate.year).reduce((a, b) => a < b ? a : b);
    final years = now.year - oldest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          media.length == 1
              ? 'Una foto de un ${fmtDayMonth(now)} de hace ${years == 1 ? '1 año' : '$years años'}'
              : '${media.length} fotos de un ${fmtDayMonth(now)}, de otros años',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: media.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final ago = now.year - media[i].memoryDate.year;
              return GestureDetector(
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => PhotoViewer(media: media, initial: i))),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 110,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        MediaThumb(media[i]),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.center,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black87],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          bottom: 6,
                          child: Text(
                            ago == 1 ? 'Hace 1 año' : 'Hace $ago años',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
