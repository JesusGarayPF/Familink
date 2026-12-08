import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../family/person_screen.dart';
import 'story_viewer.dart';

/// Cabecera de Inicio: una tarjeta por miembro. Dentro, sus fotos van
/// cambiando solas en pequeño; al pulsar se abren sus publicaciones.
class MemberCarousel extends ConsumerWidget {
  const MemberCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reels = ref.watch(reelsProvider).value;
    if (reels == null || reels.isEmpty) return const SizedBox(height: 8);
    final me = ref.watch(sessionProvider).requireValue!.person.id;
    final withContent = reels.where((r) => r.posts.isNotEmpty).toList();

    return SizedBox(
      height: 184 + MediaQuery.textScalerOf(context).scale(27),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        itemCount: reels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final reel = reels[i];
          return _MemberTile(
            reel: reel,
            isMe: reel.member.person.id == me,
            delay: Duration(milliseconds: 600 * i),
            onTap: () {
              if (reel.posts.isEmpty) {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => PersonScreen(personId: reel.member.person.id)));
              } else {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    opaque: false,
                    transitionDuration: const Duration(milliseconds: 300),
                    pageBuilder: (_, __, ___) => StoryViewer(reels: withContent, initialPersonId: reel.member.person.id),
                    transitionsBuilder: (_, a, __, child) => FadeTransition(
                      opacity: a,
                      child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(a), child: child),
                    ),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}

class _MemberTile extends StatefulWidget {
  const _MemberTile({required this.reel, required this.isMe, required this.delay, required this.onTap});
  final MemberReel reel;
  final bool isMe;
  final Duration delay;
  final VoidCallback onTap;

  @override
  State<_MemberTile> createState() => _MemberTileState();
}

class _MemberTileState extends State<_MemberTile> {
  Timer? _start;
  Timer? _timer;
  int _index = 0;

  List<MediaFile> get _thumbs => widget.reel.thumbs;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(covariant _MemberTile old) {
    super.didUpdateWidget(old);
    if (_index >= _thumbs.length) _index = 0;
    if (old.reel.thumbs.length != _thumbs.length) _schedule();
  }

  void _schedule() {
    _start?.cancel();
    _timer?.cancel();
    if (_thumbs.length < 2) return;
    // Cada tarjeta arranca desfasada para que no cambien todas a la vez.
    _start = Timer(widget.delay, () {
      _timer = Timer.periodic(const Duration(milliseconds: 3800), (_) {
        if (mounted) setState(() => _index = (_index + 1) % _thumbs.length);
      });
    });
  }

  @override
  void dispose() {
    _start?.cancel();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.reel.member.person;
    final count = widget.reel.posts.length;
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: personGradient(p),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_thumbs.isNotEmpty)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 900),
                child: SizedBox.expand(
                  key: ValueKey(_thumbs[_index].id),
                  child: MediaThumb(_thumbs[_index]),
                ),
              )
            else
              Center(
                child: Icon(p.deceased ? Icons.local_florist_outlined : Icons.photo_camera_outlined,
                    color: Colors.white54, size: 40),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black26, Colors.transparent, Colors.black87],
                  stops: [0, 0.4, 1],
                ),
              ),
            ),
            Positioned(top: 10, left: 10, child: PersonAvatar(p, radius: 18, ring: count > 0)),
            Positioned(
              left: 12,
              right: 10,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isMe ? 'Tú' : displayName(p),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    count == 0 ? 'Aún nada' : (count == 1 ? '1 publicación' : '$count publicaciones'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xF2FFFFFF), fontSize: 15),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
