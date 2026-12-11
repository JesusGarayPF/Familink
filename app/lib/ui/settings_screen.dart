import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/providers.dart';
import '../data/repository.dart';
import '../sync/keep_awake.dart';
import '../sync/live_service.dart';
import '../sync/mobile_data.dart';
import '../update/installer.dart';
import '../update/update_check.dart';
import '../version.dart';
import 'app_lock.dart';
import 'common.dart';
import 'design.dart' show Look;
import '../sync/role_guard.dart';
import 'family/admin_devices_screen.dart';
import 'family/reaction_kinds_screen.dart';
import 'notify_settings_screen.dart';
import 'sync/backup_screen.dart';
import 'sync/devices_screen.dart';
import 'sync/invite_sheet.dart';

/// Tamaños de letra que se pueden elegir (se suman al del móvil).
const textSizes = [(1.0, 'Normal'), (1.15, 'Grande'), (1.3, 'Muy grande')];

/// Ajustes: letra, avisos, reacciones, dispositivos, copias y versión.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final size = ref.watch(textSizeProvider).value ?? 1.0;
    final chosen = textSizes.map((s) => s.$1).reduce((a, b) => (a - size).abs() <= (b - size).abs() ? a : b);
    Widget tile(IconData icon, String title, Widget? subtitle, Widget screen) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const SectionTitle('Tamaño de letra'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Con letra grande, tres botones no caben en una fila: van en Wrap.
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (value, label) in textSizes)
                      ChoiceChip(
                        label: Text(label),
                        selected: chosen == value,
                        onSelected: (_) => ref.read(repoProvider).setTextSize(value),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Así se lee el texto de Familink en este móvil.', style: t.bodyLarge),
                  ),
                ),
                const SizedBox(height: 4),
                Text('Solo cambia en este dispositivo.', style: t.bodyMedium),
              ],
            ),
          ),
          const SectionTitle('Aspecto'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final look in Look.values)
                      ChoiceChip(
                        label: Text(look.label),
                        selected: (ref.watch(lookProvider).value ?? Look.auto) == look,
                        onSelected: (_) => ref.read(syncStoreProvider).setSetting('aspecto', look.name),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '«Automático» sigue al móvil (claro de día, oscuro si lo tienes así). «Colorido» pone '
                  'tonos verdes en Inicio. Solo cambia en este dispositivo.',
                  style: t.bodyMedium,
                ),
              ],
            ),
          ),
          const SectionTitle('Recuerdos en Inicio'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final every in MemoryEvery.values)
                      ChoiceChip(
                        label: Text(every.title),
                        selected: (ref.watch(memoryEveryProvider).value ?? MemoryEvery.day) == every,
                        onSelected: (_) => ref.read(syncStoreProvider).setSetting(memoryEverySetting, every.name),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Qué fotos de otros años salen en la tarjeta de recuerdos. Si no hay ninguna, sale el último '
                  'recuerdo; y mientras la familia no lleve un año en la app, la primera foto que se subió. '
                  'Solo cambia en este dispositivo.',
                  style: t.bodyMedium,
                ),
              ],
            ),
          ),
          const SectionTitle('La familia'),
          if (ref.watch(sessionProvider).value?.isAdmin ?? false)
            tile(
              Icons.admin_panel_settings_outlined,
              'Administradores y dispositivos',
              Builder(
                builder: (context) {
                  final devices = ref.watch(adminDevicesProvider).value ?? const <AdminDevice>[];
                  final admins = (ref.watch(personsProvider).value ?? const []).where((p) => p.isAdmin && p.hasAccount);
                  final pending = devices.where((d) => d.status == DeviceStatus.pending).length;
                  return Text(
                    pending > 0
                        ? pending == 1
                              ? 'Hay 1 dispositivo por confirmar'
                              : 'Hay $pending dispositivos por confirmar'
                        : admins.length == 1
                        ? 'Solo hay un administrador: nombra a alguien más'
                        : 'Quién administra y desde qué dispositivos',
                  );
                },
              ),
              const AdminDevicesScreen(),
            ),
          tile(
            Icons.notifications_outlined,
            'Avisos',
            const Text('Cumpleaños, planes, cápsulas y comentarios'),
            const NotifySettingsScreen(),
          ),
          tile(
            Icons.emoji_emotions_outlined,
            'Reacciones de la familia',
            Text((ref.watch(reactionKindsProvider).value ?? const []).map((k) => k.emoji).join(' ')),
            const ReactionKindsScreen(),
          ),
          const SectionTitle('Este dispositivo'),
          tile(
            Icons.devices,
            'Dispositivos y servidores',
            ValueListenableBuilder(
              valueListenable: ref.watch(syncServiceProvider).status,
              builder: (_, s, _) => Text(
                s.peers == 0
                    ? 'Solo en este dispositivo'
                    : (s.lastError ?? (s.lastOk != null ? 'Sincronizado ${fmtRelative(s.lastOk!)}' : 'Conectando…')),
              ),
            ),
            const DevicesScreen(),
          ),
          // Para entrar como tú en el ordenador o en otro móvil, sin pedir
          // otra invitación a nadie.
          ListTile(
            leading: const Icon(Icons.add_to_queue),
            title: const Text('Usar Familink en otro dispositivo'),
            subtitle: const Text('En el ordenador, una tablet u otro móvil, entrando como tú'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              final me = ref.read(sessionProvider).value?.person;
              if (me != null) showInviteSheet(context, ref, me);
            },
          ),
          // En el móvil: si las descargas grandes pueden gastar datos móviles.
          if (!ref.watch(isNodeProvider))
            StreamBuilder<String?>(
              stream: ref.watch(repoProvider).watchSetting(mobileDataSetting),
              builder: (context, snap) => SwitchListTile(
                secondary: const Icon(Icons.signal_cellular_alt),
                title: const Text('Bajar fotos con datos móviles'),
                subtitle: const Text(
                  'Si está apagado, cuando falten muchas fotos se espera al wifi '
                  '(o te pregunta). Las pocas fotos nuevas de cada día bajan siempre.',
                ),
                value: snap.data == 'si',
                onChanged: (on) async {
                  await ref.read(syncStoreProvider).setSetting(mobileDataSetting, on ? 'si' : 'no');
                  if (on) ref.read(syncServiceProvider).syncFiles();
                },
              ),
            ),
          // En Android: mantenerse conectado para que los avisos lleguen al momento.
          if (Platform.isAndroid)
            StreamBuilder<String?>(
              stream: ref.watch(repoProvider).watchSetting(liveSetting),
              builder: (context, snap) => SwitchListTile(
                secondary: const Icon(Icons.notifications_active_outlined),
                title: const Text('Avisos al instante'),
                subtitle: const Text(
                  'Los mensajes llegan en un minuto como mucho. Android obliga a dejar un aviso '
                  'fijo de Familink; para que no se vea, mantenlo pulsado en la lista de avisos y '
                  'desactiva «Familink conectado»: todo sigue llegando igual de rápido. Apagado, '
                  'los avisos llegan con hasta un cuarto de hora de retraso.',
                ),
                value: snap.data != 'no',
                onChanged: (on) async {
                  final store = ref.read(syncStoreProvider);
                  await store.setSetting(liveSetting, on ? 'si' : 'no');
                  await applyLiveService(store);
                },
              ),
            ),
          // En el PC (Windows): que no se suspenda solo mientras hace de servidor.
          if (Platform.isWindows)
            StreamBuilder<String?>(
              stream: ref.watch(repoProvider).watchSetting(awakeSetting),
              builder: (context, snap) => SwitchListTile(
                secondary: const Icon(Icons.power_settings_new),
                title: const Text('No dejar que el PC se suspenda'),
                subtitle: const Text(
                  'Mientras Familink está abierto, los móviles pueden ponerse al día '
                  'aunque nadie use el ordenador. La pantalla sí se apaga y se bloquea como siempre.',
                ),
                value: snap.data != 'no',
                onChanged: (on) async {
                  await ref.read(syncStoreProvider).setSetting(awakeSetting, on ? 'si' : 'no');
                  keepSystemAwake(on);
                },
              ),
            ),
          const AppLockTile(),
          tile(
            Icons.shield_outlined,
            'Copias de seguridad',
            const Text('Exportar la familia y comprobar los archivos'),
            const BackupScreen(),
          ),
          const SectionTitle('Familink'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Versión'),
            subtitle: const Text(appVersion),
            trailing: TextButton(onPressed: () => _check(context, ref), child: const Text('Buscar versión nueva')),
          ),
        ],
      ),
    );
  }

  Future<void> _check(BuildContext context, WidgetRef ref) async {
    showMessage(context, 'Mirando si hay una versión nueva…');
    final update = await checkForUpdate(ref.read(syncStoreProvider), force: true, fileType: updateFileType ?? '.apk');
    ref.invalidate(updateProvider);
    if (!context.mounted) return;
    if (update == null) {
      showMessage(context, 'Tienes la última versión ($appVersion)');
      return;
    }
    await ref.read(syncStoreProvider).setSetting('version_aplazada', '');
    if (context.mounted) await installUpdate(context, update);
  }
}

