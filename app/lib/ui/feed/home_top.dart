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
import 'home_cards.dart';
import '../design.dart';
import '../inbox/inbox_screen.dart';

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

/// Planes próximos a los que estoy invitado (en los próximos 45 días).
List<FamilyEvent> nextPlans(HomeData data, String personId) => [
      for (final c in data.upcoming)
        if (c.event != null && isInvited(c.event!, personId)) c.event!,
    ];


/// Toda la zona de arriba: la fila de planes y la de tarjetas por tipo.
class HomeHighlights extends ConsumerWidget {
  const HomeHighlights(this.data, {super.key});
  final HomeData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(sessionProvider).requireValue!.person.id;
    // Los 3 primeros planes con sus respuestas: lo que tienes en 2 días y
    // has dicho «Voy» va en pequeño; el primero de los demás, en grande.
    final details = [
      for (final e in nextPlans(data, me).take(6)) ref.watch(eventProvider(e.id)).value,
    ].nonNulls.toList();
    final now = DateTime.now();
    bool soon(EventDetail d) =>
        d.event.cancelledAt == null &&
        !d.event.dateOpen &&
        d.responses[me] == 'yes' &&
        DateUtils.dateOnly(d.event.startsAt).difference(DateUtils.dateOnly(now)).inDays <= 2;
    final reminders = details.where(soon).take(2).toList();
    final plans = details.where((d) => !reminders.contains(d)).take(4).toList();
    void openPlan(String id) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: id)));
    return HomeRows(plans: plans, reminders: reminders, onOpenPlan: openPlan);
  }
}
