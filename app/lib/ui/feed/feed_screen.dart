import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../design.dart';
import '../settings_screen.dart';
import 'download_banner.dart';
import 'event_cards.dart';
import 'home_top.dart';
import 'member_carousel.dart';
import 'post_card.dart';

/// Inicio, según el diseño de Figma: arriba, sobre un fondo con manchas de
/// color, la cabecera, las historias, el próximo plan, un recuerdo y la
/// pregunta; debajo, en una hoja redondeada, lo compartido por la familia.
class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    final pal = Palette.of(context);

    Widget sheet(List<Widget> slivers) => DecoratedSliver(
          decoration: BoxDecoration(
            color: pal.sheet,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          sliver: SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
            sliver: SliverMainAxisGroup(slivers: slivers),
          ),
        );

    // Publicar se hace desde el «+» de la barra, igual en todas las pantallas.
    return Scaffold(
      backgroundColor: pal.sheet.withValues(alpha: 1),
      body: Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: pal.backdrop.last)),
          const Positioned(left: 0, right: 0, top: 0, child: Backdrop()),
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: SafeArea(bottom: false, child: const HomeHeader())),
              const SliverToBoxAdapter(child: UpdateBanner()),
              const SliverToBoxAdapter(child: DownloadBanner()),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              const SliverToBoxAdapter(child: MemberCarousel()),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ...home.when(
                loading: () => [const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))],
                error: (e, _) => [SliverFillRemaining(child: Center(child: Text('Algo ha fallado: $e')))],
                data: (data) => [
                  SliverToBoxAdapter(child: HomeHighlights(data)),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  sheet([
                    if (data.entries.isEmpty)
                      const SliverToBoxAdapter(
                        child: EmptyState(
                          icon: Icons.photo_camera_back_outlined,
                          title: 'Todavía no hay nada',
                          message: 'Pulsa «Subir», abajo, para compartir las primeras fotos de la familia.',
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
                  ]),
                  SliverFillRemaining(hasScrollBody: false, child: ColoredBox(color: pal.sheet)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