/// Cuándo se propuso la versión nueva por última vez (mientras la app sigue
/// abierta): al volver a ella no se insiste antes de una hora.
DateTime? _offeredAt;

/// Al abrir la app (y al volver a ella, si ha pasado una hora): si hay una
/// versión nueva, la propone. Se propone cada vez que se abre, aunque antes
/// se dijera «Más tarde». Al abrir se mira siempre en internet (antes podía
/// valer lo mirado hace una hora, de antes de publicarse la versión).
Future<void> offerUpdate(BuildContext context, WidgetRef ref, {bool opening = false}) async {
  final type = updateFileType;
  if (type == null) return;
  final last = _offeredAt;
  if (!opening && last != null && DateTime.now().difference(last) < const Duration(hours: 1)) return;
  final AppUpdate? update;
  try {
    update = await checkForUpdate(ref.read(syncStoreProvider), force: opening, fileType: type);
  } catch (_) {
    return;
  }
  ref.invalidate(updateProvider);
  if (update == null || !context.mounted) return;
  _offeredAt = DateTime.now();
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.system_update, size: 40),
      title: Text('Hay una versión nueva: la ${update!.version}'),
      content: Text(
        type == '.exe'
            ? 'Familink la descarga y se actualiza sola: se cerrará un momento y volverá a abrirse. No se pierde nada.'
            : 'Familink la descarga y abre la instalación: solo tienes que pulsar «Instalar». No se pierde nada.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Más tarde')),
        FilledButton.icon(
          icon: const Icon(Icons.system_update),
          onPressed: () => Navigator.pop(context, true),
          label: const Text('Instalar ahora'),
        ),
      ],
    ),
  );
  if (go == true && context.mounted) await installUpdate(context, update);
}

