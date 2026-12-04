import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../data/backup.dart';
import '../../data/providers.dart';
import '../common.dart';

/// Copias de seguridad y comprobación de los archivos.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  String? _progress;
  IntegrityReport? _report;

  bool get _busy => _progress != null;

  Future<void> _export() async {
    setState(() => _progress = 'Preparando la copia…');
    try {
      final file = await ref.read(backupProvider).export(onProgress: (m) => setState(() => _progress = m));
      setState(() => _progress = null);
      if (!mounted) return;
      if (Platform.isAndroid || Platform.isIOS) {
        // En el móvil: compartir para guardarla en Archivos, Drive, un PC…
        await SharePlus.instance.share(ShareParams(
          files: [XFile(file.path)],
          subject: 'Copia de la familia',
          text: 'Copia de seguridad de la familia. Guárdala en un sitio seguro.',
        ));
      } else {
        final dir = await FilePicker.getDirectoryPath(dialogTitle: '¿Dónde guardo la copia?');
        if (dir == null) return;
        final target = p.join(dir, p.basename(file.path));
        await file.copy(target);
        await file.delete();
        if (mounted) showMessage(context, 'Copia guardada en $target');
      }
    } catch (e) {
      setState(() => _progress = null);
      if (mounted) showMessage(context, 'No se pudo crear la copia: $e');
    }
  }

  Future<void> _check() async {
    setState(() {
      _progress = 'Comprobando…';
      _report = null;
    });
    final r = await ref.read(backupProvider).check(onProgress: (m) => setState(() => _progress = m));
    setState(() {
      _progress = null;
      _report = r;
    });
  }

  Future<void> _repair() async {
    final r = _report;
    if (r == null) return;
    setState(() => _progress = 'Recuperando desde los servidores…');
    final fixed = await ref.read(backupProvider).repair(r, includeMissingOriginals: ref.read(isNodeProvider));
    setState(() => _progress = null);
    if (mounted) showMessage(context, fixed == 0 ? 'No se ha podido recuperar nada ahora mismo.' : 'Recuperados $fixed archivos.');
    await _check();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).requireValue!;
    final isNode = ref.watch(isNodeProvider);
    final t = Theme.of(context).textTheme;
    final r = _report;

    return Scaffold(
      appBar: AppBar(title: const Text('Copias de seguridad')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.tertiary]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: Colors.white, size: 40),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Los recuerdos son de la familia. Una copia es un .zip normal que se abre sin la app: '
                    'fotos originales por año y todos los datos en texto.',
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_busy)
            Card(
              child: ListTile(
                leading: const SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 3)),
                title: Text(_progress!),
              ),
            ),
          const SectionTitle('Exportar'),
          Text(
            session.isAdmin
                ? 'Crea un .zip con toda la familia. ${isNode ? 'Este equipo tiene todos los originales.' : 'Incluye los originales que haya en este móvil; los que estén solo en el servidor van en la copia que hagas desde el PC.'}'
                : 'Solo quien administra la familia puede exportarla entera.',
            style: t.bodyLarge,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.archive_outlined),
            label: const Text('Exportar una copia'),
            onPressed: session.isAdmin && !_busy ? _export : null,
          ),
          const SizedBox(height: 8),
          Text(
            'La copia incluye la clave de la familia: guárdala donde guardarías una llave de casa.',
            style: t.bodySmall,
          ),
          const SectionTitle('Comprobar los archivos'),
          Text(
            'Revisa que cada foto está entera comparando su contenido con su huella digital, '
            'y recupera desde los servidores las que estén estropeadas.',
            style: t.bodyLarge,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.fact_check_outlined),
            label: const Text('Comprobar ahora'),
            onPressed: _busy ? null : _check,
          ),
          if (r != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Line(Icons.check_circle, Colors.green, '${r.ok} fotos enteras'),
                    if (r.damaged.isNotEmpty)
                      _Line(Icons.error, Theme.of(context).colorScheme.error, '${r.damaged.length} estropeadas'),
                    if (r.missing.isNotEmpty)
                      _Line(
                        Icons.cloud_outlined,
                        Colors.blueGrey,
                        isNode
                            ? '${r.missing.length} originales que faltan en este servidor'
                            : '${r.missing.length} originales solo en los servidores (normal en un móvil)',
                      ),
                    if (r.missingThumbs.isNotEmpty)
                      _Line(Icons.image_not_supported_outlined, Colors.orange, '${r.missingThumbs.length} miniaturas que faltan'),
                    if (r.damaged.isNotEmpty || r.missingThumbs.isNotEmpty || (isNode && r.missing.isNotEmpty)) ...[
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        icon: const Icon(Icons.healing),
                        label: const Text('Reparar desde los servidores'),
                        onPressed: _busy ? null : _repair,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.color, this.text);
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
        ]),
      );
}

