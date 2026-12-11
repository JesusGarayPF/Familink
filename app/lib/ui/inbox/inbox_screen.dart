import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../calendar/event_detail_screen.dart';
import '../memories/album_screen.dart';
import '../memories/photo_viewer.dart';
import '../lists/list_screen.dart';
import '../question/question_screen.dart';
import '../capsules/capsules_tab.dart';
import '../common.dart';
import '../icons.dart';
import '../design.dart';
import '../../sync/role_guard.dart';
import '../family/admin_devices_screen.dart';
import '../family/person_screen.dart';
import '../tree/claim.dart';
import '../feed/post_detail_screen.dart';

/// Campana con el número de avisos sin leer.
class InboxButton extends ConsumerWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(activityProvider).value ?? const <ActivityItem>[];
    final seen = ref.watch(inboxSeenProvider).value;
    final read = ref.watch(readNoticesProvider).value ?? const <String>{};
    final unseen = items.where((a) => isUnread(a, seen, read)).length;
    return HeaderButton(
      tooltip: unseen > 0 ? 'Notificaciones, tienes avisos nuevos' : 'Notificaciones',
      icon: unseen > 0 ? Icons.notifications_active_outlined : Icons.notifications_none,
      count: unseen,
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InboxScreen())),
    );
  }
}

/// Notificaciones (Figma, «Wireframe · Notificaciones»): lo que han hecho
/// otros y te afecta, agrupado por Hoy · Ayer · Esta semana · Anteriores.
/// Las no leídas, con fondo ámbar suave y punto. Al abrir una, se marca
/// como leída; «Marcar como leídas» las marca todas.
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  void _open(ActivityItem a) {
    ref.read(repoProvider).markNoticeRead(a.key);
    final id = a.targetId;
    if (id == null) return;
    if (a.kind == ActivityKind.claim) {
      final c = (ref.read(pendingClaimsProvider).value ?? const []).where((c) => c.id == id).firstOrNull;
      if (c == null) {
        showMessage(context, 'Ya está resuelta');
      } else {
        decideClaim(context, ref, c);
      }
      return;
    }
    if (a.kind == ActivityKind.adminDevice) {
      final d = (ref.read(adminDevicesProvider).value ?? const []).where((d) => d.keyId == id).firstOrNull;
      if (d == null || d.status != DeviceStatus.pending) {
        showMessage(context, 'Ya está resuelto');
      } else {
        confirmDevice(context, ref, d);
      }
      return;
    }
    if (a.kind == ActivityKind.suggestion) {
      _openSuggestionTarget(id);
      return;
    }
    final page = switch (a.kind) {
      ActivityKind.post ||
      ActivityKind.comment ||
      ActivityKind.tagged ||
      ActivityKind.mention => PostDetailScreen(postId: id),
      ActivityKind.reaction => PostDetailScreen(postId: id),
      ActivityKind.joined || ActivityKind.birthday => PersonScreen(personId: id),
      ActivityKind.album => AlbumScreen(albumId: id),
      ActivityKind.list => ListScreen(listId: id),
      ActivityKind.question => QuestionScreen(questionId: id),
      ActivityKind.capsule => null,
      _ => EventDetailScreen(eventId: id),
    };
    if (page == null) {
      openCapsule(context, id);
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  /// 'media:<id>' abre la foto; 'person:<id>', la ficha.
  Future<void> _openSuggestionTarget(String target) async {
    final i = target.indexOf(':');
    final kind = target.substring(0, i), id = target.substring(i + 1);
    if (kind == 'person') {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => PersonScreen(personId: id)));
      return;
    }
    final m = await ref.read(repoProvider).mediaById(id);
    if (!mounted) return;
    if (m == null || m.deletedAt != null) {
      showMessage(context, 'Esa foto ya no está');
      return;
    }
    await Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoViewer(media: [m])));
  }

  static String _group(DateTime at) {
    final today = DateUtils.dateOnly(DateTime.now());
    final days = today.difference(DateUtils.dateOnly(at)).inDays;
    if (days <= 0) return 'HOY';
    if (days == 1) return 'AYER';
    if (days < 7) return 'ESTA SEMANA';
    return 'ANTERIORES';
  }

  /// «hace 2 h», «ayer, 20:15», «mar 8», «3 dic».
  static String _when(DateTime at) {
    final now = DateTime.now();
    final days = DateUtils.dateOnly(now).difference(DateUtils.dateOnly(at)).inDays;
    if (days <= 0) {
      final m = now.difference(at).inMinutes;
      if (m < 1) return 'ahora';
      if (m < 60) return 'hace $m min';
      return 'hace ${m ~/ 60} h';
    }
    if (days == 1) return 'ayer, ${fmtTime(at)}';
    if (days < 7) return '${fmtWeekday(at).substring(0, 3).toLowerCase()} ${at.day}';
    return '${at.day} ${fmtMonthShort(at).toLowerCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final seen = ref.watch(inboxSeenProvider).value;
    final read = ref.watch(readNoticesProvider).value ?? const <String>{};
    final items = ref.watch(activityProvider).value;
    final anyUnread = (items ?? const <ActivityItem>[]).any((a) => isUnread(a, seen, read));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          if (anyUnread)
            TextButton(
              onPressed: () => ref.read(repoProvider).markInboxSeen(),
              child: const Text('Marcar como leídas'),
            ),
        ],
      ),
      body: ref.watch(activityProvider).ui((items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.notifications_none,
            title: 'Todavía no hay notificaciones',
            message: 'Aquí verás cuando alguien reaccione o comente lo tuyo, se una a la familia o cree algo nuevo.',
          );
        }
        final rows = <Widget>[];
        String? last;
        for (final a in items) {
          final g = _group(a.at);
          if (g != last) {
            rows.add(
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Text(g, style: mono(12, k.textSoft, letterSpacing: 0.9)),
              ),
            );
            last = g;
          }
          rows.add(_Notice(a, unread: isUnread(a, seen, read), when: _when(a.at), onTap: () => _open(a)));
        }
        return ListView(padding: const EdgeInsets.only(bottom: 120), children: rows);
      }),
    );
  }
}

