import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../data/repository.dart';
import '../sync/sync_store.dart';
import 'common.dart';

/// Compartir fuera de la app (WhatsApp, correo…): solo sale texto y un
/// enlace a la página de Familink, nunca las fotos. Quien tiene la app la
/// abre; quien no, ve cómo instalarla y pide una invitación.
Future<void> shareOutside(BuildContext context, WidgetRef ref, String text) async {
  final relay = await ref.read(syncStoreProvider).relayUrl() ?? defaultRelayUrl;
  final box = context.mounted ? context.findRenderObject() as RenderBox? : null;
  await SharePlus.instance.share(ShareParams(
    text: '$text\n\nLo tienes en Familink, la app de nuestra familia: $relay/',
    sharePositionOrigin: box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size,
  ));
}

/// Texto de una publicación para compartir fuera.
String postShareText(PostView view) {
  final who = displayName(view.author);
  final photos = view.media.length;
  final what = photos == 0
      ? 'ha escrito en Familink'
      : (photos == 1 ? 'ha subido una foto a Familink' : 'ha subido $photos fotos a Familink');
  final body = view.post.body.trim();
  final quote = body.isEmpty ? '' : '\n«${body.length > 200 ? '${body.substring(0, 200)}…' : body}»';
  return '$who $what$quote';
}

/// Texto de un plan para compartir fuera (p. ej. por WhatsApp).
String eventShareText(FamilyEvent e) {
  final when = e.allDay ? fmtDay(e.startsAt) : '${fmtDay(e.startsAt)}, a las ${fmtTime(e.startsAt)}';
  final b = StringBuffer('🗓️ ${e.title}\n${fmtWeekday(e.startsAt)} $when');
  if (e.location?.isNotEmpty ?? false) b.write('\n📍 ${e.location}');
  b.write('\n\n¿Vienes? Contesta en Familink.');
  return b.toString();
}