/// Restaurar una copia en un dispositivo sin familia.
class RestoreScreen extends ConsumerStatefulWidget {
  const RestoreScreen({super.key});

  @override
  ConsumerState<RestoreScreen> createState() => _RestoreScreenState();
}

class _RestoreScreenState extends ConsumerState<RestoreScreen> {
  BackupSummary? _summary;
  String? _personId;
  String? _progress;
  String? _error;

  Future<void> _pick() async {
    setState(() => _error = null);
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Elige la copia de la familia (.zip)',
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    if (picked == null) return;
    setState(() => _progress = 'Leyendo la copia…');
    try {
      // En Android el archivo puede no tener ruta: se copia a una temporal.
      var path = picked.path;
      if (path == null) {
        final tmp = File(p.join(Directory.systemTemp.path, 'restaurar.zip'));
        final sink = tmp.openWrite();
        await sink.addStream(picked.readAsByteStream());
        await sink.close();
        path = tmp.path;
      }
      final s = await ref.read(backupProvider).inspect(path);
      setState(() {
        _summary = s;
        _progress = null;
      });
    } catch (e) {
      setState(() {
        _progress = null;
        _error = 'No se ha podido leer: $e';
      });
    }
  }

  Future<void> _restore() async {
    final s = _summary, person = _personId;
    if (s == null || person == null) return;
    setState(() => _progress = 'Restaurando…');
    try {
      await ref.read(backupProvider).restore(s.path, person, onProgress: (m) => setState(() => _progress = m));
      await ref.read(repoProvider).finishJoinIfReady();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() {
        _progress = null;
        _error = 'No se ha podido restaurar: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _summary;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Restaurar desde una copia')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (s == null) ...[
            const Text('Elige el archivo .zip de una copia de la familia. Lo habrá creado un administrador '
                'desde Familia → Copias de seguridad.'),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.folder_open),
              label: const Text('Elegir la copia'),
              onPressed: _progress == null ? _pick : null,
            ),
          ] else ...[
            Text(s.familyName, style: t.headlineSmall),
            Text('Copia del ${fmtDay(s.createdAt)} · ${s.photos} fotos'),
            const SizedBox(height: 24),
            Text('¿Quién eres?', style: t.titleMedium),
            const SizedBox(height: 8),
            for (final (id, name) in s.persons)
              Card(
                color: _personId == id ? Theme.of(context).colorScheme.primaryContainer : null,
                child: ListTile(
                  leading: Icon(_personId == id ? Icons.check_circle : Icons.person_outline),
                  title: Text(name),
                  onTap: () => setState(() => _personId = id),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _personId != null && _progress == null ? _restore : null,
              child: const Text('Restaurar'),
            ),
          ],
          if (_progress != null) ...[
            const SizedBox(height: 24),
            Row(children: [
              const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3)),
              const SizedBox(width: 12),
              Expanded(child: Text(_progress!)),
            ]),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
    );
  }
}
