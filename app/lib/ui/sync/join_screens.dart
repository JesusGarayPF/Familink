import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../sync/invite.dart';
import '../../sync/node_server.dart';
import '../../sync/sync_service.dart';
import '../common.dart';

/// Pegar un código de invitación.
class JoinScreen extends ConsumerStatefulWidget {
  const JoinScreen({super.key});

  @override
  ConsumerState<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends ConsumerState<JoinScreen> {
  final _code = TextEditingController();
  String? _error;

  /// Invitación encontrada ya copiada (desde la página de descarga).
  Invite? _found;

  // Al volver del navegador tras copiarla, se mira otra vez.
  late final _life = AppLifecycleListener(
    onResume: () {
      if (_found == null) _lookInClipboard();
    },
  );

  @override
  void initState() {
    super.initState();
    _life;
    _lookInClipboard();
  }

  @override
  void dispose() {
    _life.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _lookInClipboard() async {
    try {
      final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
      final invite = text == null ? null : Invite.tryParse(text);
      if (invite != null && mounted) {
        setState(() {
          _found = invite;
          _code.text = text!.trim();
        });
      }
    } catch (_) {}
  }

  Future<void> _join() async {
    final invite = Invite.tryParse(_code.text);
    if (invite == null) {
      setState(() => _error = 'Esa invitación no es válida. Copia el enlace entero que te mandaron.');
      return;
    }
    if (invite.expired) {
      setState(
        () => _error =
            'Este enlace caducó el ${fmtDay(invite.expiresAt!)}. '
            'Pide uno nuevo a quien te lo pasó.',
      );
      return;
    }
    await ref.read(repoProvider).startJoin(invite);
    if (ref.read(isNodeProvider)) await ref.read(nodeServerProvider).start();
    ref.read(syncServiceProvider).syncNow();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unirse a una familia')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (_found != null) ...[
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _found!.hello != null
                          ? '¡Hola, ${_found!.hello}! Ya tenemos tu invitación a ${_found!.familyName}.'
                          : 'Ya tenemos tu invitación a ${_found!.familyName}.',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: _join, child: const Text('Entrar')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('¿No es esa? Usa otra:'),
            const SizedBox(height: 8),
          ] else ...[
            const Text(
              'Abre el enlace de invitación que te mandaron y pulsa «Copiar mi invitación»; al volver aquí '
              'aparecerá sola. También puedes escanear su QR o pegar el enlace abajo.',
            ),
            const SizedBox(height: 16),
          ],
          if (Platform.isAndroid || Platform.isIOS) ...[
            FilledButton.icon(
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Escanear el QR'),
              onPressed: () async {
                final code = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(builder: (_) => const QrScanScreen()),
                );
                if (code == null) return;
                setState(() => _code.text = code);
                await _join();
              },
            ),
            const SizedBox(height: 24),
            const Text('O pega el enlace:'),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: _code,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(labelText: 'Enlace o código de invitación', errorText: _error),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.content_paste),
            label: const Text('Pegar'),
            onPressed: () async {
              final data = await Clipboard.getData(Clipboard.kTextPlain);
              if (data?.text != null) setState(() => _code.text = data!.text!);
            },
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _join, child: const Text('Unirme')),
        ],
      ),
    );
  }
}

