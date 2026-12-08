import 'package:flutter/material.dart';

import '../../data/repository.dart';
import '../calendar/event_detail_screen.dart';
import '../capsules/capsules_tab.dart';
import '../common.dart';
import '../family/person_screen.dart';

const _eventGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF4A6785), Color(0xFF5A7898)],
);

const _birthdayGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFA0583F), Color(0xFFC07A57)],
);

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
                        Text(subtitle, style: const TextStyle(color: Color(0xF2FFFFFF), fontSize: 15)),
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
