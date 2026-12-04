import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/providers.dart';
import '../../sync/invite.dart';
import '../../sync/node_server.dart';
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

  Future<void> _join() async {
    final invite = Invite.tryParse(_code.text);
    if (invite == null) {
      setState(() => _error = 'Ese código no es válido. Cópialo entero, empieza por FAMILIA1-');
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
          const Text(
            'Pide a alguien de tu familia que te enseñe su código de invitación '
            '(Familia → Invitar a alguien). Escanea el QR con la cámara o pega el código.',
          ),
          const SizedBox(height: 16),
          if (Platform.isAndroid || Platform.isIOS) ...[
            FilledButton.icon(
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Escanear el QR'),
              onPressed: () async {
                final code = await Navigator.push<String>(
                    context, MaterialPageRoute(builder: (_) => const QrScanScreen()));
                if (code == null) return;
                setState(() => _code.text = code);
                await _join();
              },
            ),
            const SizedBox(height: 24),
            const Text('O pega el código:'),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: _code,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(labelText: 'Código de invitación', errorText: _error),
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

/// Cámara para leer el QR de invitación. Devuelve el código leído.
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Escanear el QR'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (_done) return;
              for (final b in capture.barcodes) {
                final v = b.rawValue;
                // Solo códigos de invitación de la familia.
                if (v != null && Invite.tryParse(v) != null) {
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
          const Positioned(
            bottom: 48,
            left: 24,
            right: 24,
            child: Text(
              'Apunta al QR de la pantalla de quien te invita',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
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
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 24),
            Text('Uniéndote a $familyName', style: t.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            ValueListenableBuilder(
              valueListenable: sync.status,
              builder: (_, s, __) => Text(
                s.peers == 0
                    ? 'Esperando a que te envíen los datos de la familia.'
                    : (s.lastError ?? 'Recibiendo los datos de la familia…'),
                textAlign: TextAlign.center,
              ),
            ),
            if (isNode) ...[
              const SizedBox(height: 32),
              Text('Este equipo será un servidor de la familia', style: t.titleMedium),
              const SizedBox(height: 8),
              const Text(
                'Desde el móvil de un administrador: Familia → Dispositivos y servidores → '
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
                final ok = await confirmAction(context,
                    title: '¿Cancelar?', message: 'Podrás volver a usar el código más tarde.', action: 'Cancelar unión');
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
