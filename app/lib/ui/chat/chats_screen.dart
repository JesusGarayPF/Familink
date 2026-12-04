import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import 'chat_screen.dart';
import 'group_form_screen.dart';

/// Botón del chat con el número de mensajes sin leer.
class ChatButton extends ConsumerWidget {
  const ChatButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = (ref.watch(chatsProvider).value ?? const <ChatSummary>[]).fold<int>(0, (n, c) => n + c.unread);
    return IconButton(
      tooltip: 'Chat',
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 99 ? '99+' : '$unread'),
        child: const Icon(Icons.forum_outlined),
      ),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatsScreen())),
    );
  }
}

/// Conversaciones: la de toda la familia arriba y, debajo, los grupos
/// (como las comunidades de WhatsApp: «Primos», «Comida del domingo»…).
class ChatsScreen extends ConsumerWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.group_add_outlined),
        label: const Text('Nuevo grupo'),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GroupFormScreen())),
      ),
      body: ref.watch(chatsProvider).ui((chats) => ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              for (final c in chats) ...[
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: ChatAvatar(c.chat, radius: 26,
                      color: c.chat.kind == 'family' ? scheme.primaryContainer : scheme.secondaryContainer),
                  title: Text(c.chat.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: c.unread > 0 ? FontWeight.w800 : FontWeight.w600)),
                  subtitle: Text(
                    c.last == null
                        ? (c.chat.kind == 'family' ? 'Todos los de la familia' : '${c.members.length} personas')
                        : '${displayName(c.last!.author)}: ${c.last!.message.deletedAt != null ? 'mensaje borrado' : c.last!.message.body.isEmpty ? '📷 Foto' : c.last!.message.body}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (c.last != null) Text(fmtRelative(c.last!.message.createdAt), style: Theme.of(context).textTheme.bodySmall),
                      if (c.unread > 0) ...[
                        const SizedBox(height: 4),
                        Badge(label: Text('${c.unread}'), largeSize: 22),
                      ],
                    ],
                  ),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chatId: c.chat.id))),
                ),
                if (c.chat.kind == 'family' && chats.length > 1)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text('GRUPOS', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                  ),
              ],
              if (chats.length <= 1)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Crea grupos para hablar solo con una parte de la familia: los primos, los que organizan '
                    'la comida del domingo, los hermanos…',
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          )),
    );
  }
}

/// Imagen de una conversación: su foto si la tiene, si no, su icono.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar(this.chat, {super.key, this.radius = 20, required this.color});
  final Chat chat;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final photo = chat.photoPath;
    final hasPhoto = photo != null && File(photo).existsSync();
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      backgroundImage: hasPhoto ? FileImage(File(photo)) : null,
      child: hasPhoto ? null : Text(chat.emoji, style: TextStyle(fontSize: radius)),
    );
  }
}