/// Descarga la versión nueva dentro de la app (con su progreso) y abre la
/// instalación. Si algo falla, ofrece descargarla con el navegador.
Future<void> installUpdate(BuildContext context, AppUpdate update) async {
  if (!canInstallInApp) return _openInBrowser(context, update);
  final progress = ValueNotifier<double?>(null);
  final download = downloadUpdateFile(update, onProgress: (v) => progress.value = v);
  // Diálogo de progreso hasta que acaba la descarga (o falla).
  final dialogReady = Completer<BuildContext>();
  final shown = showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialog) {
      if (!dialogReady.isCompleted) dialogReady.complete(dialog);
      return PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text('Descargando la versión ${update.version}…'),
          content: ValueListenableBuilder(
            valueListenable: progress,
            builder: (_, v, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(value: v),
                const SizedBox(height: 12),
                Text(v == null ? 'Un momento…' : '${(v * 100).round()} %', textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
    },
  );
  Future<void> closeDialog() async {
    final d = await dialogReady.future;
    if (d.mounted) Navigator.of(d).pop();
    await shown;
  }

  try {
    final f = await download;
    await closeDialog();
    if (!context.mounted) return;
    if (Platform.isAndroid) {
      // La primera vez, Android pide permitir instalar desde Familink.
      showMessage(context, 'Si el móvil pregunta si permites instalar desde Familink, di que sí y vuelve.');
    }
    final ok = await launchInstaller(f);
    if (!ok && context.mounted) await _openInBrowser(context, update);
  } catch (_) {
    await closeDialog();
    if (!context.mounted) return;
    final retry = await confirmAction(
      context,
      title: 'No se ha podido descargar',
      message: 'Puede que se haya cortado la conexión. ¿Quieres descargarla con el navegador?',
      action: 'Abrir el navegador',
    );
    if (retry && context.mounted) await _openInBrowser(context, update);
  } finally {
    progress.dispose();
  }
}

Future<void> _openInBrowser(BuildContext context, AppUpdate update) async {
  final ok = await launchUrl(Uri.parse(update.url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) showMessage(context, 'No se ha podido abrir la descarga');
}

/// Aviso en Inicio de que hay una versión nueva. «Ahora no» lo esconde
/// hasta la siguiente versión; desde Ajustes se puede descargar igual.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(updateProvider).value;
    final skipped = ref.watch(skippedUpdateProvider).value;
    if (update == null || skipped == update.version) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.system_update, color: scheme.onTertiaryContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hay una versión nueva de Familink',
                    style: t.titleMedium?.copyWith(color: scheme.onTertiaryContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'La ${update.version}. Se instala encima en un momento: no se pierde nada.',
              style: t.bodyMedium?.copyWith(color: scheme.onTertiaryContainer),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.download),
                  label: const Text('Instalar'),
                  onPressed: () => installUpdate(context, update),
                ),
                TextButton(
                  onPressed: () => ref.read(syncStoreProvider).setSetting('version_aplazada', update.version),
                  child: const Text('Ahora no'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
