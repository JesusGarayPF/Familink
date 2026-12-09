// El PC de la familia hace de servidor: mientras la app está abierta, se le
// pide a Windows que no se suspenda solo. La pantalla sí puede apagarse o
// bloquearse (eso no corta nada).
import 'dart:ffi';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// Ajuste local: 'no' si se ha apagado en Ajustes (por defecto, encendido).
const awakeSetting = 'pc_despierto';

const _esContinuous = 0x80000000;
const _esSystemRequired = 0x00000001;

typedef _NativeSet = Uint32 Function(Uint32 flags);
typedef _DartSet = int Function(int flags);

/// Activa o desactiva el «no suspender». Devuelve si Windows lo aceptó.
bool keepSystemAwake(bool on) {
  if (!Platform.isWindows) return false;
  try {
    final set = DynamicLibrary.open('kernel32.dll').lookupFunction<_NativeSet, _DartSet>('SetThreadExecutionState');
    return set(on ? _esContinuous | _esSystemRequired : _esContinuous) != 0;
  } catch (e) {
    debugPrint('No se pudo evitar la suspensión: $e');
    return false;
  }
}
