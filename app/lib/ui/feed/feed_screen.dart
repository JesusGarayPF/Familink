import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../chat/chats_screen.dart';
import '../common.dart';
import '../inbox/inbox_screen.dart';
import '../settings_screen.dart';
import 'download_banner.dart';
import 'event_cards.dart';
import 'highlights.dart';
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

    // Publicar se hace desde el «+» de la barra, igual en todas las pantallas.
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            toolbarHeight: 68,
            title: Tooltip(message: session.family.name, child: const FamilinkLogo()),
            actions: const [ChatButton(), InboxButton(), SizedBox(width: 8)],
          ),
          const SliverToBoxAdapter(child: UpdateBanner()),
          const SliverToBoxAdapter(child: DownloadBanner()),
          const SliverToBoxAdapter(child: MemberCarousel()),
          const SliverToBoxAdapter(child: QuestionCard()),
          ...home.when(
            loading: () => [const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))],
            error: (e, _) => [SliverFillRemaining(child: Center(child: Text('Algo ha fallado: $e')))],
            data: (data) => [
              SliverToBoxAdapter(child: Highlights(data)),
              const SliverToBoxAdapter(child: SectionTitle('Lo último en la familia')),
              if (data.entries.isEmpty)
                const SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.photo_camera_back_outlined,
                    title: 'Todavía no hay nada',
                    message: 'Pulsa el «+» de abajo para subir las primeras fotos de la familia.',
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
