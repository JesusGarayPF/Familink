import 'package:flutter/material.dart';

import '../../data/repository.dart';
import '../calendar/event_detail_screen.dart';
import '../capsules/capsules_tab.dart';
import '../common.dart';
import '../family/person_screen.dart';

const _eventGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF2E6B5E), Color(0xFF4F9A86)],
);

const _birthdayGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFE8618C), Color(0xFFF7A35C)],
);

/// Tarjeta grande de «Próximamente», en la franja horizontal de Inicio.
/// Las tarjetas de «Próximamente» crecen con el tamaño de letra.
double upcomingCardWidth(BuildContext context) => 150 + MediaQuery.textScalerOf(context).scale(70);
double upcomingCardHeight(BuildContext context) => 70 + MediaQuery.textScalerOf(context).scale(80);

class UpcomingCard extends StatelessWidget {
  const UpcomingCard(this.item, {super.key});
  final CalendarItem item;

  @override
  Widget build(BuildContext context) {
    final days = DateUtils.dateOnly(item.date).difference(DateUtils.dateOnly(DateTime.now())).inDays;
    final when = days == 0 ? 'Hoy' : (days == 1 ? 'Mañana' : 'En $days días');
    final e = item.event;
    return GestureDetector(
      onTap: () {
        if (e != null) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: e.id)));
        } else if (item.birthdayOf != null) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => PersonScreen(personId: item.birthdayOf!.id)));
        }
      },
      child: Container(
        width: upcomingCardWidth(context),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: item.isBirthday ? _birthdayGradient : _eventGradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                  child: Text(when, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
                const Spacer(),
                Icon(item.isBirthday ? Icons.cake : Icons.celebration, color: Colors.white, size: 28),
              ],
            ),
            const Spacer(),
            Text(item.title,
                maxLines: MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700, height: 1.2)),
            const SizedBox(height: 4),
            Text(
              item.isBirthday
                  ? 'Cumple ${item.turningAge} · ${fmtWeekday(item.date)}'
                  : '${fmtWeekday(item.date)}${e != null && !e.allDay ? ', ${fmtTime(e.startsAt)}' : ''}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un plan ya pasado, intercalado en el muro.
class EventFeedCard extends StatelessWidget {
  const EventFeedCard(this.entry, {super.key});
  final EventEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry.event;
    return _FeedBanner(
      gradient: _eventGradient,
      icon: Icons.celebration,
      title: e.title,
      subtitle: [
        fmtDay(e.startsAt),
        if (e.location?.isNotEmpty ?? false) e.location!,
        if (entry.going > 0) entry.going == 1 ? '1 persona fue' : '${entry.going} personas fueron',
      ].join(' · '),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: e.id))),
    );
  }
}

/// Un cumpleaños ya pasado, intercalado en el muro.
class BirthdayFeedCard extends StatelessWidget {
  const BirthdayFeedCard(this.entry, {super.key});
  final BirthdayEntry entry;

  @override
  Widget build(BuildContext context) {
    return _FeedBanner(
      gradient: _birthdayGradient,
      icon: Icons.cake,
      leading: PersonAvatar(entry.person, radius: 24),
      title: '${displayName(entry.person)} cumplió ${entry.age} años',
      subtitle: fmtDay(entry.date),
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => PersonScreen(personId: entry.person.id))),
    );
  }
}

/// Una cápsula del tiempo que se acaba de abrir.
class CapsuleFeedCard extends StatelessWidget {
  const CapsuleFeedCard(this.entry, {super.key});
  final CapsuleEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = entry.view;
    return _FeedBanner(
      gradient: capsuleGradient,
      icon: Icons.lock_open,
      leading: PersonAvatar(c.author, radius: 24),
      title: 'Se ha abierto una cápsula de ${displayName(c.author)}',
      subtitle: '«${c.capsule.title}» · escrita el ${fmtShort(c.capsule.createdAt)}',
      onTap: () => openCapsule(context, c.capsule.id),
    );
  }
}

class _FeedBanner extends StatelessWidget {
  const _FeedBanner({
    required this.gradient,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.leading,
  });
  final Gradient gradient;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Material(
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(gradient: gradient),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  leading ??
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                        child: Icon(icon, color: Colors.white),
                      ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white70),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