/// Un aviso: avatar con la insignia del tipo, texto y cuándo.
class _Notice extends StatelessWidget {
  const _Notice(this.a, {required this.unread, required this.when, required this.onTap});
  final ActivityItem a;
  final bool unread;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = Tokens.of(context);
    final (icon, color) = noticeBadge(a.kind);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Semantics(
        button: true,
        label: '${unread ? 'Sin leer. ' : ''}${displayName(a.who)} ${a.text}. $when',
        excludeSemantics: true,
        child: Material(
          color: unread ? k.amberSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        PersonAvatar(a.who, radius: 22),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2),
                            ),
                            child: Icon(icon, size: 12, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: displayName(a.who),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              TextSpan(text: ' ${a.text}'),
                            ],
                          ),
                          style: TextStyle(fontSize: 16, height: 1.3, color: k.text),
                        ),
                        if (a.detail != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            a.detail!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, color: k.textSoft),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(when, style: mono(12, k.textSoft)),
                      ],
                    ),
                  ),
                  if (unread)
                    Padding(
                      padding: const EdgeInsets.only(left: 8, top: 4),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: k.amber, shape: BoxShape.circle),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Insignia de cada tipo con el color de su función (Figma, «Insignia de
/// notificación»): eventos en azul, familia en salvia, reacciones y
/// comentarios en neutro.
(IconData, Color) noticeBadge(ActivityKind k) => switch (k) {
  ActivityKind.capsule => (PhosphorIconsRegular.hourglassSimple, const Color(0xFFB0707F)),
  ActivityKind.post ||
  ActivityKind.album ||
  ActivityKind.tagged => (PhosphorIconsRegular.images, const Color(0xFF8C6E5A)),
  ActivityKind.joined => (PhosphorIconsRegular.userPlus, const Color(0xFF557564)),
  ActivityKind.claim => (PhosphorIconsRegular.usersThree, const Color(0xFF557564)),
  ActivityKind.adminDevice => (PhosphorIconsRegular.usersThree, const Color(0xFF557564)),
  ActivityKind.suggestion => (Icons.lightbulb_outline, const Color(0xFF557564)),
  ActivityKind.list => (PhosphorIconsRegular.listChecks, const Color(0xFF4E8A8C)),
  ActivityKind.event ||
  ActivityKind.eventChanged ||
  ActivityKind.attendance => (PhosphorIconsRegular.calendarBlank, const Color(0xFF5B7A99)),
  ActivityKind.birthday => (PhosphorIconsRegular.cake, const Color(0xFF5B7A99)),
  ActivityKind.question => (PhosphorIconsRegular.question, const Color(0xFF8A78B5)),
  ActivityKind.reaction => (PhosphorIconsRegular.smiley, const Color(0xFF1C1C1A)),
  ActivityKind.comment || ActivityKind.mention => (PhosphorIconsRegular.chatCircle, const Color(0xFF1C1C1A)),
};
