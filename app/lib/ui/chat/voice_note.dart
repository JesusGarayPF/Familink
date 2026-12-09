import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../common.dart';
import '../stories/stories.dart' show fmtDuration;

/// Lo más largo que puede durar una nota de voz.
const maxVoiceNote = Duration(minutes: 5);

/// Graba una nota de voz para el chat. Empieza a grabar al abrirse; «Enviar»
/// la termina y la devuelve (ruta y segundos). Sin mantener pulsado nada:
/// es más fácil para los mayores.
Future<(String, int)?> recordVoiceNote(BuildContext context) async {
  final recorder = AudioRecorder();
  try {
    if (!await recorder.hasPermission()) {
      if (context.mounted) showMessage(context, 'Hace falta permiso para usar el micrófono.');
      return null;
    }
    if (!context.mounted) return null;
    return await showModalBottomSheet<(String, int)>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => _Recorder(recorder: recorder),
    );
  } finally {
    await recorder.dispose();
  }
}

class _Recorder extends StatefulWidget {
  const _Recorder({required this.recorder});
  final AudioRecorder recorder;

  @override
  State<_Recorder> createState() => _RecorderState();
}

class _RecorderState extends State<_Recorder> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);
  final _watch = Stopwatch();
  Timer? _ticker;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final dir = await getTemporaryDirectory();
    final path = p.join(dir.path, 'nota_${DateTime.now().millisecondsSinceEpoch}.m4a');
    await widget.recorder
        .start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 48000, numChannels: 1), path: path);
    _watch.start();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (_watch.elapsed >= maxVoiceNote) {
        _finish(send: true);
      } else {
        setState(() {});
      }
    });
    if (mounted) setState(() => _started = true);
  }

  Future<void> _finish({required bool send}) async {
    _ticker?.cancel();
    _watch.stop();
    final path = await widget.recorder.stop();
    if (!mounted) return;
    // Menos de un segundo: se ha tocado sin querer.
    final ok = send && path != null && _watch.elapsed >= const Duration(seconds: 1);
    Navigator.pop(context, ok ? (path, _watch.elapsed.inSeconds.clamp(1, maxVoiceNote.inSeconds)) : null);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: Tween(begin: 0.9, end: 1.1).animate(_pulse),
              child: CircleAvatar(
                radius: 40,
                backgroundColor: scheme.errorContainer,
                child: Icon(Icons.mic, size: 44, color: scheme.error),
              ),
            ),
            const SizedBox(height: 16),
            Text(_started ? 'Grabando… habla ahora' : 'Preparando el micrófono…', style: t.titleLarge),
            const SizedBox(height: 4),
            Text(fmtDuration(_watch.elapsed.inSeconds),
                style: t.headlineMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Cancelar'),
                    onPressed: () => _finish(send: false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.send),
                    label: const Text('Enviar'),
                    onPressed: _started ? () => _finish(send: true) : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
