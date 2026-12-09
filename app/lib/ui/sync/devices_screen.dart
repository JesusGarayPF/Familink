import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../sync/node_server.dart';
import '../../sync/relay_link.dart';
import '../../sync/sync_store.dart';
import '../common.dart';
import 'invite_sheet.dart';

/// Dispositivos y servidores: estado de la sincronización, servidores de
/// la familia y conexión de dispositivos nuevos.
class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  int _refresh = 0;

  Future<({List<String> urls, Map<String, ({DateTime? lastOk, String? error})> status})> _loadPeers() async => (
        urls: await ref.read(syncServiceProvider).peers(),
        status: await ref.read(syncStoreProvider).peerStatus(),
      );

  Future<void> _addServer() async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Añadir servidor'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Escribe la dirección que muestra el PC servidor, por ejemplo 192.168.1.20'),
            const SizedBox(height: 12),
            TextField(
              controller: c,
              autofocus: true,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(labelText: 'Dirección', hintText: 'http://192.168.1.20:47800'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Añadir')),
        ],
      ),
    );
    if (ok != true || c.text.trim().isEmpty) return;
    final session = ref.read(sessionProvider).requireValue!;
    await ref.read(repoProvider).ensureFamilyKey(session);
    await ref.read(syncStoreProvider).addPeer(c.text);
    setState(() => _refresh++);
    await ref.read(syncServiceProvider).syncNow();
    if (mounted) setState(() => _refresh++);
  }

  Future<void> _editRelay() async {
    final store = ref.read(syncStoreProvider);
    final c = TextEditingController(text: await store.relayUrl() ?? '');
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Relevo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dirección del relevo que une este PC con los móviles que están fuera de casa. '
              'Déjala vacía para no usar relevo.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: c,
              autofocus: true,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Dirección',
                hintText: 'https://familia-relevo.ejemplo.workers.dev',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Guardar')),
        ],
      ),
    );
    if (ok != true) return;
    await store.setRelayUrl(c.text);
    await ref.read(nodeServerProvider).relayChanged();
    if (mounted) setState(() => _refresh++);
  }

  Widget _relayTile(BuildContext context, bool isAdmin) {
    final server = ref.watch(nodeServerProvider);
    return ValueListenableBuilder(
      valueListenable: server.relayState,
      builder: (context, st, _) {
        final (icon, color, title, sub) = switch (st) {
          null => (Icons.public_off, Colors.grey, 'Sin relevo',
              'Los móviles solo sincronizan cuando están en la wifi de casa.'),
          RelayState.connected => (Icons.public, Colors.green, 'Conectado al relevo',
              'Los móviles de la familia llegan a este PC desde cualquier sitio mientras esté encendido.'),
          RelayState.connecting => (Icons.sync, Colors.orange, 'Conectando con el relevo…', 'Un momento.'),
          RelayState.offline => (Icons.cloud_off, Colors.orange, 'Sin conexión con el relevo',
              'Se reintenta solo. Comprueba que este PC tiene internet.'),
          RelayState.rejected => (Icons.block, Theme.of(context).colorScheme.error, 'El relevo no acepta este PC',
              'Otro equipo está usando su sitio en el relevo. Avisa a quien mantiene la app.'),
        };
        return ListTile(
          leading: Icon(icon, color: color, size: 32),
          title: Text(title),
          subtitle: Text(sub),
          trailing: isAdmin
              ? IconButton(tooltip: 'Cambiar el relevo', icon: const Icon(Icons.edit_outlined), onPressed: _editRelay)
              : null,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).requireValue!;
    final sync = ref.watch(syncServiceProvider);
    final store = ref.watch(syncStoreProvider);
    final isNode = ref.watch(isNodeProvider);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Dispositivos y servidores')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ValueListenableBuilder(
            valueListenable: sync.status,
            builder: (context, s, _) {
              final ok = s.lastError == null && s.lastOk != null;
              final color = s.peers == 0
                  ? Colors.grey
                  : (ok ? Colors.green : Theme.of(context).colorScheme.error);
              return Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(s.peers == 0 ? Icons.cloud_off : (ok ? Icons.cloud_done : Icons.cloud_sync),
                          color: color, size: 40),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.running
                                  ? 'Sincronizando…'
                                  : s.peers == 0
                                      ? 'Sin servidores'
                                      : (ok ? 'Sincronizado' : 'Sin conexión'),
                              style: t.titleMedium,
                            ),
                            Text(
                              s.peers == 0
                                  ? 'Todo se guarda solo en este dispositivo.'
                                  : [
                                      if (s.lastOk != null) 'Última vez ${fmtRelative(s.lastOk!)}',
                                      if (s.lastError != null) s.lastError!,
                                    ].join(' · '),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Sincronizar ahora',
                        onPressed: s.running
                            ? null
                            : () async {
                                await sync.syncNow();
                                if (mounted) setState(() => _refresh++);
                              },
                        icon: const Icon(Icons.sync),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (isNode) ...[
            const SectionTitle('Este equipo es un servidor'),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Guarda la copia completa de los recuerdos y los comparte con los móviles de la familia '
                'mientras esté encendido. Direcciones en tu red:',
              ),
            ),
            FutureBuilder(
              future: NodeServer.localUrls(),
              builder: (_, snap) => Column(
                children: [
                  for (final u in snap.data ?? const <String>[])
                    ListTile(
                      leading: const Icon(Icons.dns_outlined),
                      title: SelectableText(u),
                      trailing: IconButton(
                        tooltip: 'Copiar',
                        icon: const Icon(Icons.copy),
                        onPressed: () => Clipboard.setData(ClipboardData(text: u)),
                      ),
                    ),
                ],
              ),
            ),
            const SectionTitle('Conexión desde fuera de casa'),
            _relayTile(context, session.isAdmin),
          ],
          SectionTitle(
            'Servidores de la familia',
            trailing: session.isAdmin
                ? TextButton.icon(onPressed: _addServer, icon: const Icon(Icons.add), label: const Text('Añadir'))
                : null,
          ),
          FutureBuilder(
            key: ValueKey(_refresh),
            future: _loadPeers(),
            builder: (context, snap) {
              final data = snap.data;
              if (data == null) return const SizedBox(height: 48);
              if (data.urls.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Ninguno todavía. Instala la versión de escritorio en el PC de un administrador '
                    'y añade aquí la dirección que te muestre.',
                  ),
                );
              }
              return Column(
                children: [
                  for (final u in data.urls)
                    ListTile(
                      leading: Icon(
                        data.status[u]?.error == null && data.status[u]?.lastOk != null
                            ? Icons.check_circle
                            : Icons.error_outline,
                        color: data.status[u]?.error == null && data.status[u]?.lastOk != null
                            ? Colors.green
                            : Colors.orange,
                      ),
                      title: Text(u),
                      subtitle: Text(data.status[u]?.error ??
                          (data.status[u]?.lastOk != null
                              ? 'Conectado ${fmtRelative(data.status[u]!.lastOk!)}'
                              : 'Sin probar todavía')),
                      trailing: session.isAdmin
                          ? IconButton(
                              tooltip: 'Quitar',
                              icon: const Icon(Icons.close),
                              onPressed: () async {
                                await store.removePeer(u);
                                setState(() => _refresh++);
                              },
                            )
                          : null,
                    ),
                ],
              );
            },
          ),
          const SectionTitle('Otros dispositivos'),
          ListTile(
            leading: const Icon(Icons.devices_other),
            title: const Text('Usar Familink en otro dispositivo'),
            subtitle: const Text('Un móvil, una tablet o un PC (que también hará de servidor), entrando como tú'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showInviteSheet(context, ref, session.person),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Todo lo que viaja entre dispositivos va cifrado con la clave de la familia, también '
              'cuando pasa por el relevo: el relevo solo lo transporta y no puede leerlo.',
            ),
          ),
        ],
      ),
    );
  }
}
