import 'package:flutter/material.dart';

import '../../data/repository.dart';
import '../calendar/event_detail_screen.dart';
import '../capsules/capsules_tab.dart';
import '../common.dart';
import '../components.dart';
import '../design.dart';
import '../family/person_screen.dart';

/// Un plan ya pasado, intercalado en el muro.
class EventFeedCard extends StatelessWidget {
  const EventFeedCard(this.entry, {super.key});
  final EventEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry.event;
    return _FeedBanner(
      tag: 'PLAN',
      icon: Icons.celebration,
      title: e.title,
      subtitle: [
        planDay(e.startsAt),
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
      tag: 'CUMPLEAÑOS',
      icon: Icons.cake,
      leading: PersonAvatar(entry.person, radius: 24),
      title: '${displayName(entry.person)} cumplió ${entry.age} años',
      subtitle: planDay(entry.date),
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
      tag: 'CÁPSULA',
      icon: Icons.lock_open,
      leading: PersonAvatar(c.author, radius: 24),
      title: 'Se ha abierto una cápsula de ${displayName(c.author)}',
      subtitle: '«${c.capsule.title}» · escrita el ${fmtShort(c.capsule.createdAt)}',
      onTap: () => openCapsule(context, c.capsule.id),
    );
  }
}

/// Aviso intercalado en el muro, con el aspecto de las tarjetas del diseño:
/// blanca, etiqueta en Geist Mono («PLAN», «CUMPLEAÑOS»…) y título.
class _FeedBanner extends StatelessWidget {
  const _FeedBanner({
    required this.tag,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.leading,
  });
  final String tag;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final k = Tokens.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Material(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                leading ??
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: k.surface, shape: BoxShape.circle),
                      child: Icon(icon, color: k.text),
                    ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tag, style: mono(11, k.textSoft, weight: FontWeight.w500, letterSpacing: 0.88)),
                      const SizedBox(height: 4),
                      Text(title, style: TextStyle(color: p.cardText, fontSize: 18, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: mono(13, k.textSoft)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: k.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
