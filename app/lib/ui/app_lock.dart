// Bloqueo con huella (o con el PIN o el patrón del móvil): opcional, en
// Android. Al abrir Familink, o al volver a ella tras un rato fuera, pide
// desbloquear. Si se pierde el móvil no se pierde nada: se entra desde otro
// dispositivo, con una invitación nueva de un admin o con una copia.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../data/providers.dart';
import 'common.dart';

/// Ajuste local: 'si' si se pide la huella al entrar.
const lockSetting = 'bloqueo_huella';

/// Tiempo fuera de la app a partir del cual se vuelve a pedir (elegir fotos
/// o hacer una con la cámara no debe bloquearla).
const lockAfter = Duration(minutes: 3);

final _auth = LocalAuthentication();

/// Si este móvil puede bloquear la app (tiene huella, PIN o patrón).
Future<bool> canLockApp() async {
  if (!Platform.isAndroid) return false;
  try {
    return await _auth.isDeviceSupported();
  } catch (_) {
    return false;
  }
}

/// Pide la huella (o el PIN del móvil). Devuelve true si se desbloquea; null
/// si el móvil ya no tiene ningún bloqueo (entonces no tiene sentido pedirlo).
Future<bool?> unlockWithDevice(String reason) async {
  try {
    return await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);
  } on LocalAuthException catch (e) {
    return switch (e.code) {
      LocalAuthExceptionCode.noCredentialsSet ||
      LocalAuthExceptionCode.noBiometricHardware ||
      LocalAuthExceptionCode.noBiometricsEnrolled => null,
      _ => false,
    };
  } catch (_) {
    return false;
  }
}

/// Antes de algo delicado (firmar como admin): pide la huella o el PIN del
/// móvil si lo tiene. Sin bloqueo en el móvil (o en el ordenador), sigue.
Future<bool> confirmIdentity(String reason) async {
  if (!await canLockApp()) return true;
  return await unlockWithDevice(reason) != false;
}

class AppLock extends ConsumerStatefulWidget {
  const AppLock({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppLock> createState() => _AppLockState();
}

class _AppLockState extends ConsumerState<AppLock> {
  /// null mientras se mira el ajuste.
  bool? _locked;
  bool _asking = false;
  DateTime? _leftAt;

  late final _life = AppLifecycleListener(
    onHide: () => _leftAt ??= DateTime.now(),
    onShow: () async {
      final left = _leftAt;
      _leftAt = null;
      if (left != null && DateTime.now().difference(left) >= lockAfter && await _enabled() && mounted) {
        setState(() => _locked = true);
        _unlock();
      }
    },
  );

  Future<bool> _enabled() async => Platform.isAndroid && await ref.read(syncStoreProvider).setting(lockSetting) == 'si';

  @override
  void initState() {
    super.initState();
    _life;
    _enabled().then((on) {
      if (!mounted) return;
      setState(() => _locked = on);
      if (on) _unlock();
    });
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    if (_asking) return;
    _asking = true;
    final ok = await unlockWithDevice('Desbloquea Familink');
    _asking = false;
    if (!mounted) return;
    if (ok == null) {
      // El móvil ya no tiene huella ni PIN: se quita el bloqueo.
      await ref.read(syncStoreProvider).setSetting(lockSetting, 'no');
      if (mounted) setState(() => _locked = false);
      return;
    }
    if (ok) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    return switch (_locked) {
      null => const Scaffold(body: SizedBox.shrink()),
      false => widget.child,
      true => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FamilinkLogo(size: 32),
                  const SizedBox(height: 32),
                  const Icon(Icons.fingerprint, size: 72),
                  const SizedBox(height: 16),
                  Text(
                    'Familink está bloqueada',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text('Usa tu huella o el PIN del móvil para entrar.', textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    icon: const Icon(Icons.lock_open),
                    label: const Text('Desbloquear'),
                    onPressed: _unlock,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    };
  }
}

/// El interruptor de Ajustes (solo aparece si el móvil tiene huella o PIN).
class AppLockTile extends ConsumerWidget {
  const AppLockTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<bool>(
      future: canLockApp(),
      builder: (context, can) {
        if (can.data != true) return const SizedBox.shrink();
        return StreamBuilder<String?>(
          stream: ref.watch(repoProvider).watchSetting(lockSetting),
          builder: (context, snap) => SwitchListTile(
            secondary: const Icon(Icons.fingerprint),
            title: const Text('Bloquear con huella'),
            subtitle: const Text(
              'Al abrir Familink te pedirá la huella o el PIN del móvil. Si lo pierdes, no se pierde nada: '
              'entra desde otro dispositivo tuyo, pide a un admin una invitación nueva o recupera una copia.',
            ),
            value: snap.data == 'si',
            onChanged: (on) async {
              // Antes de encenderlo (o apagarlo), se comprueba que funciona.
              final ok = await unlockWithDevice(on ? 'Comprueba tu huella' : 'Quitar el bloqueo de Familink');
              if (ok == null) {
                if (context.mounted) showMessage(context, 'Primero pon una huella o un PIN en los ajustes del móvil.');
                return;
              }
              if (!ok) return;
              await ref.read(syncStoreProvider).setSetting(lockSetting, on ? 'si' : 'no');
            },
          ),
        );
      },
    );
  }
}