/// Cámara para leer un QR: por defecto, el de invitación. Devuelve el
/// código leído.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key, this.accept, this.hint = 'Apunta al QR de la pantalla de quien te invita'});

  /// Qué códigos vale (por defecto, solo los de invitación de la familia).
  final bool Function(String code)? accept;
  final String hint;

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Escanear el QR'), backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: Stack(
        alignment: Alignment.center,
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (_done) return;
              for (final b in capture.barcodes) {
                final v = b.rawValue;
                final ok = widget.accept ?? (String c) => Invite.tryParse(c) != null;
                if (v != null && ok(v)) {
                  _done = true;
                  Navigator.pop(context, v);
                  return;
                }
              }
            },
          ),
          // Marco donde poner el QR.
          IgnorePointer(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 4),
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          Positioned(
            bottom: 48,
            left: 24,
            right: 24,
            child: Text(
              widget.hint,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mientras llegan los datos de la familia.
class JoinWaitingScreen extends ConsumerWidget {
  const JoinWaitingScreen({super.key, required this.familyName});
  final String familyName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNode = ref.watch(isNodeProvider);
    final sync = ref.watch(syncServiceProvider);
    final t = Theme.of(context).textTheme;
    final hello = ref.watch(joinHelloProvider).value;
    final candidates = ref.watch(joinCandidatesProvider).value;
    // Enlace general: en cuanto llegan las fichas, cada uno elige la suya.
    if (candidates != null && candidates.isNotEmpty) {
      return _ChooseYourself(familyName: familyName, candidates: candidates);
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 24),
            if (hello != null) Text('¡Hola, $hello!', style: t.headlineMedium, textAlign: TextAlign.center),
            Text('Uniéndote a $familyName', style: t.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            // Lo que está pasando de verdad: conectando, recibiendo (con
            // cuánto), el error concreto o que la invitación no lleva servidor.
            ValueListenableBuilder(
              valueListenable: sync.status,
              builder: (_, s, _) {
                final (text, problem) = switch (s) {
                  // Si el intento anterior falló, se dice por qué aunque ya
                  // se esté reintentando (antes solo se veía «Conectando…»).
                  SyncStatus(running: true, :final step, lastError: final e?)
                      when !(step ?? '').startsWith('Recibiendo') =>
                    (
                      '${step ?? 'Conectando con la familia…'}\n\nEl último intento falló: $e. '
                          'Comprueba que el PC de la familia está encendido con Familink abierto.',
                      true,
                    ),
                  SyncStatus(running: true, :final step) => (step ?? 'Conectando con la familia…', false),
                  SyncStatus(checked: false) => ('Conectando con la familia…', false),
                  SyncStatus(peers: 0) when !isNode => (
                    'Esta invitación no lleva la dirección del PC de la familia, así que no hay a quién '
                        'pedir los datos. Pide una invitación nueva hecha desde el PC de la familia '
                        '(Familia → Invitar a alguien) y pulsa «Cancelar» para usarla.',
                    true,
                  ),
                  SyncStatus(peers: 0) => ('Esperando a que te envíen los datos de la familia.', false),
                  SyncStatus(lastError: final e?) => (
                    '$e. Se vuelve a intentar solo cada poco; deja la app abierta. '
                        'Si dura mucho, comprueba que el PC de la familia está encendido con Familink abierto.',
                    true,
                  ),
                  _ => ('Recibiendo los datos de la familia…', false),
                };
                return Text(
                  text,
                  textAlign: TextAlign.center,
                  style: problem ? t.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.error) : t.bodyLarge,
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              'La primera vez puede tardar unos minutos. Deja la app abierta y el móvil desbloqueado.',
              textAlign: TextAlign.center,
              style: t.bodyMedium,
            ),
            if (isNode) ...[
              const SizedBox(height: 32),
              Text('Este equipo será un servidor de la familia', style: t.titleMedium),
              const SizedBox(height: 8),
              const Text(
                'Desde el móvil de un administrador: Familia → Ajustes → Dispositivos y servidores → '
                'Añadir servidor, y escribe una de estas direcciones:',
              ),
              const SizedBox(height: 8),
              FutureBuilder(
                future: NodeServer.localUrls(),
                builder: (_, snap) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final u in snap.data ?? const <String>[])
                      ListTile(
                        leading: const Icon(Icons.dns_outlined),
                        title: SelectableText(u, style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: () => Clipboard.setData(ClipboardData(text: u)),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: () async {
                final ok = await confirmAction(
                  context,
                  title: '¿Cancelar?',
                  message: 'Podrás volver a usar el código más tarde.',
                  action: 'Cancelar unión',
                );
                if (ok) await ref.read(repoProvider).cancelJoin();
              },
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Enlace general: «¿Ya estás en el árbol?». Quien entra elige su ficha o,
/// si no está, escribe su nombre y se crea una nueva.
class _ChooseYourself extends ConsumerWidget {
  const _ChooseYourself({required this.familyName, required this.candidates});
  final String familyName;
  final List<Person> candidates;

  Future<void> _pick(BuildContext context, WidgetRef ref, Person p) async {
    final ok = await confirmAction(
      context,
      title: '¿Eres ${p.name}?',
      message: 'Entrarás en $familyName con esta ficha. Los administradores recibirán un aviso.',
      action: 'Sí, soy yo',
      cancel: 'No',
    );
    if (ok) await ref.read(repoProvider).joinAs(p.id);
  }

  Future<void> _new(BuildContext context, WidgetRef ref) async {
    final name = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('¿Cómo te llamas?'),
        content: TextField(
          controller: name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Tu nombre', hintText: 'Rosa García'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Entrar')),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) await ref.read(repoProvider).joinAsNew(name.text.trim());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Bienvenido a $familyName', style: t.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('¿Ya estás en el árbol? Búscate y tócate.', style: t.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            for (final p in candidates)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: PersonAvatar(p),
                  title: Text(p.name),
                  subtitle: p.nickname?.isNotEmpty ?? false ? Text(p.nickname!) : null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _pick(context, ref, p),
                ),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: const Text('No estoy: soy nuevo en la familia'),
              onPressed: () => _new(context, ref),
            ),
            const SizedBox(height: 8),
            Text(
              '¿No te encuentras? Espera un momento: puede que aún estén llegando los datos.',
              style: t.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () async {
                final ok = await confirmAction(
                  context,
                  title: '¿Cancelar?',
                  message: 'Podrás volver a usar el enlace mientras no caduque.',
                  action: 'Cancelar unión',
                );
                if (ok) await ref.read(repoProvider).cancelJoin();
              },
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
