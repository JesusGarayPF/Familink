import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../chat/chats_screen.dart';
import '../common.dart';
import '../inbox/inbox_screen.dart';
import '../memories/photo_viewer.dart';
import 'composer_screen.dart';
import 'event_cards.dart';
import '../question/question_screen.dart';
import 'member_carousel.dart';
import 'post_card.dart';

/// Inicio: carrusel de la familia arriba; debajo, todo lo compartido
/// mezclado con los planes y cumpleaños, ordenado por fecha.
class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final home = ref.watch(homeProvider);
    final onThisDay = ref.watch(onThisDayProvider).value ?? const <MediaFile>[];
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Compartir'),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ComposerScreen())),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [scheme.primary, scheme.tertiary]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.family_restroom, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(session.family.name,
                      overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            actions: const [InboxButton(), ChatButton(), SizedBox(width: 4)],
          ),
          const SliverToBoxAdapter(child: MemberCarousel()),
          const SliverToBoxAdapter(child: QuestionCard()),
          ...home.when(
            loading: () => [const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))],
            error: (e, _) => [SliverFillRemaining(child: Center(child: Text('Algo ha fallado: $e')))],
            data: (data) => [
              if (data.upcoming.isNotEmpty) ...[
                const SliverToBoxAdapter(child: SectionTitle('Próximamente')),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: upcomingCardHeight(context),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      itemCount: data.upcoming.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => UpcomingCard(data.upcoming[i]),
                    ),
                  ),
                ),
              ],
              if (onThisDay.isNotEmpty) SliverToBoxAdapter(child: _OnThisDay(onThisDay)),
              const SliverToBoxAdapter(child: SectionTitle('Lo último en la familia')),
              if (data.entries.isEmpty)
                const SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.photo_camera_back_outlined,
                    title: 'Todavía no hay nada',
                    message: 'Pulsa «Compartir» para subir las primeras fotos de la familia.',
                  ),
                ),
              SliverList.builder(
                itemCount: data.entries.length,
                itemBuilder: (_, i) => switch (data.entries[i]) {
                  PostEntry(:final view) => PostCard(view, key: ValueKey(view.post.id)),
                  EventEntry e => EventFeedCard(e),
                  BirthdayEntry b => BirthdayFeedCard(b),
                  CapsuleEntry c => CapsuleFeedCard(c),
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          ),
        ],
      ),
    );
  }
}

class _OnThisDay extends StatelessWidget {
  const _OnThisDay(this.media);
  final List<MediaFile> media;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Un día como hoy'),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: media.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final years = now.year - media[i].memoryDate.year;
              return GestureDetector(
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => PhotoViewer(media: media, initial: i))),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    width: 130,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        MediaThumb(media[i]),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black87],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 10,
                          bottom: 10,
                          child: Text(
                            years == 1 ? 'Hace 1 año' : 'Hace $years años',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
