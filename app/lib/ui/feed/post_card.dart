import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../icons.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../download.dart';
import '../design.dart';
import '../family/person_screen.dart';
import '../memories/photo_viewer.dart';
import '../memory_date.dart';
import '../share_text.dart';
import 'post_detail_screen.dart';
import 'comments_sheet.dart';
import 'reactions.dart';

class PostCard extends ConsumerWidget {
  const PostCard(this.view, {super.key, this.inDetail = false});
  final PostView view;

  /// Ya estamos en la publicación abierta: tocarla no abre otra igual.
  final bool inDetail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = view.post;
    final pal = Palette.of(context);
    final session = ref.watch(sessionProvider).requireValue!;
    void openDetail() {
      if (inDetail) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => PostDetailScreen(postId: p.id)));
    }
    void openAuthor() => Navigator.push(
        context, MaterialPageRoute(builder: (_) => PersonScreen(personId: view.author.id)));
    final old = isOldMemory(p.memoryDate, p.publishedAt, p.datePrecision);
    final sameDay = DateUtils.isSameDay(p.memoryDate, p.publishedAt);
    final saved = ref.watch(savedIdsProvider).value?.contains(p.id) ?? false;
    final when = old
        ? (p.datePrecision == 'unknown'
            ? 'Recuerdo antiguo · ${fmtRelative(p.publishedAt)}'
            : 'Recuerdo de ${fmtMemory(p.memoryDate, p.datePrecision)} · ${fmtRelative(p.publishedAt)}')
        : sameDay
            ? fmtRelative(p.publishedAt)
            : '${fmtRelative(p.publishedAt)} · del ${fmtShort(p.memoryDate)}';
    // «Hace 3 horas · Todos»: lo publicado lo ve toda la familia.
    final meta = '${when[0].toUpperCase()}${when.substring(1)} · Todos';
    final hasPhotos = view.media.isNotEmpty;

    // Autor: encima de la foto (con un velo) o, sin fotos, arriba del texto.
    final author = InkWell(
      onTap: openAuthor,
      child: Container(
        padding: EdgeInsets.fromLTRB(16, 16, 8, hasPhotos ? 24 : 8),
        decoration: hasPhotos
            ? BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [pal.authorFade, pal.authorFade.withValues(alpha: 0)],
                ),
              )
            : null,
        child: Row(
          children: [
            PersonAvatar(view.author, radius: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(displayName(view.author),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: mono(14, pal.authorText, weight: FontWeight.w500)),
                  Text(meta, maxLines: 2, overflow: TextOverflow.ellipsis, style: mono(13, pal.authorMeta)),
                ],
              ),
            ),
            if (hasPhotos)
              IconButton(
                tooltip: view.media.length == 1 ? 'Descargar la foto' : 'Descargar las fotos',
                icon: Icon(Icons.download_outlined, size: 26, color: pal.authorText),
                onPressed: () => downloadMedia(context, view.media),
              ),
          ],
        ),
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 28),
      decoration: BoxDecoration(color: pal.card, borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasPhotos)
            Stack(
              children: [
                DoubleTapLike(
                  onLike: () => ref.read(repoProvider).like(p.id, session.membership.id, kind: mainReaction(ref)),
                  child: PhotoPager(view.media),
                ),
                Positioned(left: 0, right: 0, top: 0, child: author),
              ],
            )
          else
            author,
          if (p.body.isNotEmpty)
            InkWell(
              onTap: openDetail,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: MoreText(
                  p.body,
                  maxLines: hasPhotos ? 3 : 6,
                  style: TextStyle(
                    fontSize: hasPhotos ? 16 : 20,
                    height: hasPhotos ? 1.25 : 1.3,
                    color: pal.cardText,
                  ),
                ),
              ),
            ),
          // «😍❤️👏 6 ······ 4 comentarios»: los dos abren la hoja de
          // comentarios y reacciones.
          if (view.reactionCounts.isNotEmpty || view.comments > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: Row(
                children: [
                  if (view.reactionCounts.isNotEmpty)
                    TextButton(
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                      onPressed: () => showCommentsSheet(context, p.id),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        for (final e in (view.reactionCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(3))
                          ReactionGlyph(e.key, size: 16),
                        const SizedBox(width: 6),
                        Text('${view.reactionCounts.values.fold<int>(0, (a, b) => a + b)}',
                            style: TextStyle(fontSize: 15, color: pal.cardText)),
                      ]),
                    ),
                  const Spacer(),
                  if (view.comments > 0)
                    TextButton(
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                      onPressed: () => showCommentsSheet(context, p.id),
                      child: Text('${view.comments} ${view.comments == 1 ? 'comentario' : 'comentarios'}',
                          style: TextStyle(fontSize: 15, color: pal.cardText)),
                    ),
                ],
              ),
            ),
          // Reaccionar · Comentar · Compartir · Guardar. La letra de esta fila
          // no pasa de un tamaño para que quepan los cuatro en el móvil.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.1,
            child: Container(
              margin: const EdgeInsets.fromLTRB(8, 12, 8, 8),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(color: pal.actions, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Expanded(child: ReactionButton(view)),
                  Expanded(
                    child: PostAction(
                      icon: const Icon(PhosphorIconsRegular.chatCircle),
                      label: 'Comentar',
                      count: view.comments,
                      tooltip: view.comments == 0 ? null : '${view.comments} comentarios',
                      onTap: () => showCommentsSheet(context, p.id, write: true),
                    ),
                  ),
                  Expanded(
                    child: Builder(
                      builder: (context) => PostAction(
                        icon: const Icon(PhosphorIconsRegular.shareFat),
                        label: 'Compartir',
                        tooltip: 'Contarlo por WhatsApp u otra app (sin las fotos)',
                        onTap: () => shareOutside(context, ref, postShareText(view)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PostAction(
                      icon: Icon(saved ? PhosphorIconsFill.bookmarkSimple : PhosphorIconsRegular.bookmarkSimple),
                      label: saved ? 'Guardada' : 'Guardar',
                      tooltip: saved ? 'Quitar de mis guardadas' : 'Guardar en el móvil o en Familink',
                      selected: saved,
                      onTap: () => saveSheet(context, ref, view, saved: saved),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fotos de una publicación, una a una a lo ancho (cuadradas), con «1/3»
/// abajo en el centro y puntos debajo de la foto. Al tocar se abre a pantalla completa.
class PhotoPager extends StatefulWidget {
  const PhotoPager(this.media, {super.key});
  final List<MediaFile> media;

  @override
  State<PhotoPager> createState() => _PhotoPagerState();
}

class _PhotoPagerState extends State<PhotoPager> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final media = widget.media;
    final many = media.length > 1;
    final k = Tokens.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  itemCount: media.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, i) => GestureDetector(
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => PhotoViewer(media: media, initial: i))),
                    child: MediaThumb(media[i]),
                  ),
                ),
                if (many)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 16,
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            color: const Color(0x66F6F6F4),
                            child: Text('${_page + 1}/${media.length}', style: mono(14, const Color(0xFF1A1A1A))),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        // Puntos debajo de la foto: el de la que se ve, oscuro.
        if (many)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < media.length && i < 10; i++)
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _page ? k.text : k.storyBorder,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Una foto a lo ancho; varias, en mosaico con «+N».
class PhotoGrid extends StatelessWidget {
  const PhotoGrid(this.media, {super.key});
  final List<MediaFile> media;

  @override
  Widget build(BuildContext context) {
    if (media.isEmpty) return const SizedBox.shrink();
    void open(int i) => Navigator.push(
        context, MaterialPageRoute(builder: (_) => PhotoViewer(media: media, initial: i)));
    Widget tile(int i, {bool more = false}) => GestureDetector(
          onTap: () => open(i),
          child: Stack(
            fit: StackFit.expand,
            children: [
              MediaThumb(media[i]),
              if (more)
                Container(
                  color: Colors.black54,
                  alignment: Alignment.center,
                  child: Text('+${media.length - 3}',
                      style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        );

    if (media.length == 1) return AspectRatio(aspectRatio: 4 / 3, child: tile(0));
    if (media.length == 2) {
      return AspectRatio(
        aspectRatio: 2,
        child: Row(children: [
          Expanded(child: tile(0)),
          const SizedBox(width: 3),
          Expanded(child: tile(1)),
        ]),
      );
    }
    // Tres o más: una grande a la izquierda y dos apiladas a la derecha.
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Row(
        children: [
          Expanded(flex: 2, child: tile(0)),
          const SizedBox(width: 3),
          Expanded(
            child: Column(children: [
              Expanded(child: tile(1)),
              const SizedBox(height: 3),
              Expanded(child: tile(2, more: media.length > 3)),
            ]),
          ),
        ],
      ),
    );
  }
}


/// Texto que se corta a [maxLines] líneas con «Ver más» para leerlo entero
/// ahí mismo (6 líneas en un mensaje, 3 en el pie de una foto).
class MoreText extends StatefulWidget {
  const MoreText(this.text, {super.key, required this.maxLines, required this.style});
  final String text;
  final int maxLines;
  final TextStyle style;

  @override
  State<MoreText> createState() => _MoreTextState();
}

class _MoreTextState extends State<MoreText> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    if (_open) return Text(widget.text, style: widget.style);
    return LayoutBuilder(builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(text: widget.text, style: widget.style),
        maxLines: widget.maxLines,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: box.maxWidth);
      final cut = painter.didExceedMaxLines;
      painter.dispose();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.text, maxLines: widget.maxLines, overflow: TextOverflow.ellipsis, style: widget.style),
          if (cut)
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(48, 40),
                foregroundColor: widget.style.color,
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              onPressed: () => setState(() => _open = true),
              child: const Text('Ver más'),
            ),
        ],
      );
    });
  }
}


