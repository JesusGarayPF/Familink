// Administradores y sus dispositivos (#80). Para administrar desde un
// dispositivo, otro dispositivo de admin tiene que confirmarlo; aquí se
// confirman los nuevos y se dan de baja los perdidos.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../sync/role_guard.dart';
import '../app_lock.dart';
import '../common.dart';

/// Hace algo que hay que firmar como admin: pide la huella y, si este
/// dispositivo no está confirmado, lo explica. Devuelve si se hizo.
Future<bool> signedAction(BuildContext context, Future<void> Function() action) async {
  if (!await confirmIdentity('Confirma que eres tú para cambiar los administradores')) return false;
  try {
    await action();
    return true;
  } on SigningUnavailable {
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Este dispositivo aún no está confirmado'),
          content: const Text(
            'Para cambiar administradores desde aquí, otro administrador tiene que confirmar este dispositivo '
            '(le aparece en Notificaciones). También puedes confirmarlo tú desde otro dispositivo tuyo ya '
            'confirmado, en Ajustes › Administradores y dispositivos.',
          ),
          actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Entendido'))],
        ),
      );
    }
    return false;
  }
}

/// Al hacer admin a alguien: qué dispositivos suyos se confirman. null si se
/// cancela. Sin dispositivos publicados, lista vacía (se confirmarán luego).
Future<List<String>?> pickDevicesToConfirm(
  BuildContext context,
  String name,
  List<({String keyId, String deviceName, DateTime createdAt})> devices,
) async {
  if (devices.isEmpty) return const [];
  final chosen = {for (final d in devices) d.keyId};
  return showDialog<List<String>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text('Dispositivos de $name'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Podrá administrar desde los que confirmes. Desmarca alguno si no lo reconoces.'),
            const SizedBox(height: 8),
            for (final d in devices)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: chosen.contains(d.keyId),
                title: Text(d.deviceName),
                subtitle: Text('Desde el ${fmtDay(d.createdAt)}'),
                onChanged: (v) => setState(() => v == true ? chosen.add(d.keyId) : chosen.remove(d.keyId)),
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, chosen.toList()), child: const Text('Hacer admin')),
        ],
      ),
    ),
  );
}

class AdminDevicesScreen extends ConsumerWidget {
  const AdminDevicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final devices = ref.watch(adminDevicesProvider).value ?? const <AdminDevice>[];
    final persons = ref.watch(personsProvider).value ?? const [];
    final canSign = ref.watch(canSignProvider).value ?? false;
    final t = Theme.of(context).textTheme;
    final admins = [
      for (final pv in persons)
        if (pv.isAdmin && pv.hasAccount) pv,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Administradores y dispositivos')),
      body: session == null
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (admins.length == 1) const _Warning(singleAdminWarning),
                if (session.isAdmin && !canSign)
                  const _Warning(
                    'Este dispositivo aún no está confirmado: desde aquí no puedes cambiar administradores. '
                    'Pide a otro administrador que lo confirme, o confírmalo desde otro dispositivo tuyo.',
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Text(
                    'Cada administrador puede administrar solo desde sus dispositivos confirmados. Si alguien '
                    'pierde el móvil, dalo de baja aquí y confirma el nuevo.',
                    style: t.bodyLarge,
                  ),
                ),
                for (final pv in admins) ...[
                  SectionTitle(displayName(pv.person)),
                  for (final d in devices.where((d) => d.membershipId == pv.membership.id))
                    _DeviceTile(device: d, canAct: session.isAdmin && canSign),
                  if (!devices.any((d) => d.membershipId == pv.membership.id))
                    const ListTile(
                      leading: Icon(Icons.hourglass_empty),
                      title: Text('Aún sin dispositivos'),
                      subtitle: Text('Aparecerán cuando use una versión nueva de Familink'),
                    ),
                ],
              ],
            ),
    );
  }
}

const singleAdminWarning =
    'Solo hay un administrador. Si pierde su dispositivo, nadie podrá confirmar el nuevo ni cambiar '
    'administradores. Haz administrador a alguien más de confianza.';

class _Warning extends StatelessWidget {
  const _Warning(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    color: Theme.of(context).colorScheme.errorContainer,
    child: ListTile(
      leading: Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.onErrorContainer),
      title: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer)),
    ),
  );
}

class _DeviceTile extends ConsumerWidget {
  const _DeviceTile({required this.device, required this.canAct});
  final AdminDevice device;
  final bool canAct;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = device;
    final status = switch (d.status) {
      DeviceStatus.confirmed => 'Confirmado',
      DeviceStatus.pending => 'Por confirmar · desde el ${fmtDay(d.createdAt)}',
      DeviceStatus.revoked => 'Dado de baja',
    };
    final pc = d.deviceName.startsWith('Ordenador');
    return ListTile(
      leading: Icon(
        pc ? Icons.computer : Icons.smartphone,
        color: d.status == DeviceStatus.revoked ? Theme.of(context).disabledColor : null,
      ),
      title: Text(d.isThis ? '${d.deviceName} (este)' : d.deviceName),
      subtitle: Text(status),
      trailing: !canAct
          ? null
          : switch (d.status) {
              DeviceStatus.pending => FilledButton(
                onPressed: () => confirmDevice(context, ref, d),
                child: const Text('Confirmar'),
              ),
              DeviceStatus.confirmed when !d.isThis => TextButton(
                onPressed: () => _revoke(context, ref),
                child: const Text('Dar de baja'),
              ),
              _ => null,
            },
    );
  }

  Future<void> _revoke(BuildContext context, WidgetRef ref) async {
    final ok = await confirmAction(
      context,
      title: '¿Dar de baja «${device.deviceName}»?',
      message:
          'Desde él ya no se podrá administrar (sí seguir usando Familink). Hazlo si se ha perdido o ya no se usa.',
      action: 'Dar de baja',
    );
    if (!ok || !context.mounted) return;
    final session = ref.read(sessionProvider).value!;
    await signedAction(context, () => ref.read(repoProvider).approveDevice(session, device, confirm: false));
  }
}

/// Pregunta y confirma un dispositivo pendiente (también desde
/// Notificaciones).
Future<void> confirmDevice(BuildContext context, WidgetRef ref, AdminDevice d) async {
  final session = ref.read(sessionProvider).value!;
  final persons = ref.read(personsProvider).value ?? const [];
  final who = persons.where((pv) => pv.membership.id == d.membershipId).firstOrNull;
  final name = who == null ? 'esta persona' : displayName(who.person);
  final mine = d.membershipId == session.membership.id;
  final ok = await confirmAction(
    context,
    title: mine ? '¿«${d.deviceName}» es tuyo?' : '¿«${d.deviceName}» es de $name?',
    message: mine
        ? 'Si lo es, podrás administrar también desde él.'
        : 'Si no estás seguro, pregúntale antes. Si lo confirmas, $name podrá administrar desde él.',
    action: 'Sí, confirmar',
  );
  if (!ok || !context.mounted) return;
  if (await signedAction(context, () => ref.read(repoProvider).approveDevice(session, d, confirm: true)) &&
      context.mounted) {
    showMessage(context, 'Confirmado');
  }
}
