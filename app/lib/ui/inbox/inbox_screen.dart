import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../calendar/event_detail_screen.dart';
import '../common.dart';
import '../family/person_screen.dart';
import '../feed/post_detail_screen.dart';

/// Campana con el número de novedades sin mirar.
class InboxButton extends ConsumerWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(activityProvider).value ?? const <ActivityItem>[];
    final seen = ref.watch(inboxSeenProvider).value;
    final unseen = seen == null ? 0 : items.where((a) => a.at.isAfter(seen)).length;
    return HeaderButton(
      tooltip: 'Novedades',
      icon: unseen > 0 ? Icons.notifications_active_outlined : Icons.notifications_none,
      count: unseen,
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InboxScreen())),
    );
  }
}

/// Novedades del último mes: lo que han hecho otros y te afecta. Es lo
/// mismo que llega como aviso, pero aquí se puede repasar con calma (y en
/// el ordenador, donde los avisos del sistema pasan más desapercibidos).
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  DateTime? _seenBefore;

  @override
  void initState() {
    super.initState();
    // Se recuerda qué era nuevo al entrar, para resaltarlo, y se marca
    // todo como visto.
    _seenBefore = ref.read(inboxSeenProvider).value;
    ref.read(repoProvider).markInboxSeen();
  }

  void _open(ActivityItem a) {
    final id = a.targetId;
    if (id == null) return;
    final page = switch (a.kind) {
      ActivityKind.post || ActivityKind.comment || ActivityKind.tagged || ActivityKind.mention =>
        PostDetailScreen(postId: id),
      ActivityKind.joined => PersonScreen(personId: id),
      _ => EventDetailScreen(eventId: id),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Novedades')),
      body: ref.watch(activityProvider).ui((items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.notifications_none,
            title: 'Nada nuevo',
            message: 'Aquí verás cuando alguien comente lo tuyo, proponga un plan o se apunte a los tuyos.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
          itemBuilder: (context, i) {
            final a = items[i];
            final fresh = _seenBefore != null && a.at.isAfter(_seenBefore!);
            return ListTile(
              tileColor: fresh ? scheme.primaryContainer.withValues(alpha: 0.35) : null,
              leading: Badge(
                backgroundColor: scheme.surface,
                offset: const Offset(4, 4),
                alignment: Alignment.bottomRight,
                label: Icon(_icon(a.kind), size: 14, color: scheme.primary),
                child: PersonAvatar(a.who),
              ),
              title: Text.rich(TextSpan(children: [
                TextSpan(text: displayName(a.who), style: const TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: ' ${a.text}'),
              ])),
              subtitle: Text(
                [if (a.detail != null) a.detail!, fmtRelative(a.at)].join('\n'),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => _open(a),
            );
          },
        );
      }),
    );
  }

  static IconData _icon(ActivityKind k) => switch (k) {
        ActivityKind.post => Icons.photo,
        ActivityKind.comment => Icons.chat_bubble,
        ActivityKind.event => Icons.event,
        ActivityKind.eventChanged => Icons.edit_calendar,
        ActivityKind.attendance => Icons.how_to_reg,
        ActivityKind.joined => Icons.waving_hand_outlined,
        ActivityKind.tagged => Icons.sell_outlined,
        ActivityKind.mention => Icons.alternate_email,
      };
}