/// Hoja «Guardar» (Figma, «Hoja Guardar foto»): en el móvil (las fotos a
/// la galería) o en Familink (en «Guardadas» de tu perfil). Sin fotos, va
/// directo a Familink.
Future<void> saveSheet(BuildContext context, WidgetRef ref, PostView view, {required bool saved}) async {
  final me = ref.read(sessionProvider).requireValue!.person.id;
  Future<void> toFamilink() async {
    await ref.read(repoProvider).setSaved(me, view.post.id, !saved);
    if (context.mounted) showMessage(context, saved ? 'Quitada de «Guardadas»' : 'Guardada en tu perfil, en «Guardadas»');
  }

  if (view.media.isEmpty) return toFamilink();
  final choice = await showModalBottomSheet<String>(
    context: context,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(view.media.length == 1 ? 'Guardar foto' : 'Guardar fotos',
                  style: Theme.of(sheet).textTheme.titleLarge),
            ),
            ListTile(
              leading: const Icon(PhosphorIconsRegular.trayArrowDown),
              title: const Text('En mi móvil'),
              subtitle: const Text('Se guarda en la galería'),
              onTap: () => Navigator.pop(sheet, 'movil'),
            ),
            ListTile(
              leading: Icon(saved ? PhosphorIconsFill.bookmarkSimple : PhosphorIconsRegular.bookmarkSimple),
              title: Text(saved ? 'Quitar de Familink' : 'En Familink'),
              subtitle: Text(saved ? 'Ya está en «Guardadas» de tu perfil' : 'En «Guardadas» de tu perfil'),
              onTap: () => Navigator.pop(sheet, 'familink'),
            ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted) return;
  if (choice == 'movil') await downloadMedia(context, view.media);
  if (choice == 'familink') await toFamilink();
}
