import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../design.dart';

const voiceGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF7A4E36), Color(0xFFB07F5A)],
);

String fmtDuration(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// Pestaña «Voces» de Recuerdos (y lista dentro de un perfil).
class StoriesTab extends ConsumerWidget {
  const StoriesTab({super.key, this.narratorId, this.embedded = false});
  final String? narratorId;

  /// Dentro de otra lista (perfil): sin botón flotante ni scroll propio.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(storiesProvider(narratorId));
    final list = stories.ui((items) {
      if (items.isEmpty) {
        return EmptyState(
          icon: Icons.record_voice_over_outlined,
          title: 'Ninguna historia todavía',
          message: narratorId == null
              ? 'Graba a los mayores contando cómo se conocieron, cómo era su casa o qué jugaban de pequeños. '
                  'Es lo más valioso que guardará la familia.'
              : 'Aún no hay historias contadas por esta persona.',
        );
      }
      final cards = [for (final s in items) StoryCard(s)];
      return embedded
          ? Column(children: cards)
          : ListView(padding: EdgeInsets.only(top: 8, bottom: NavClearance.listBottom(context)), children: cards);
    });
    if (embedded) return list;
    return Scaffold(
      floatingActionButton: AboveNav(
        child: FloatingActionButton.extended(
          heroTag: 'grabar-historia',
          icon: const Icon(Icons.mic),
          label: const Text('Grabar una historia'),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecordStoryScreen())),
        ),
      ),
      body: list,
    );
  }
}

class StoryCard extends ConsumerWidget {
  const StoryCard(this.view, {super.key});
  final StoryView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final st = view.story;
    final canDelete = st.recordedByMembershipId == session.membership.id || session.isAdmin;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        decoration: BoxDecoration(gradient: voiceGradient, borderRadius: BorderRadius.circular(22)),
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: PersonAvatar(view.narrator, radius: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName(view.narrator),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(
                        '${fmtShort(st.createdAt)}${view.recordedBy.id != view.narrator.id ? ' · grabada por ${displayName(view.recordedBy)}' : ''}',
                        style: const TextStyle(color: Color(0xF2FFFFFF), fontSize: 15),
                      ),
                    ],
                  ),
                ),
                if (canDelete)
                  IconButton(
                    tooltip: 'Borrar',
                    icon: const Icon(Icons.delete_outline, color: Colors.white70),
                    onPressed: () async {
                      final ok = await confirmAction(context,
                          title: '¿Borrar la historia?', message: 'Se borra para toda la familia.');
                      if (!ok) return;
                      final repo = ref.read(repoProvider);
                      await repo.deleteStory(session, st.id);
                      if (context.mounted) showMessage(context, 'Historia borrada', onUndo: () => repo.restoreStory(st.id));
                    },
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(st.prompt, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            AudioPlayerBar(path: st.audioPath, seconds: st.durationSeconds),
          ],
        ),
      ),
    );
  }
}

/// Botón de reproducir con barra de progreso. Si el audio aún no ha
/// llegado a este dispositivo, lo pide a un servidor.
class AudioPlayerBar extends ConsumerStatefulWidget {
  const AudioPlayerBar({super.key, required this.path, required this.seconds, this.light = true});
  final String path;
  final int seconds;
  final bool light;

  @override
  ConsumerState<AudioPlayerBar> createState() => _AudioPlayerBarState();
}

class _AudioPlayerBarState extends ConsumerState<AudioPlayerBar> {
  // El reproductor se crea al pulsar «Escuchar»: un chat con muchas notas
  // de voz no abre un reproductor por cada una.
  AudioPlayer? _audio;
  AudioPlayer get _player => _audio ??= _create();
  final _subs = <StreamSubscription>[];
  Duration _pos = Duration.zero;
  Duration? _total;
  bool _playing = false;
  bool _loading = false;

  AudioPlayer _create() {
    final player = AudioPlayer();
    _subs
      ..add(player.onPositionChanged.listen((d) => setState(() => _pos = d)))
      ..add(player.onDurationChanged.listen((d) => setState(() => _total = d)))
      ..add(player.onPlayerComplete.listen((_) => setState(() {
            _playing = false;
            _pos = Duration.zero;
          })));
    return player;
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _audio?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.pause();
      setState(() => _playing = false);
      return;
    }
    if (!File(widget.path).existsSync()) {
      setState(() => _loading = true);
      final ok = await ref.read(syncServiceProvider).fetchFile('originales', p.basename(widget.path));
      if (!mounted) return;
      setState(() => _loading = false);
      if (!ok) {
        showMessage(context, 'Este audio está en un servidor que ahora no responde.');
        return;
      }
    }
    await _player.play(DeviceFileSource(widget.path));
    setState(() => _playing = true);
  }

  @override
  Widget build(BuildContext context) {
    final total = _total ?? Duration(seconds: widget.seconds);
    final scheme = Theme.of(context).colorScheme;
    // Sobre el degradado de Voces, blanco; en el resto, el botón principal
    // del tema (negro con icono blanco en claro, blanco con icono negro en
    // oscuro) y la barra del color del texto.
    final fg = widget.light ? Colors.white : scheme.onSurface;
    final buttonBg = widget.light ? Colors.white : scheme.primary;
    final buttonFg = widget.light ? const Color(0xFF8A4B2E) : scheme.onPrimary;
    return Row(
      children: [
        IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor: buttonBg,
            foregroundColor: buttonFg,
            disabledBackgroundColor: buttonBg,
            disabledForegroundColor: buttonFg,
            minimumSize: const Size(52, 52),
          ),
          tooltip: _playing ? 'Pausa' : 'Escuchar',
          onPressed: _loading ? null : _toggle,
          icon: _loading
              ? SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: buttonFg))
              : Icon(_playing ? Icons.pause : Icons.play_arrow, size: 30, color: buttonFg),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: fg,
              inactiveTrackColor: fg.withValues(alpha: 0.3),
              thumbColor: fg,
            ),
            child: Slider(
              value: total.inMilliseconds == 0 ? 0 : (_pos.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0),
              onChanged: (v) => _player.seek(Duration(milliseconds: (v * total.inMilliseconds).round())),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Text('${fmtDuration(_pos.inSeconds)} / ${fmtDuration(total.inSeconds)}',
              style: TextStyle(color: fg, fontFeatures: const [FontFeature.tabularFigures()])),
        ),
      ],
    );
  }
}

