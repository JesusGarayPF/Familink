import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../icons.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../create_sheet.dart';
import '../design.dart';
import 'story_viewer.dart';

/// Historias de Inicio (componente «Historia» de Figma): primero la tuya,
/// luego quien tiene algo nuevo (anillo ámbar y nombre en Medium) y después
/// el resto. Cada una abre lo que ha compartido esa persona.
class MemberCarousel extends ConsumerWidget {
  const MemberCarousel({super.key});

  /// Lo publicado en estos días cuenta como «nuevo».
  static const fresh = Duration(days: 2);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reels = ref.watch(reelsProvider).value;
    if (reels == null) return const SizedBox(height: 104);
    final me = ref.watch(sessionProvider).requireValue!.person.id;
    final now = DateTime.now();
    bool isNew(MemberReel r) => r.latest != null && now.difference(r.latest!) < fresh;
    final mine = reels.where((r) => r.member.person.id == me).firstOrNull;
    final others = reels.where((r) => r.member.person.id != me && r.posts.isNotEmpty).toList()
      ..sort((a, b) {
        final byNew = (isNew(b) ? 1 : 0) - (isNew(a) ? 1 : 0);
        return byNew != 0 ? byNew : b.latest!.compareTo(a.latest!);
      });
    final withContent = [if (mine != null && mine.posts.isNotEmpty) mine, ...others];

    void open(MemberReel reel) => Navigator.push(
          context,
          PageRouteBuilder(
            opaque: false,
            transitionDuration: const Duration(milliseconds: 300),
            pageBuilder: (_, _, _) => StoryViewer(reels: withContent, initialPersonId: reel.member.person.id),
            transitionsBuilder: (_, a, _, child) => FadeTransition(
              opacity: a,
              child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(a), child: child),
            ),
          ),
        );

    return SizedBox(
      height: 78 + 6 + MediaQuery.textScalerOf(context).scale(16) + 4,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _Story(
            label: 'Tu historia',
            reel: mine != null && mine.posts.isNotEmpty ? mine : null,
            onTap: mine != null && mine.posts.isNotEmpty ? () => open(mine) : () => showCreateSheet(context, ref),
            onAdd: () => showCreateSheet(context, ref),
          ),
          for (final r in others)
            _Story(label: displayName(r.member.person), reel: r, isNew: isNew(r), onTap: () => open(r)),
        ],
      ),
    );
  }
}

class _Story extends StatelessWidget {
  const _Story({required this.label, required this.reel, required this.onTap, this.onAdd, this.isNew = false});
  final String label;
  final MemberReel? reel;
  final VoidCallback onTap;

  /// Solo en la tuya: el «+» para subir algo nuevo.
  final VoidCallback? onAdd;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final reel = this.reel;
    final person = reel?.member.person;
    final thumbs = reel?.thumbs ?? const [];
    Widget face;
    if (reel == null) {
      face = Container(
        color: Colors.white,
        alignment: Alignment.center,
        child: const Icon(PhosphorIconsRegular.plus, size: 24, color: Color(0xFF1C1C1A)),
      );
    } else if (person!.photoPath != null) {
      face = Image.file(File(person.photoPath!), fit: BoxFit.cover);
    } else if (thumbs.isNotEmpty) {
      face = MediaThumb(thumbs.first);
    } else {
      face = DecoratedBox(
        decoration: BoxDecoration(gradient: personGradient(person)),
        child: Center(child: PersonAvatar(person, radius: 20)),
      );
    }
    const amber = RoundHeaderButton.amber;
    return Padding(
      padding: const EdgeInsets.only(right: 2),
      child: Semantics(
        button: true,
        label: isNew ? '$label, con algo nuevo' : label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: SizedBox(
            width: 68,
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 60,
                      height: 78,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: reel == null
                            ? null
                            : Border.all(color: isNew ? amber : const Color(0xFFCFCFCA), width: isNew ? 2.5 : 2),
                      ),
                      child: ClipRRect(borderRadius: BorderRadius.circular(28), child: SizedBox.expand(child: face)),
                    ),
                    if (reel != null && onAdd != null)
                      Positioned(
                        right: 10,
                        bottom: -4,
                        child: GestureDetector(
                          onTap: onAdd,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1C1C1A),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.5),
                            ),
                            child: const Icon(PhosphorIconsRegular.plus, size: 12, color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: p.onBackdrop,
                    fontWeight: isNew ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
