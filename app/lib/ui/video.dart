// Vídeos dentro de la app: vista previa (el primer fotograma con un botón
// de reproducir) y reproductor a pantalla completa.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import 'common.dart';

const videoExtensions = {'.mp4', '.mov', '.m4v', '.3gp', '.webm', '.mkv', '.avi'};

bool isVideoName(String name) => videoExtensions.contains(p.extension(name).toLowerCase());

String _fmt(Duration d) {
  final m = d.inMinutes, s = d.inSeconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// Recuadro con el primer fotograma y el botón de reproducir. Al tocarlo se
/// abre a pantalla completa.
class VideoPreview extends StatefulWidget {
  const VideoPreview({super.key, required this.path, this.width = 240});
  final String path;
  final double width;

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  VideoPlayerController? _c;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!File(widget.path).existsSync()) return;
    final c = VideoPlayerController.file(File(widget.path));
    try {
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      setState(() => _c = c);
    } catch (_) {
      await c.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final here = File(widget.path).existsSync();
    final c = _c;
    final ratio = c != null && c.value.aspectRatio > 0 ? c.value.aspectRatio.clamp(0.56, 1.8) : 16 / 9;
    return Semantics(
      button: true,
      label: 'Vídeo. Tocar para verlo',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () {
          if (!here) {
            showMessage(context, 'El vídeo aún se está descargando. Prueba en un momento.');
            return;
          }
          Navigator.push(context, MaterialPageRoute(builder: (_) => VideoScreen(path: widget.path)));
        },
        child: SizedBox(
          width: widget.width,
          child: AspectRatio(
            aspectRatio: ratio.toDouble(),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: const Color(0xFF1C1C1A),
                    child: c != null ? FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(
                      width: c.value.size.width,
                      height: c.value.size.height,
                      child: VideoPlayer(c),
                    )) : null,
                  ),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(color: Color(0x99000000), shape: BoxShape.circle),
                      child: Icon(
                        !here ? Icons.downloading : (_failed ? Icons.videocam_off_outlined : Icons.play_arrow_rounded),
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                  if (c != null)
                    Positioned(
                      right: 8,
                      bottom: 6,
                      child: Text(_fmt(c.value.duration),
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600,
                              shadows: [Shadow(blurRadius: 4)])),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reproductor a pantalla completa, con pausa, barra para moverse y
/// «Descargar».
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key, required this.path});
  final String path;

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  late final VideoPlayerController _c = VideoPlayerController.file(File(widget.path));
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _c.addListener(_tick);
    _c.initialize().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      _c.play();
    }).catchError((Object e) {
      if (mounted) setState(() => _error = 'No se ha podido reproducir este vídeo en este dispositivo.');
    });
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _c.removeListener(_tick);
    _c.dispose();
    super.dispose();
  }

  Future<void> _download() async {
    try {
      if (Platform.isAndroid || Platform.isIOS) {
        if (!await Gal.hasPermission(toAlbum: true) && !await Gal.requestPermission(toAlbum: true)) {
          if (mounted) showMessage(context, 'Hace falta permiso para guardar en la galería.');
          return;
        }
        await Gal.putVideo(widget.path, album: 'Familink');
        if (mounted) showMessage(context, 'Vídeo guardado en la galería (álbum Familink).');
      } else {
        final downloads = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
        final dir = Directory(p.join(downloads.path, 'Familink'));
        await dir.create(recursive: true);
        await File(widget.path).copy(p.join(dir.path, p.basename(widget.path)));
        if (mounted) showMessage(context, 'Vídeo guardado en Descargas\\Familink.');
      }
    } catch (e) {
      if (mounted) showMessage(context, 'No se ha podido guardar: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = _c.value;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Vídeo'),
        actions: [
          IconButton(tooltip: 'Descargar el vídeo', icon: const Icon(Icons.download_outlined), onPressed: _download),
        ],
      ),
      body: _error != null
          ? Center(child: Text(_error!, style: const TextStyle(color: Colors.white, fontSize: 17)))
          : !_ready
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : Column(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => v.isPlaying ? _c.pause() : _c.play(),
                        child: Center(child: AspectRatio(aspectRatio: v.aspectRatio, child: VideoPlayer(_c))),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: v.isPlaying ? 'Pausa' : 'Reproducir',
                              iconSize: 36,
                              color: Colors.white,
                              icon: Icon(v.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                              onPressed: () => v.isPlaying ? _c.pause() : _c.play(),
                            ),
                            Expanded(
                              child: Slider(
                                value: v.position.inMilliseconds.clamp(0, v.duration.inMilliseconds).toDouble(),
                                max: v.duration.inMilliseconds.toDouble().clamp(1, double.infinity),
                                activeColor: Colors.white,
                                inactiveColor: Colors.white24,
                                onChanged: (ms) => _c.seekTo(Duration(milliseconds: ms.round())),
                              ),
                            ),
                            Text('${_fmt(v.position)} / ${_fmt(v.duration)}',
                                style: const TextStyle(color: Colors.white, fontSize: 14)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