/// Grabar una historia: quién la cuenta, sobre qué, y grabar.
class RecordStoryScreen extends ConsumerStatefulWidget {
  const RecordStoryScreen({super.key, this.narratorId});
  final String? narratorId;

  @override
  ConsumerState<RecordStoryScreen> createState() => _RecordStoryScreenState();
}

class _RecordStoryScreenState extends ConsumerState<RecordStoryScreen> with SingleTickerProviderStateMixin {
  final _recorder = AudioRecorder();
  final _customPrompt = TextEditingController();
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late String? _narrator = widget.narratorId;
  String? _prompt;
  String? _recordedPath;
  final _watch = Stopwatch();
  Timer? _ticker;
  bool _recording = false;
  bool _saving = false;

  @override
  void dispose() {
    _ticker?.cancel();
    _pulse.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (!await _recorder.hasPermission()) {
      if (mounted) showMessage(context, 'Hace falta permiso para usar el micrófono.');
      return;
    }
    final dir = await getTemporaryDirectory();
    final path = p.join(dir.path, 'historia_${DateTime.now().millisecondsSinceEpoch}.m4a');
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000, numChannels: 1), path: path);
    _watch
      ..reset()
      ..start();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => setState(() {}));
    _pulse.repeat(reverse: true);
    setState(() {
      _recording = true;
      _recordedPath = null;
    });
  }

  Future<void> _stop() async {
    final path = await _recorder.stop();
    _watch.stop();
    _ticker?.cancel();
    _pulse.stop();
    setState(() {
      _recording = false;
      _recordedPath = path;
    });
  }

  Future<void> _save() async {
    final path = _recordedPath, narrator = _narrator, prompt = _prompt;
    if (path == null || narrator == null || prompt == null) return;
    setState(() => _saving = true);
    await ref.read(repoProvider).saveStory(
          ref.read(sessionProvider).requireValue!,
          narratorId: narrator,
          prompt: prompt,
          recordedPath: path,
          durationSeconds: _watch.elapsed.inSeconds,
        );
    if (!mounted) return;
    Navigator.pop(context);
    showMessage(context, 'Historia guardada');
  }

  @override
  Widget build(BuildContext context) {
    final persons = (ref.watch(personsProvider).value ?? const <PersonView>[]).where((pv) => !pv.person.deceased).toList();
    final t = Theme.of(context).textTheme;
    final ready = _narrator != null && _prompt != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Grabar una historia')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('1. ¿Quién la cuenta?', style: t.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final pv in persons)
                ChoiceChip(
                  avatar: PersonAvatar(pv.person, radius: 12),
                  label: Text(displayName(pv.person)),
                  selected: _narrator == pv.person.id,
                  onSelected: _recording ? null : (_) => setState(() => _narrator = pv.person.id),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('2. ¿Qué va a contar?', style: t.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in storyPrompts)
                ChoiceChip(
                  label: Text(q),
                  selected: _prompt == q,
                  onSelected: _recording ? null : (_) => setState(() => _prompt = q),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _customPrompt,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'U otra pregunta o tema'),
            onChanged: (v) => setState(() => _prompt = v.trim().isEmpty ? null : v.trim()),
          ),
          const SizedBox(height: 28),
          Text('3. Grabar', style: t.titleMedium),
          const SizedBox(height: 16),
          Center(
            child: GestureDetector(
              onTap: !ready || _saving ? null : (_recording ? _stop : _start),
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, child) => Container(
                  width: 140 + (_recording ? _pulse.value * 16 : 0),
                  height: 140 + (_recording ? _pulse.value * 16 : 0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: !ready ? Colors.grey : (_recording ? Colors.red : const Color(0xFF8A4B2E)),
                    boxShadow: [
                      if (_recording)
                        BoxShadow(color: Colors.red.withValues(alpha: 0.4), blurRadius: 20 + _pulse.value * 20),
                    ],
                  ),
                  child: child,
                ),
                child: Icon(_recording ? Icons.stop : Icons.mic, color: Colors.white, size: 64),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              !ready
                  ? 'Elige quién cuenta y sobre qué'
                  : (_recording
                      ? 'Grabando… ${fmtDuration(_watch.elapsed.inSeconds)} · toca para parar'
                      : (_recordedPath == null ? 'Toca para empezar a grabar' : 'Grabación lista (${fmtDuration(_watch.elapsed.inSeconds)})')),
              style: t.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          if (_recordedPath != null && !_recording) ...[
            const SizedBox(height: 16),
            AudioPlayerBar(path: _recordedPath!, seconds: _watch.elapsed.inSeconds, light: false),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.replay),
                    label: const Text('Repetir'),
                    onPressed: _saving ? null : _start,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('Guardar'),
                    onPressed: _saving ? null : _save,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'Consejo: deja que hable sin prisa y sin interrumpir. Lo que cuenta hoy es un regalo para los nietos de mañana.',
            style: t.bodySmall,
          ),
        ],
      ),
    );
  }
}
