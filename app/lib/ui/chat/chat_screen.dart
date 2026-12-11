import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/database.dart' show Person;
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../icons.dart';
import '../mention_bar.dart';
import '../video.dart';
import 'contact_card.dart';
import '../../data/mentions.dart';
import '../memories/photo_viewer.dart';
import '../photo_crop.dart';
import '../stories/stories.dart' show AudioPlayerBar;
import 'chats_screen.dart' show ChatAvatar;
import 'group_form_screen.dart';
import 'voice_note.dart';

/// Una conversación: burbujas, fotos y respuestas, con letra grande y
/// botones claros (pensado también para los mayores).
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.chatId});
  final String chatId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();
  ChatLine? _replyTo;
  bool _sending = false;

  /// Mensajes elegidos para reenviarlos juntos (vacío: no se está eligiendo).
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    currentOpenChatId = widget.chatId;
    ref.read(repoProvider).markChatRead(widget.chatId, s: ref.read(sessionProvider).value);
  }

  @override
  void dispose() {
    if (currentOpenChatId == widget.chatId) currentOpenChatId = null;
    _text.dispose();
    super.dispose();
  }

  Future<void> _send({XFile? photo}) async {
    final body = _text.text.trim();
    if (body.isEmpty && photo == null) return;
    setState(() => _sending = true);
    try {
      final s = ref.read(sessionProvider).requireValue!;
      await ref.read(repoProvider).sendMessage(s, widget.chatId, body, photo: photo, replyToId: _replyTo?.message.id);
      _text.clear();
      setState(() => _replyTo = null);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _recordVoice() async {
    final note = await recordVoiceNote(context);
    if (note == null || !mounted) return;
    setState(() => _sending = true);
    try {
      final s = ref.read(sessionProvider).requireValue!;
      await ref
          .read(repoProvider)
          .sendVoiceMessage(s, widget.chatId, recordedPath: note.$1, seconds: note.$2, replyToId: _replyTo?.message.id);
      setState(() => _replyTo = null);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _react(ChatLine line, String kind) =>
      ref.read(repoProvider).reactToMessage(ref.read(sessionProvider).requireValue!, line.message.id, kind);

  /// Límite de un documento: el archivo viaja a todos los móviles de la familia.
  static const maxDocumentBytes = 25 * 1024 * 1024;

  /// Los vídeos pesan más: hasta 100 MB (unos minutos grabados con el móvil).
  static const maxVideoBytes = 100 * 1024 * 1024;

  /// Contacto de la agenda: en el móvil, el selector del propio teléfono
  /// (no hace falta dar permiso a toda la agenda); en el PC, a mano.
  Future<void> _pickContact() async {
    String? name, phone;
    if (Platform.isAndroid || Platform.isIOS) {
      try {
        final c = await FlutterNativeContactPicker().selectPhoneNumber();
        name = c?.fullName;
        phone = c?.selectedPhoneNumber ?? c?.phoneNumbers?.firstOrNull;
      } catch (e) {
        if (mounted) showMessage(context, 'No se ha podido abrir la agenda: $e');
        return;
      }
    } else {
      final nameCtl = TextEditingController(), phoneCtl = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: const Text('Mandar un contacto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtl,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Teléfono'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Mandar')),
          ],
        ),
      );
      if (ok != true) return;
      name = nameCtl.text.trim();
      phone = phoneCtl.text.trim();
    }
    if (phone == null || phone.trim().isEmpty || !mounted) return;
    final s = ref.read(sessionProvider).requireValue!;
    await ref
        .read(repoProvider)
        .sendMessage(
          s,
          widget.chatId,
          contactMessage((name ?? '').trim().isEmpty ? phone : name!.trim(), phone.trim()),
          replyToId: _replyTo?.message.id,
        );
    if (mounted) setState(() => _replyTo = null);
  }

  /// Clip del chat: hacer una foto, elegir una de la galería o mandar un
  /// documento (PDF, Word, hojas de cálculo…).
  Future<void> _attach() async {
    final picker = ImagePicker();
    final camera = picker.supportsImageSource(ImageSource.camera);
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (camera)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Hacer una foto'),
                onTap: () => Navigator.pop(sheet, 'camera'),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir una foto'),
              onTap: () => Navigator.pop(sheet, 'gallery'),
            ),
            if (camera)
              ListTile(
                leading: const Icon(Icons.videocam_outlined),
                title: const Text('Grabar un vídeo'),
                onTap: () => Navigator.pop(sheet, 'video-camera'),
              ),
            ListTile(
              leading: const Icon(Icons.video_library_outlined),
              title: const Text('Elegir un vídeo'),
              onTap: () => Navigator.pop(sheet, 'video-gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.contact_phone_outlined),
              title: const Text('Mandar un contacto'),
              subtitle: const Text('De la agenda del móvil'),
              onTap: () => Navigator.pop(sheet, 'contact'),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Mandar un documento'),
              subtitle: const Text('PDF, Word, hojas de cálculo…'),
              onTap: () => Navigator.pop(sheet, 'document'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'document') return _pickDocument();
    if (choice == 'contact') return _pickContact();
    if (choice.startsWith('video')) {
      final v = await picker.pickVideo(
        source: choice == 'video-camera' ? ImageSource.camera : ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );
      if (v == null || !mounted) return;
      return _sendFile(
        v.path,
        p.basename(v.path),
        limit: maxVideoBytes,
        tooBig: 'Ese vídeo pesa demasiado (más de 100 MB). Prueba con uno más corto.',
      );
    }
    final x = await picker.pickImage(
      source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
      requestFullMetadata: true,
    );
    if (x != null) await _send(photo: x);
  }

  Future<void> _pickDocument() async {
    final picked = await FilePicker.pickFile(dialogTitle: 'Elige el documento');
    if (picked == null || !mounted) return;
    final video = isVideoName(picked.name);
    final size = await picked.length() ?? 0;
    if (!mounted) return;
    final limit = video ? maxVideoBytes : maxDocumentBytes;
    if (size > limit) {
      showMessage(
        context,
        video
            ? 'Ese vídeo pesa demasiado (más de 100 MB). Prueba con uno más corto.'
            : 'Ese documento pesa demasiado (más de 25 MB). Prueba con uno más pequeño.',
      );
      return;
    }
    // En Android puede no tener ruta: se copia a una temporal.
    var path = picked.path;
    if (path == null) {
      final tmp = File(p.join(Directory.systemTemp.path, picked.name));
      await tmp.writeAsBytes(await picked.readAsBytes(), flush: true);
      path = tmp.path;
    }
    if (!mounted) return;
    await _sendFile(path, picked.name, limit: limit, tooBig: '');
  }

  /// Manda un archivo (documento o vídeo) tal cual.
  Future<void> _sendFile(String path, String name, {required int limit, required String tooBig}) async {
    if (await File(path).length() > limit) {
      if (mounted) showMessage(context, tooBig);
      return;
    }
    setState(() => _sending = true);
    try {
      final s = ref.read(sessionProvider).requireValue!;
      await ref
          .read(repoProvider)
          .sendDocument(s, widget.chatId, sourcePath: path, name: name, replyToId: _replyTo?.message.id);
      if (mounted) setState(() => _replyTo = null);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// Reacciones de la familia (las que salen arriba al elegir un mensaje).
  List<String> _reactionKinds() =>
      (ref.read(reactionKindsProvider).value ?? const []).map((k) => k.emoji).take(6).toList();

  Future<void> _copy(List<ChatLine> lines) async {
    final text = [
      for (final l in lines)
        if (l.message.body.isNotEmpty && !l.isVoice) l.message.body,
    ].join('\n');
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(_selected.clear);
    showMessage(context, lines.length == 1 ? 'Texto copiado' : 'Mensajes copiados');
  }

  Future<void> _delete(List<ChatLine> lines) async {
    final ok = await confirmAction(
      context,
      title: lines.length == 1 ? '¿Borrar el mensaje?' : '¿Borrar ${lines.length} mensajes?',
      message: 'Se borra para todos los de la conversación.',
      action: 'Borrar',
    );
    if (!ok || !mounted) return;
    for (final l in lines) {
      await ref.read(repoProvider).deleteMessage(l.message.id);
    }
    if (mounted) setState(_selected.clear);
  }

  Future<void> _edit(ChatLine line) async {
    final c = TextEditingController(text: line.message.body);
    final text = await showDialog<String>(
      context: context,
      builder: (dialog) => TextDiscardGuard(
        controllers: [c],
        child: AlertDialog(
          title: const Text('Editar el mensaje'),
          content: TextField(
            controller: c,
            autofocus: true,
            minLines: 1,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(dialog, c.text), child: const Text('Guardar')),
          ],
        ),
      ),
    );
    if (text == null || text.trim().isEmpty || text.trim() == line.message.body || !mounted) return;
    await ref.read(repoProvider).editMessage(ref.read(sessionProvider).requireValue!, line.message.id, text);
    if (mounted) setState(_selected.clear);
  }

  Future<void> _pin(ChatDetail d, ChatLine line) async {
    final unpin = d.chat.pinnedMessageId == line.message.id;
    await ref.read(repoProvider).pinMessage(d.chat.id, unpin ? null : line.message.id);
    if (!mounted) return;
    setState(_selected.clear);
    showMessage(context, unpin ? 'Ya no está fijado' : 'Fijado arriba de la conversación');
  }

  void _toggleSelected(ChatLine line) => setState(
    () => _selected.contains(line.message.id) ? _selected.remove(line.message.id) : _selected.add(line.message.id),
  );

  /// Elegir a qué conversaciones se reenvían los mensajes elegidos (una o
  /// varias), en el orden en que se escribieron.
  Future<void> _forward(List<ChatLine> lines) async {
    final s = ref.read(sessionProvider).requireValue!;
    final chats = ((ref.read(chatsProvider).value ?? await ref.read(chatsProvider.future)) ?? const <ChatSummary>[])
        .where((c) => c.chat.id != widget.chatId)
        .toList();
    if (!mounted) return;
    if (chats.isEmpty) {
      showMessage(context, 'No hay otras conversaciones. Crea un grupo primero.');
      return;
    }
    final chosen = <String>{};
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setSheet) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * 0.75),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text('Reenviar a…', style: Theme.of(sheet).textTheme.titleLarge),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final c in chats)
                        CheckboxListTile(
                          secondary: ChatAvatar(
                            c.chat,
                            radius: 22,
                            color: Theme.of(sheet).colorScheme.primaryContainer,
                          ),
                          title: Text(c.chat.title),
                          value: chosen.contains(c.chat.id),
                          onChanged: (v) => setSheet(() => v! ? chosen.add(c.chat.id) : chosen.remove(c.chat.id)),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: chosen.isEmpty ? null : () => Navigator.pop(sheet, true),
                      child: Text(chosen.length > 1 ? 'Reenviar a ${chosen.length}' : 'Reenviar'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final ordered = [...lines]..sort((a, b) => a.message.createdAt.compareTo(b.message.createdAt));
    await ref.read(repoProvider).forwardMessages(s, [for (final l in ordered) l.message.id], chosen);
    if (!mounted) return;
    setState(_selected.clear);
    final what = ordered.length == 1 ? 'Mensaje reenviado' : '${ordered.length} mensajes reenviados';
    showMessage(context, chosen.length == 1 ? what : '$what a ${chosen.length} conversaciones');
  }

  /// Fondo de la conversación: un color suave o una foto propia. Solo se ve
  /// en este móvil.
  Future<void> _background() async {
    final repo = ref.read(repoProvider);
    final choice = await showModalBottomSheet<Object>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Fondo de la conversación', style: Theme.of(sheet).textTheme.titleLarge),
              const SizedBox(height: 4),
              const Text('Solo lo verás tú, en este móvil.'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final (name, c) in chatBackgrounds)
                    Semantics(
                      button: true,
                      label: name,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.pop(sheet, c),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Color(c),
                            shape: BoxShape.circle,
                            border: Border.all(color: Theme.of(sheet).colorScheme.outline),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Una foto mía'),
                onTap: () => Navigator.pop(sheet, 'foto'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.format_color_reset_outlined),
                title: const Text('Quitar el fondo'),
                onTap: () => Navigator.pop(sheet, 'quitar'),
              ),
            ],
          ),
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice is int) {
      await repo.setChatBackgroundColor(widget.chatId, choice);
    } else if (choice == 'quitar') {
      await repo.setChatBackgroundColor(widget.chatId, null);
    } else {
      final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2000, maxHeight: 2000);
      if (x == null) return;
      await repo.setChatBackgroundPhoto(widget.chatId, x.path);
    }
  }

  /// Silenciar la conversación en este móvil: 8 horas, 1 semana o siempre.
  /// Las menciones con @ avisan igualmente.
  Future<void> _mute() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
              child: Text('Silenciar la conversación', style: Theme.of(sheet).textTheme.titleLarge),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('No te llegarán avisos de sus mensajes en este móvil. Si alguien te menciona con @, sí.'),
            ),
            for (final (key, label) in const [('8h', '8 horas'), ('semana', '1 semana'), ('siempre', 'Siempre')])
              ListTile(
                leading: const Icon(Icons.notifications_off_outlined),
                title: Text(label),
                onTap: () => Navigator.pop(sheet, key),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    final now = DateTime.now();
    await ref
        .read(repoProvider)
        .muteChat(
          widget.chatId,
          until: switch (choice) {
            '8h' => now.add(const Duration(hours: 8)),
            'semana' => now.add(const Duration(days: 7)),
            _ => null,
          },
        );
    if (mounted) showMessage(context, 'Conversación silenciada');
  }

  /// La opción de silenciar (o quitar el silencio) de los menús.
  Widget _muteTile(BuildContext sheet, DateTime? mutedUntil) => mutedUntil == null
      ? ListTile(
          leading: const Icon(Icons.notifications_off_outlined),
          title: const Text('Silenciar'),
          onTap: () => Navigator.pop(sheet, 'mute'),
        )
      : ListTile(
          leading: const Icon(Icons.notifications_active_outlined),
          title: const Text('Quitar el silencio'),
          subtitle: Text(
            mutedUntil == chatMutedForever ? 'Silenciada siempre' : 'Silenciada hasta ${fmtMutedUntil(mutedUntil)}',
          ),
          onTap: () => Navigator.pop(sheet, 'unmute'),
        );

  Future<void> _muteAction(String action) async {
    if (action == 'mute') await _mute();
    if (action == 'unmute') {
      await ref.read(repoProvider).unmuteChat(widget.chatId);
      if (mounted) showMessage(context, 'Vuelves a recibir sus avisos');
    }
  }

  Future<void> _changePhoto(ChatDetail d) async {
    final x = await pickAndCropPhoto(context, title: d.chat.kind == 'family' ? 'Foto de la familia' : 'Foto del grupo');
    if (x == null) return;
    await ref.read(repoProvider).setChatPhoto(d.chat.id, x);
    if (mounted) showMessage(context, 'Foto cambiada');
  }

  /// Opciones del chat de toda la familia, para todos: foto, fondo y
  /// silenciar.
  Future<void> _familyMenu(ChatDetail d) async {
    final muted = ref.read(chatMutedProvider(widget.chatId)).value;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(d.chat.photoPath == null ? 'Poner una foto' : 'Cambiar la foto'),
              onTap: () => Navigator.pop(sheet, 'photo'),
            ),
            if (d.chat.photoPath != null)
              ListTile(
                leading: const Icon(Icons.hide_image_outlined),
                title: const Text('Quitar la foto'),
                onTap: () => Navigator.pop(sheet, 'nophoto'),
              ),
            ListTile(
              leading: const Icon(Icons.wallpaper_outlined),
              title: const Text('Fondo de la conversación'),
              onTap: () => Navigator.pop(sheet, 'fondo'),
            ),
            _muteTile(sheet, muted),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'photo':
        await _changePhoto(d);
      case 'nophoto':
        await ref.read(repoProvider).setChatPhoto(d.chat.id, null);
      case 'fondo':
        await _background();
      default:
        await _muteAction(action);
    }
  }

  Future<void> _groupMenu(ChatDetail d) async {
    final s = ref.read(sessionProvider).requireValue!;
    final canManage = d.chat.createdByMembershipId == s.membership.id || s.isAdmin;
    final muted = ref.read(chatMutedProvider(widget.chatId)).value;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('${d.chat.emoji} ${d.chat.title}', style: Theme.of(sheet).textTheme.titleLarge),
              subtitle: Text(d.members.map(displayName).join(', ')),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(d.chat.photoPath == null ? 'Poner una foto' : 'Cambiar la foto'),
              onTap: () => Navigator.pop(sheet, 'photo'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Cambiar nombre o personas'),
              onTap: () => Navigator.pop(sheet, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.wallpaper_outlined),
              title: const Text('Fondo de la conversación'),
              onTap: () => Navigator.pop(sheet, 'fondo'),
            ),
            _muteTile(sheet, muted),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Salir del grupo'),
              onTap: () => Navigator.pop(sheet, 'leave'),
            ),
            if (canManage)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Borrar el grupo'),
                onTap: () => Navigator.pop(sheet, 'delete'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    final repo = ref.read(repoProvider);
    switch (action) {
      case 'photo':
        await _changePhoto(d);
      case 'fondo':
        await _background();
      case 'edit':
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GroupFormScreen(chat: d.chat, members: d.members),
          ),
        );
      case 'leave':
        if (!await confirmAction(
          context,
          title: '¿Salir del grupo?',
          message: 'Dejarás de ver sus mensajes. Te pueden volver a añadir.',
          action: 'Salir',
        )) {
          return;
        }
        await repo.leaveGroup(s, d.chat.id);
        if (mounted) Navigator.pop(context);
      case 'delete':
        if (!await confirmAction(
          context,
          title: '¿Borrar el grupo?',
          message: 'Desaparecerá para todos, con sus mensajes.',
        )) {
          return;
        }
        await repo.deleteGroup(s, d.chat.id);
        if (mounted) Navigator.pop(context);
      default:
        await _muteAction(action);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).requireValue!;
    final scheme = Theme.of(context).colorScheme;
    // Para que estén listas al mantener pulsado un mensaje.
    ref.watch(reactionKindsProvider);
    final muted = ref.watch(chatMutedProvider(widget.chatId)).value != null;
    // Lo que llega mientras la conversación está abierta ya está leído.
    ref.listen(chatProvider(widget.chatId), (_, next) {
      if (next.hasValue) ref.read(repoProvider).markChatRead(widget.chatId, s: session);
    });
    return ref.watch(chatProvider(widget.chatId)).ui((d) {
      if (d == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyState(icon: Icons.forum_outlined, title: 'Ya no está', message: 'Este grupo se ha borrado.'),
        );
      }
      final lines = d.lines.reversed.toList();
      final selecting = _selected.isNotEmpty;
      final chosen = [
        for (final l in d.lines)
          if (_selected.contains(l.message.id)) l,
      ];
      final one = chosen.length == 1 ? chosen.single : null;
      final allMine = chosen.isNotEmpty && chosen.every((l) => l.message.authorMembershipId == session.membership.id);
      final anyText = chosen.any((l) => l.message.body.isNotEmpty && !l.isVoice);
      final selectionBar = AppBar(
        leading: IconButton(
          tooltip: 'Dejar de elegir',
          icon: const Icon(Icons.close),
          onPressed: () => setState(_selected.clear),
        ),
        titleSpacing: 0,
        title: Text('${_selected.length}'),
        actions: [
          if (anyText) IconButton(tooltip: 'Copiar', icon: const Icon(Icons.copy), onPressed: () => _copy(chosen)),
          IconButton(
            tooltip: 'Reenviar',
            icon: const Icon(PhosphorIconsRegular.arrowRight),
            onPressed: () => _forward(chosen),
          ),
          if (one != null)
            IconButton(
              tooltip: d.chat.pinnedMessageId == one.message.id ? 'Quitar de fijado' : 'Fijar arriba',
              icon: Icon(d.chat.pinnedMessageId == one.message.id ? Icons.push_pin : Icons.push_pin_outlined),
              onPressed: () => _pin(d, one),
            ),
          if (one != null && allMine && one.message.body.isNotEmpty && !one.isVoice)
            IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(one)),
          if (allMine)
            IconButton(
              tooltip: 'Borrar para todos',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(chosen),
            ),
          const SizedBox(width: 4),
        ],
      );
      return PopScope(
        // Atrás deja de elegir, en vez de salir de la conversación.
        canPop: !selecting,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(_selected.clear);
        },
        child: Scaffold(
          appBar: selecting
              ? selectionBar
              : AppBar(
                  titleSpacing: 0,
                  title: InkWell(
                    onTap: d.chat.kind == 'group' ? () => _groupMenu(d) : null,
                    child: Row(
                      children: [
                        EditableAvatar(
                          onTap: () => _changePhoto(d),
                          tooltip: d.chat.photoPath == null ? 'Poner una foto' : 'Cambiar la foto',
                          child: ChatAvatar(d.chat, radius: 20, color: scheme.primaryContainer),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(child: Text(d.chat.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
                                  if (muted) ...[
                                    const SizedBox(width: 6),
                                    const Icon(Icons.notifications_off_outlined, size: 18, semanticLabel: 'Silenciada'),
                                  ],
                                ],
                              ),
                              Text(
                                d.chat.kind == 'family' ? 'Toda la familia' : d.members.map(displayName).join(', '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    if (d.chat.kind == 'group')
                      IconButton(
                        tooltip: 'Opciones del grupo',
                        icon: const Icon(Icons.more_vert),
                        onPressed: () => _groupMenu(d),
                      ),
                    if (d.chat.kind == 'family')
                      IconButton(
                        tooltip: 'Opciones del chat',
                        icon: const Icon(Icons.more_vert),
                        onPressed: () => _familyMenu(d),
                      ),
                  ],
                ),
          body: Column(
            children: [
              // Con un mensaje elegido: reaccionar o responderle.
              if (one != null)
                Material(
                  color: scheme.surfaceContainerHigh,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        for (final k in _reactionKinds())
                          InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () {
                              setState(_selected.clear);
                              _react(one, k);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: one.reactions.any((r) => r.mine && r.kind == k) ? scheme.primaryContainer : null,
                              ),
                              child: Text(k, style: const TextStyle(fontSize: 28)),
                            ),
                          ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          icon: const Icon(Icons.reply),
                          label: const Text('Responder'),
                          onPressed: () => setState(() {
                            _replyTo = one;
                            _selected.clear();
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              if (d.pinned != null)
                Material(
                  color: scheme.surfaceContainer,
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.push_pin, color: scheme.primary),
                    title: Text(
                      '${displayName(d.pinned!.author)}: ${d.pinned!.message.body.isEmpty ? '📷 Foto' : d.pinned!.message.body}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      tooltip: 'Quitar de fijado',
                      icon: const Icon(Icons.close),
                      onPressed: () => ref.read(repoProvider).pinMessage(d.chat.id, null),
                    ),
                  ),
                ),
              Expanded(
                child: _ChatBackground(
                  chatId: widget.chatId,
                  child: lines.isEmpty
                      ? const EmptyState(
                          icon: Icons.waving_hand_outlined,
                          title: 'Di hola',
                          message: 'Escribe el primer mensaje. Lo verá todo el que esté en esta conversación.',
                        )
                      : ListView.builder(
                          reverse: true,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          itemCount: lines.length,
                          itemBuilder: (context, i) {
                            final line = lines[i];
                            final older = i + 1 < lines.length ? lines[i + 1] : null;
                            final newDay =
                                older == null || !DateUtils.isSameDay(older.message.createdAt, line.message.createdAt);
                            final sameAuthor = older != null && !newDay && older.author.id == line.author.id;
                            final mine = line.message.authorMembershipId == session.membership.id;
                            final bubble = _Bubble(
                              line: line,
                              mine: mine,
                              showAuthor: !mine && !sameAuthor,
                              onLongPress: line.message.deletedAt == null ? () => _toggleSelected(line) : null,
                              onReact: line.message.deletedAt == null ? (k) => _react(line, k) : null,
                              ticks: mine ? d.ticksFor(line.message) : null,
                            );
                            final picked = _selected.contains(line.message.id);
                            return Column(
                              children: [
                                if (newDay) _DayChip(line.message.createdAt),
                                if (!selecting)
                                  bubble
                                else
                                  // Eligiendo: tocar el mensaje lo marca o desmarca.
                                  Semantics(
                                    selected: picked,
                                    button: true,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: line.message.deletedAt == null ? () => _toggleSelected(line) : null,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: picked ? scheme.primary.withValues(alpha: 0.18) : null,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 4),
                                              child: Icon(
                                                picked ? Icons.check_circle : Icons.radio_button_unchecked,
                                                color: picked ? scheme.primary : scheme.outline,
                                              ),
                                            ),
                                            Expanded(child: AbsorbPointer(child: bubble)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                ),
              ),
              if (_replyTo != null)
                Container(
                  color: scheme.surfaceContainerHigh,
                  padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
                  child: Row(
                    children: [
                      Icon(Icons.reply, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Respondiendo a ${displayName(_replyTo!.author)}: ${_replyTo!.message.body.isEmpty ? '📷 Foto' : _replyTo!.message.body}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _replyTo = null)),
                    ],
                  ),
                ),
              MentionBar(controller: _text),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'Adjuntar foto o documento',
                        icon: const Icon(Icons.attach_file),
                        onPressed: _sending ? null : _attach,
                      ),
                      Expanded(
                        child: TextField(
                          controller: _text,
                          minLines: 1,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: 'Escribe un mensaje',
                            filled: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 6),
                      // Sin texto, el botón graba una nota de voz.
                      if (_text.text.trim().isEmpty)
                        IconButton.filled(
                          tooltip: 'Grabar una nota de voz',
                          iconSize: 26,
                          icon: const Icon(Icons.mic),
                          onPressed: _sending ? null : _recordVoice,
                        )
                      else
                        IconButton.filled(
                          tooltip: 'Enviar',
                          iconSize: 26,
                          icon: const Icon(Icons.send),
                          onPressed: _sending ? null : () => _send(),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip(this.day);
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final label = DateUtils.isSameDay(day, now)
        ? 'Hoy'
        : DateUtils.isSameDay(day, now.subtract(const Duration(days: 1)))
        ? 'Ayer'
        : '${fmtWeekday(day)}, ${fmtDay(day)}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Chip(label: Text(label), visualDensity: VisualDensity.compact),
    );
  }
}

/// Colores suaves para el fondo de una conversación (nombre, ARGB).
const chatBackgrounds = [
  ('Arena', 0xFFF1E8D8),
  ('Salvia', 0xFFDCE6DF),
  ('Cielo', 0xFFDAE4EF),
  ('Rosa', 0xFFF1DFE3),
  ('Lavanda', 0xFFE4DFF0),
  ('Noche', 0xFF23272C),
];

class _ChatBackground extends ConsumerWidget {
  const _ChatBackground({required this.chatId, required this.child});
  final String chatId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final raw = ref.watch(chatBackgroundProvider(chatId)).value;
    if (raw == null) return child;
    if (raw.startsWith('color:')) {
      final c = Color(int.parse(raw.substring(6), radix: 16));
      // Lo que va directamente sobre el fondo (fechas, «Di hola») toma
      // colores que se leen sobre él.
      final dark = c.computeLuminance() < 0.3;
      final base = Theme.of(context);
      final theme = dark == (base.brightness == Brightness.dark)
          ? base
          : (dark ? ThemeData.dark() : ThemeData.light()).copyWith(
              textTheme: base.textTheme.apply(
                bodyColor: dark ? Colors.white : const Color(0xFF1C1C1A),
                displayColor: dark ? Colors.white : const Color(0xFF1C1C1A),
              ),
            );
      return ColoredBox(
        color: c,
        child: dark == (base.brightness == Brightness.dark) ? child : Theme(data: theme, child: child),
      );
    }
    final file = File(raw.substring(5));
    if (!file.existsSync()) return child;
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: FileImage(file),
          fit: BoxFit.cover,
          // Un velo para que los mensajes se lean sobre cualquier foto.
          colorFilter: ColorFilter.mode(
            Theme.of(context).colorScheme.surface.withValues(alpha: 0.35),
            BlendMode.srcOver,
          ),
        ),
      ),
      child: child,
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.line,
    required this.mine,
    required this.showAuthor,
    this.onLongPress,
    this.onReact,
    this.ticks,
  });
  final ChatLine line;
  final bool mine;
  final bool showAuthor;

  /// Solo en los míos: 1 enviado, 2 ha llegado, 3 visto (azul).
  final int? ticks;
  final VoidCallback? onLongPress;
  final void Function(String kind)? onReact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final m = line.message;
    final deleted = m.deletedAt != null;
    final bg = mine ? scheme.primaryContainer : scheme.surfaceContainerHighest;
    final fg = mine ? scheme.onPrimaryContainer : scheme.onSurface;
    final maxW = MediaQuery.sizeOf(context).width * 0.78;
    final bubble = GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxW),
        margin: EdgeInsets.only(top: showAuthor ? 8 : 2),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showAuthor)
              Text(
                displayName(line.author),
                style: TextStyle(fontWeight: FontWeight.w700, color: personGradient(line.author).colors.first),
              ),
            if (m.forwarded && !deleted)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(PhosphorIconsRegular.arrowRight, size: 14, color: fg.withValues(alpha: 0.7)),
                  const SizedBox(width: 4),
                  Text(
                    'Reenviado',
                    style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: fg.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            if (deleted)
              Text(
                'Mensaje borrado',
                style: TextStyle(fontStyle: FontStyle.italic, color: fg.withValues(alpha: 0.6)),
              )
            else ...[
              if (line.replyTo != null)
                Container(
                  margin: const EdgeInsets.only(top: 4, bottom: 4),
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                  decoration: BoxDecoration(
                    color: fg.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border(left: BorderSide(color: scheme.primary, width: 3)),
                  ),
                  child: Text(
                    '${displayName(line.replyTo!.author)}: ${line.replyTo!.message.deletedAt != null
                        ? 'mensaje borrado'
                        : line.replyTo!.message.body.isEmpty
                        ? '📷 Foto'
                        : line.replyTo!.message.body}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: fg.withValues(alpha: 0.8)),
                  ),
                ),
              if (line.media != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: GestureDetector(
                    onTap: () =>
                        Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoViewer(media: [line.media!]))),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: 280, maxWidth: maxW),
                        child: MediaThumb(line.media!),
                      ),
                    ),
                  ),
                ),
              if (line.isVoice)
                SizedBox(
                  width: maxW - 24,
                  child: AudioPlayerBar(path: m.audioPath!, seconds: m.audioSeconds ?? 0, light: false),
                )
              else if (line.isDocument && isVideoName(m.fileName ?? m.filePath!))
                VideoPreview(path: m.filePath!, width: maxW - 24)
              else if (line.isDocument)
                DocumentChip(path: m.filePath!, name: m.fileName ?? 'Documento', color: fg)
              else if (parseContact(m.body) case (final name, final phone))
                ContactCard(name: name, phone: phone, color: fg)
              else if (m.body.isNotEmpty)
                Text.rich(mentionSpans(m.body, TextStyle(color: fg, fontSize: 17))),
            ],
            Align(
              alignment: Alignment.bottomRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    m.editedAt == null ? fmtTime(m.createdAt) : 'editado · ${fmtTime(m.createdAt)}',
                    style: TextStyle(fontSize: 13, color: fg.withValues(alpha: 0.75)),
                  ),
                  if (ticks != null && !deleted) ...[
                    const SizedBox(width: 4),
                    Semantics(
                      label: switch (ticks) {
                        3 => 'Visto',
                        2 => 'Entregado',
                        _ => 'Enviado',
                      },
                      child: Icon(
                        ticks == 1 ? Icons.check : PhosphorIconsRegular.checks,
                        size: 18,
                        color: ticks == 3 ? readTickColor(bg) : fg.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final reactions = <String, List<({String kind, Person who, bool mine})>>{};
    for (final r in line.reactions) {
      (reactions[r.kind] ??= []).add(r);
    }
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          bubble,
          // Debajo, las reacciones: tocar una pone o quita la tuya.
          if (reactions.isNotEmpty && !deleted)
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 6, right: 6),
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final e in reactions.entries)
                    Tooltip(
                      message: e.value.map((r) => displayName(r.who)).join(', '),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: onReact == null ? null : () => onReact!(e.key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: e.value.any((r) => r.mine) ? scheme.primaryContainer : scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Text(
                            e.value.length > 1 ? '${e.key} ${e.value.length}' : e.key,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Documento adjunto en una burbuja: icono, nombre y, al tocarlo, se abre
/// con la app del móvil o del PC que corresponda. Si aún no ha llegado
/// (se descarga con la sincronización), lo dice.
class DocumentChip extends StatelessWidget {
  const DocumentChip({super.key, required this.path, required this.name, required this.color});
  final String path;
  final String name;
  final Color color;

  IconData get _icon => switch (p.extension(name).toLowerCase()) {
    '.pdf' => Icons.picture_as_pdf_outlined,
    '.xls' || '.xlsx' || '.csv' || '.ods' => Icons.table_chart_outlined,
    '.jpg' || '.jpeg' || '.png' || '.heic' => Icons.image_outlined,
    '.mp3' || '.m4a' || '.wav' => Icons.audio_file_outlined,
    '.mp4' || '.mov' => Icons.video_file_outlined,
    _ => Icons.description_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    final here = file.existsSync();
    final size = here ? file.lengthSync() : 0;
    final kb = size / 1024;
    final sizeText = !here
        ? 'Descargando…'
        : kb < 1024
        ? '${kb.ceil()} KB'
        : '${(kb / 1024).toStringAsFixed(1).replaceAll('.', ',')} MB';
    return Semantics(
      button: true,
      label: 'Documento $name. Tocar para abrir',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          if (!File(path).existsSync()) {
            showMessage(context, 'El documento aún se está descargando. Prueba en un momento.');
            return;
          }
          final r = await OpenFilex.open(path);
          if (r.type != ResultType.done && context.mounted) {
            showMessage(context, 'No hay ninguna app para abrir este documento en este dispositivo.');
          }
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_icon, size: 32, color: color),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Text(sizeText, style: TextStyle(color: color.withValues(alpha: 0.75), fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Azul de «visto» que se lee sobre la burbuja (claro u oscuro).
Color readTickColor(Color bubble) =>
    bubble.computeLuminance() > 0.4 ? const Color(0xFF1F6FD1) : const Color(0xFF6CB4FF);
