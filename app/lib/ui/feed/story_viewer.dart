import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../memory_date.dart';
import '../memories/photo_viewer.dart';
import 'post_detail_screen.dart';
import 'reactions.dart';

class _Slide {
  const _Slide(this.owner, this.post, this.media, this.indexInOwner, this.ownerTotal);
  final Person owner;
  final PostView post;
  final MediaFile? media;
  final int indexInOwner;
  final int ownerTotal;
}

/// Publicaciones a pantalla completa, una tras otra. Nunca avanza solo:
/// se pasa tocando a la derecha o a la izquierda, o arrastrando.
/// Al acabar con una persona se continúa con la siguiente.
/// Deslizar hacia abajo cierra.
class StoryViewer extends ConsumerStatefulWidget {
  const StoryViewer({super.key, required this.reels, required this.initialPersonId});
  final List<MemberReel> reels;
  final String initialPersonId;

  @override
  ConsumerState<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends ConsumerState<StoryViewer> {
  late final List<_Slide> _slides = _build();
  late final PageController _pages = PageController(initialPage: _initial);
  late int _index = _initial;
  double _drag = 0;

  late final int _initial = () {
    final i = _slides.indexWhere((s) => s.owner.id == widget.initialPersonId);
    return i < 0 ? 0 : i;
  }();

  List<_Slide> _build() {
    final out = <_Slide>[];
    for (final reel in widget.reels) {
      final owner = reel.member.person;
      final items = <(PostView, MediaFile?)>[
        for (final p in reel.posts)
          if (p.media.isEmpty) (p, null) else for (final m in p.media) (p, m),
      ];
      for (final (i, item) in items.indexed) {
        out.add(_Slide(owner, item.$1, item.$2, i, items.length));
      }
    }
    return out;
  }

  @override
  void initState() {
    super.initState();
    _markSeen(_initial);
  }

  /// La historia de esa persona pasa a «vista» (anillo gris, no ámbar).
  void _markSeen(int i) {
    if (i < 0 || i >= _slides.length) return;
    final owner = _slides[i].owner.id;
    final latest = widget.reels.where((r) => r.member.person.id == owner).firstOrNull?.latest;
    if (latest != null) ref.read(repoProvider).markStorySeen(owner, latest);
  }

  void _go(int delta) {
    final next = _index + delta;
    if (next < 0) return;
    if (next >= _slides.length) {
      Navigator.pop(context);
      return;
    }
    _pages.animateToPage(next, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final s = _slides[_index];
    final session = ref.watch(sessionProvider).requireValue!;
    // La publicación actual puede haber cambiado (me gusta, comentarios).
    final live = ref.watch(postProvider(s.post.post.id)).value ?? s.post;
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onVerticalDragUpdate: (d) => setState(() => _drag = (_drag + d.delta.dy).clamp(0, 400)),
        onVerticalDragEnd: (d) {
          if (_drag > 120 || (d.primaryVelocity ?? 0) > 700) {
            Navigator.pop(context);
          } else {
            setState(() => _drag = 0);
          }
        },
        child: Transform.translate(
          offset: Offset(0, _drag),
          child: Opacity(
            opacity: (1 - _drag / 600).clamp(0.3, 1),
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  controller: _pages,
                  itemCount: _slides.length,
                  onPageChanged: (i) {
                    setState(() => _index = i);
                    _markSeen(i);
                  },
                  itemBuilder: (_, i) => _SlideView(_slides[i]),
                ),
                // Zonas de toque: izquierda = anterior, derecha = siguiente.
                // El doble toque da «me gusta».
                Positioned.fill(
                  top: 110,
                  bottom: 150,
                  child: DoubleTapLike(
                    onLike: () => ref.read(repoProvider).like(s.post.post.id, session.membership.id, kind: mainReaction(ref)),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () => _go(-1),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () => _go(1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _Header(slide: s, onClose: () => Navigator.pop(context)),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _Footer(
                    post: live,
                    onLike: () => ref.read(repoProvider).react(live.post.id, session.membership.id, live.myReaction ?? mainReaction(ref)),
                    onPick: () => pickReaction(context, ref, live),
                    onComments: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => PostDetailScreen(postId: live.post.id))),
                  ),
                ),
                if (size.width > 0 && _index == 0 && _slides.length > 1)
                  const Positioned(
                    right: 12,
                    top: 0,
                    bottom: 0,
                    child: IgnorePointer(child: Icon(Icons.chevron_right, color: Colors.white54, size: 40)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView(this.slide);
  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final m = slide.media;
    if (m == null) {
      return Container(
        decoration: BoxDecoration(gradient: personGradient(slide.owner)),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(32),
        child: Text(
          slide.post.post.body,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w600, height: 1.3),
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        // Fondo: la misma foto, desenfocada, para rellenar sin bandas negras.
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Opacity(opacity: 0.6, child: MediaThumb(m)),
        ),
        InteractiveViewer(maxScale: 4, child: Center(child: OriginalImage(m))),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.slide, required this.onClose});
  final _Slide slide;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final author = slide.post.author;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black54, Colors.transparent],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 4, 16),
            child: Column(
              children: [
                // Marcas de progreso: muestran dónde estás, no un tiempo.
                Row(
                  children: [
                    for (var i = 0; i < slide.ownerTotal; i++)
                      Expanded(
                        child: Container(
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: i <= slide.indexInOwner ? Colors.white : Colors.white30,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    PersonAvatar(slide.owner, radius: 20, ring: true),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(displayName(slide.owner),
                              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                          Text(
                            [
                              slide.post.post.datePrecision == 'unknown'
                                  ? 'Recuerdo sin fecha'
                                  : 'Recuerdo de ${fmtMemory(slide.post.post.memoryDate, slide.post.post.datePrecision)}',
                              if (author.id != slide.owner.id) 'de ${displayName(author)}',
                            ].join(' · '),
                            style: const TextStyle(color: Color(0xF2FFFFFF), fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar',
                      onPressed: onClose,
                      icon: const Icon(Icons.close, color: Colors.white, size: 30),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.post, required this.onLike, required this.onPick, required this.onComments});
  final PostView post;
  final VoidCallback onLike;
  final VoidCallback onPick;
  final VoidCallback onComments;

  @override
  Widget build(BuildContext context) {
    final body = post.post.body;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black87, Colors.transparent],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 32, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (body.isNotEmpty && post.media.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(body,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 17, height: 1.3)),
                ),
              Row(
                children: [
                  _RoundButton(
                    icon: Icons.add_reaction_outlined,
                    emoji: post.myReaction,
                    color: Colors.white,
                    label: post.reactions == 0 ? 'Reaccionar' : '${post.reactions}',
                    onTap: onLike,
                    onLongPress: onPick,
                  ),
                  const SizedBox(width: 8),
                  _RoundButton(
                    icon: Icons.chat_bubble_outline,
                    color: Colors.white,
                    label: post.comments == 0 ? 'Comentar' : '${post.comments}',
                    onTap: onComments,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.emoji,
  });
  final IconData icon;
  final String? emoji;
  final VoidCallback? onLongPress;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.15),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: emoji != null
                    ? ReactionGlyph(emoji!, key: ValueKey(emoji))
                    : Icon(icon, key: ValueKey(icon), color: color, size: 26),
              ),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
