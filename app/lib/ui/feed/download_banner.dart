import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../sync/mobile_data.dart';
import '../../sync/sync_service.dart';

/// Aviso en Inicio mientras llegan las cosas de la familia (al unirse, o
/// tras mucho tiempo sin abrir la app). Se puede usar la app mientras: lo
/// que falta va apareciendo. Con datos móviles y muchas fotos, pregunta
/// antes de gastar datos.
class DownloadBanner extends ConsumerStatefulWidget {
  const DownloadBanner({super.key});

  @override
  ConsumerState<DownloadBanner> createState() => _DownloadBannerState();
}

class _DownloadBannerState extends ConsumerState<DownloadBanner> {
  /// «Esperar al wifi»: no se vuelve a preguntar hasta abrir la app otra vez.
  bool _wait = false;

  /// Solo se enseña el progreso si hay bastante que bajar.
  static const _worthShowing = 10;

  @override
  Widget build(BuildContext context) {
    final sync = ref.watch(syncServiceProvider);
    return ValueListenableBuilder(
      valueListenable: sync.status,
      builder: (context, s, _) => ValueListenableBuilder(
        valueListenable: sync.filesStatus,
        builder: (context, f, _) => _build(context, sync, s, f),
      ),
    );
  }

  Widget _build(BuildContext context, SyncService sync, SyncStatus s, FilesStatus f) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget card({required IconData icon, required String title, required String text, Widget? bottom}) => Card(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          color: scheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(icon, color: scheme.onSecondaryContainer),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(title, style: t.titleMedium?.copyWith(color: scheme.onSecondaryContainer))),
                ]),
                const SizedBox(height: 6),
                Text(text, style: t.bodyMedium?.copyWith(color: scheme.onSecondaryContainer)),
                if (bottom != null) ...[const SizedBox(height: 12), bottom],
              ],
            ),
          ),
        );

    if (f.waitingForWifi && !_wait) {
      final mb = (f.pending * thumbBytes / (1024 * 1024)).ceil();
      return card(
        icon: Icons.signal_cellular_alt,
        title: 'Faltan ${f.pending} fotos de la familia',
        text: 'Estás con datos móviles. Son unos $mb MB: las bajamos en cuanto tengas wifi, o ahora si prefieres.',
        bottom: Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.icon(
            icon: const Icon(Icons.download),
            label: const Text('Bajarlas ahora'),
            onPressed: () {
              sync.mobileDataAllowed = true;
              sync.syncFiles();
            },
          ),
          TextButton(onPressed: () => setState(() => _wait = true), child: const Text('Esperar al wifi')),
        ]),
      );
    }
    if (s.running && (s.step?.startsWith('Recibiendo') ?? false)) {
      return card(
        icon: Icons.downloading,
        title: 'Trayendo las cosas de la familia…',
        text: 'Puedes ir usando la app: lo que falta irá apareciendo solo.',
        bottom: const LinearProgressIndicator(),
      );
    }
    if (f.downloading && f.pending + f.done >= _worthShowing) {
      final total = f.pending + f.done;
      return card(
        icon: Icons.photo_library_outlined,
        title: 'Trayendo fotos de la familia: ${f.done} de $total',
        text: 'Puedes usar la app mientras; las fotos irán apareciendo.',
        bottom: LinearProgressIndicator(value: total == 0 ? null : f.done / total),
      );
    }
    return const SizedBox.shrink();
  }
}
