import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../sync/invite.dart';
import '../../sync/sync_store.dart';
import '../common.dart';

/// Invitación personal: un enlace (y su QR) que lleva a la página de
/// Familink con la descarga para móvil y PC y la invitación lista para
/// copiar. Con [person] = yo, sirve para usar Familink en otro dispositivo
/// mío (el ordenador, una tablet…) sin pedir nada a nadie.
Future<void> showInviteSheet(BuildContext context, WidgetRef ref, Person person) async {
  final session = ref.read(sessionProvider).requireValue!;
  final urls = {
    ...await ref.read(syncServiceProvider).peers(),
    if (ref.read(isNodeProvider)) ...await ref.read(nodeServerProvider).ownUrls(),
  }.toList();
  final isMe = person.id == session.person.id;
  final code = await ref.read(repoProvider).inviteCode(session, person.id, urls, hello: isMe ? null : displayName(person));
  // Con relevo, el enlace abre la página de descarga con la invitación.
  final relay = await ref.read(syncStoreProvider).relayUrl() ??
      urls.map(relayBaseOf).firstWhere((b) => b != null, orElse: () => null);
  final link = Invite.qrFor(code, relay);
  if (!context.mounted) return;
  final name = displayName(person);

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
              isMe ? 'Usar Familink en otro dispositivo tuyo' : 'Invitar a $name',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              isMe
                  ? 'Abre este enlace en el ordenador o en el otro móvil (mándatelo por WhatsApp o por correo, '
                      'o escanea el QR). Ahí se descarga Familink y entras como tú, sin pedir otra invitación.'
                  : 'Mándale este enlace. Al abrirlo, descarga Familink (para móvil o para ordenador) '
                      'y entra directamente con su ficha. También puede escanear el QR con la cámara.',
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: QrImageView(data: link, size: 220),
              ),
            ),
            const SizedBox(height: 16),
            if (urls.isEmpty)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Este dispositivo no conoce ningún servidor de la familia: con esta invitación, el otro '
                    'dispositivo no podrá recibir los datos. Hazla desde el PC de la familia.',
                  ),
                ),
              ),
            Builder(
              builder: (context) => FilledButton.icon(
                icon: const Icon(Icons.share_outlined),
                label: Text(isMe ? 'Enviármelo' : 'Enviar por WhatsApp u otra app'),
                onPressed: () {
                  final box = context.findRenderObject() as RenderBox?;
                  SharePlus.instance.share(ShareParams(
                    text: isMe
                        ? 'Mi acceso a Familink (${session.family.name}). Ábrelo en el otro dispositivo: $link'
                        : '¡Hola, $name! Te invito a ${session.family.name} en Familink, la app de nuestra familia. '
                            'Abre este enlace para instalarla y entrar: $link',
                    sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
                  ));
                },
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copiar el enlace'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: link));
                showMessage(context, 'Enlace copiado');
              },
            ),
            const SizedBox(height: 12),
            Text(
              isMe
                  ? 'Este enlace es tu llave: quien lo abra entra como tú. No se lo pases a nadie.'
                  : 'Este enlace es como una llave de la familia: mándaselo solo a $name.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Enlace general (solo admins): sirve para cualquiera de la familia durante
/// 7 días. Se comparte por WhatsApp o se enseña el QR; quien entra elige su
/// ficha del árbol y los admins reciben un aviso de cada entrada.
Future<void> showGeneralInviteSheet(BuildContext context, WidgetRef ref) async {
  final session = ref.read(sessionProvider).requireValue!;
  final urls = {
    ...await ref.read(syncServiceProvider).peers(),
    if (ref.read(isNodeProvider)) ...await ref.read(nodeServerProvider).ownUrls(),
  }.toList();
  final code = await ref.read(repoProvider).generalInviteCode(session, urls);
  final relay = await ref.read(syncStoreProvider).relayUrl() ??
      urls.map(relayBaseOf).firstWhere((b) => b != null, orElse: () => null);
  final link = Invite.qrFor(code, relay);
  final until = DateTime.now().add(Invite.generalLifetime);
  if (!context.mounted) return;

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
            Text('Enlace para toda la familia', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Vale para cualquiera hasta el ${fmtDay(until)}. Al entrar, cada uno se busca en el árbol '
              '(o escribe su nombre si no está). Te avisaremos de cada persona que entre.',
            ),
            const SizedBox(height: 16),
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: QrImageView(data: link, size: 220),
              ),
            ),
            const SizedBox(height: 16),
            Builder(
              builder: (context) => FilledButton.icon(
                icon: const Icon(Icons.share_outlined),
                label: const Text('Enviar por WhatsApp u otra app'),
                onPressed: () {
                  final box = context.findRenderObject() as RenderBox?;
                  SharePlus.instance.share(ShareParams(
                    text: 'Te invito a ${session.family.name} en Familink, la app de nuestra familia. '
                        'Abre este enlace para instalarla y entrar (vale hasta el ${fmtDay(until)}):\n$link',
                    sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
                  ));
                },
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copiar el enlace'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: link));
                showMessage(context, 'Enlace copiado');
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Es una llave de la familia: mándalo solo a vuestro grupo familiar, no lo publiques.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    ),
  );
}
