import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../sync/invite.dart';
import '../../sync/sync_store.dart';
import '../common.dart';

/// Muestra el código (y su QR) para que [person] entre desde otro dispositivo.
Future<void> showInviteSheet(BuildContext context, WidgetRef ref, Person person) async {
  final session = ref.read(sessionProvider).requireValue!;
  final urls = {
    ...await ref.read(syncServiceProvider).peers(),
    if (ref.read(isNodeProvider)) ...await ref.read(nodeServerProvider).ownUrls(),
  }.toList();
  final code = await ref.read(repoProvider).inviteCode(session, person.id, urls);
  // Con relevo, el QR abre una página de descarga si el móvil no tiene la app.
  final relay = await ref.read(syncStoreProvider).relayUrl() ??
      urls.map(relayBaseOf).firstWhere((b) => b != null, orElse: () => null);
  final qr = Invite.qrFor(code, relay);
  if (!context.mounted) return;
  final isMe = person.id == session.person.id;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isMe ? 'Conectar otro dispositivo tuyo' : 'Invitar a ${displayName(person)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              isMe
                  ? 'En el otro dispositivo, abre la app y pulsa «Tengo un código de invitación». '
                      'Escanea este QR o pega el código.'
                  : 'En su móvil, que abra la app y pulse «Tengo un código de invitación». '
                      'Entrará directamente con su ficha.'
                      '${relay != null ? ' Si aún no tiene la app, que escanee el QR con la cámara: le llevará a la descarga.' : ''}',
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: QrImageView(data: qr, size: 220),
              ),
            ),
            const SizedBox(height: 16),
            if (urls.isEmpty)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Todavía no hay ningún servidor de la familia. El otro dispositivo esperará '
                    'hasta que le envíes los datos desde «Dispositivos y servidores».',
                  ),
                ),
              ),
            SelectableText(code, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copiar código'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: code));
                showMessage(context, 'Código copiado');
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Este código es como una llave de la familia: compártelo solo con esa persona.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    ),
  );
}
