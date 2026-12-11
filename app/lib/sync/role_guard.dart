// Cambios de rol firmados (ticket #80).
//
// Cualquiera con la clave de la familia puede escribir cualquier fila, así
// que una app modificada podría hacerse admin sin más. Para evitarlo:
//
// - Cada dispositivo tiene su clave (Ed25519). La privada se queda en él
//   (ajustes locales); la pública viaja en `device_keys`, a nombre de la
//   persona que lo usa.
// - Para administrar desde un dispositivo, su clave tiene que estar
//   confirmada: lo hace otro dispositivo de admin (de otra persona o de la
//   misma) con una nota firmada en `key_approvals`. Igual para darla de baja
//   (un móvil perdido).
// - Al cambiar el rol de alguien se deja una nota firmada en `role_grants`.
// - Cada dispositivo, al recibir un cambio de rol, solo lo aplica si la
//   última nota válida de esa persona dice ese rol. Una nota es válida si la
//   firma una clave confirmada de alguien que era admin en ese momento.
// - Punto de partida: los admins que había cuando este dispositivo empezó a
//   vigilar (al actualizar la app o al terminar de unirse), y de cada uno su
//   primera clave (`clave_raiz:<id>`), que no necesita confirmación.
//
// Si un admin pierde su único dispositivo, otro admin confirma el nuevo.
// Por eso se avisa cuando la familia tiene un solo admin.
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';

import 'sync_store.dart';

/// Ajuste local: lista (JSON) de los admins de partida. Si no está, este
/// dispositivo aún no vigila los roles (se está uniendo).
const rolesWatchSetting = 'admins_de_partida';

/// Tablas de firmas: si llega algo de ellas, se vuelven a mirar los cambios
/// de rol que esperaban.
const roleTables = {'device_keys', 'key_approvals', 'role_grants'};

/// Nombre con el que se ve este dispositivo en la lista de los admins.
String thisDeviceName() => Platform.isAndroid
    ? 'Móvil'
    : Platform.isIOS
    ? 'iPhone'
    : 'Ordenador ${Platform.localHostname}';
const _seedSetting = 'clave_firma';
String _rootSetting(String membershipId) => 'clave_raiz:$membershipId';

/// No se puede firmar desde este dispositivo: su clave no está confirmada
/// (o se dio de baja).
class SigningUnavailable implements Exception {
  const SigningUnavailable();
}

enum DeviceStatus { confirmed, pending, revoked }

/// Un dispositivo de un admin, para la pantalla de dispositivos.
class AdminDevice {
  const AdminDevice({
    required this.keyId,
    required this.membershipId,
    required this.deviceName,
    required this.createdAt,
    required this.status,
    required this.isThis,
  });
  final String keyId;
  final String membershipId;
  final String deviceName;
  final DateTime createdAt;
  final DeviceStatus status;
  final bool isThis;
}

final _ed = Ed25519();

/// Firmas ya comprobadas (id|firma|clave → válida). No cambian nunca.
final _verified = <String, bool>{};

List<int> grantMessage(String id, String familyId, String membershipId, String role, String signerM, int at) =>
    utf8.encode('familink-rol-2|$id|$familyId|$membershipId|$role|$signerM|$at');

List<int> approvalMessage(String id, String keyId, String membershipId, String action, String signerM, int at) =>
    utf8.encode('familink-disp-1|$id|$keyId|$membershipId|$action|$signerM|$at');

class RoleGuard {
  RoleGuard(this.store);
  final SyncStore store;

  GeneratedDatabase get _db => store.db;

  // ------------------------------------------------- La clave de aquí

  Future<SimpleKeyPair> _pair() async {
    var seed = await store.setting(_seedSetting);
    if (seed == null) {
      seed = base64Encode(SecretKeyData.random(length: 32).bytes);
      await store.setSetting(_seedSetting, seed);
    }
    return _ed.newKeyPairFromSeed(base64Decode(seed));
  }

  Future<String> ownKeyId() async => base64Encode((await (await _pair()).extractPublicKey()).bytes);

  /// Publica la clave de este dispositivo a nombre de [membershipId].
  Future<void> registerOwnKey(String membershipId, String deviceName) async {
    final id = await ownKeyId();
    await _db.customStatement(
      'INSERT OR IGNORE INTO device_keys (id, membership_id, device_name, created_at) VALUES (?, ?, ?, ?)',
      [id, membershipId, deviceName, DateTime.now().millisecondsSinceEpoch],
    );
    await pinRoot(membershipId);
  }

  /// Tras ponerse al día con la familia: empieza a vigilar (una vez; los
  /// admins de ahora son los de partida) y publica la clave de aquí.
  Future<void> afterFullSync(String deviceName) async {
    final me = await store.setting('membershipId');
    if (me == null || await store.setting('joinPersonId') != null) return;
    if (await store.setting(rolesWatchSetting) == null) {
      final admins = await _currentAdmins();
      await store.setSetting(rolesWatchSetting, jsonEncode(admins.toList()));
      for (final m in admins) {
        await pinRoot(m);
      }
    }
    await registerOwnKey(me, deviceName);
  }

  Future<Set<String>> _currentAdmins() async => {
    for (final r in await _db.customSelect("SELECT id FROM memberships WHERE role = 'admin' AND left_at IS NULL").get())
      r.read<String>('id'),
  };

  Future<String?> _firstKey(String membershipId) async =>
      (await _db
              .customSelect(
                'SELECT id FROM device_keys WHERE membership_id = ? ORDER BY created_at, id LIMIT 1',
                variables: [Variable(membershipId)],
              )
              .getSingleOrNull())
          ?.read<String>('id');

  /// La primera clave de un admin de partida no necesita confirmación. Si
  /// hay varias, la más antigua; una vez elegida, no cambia.
  Future<void> pinRoot(String membershipId) async {
    final watching = await store.setting(rolesWatchSetting);
    if (watching == null || !(jsonDecode(watching) as List).contains(membershipId)) return;
    if (await store.setting(_rootSetting(membershipId)) != null) return;
    final first = await _firstKey(membershipId);
    if (first != null) await store.setSetting(_rootSetting(membershipId), first);
  }

  // --------------------------------------------------------- Firmar

  /// ¿Puede [membershipId] administrar desde este dispositivo?
  Future<bool> canSign(String membershipId) async =>
      (await _evaluator()).keyValid(await ownKeyId(), membershipId, _always);

  /// Deja firmado que [membershipId] pasa a tener [role]. Va en la misma
  /// transacción que el cambio de rol. Lanza [SigningUnavailable].
  Future<void> grant({
    required String id,
    required String familyId,
    required String signerMembershipId,
    required String membershipId,
    required String role,
  }) async {
    final (pair, keyId, at) = await _signer(signerMembershipId);
    final sig = await _ed.sign(grantMessage(id, familyId, membershipId, role, signerMembershipId, at), keyPair: pair);
    await _db.customStatement(
      'INSERT INTO role_grants (id, family_id, membership_id, role, signer_membership_id, signer_key_id, signature, '
      'created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [id, familyId, membershipId, role, signerMembershipId, keyId, base64Encode(sig.bytes), at],
    );
  }

  /// Confirma (o da de baja) el dispositivo [keyId] de [membershipId].
  /// Lanza [SigningUnavailable].
  Future<void> approve({
    required String id,
    required String signerMembershipId,
    required String keyId,
    required String membershipId,
    required bool confirm,
  }) async {
    final action = confirm ? 'confirmar' : 'baja';
    final (pair, signerKey, at) = await _signer(signerMembershipId);
    final sig = await _ed.sign(approvalMessage(id, keyId, membershipId, action, signerMembershipId, at), keyPair: pair);
    await _db.customStatement(
      'INSERT INTO key_approvals (id, key_id, membership_id, action, signer_membership_id, signer_key_id, signature, '
      'created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [id, keyId, membershipId, action, signerMembershipId, signerKey, base64Encode(sig.bytes), at],
    );
  }

  Future<(SimpleKeyPair, String, int)> _signer(String membershipId) async {
    if (!await canSign(membershipId)) throw const SigningUnavailable();
    return (await _pair(), await ownKeyId(), DateTime.now().millisecondsSinceEpoch);
  }

  // ------------------------------------------------- Lo que llega

  /// ¿Se puede aplicar este cambio de `memberships`? Los que no cambian el
  /// rol (o dan de alta a un miembro normal) siempre; los que lo cambian,
  /// solo si una nota firmada válida lo respalda.
  Future<bool> allows(Change c) async {
    if (c.tbl != 'memberships' || c.data == null) return true;
    if (await store.setting(rolesWatchSetting) == null) return true;
    final id = c.data!['id'] as String?;
    final role = c.data!['role'] as String?;
    if (id == null || role == null) return true;
    final current = await _db
        .customSelect('SELECT role FROM memberships WHERE id = ?', variables: [Variable(id)])
        .getSingleOrNull();
    if (current == null ? role != 'admin' : current.read<String>('role') == role) return true;
    return (await _evaluator()).roleAt(id, _always) == role;
  }

  /// Los dispositivos de los admins de ahora, con su estado.
  Future<List<AdminDevice>> adminDevices() async {
    final ev = await _evaluator();
    final mine = await ownKeyId();
    final rows = await _db
        .customSelect(
          'SELECT k.* FROM device_keys k JOIN memberships m ON m.id = k.membership_id '
          "WHERE m.role = 'admin' AND m.left_at IS NULL ORDER BY k.created_at",
        )
        .get();
    return [
      for (final r in rows)
        AdminDevice(
          keyId: r.read<String>('id'),
          membershipId: r.read<String>('membership_id'),
          deviceName: r.read<String>('device_name'),
          createdAt: DateTime.fromMillisecondsSinceEpoch(r.read<int>('created_at')),
          status: ev.statusOf(r.read<String>('id'), r.read<String>('membership_id')),
          isThis: r.read<String>('id') == mine,
        ),
    ];
  }

  /// Claves publicadas de [membershipId] (para confirmarlas al hacerle admin).
  Future<List<({String keyId, String deviceName, DateTime createdAt})>> keysOf(String membershipId) async => [
    for (final r
        in await _db
            .customSelect(
              'SELECT * FROM device_keys WHERE membership_id = ? ORDER BY created_at',
              variables: [Variable(membershipId)],
            )
            .get())
      (
        keyId: r.read<String>('id'),
        deviceName: r.read<String>('device_name'),
        createdAt: DateTime.fromMillisecondsSinceEpoch(r.read<int>('created_at')),
      ),
  ];

  static const _always = 1 << 52;

  Future<_Evaluator> _evaluator() async {
    final watching = await store.setting(rolesWatchSetting);
    // Aún sin vigilar: se parte de los admins de ahora y su primera clave.
    final start = watching != null ? (jsonDecode(watching) as List).cast<String>().toSet() : await _currentAdmins();
    final roots = <String, String>{};
    for (final m in start) {
      final k = watching != null ? await store.setting(_rootSetting(m)) : await _firstKey(m);
      if (k != null) roots[m] = k;
    }
    final grants = <_Signed>[];
    for (final r in await _db.customSelect('SELECT * FROM role_grants').get()) {
      final g = _Signed(
        target: r.read<String>('membership_id'),
        value: r.read<String>('role'),
        signerM: r.read<String>('signer_membership_id'),
        signerKey: r.read<String>('signer_key_id'),
        at: r.read<int>('created_at'),
      );
      final msg = grantMessage(r.read<String>('id'), r.read<String>('family_id'), g.target, g.value, g.signerM, g.at);
      if (await _check(r.read<String>('id'), msg, r.read<String>('signature'), g.signerKey)) grants.add(g);
    }
    final approvals = <_Signed>[];
    for (final r in await _db.customSelect('SELECT * FROM key_approvals').get()) {
      final a = _Signed(
        target: r.read<String>('membership_id'),
        key: r.read<String>('key_id'),
        value: r.read<String>('action'),
        signerM: r.read<String>('signer_membership_id'),
        signerKey: r.read<String>('signer_key_id'),
        at: r.read<int>('created_at'),
      );
      final msg = approvalMessage(r.read<String>('id'), a.key!, a.target, a.value, a.signerM, a.at);
      if (await _check(r.read<String>('id'), msg, r.read<String>('signature'), a.signerKey)) approvals.add(a);
    }
    grants.sort((a, b) => b.at.compareTo(a.at));
    return _Evaluator(start, roots, grants, approvals);
  }

  Future<bool> _check(String id, List<int> msg, String sig, String publicKey) async {
    final cacheKey = '$id|$sig|$publicKey';
    final known = _verified[cacheKey];
    if (known != null) return known;
    var ok = false;
    try {
      ok = await _ed.verify(
        msg,
        signature: Signature(
          base64Decode(sig),
          publicKey: SimplePublicKey(base64Decode(publicKey), type: KeyPairType.ed25519),
        ),
      );
    } catch (_) {}
    return _verified[cacheKey] = ok;
  }
}

/// Una nota firmada (de rol o de dispositivo) con la firma ya comprobada.
class _Signed {
  _Signed({
    required this.target,
    required this.value,
    required this.signerM,
    required this.signerKey,
    required this.at,
    this.key,
  });
  final String target;
  final String? key;
  final String value;
  final String signerM;
  final String signerKey;
  final int at;
}

/// Decide qué notas valen. Cada paso mira solo notas anteriores, así que
/// siempre termina.
class _Evaluator {
  _Evaluator(this.start, this.roots, this.grants, this.approvals);
  final Set<String> start;
  final Map<String, String> roots;
  final List<_Signed> grants; // de la más nueva a la más vieja
  final List<_Signed> approvals;
  final _roles = <String, String>{};
  final _keys = <String, bool>{};

  String roleAt(String m, int t) => _roles['$m|$t'] ??= () {
    for (final g in grants) {
      if (g.target == m && g.at < t && keyValid(g.signerKey, g.signerM, g.at)) return g.value;
    }
    return start.contains(m) ? 'admin' : 'member';
  }();

  bool _approved(String key, String m, String action, int t) => approvals.any(
    (a) => a.key == key && a.target == m && a.value == action && a.at < t && keyValid(a.signerKey, a.signerM, a.at),
  );

  bool keyValid(String key, String m, int t) => _keys['$key|$m|$t'] ??= () {
    if (roleAt(m, t) != 'admin') return false;
    if (_approved(key, m, 'baja', t)) return false;
    return roots[m] == key || _approved(key, m, 'confirmar', t);
  }();

  DeviceStatus statusOf(String key, String m) {
    const now = RoleGuard._always;
    if (_approved(key, m, 'baja', now)) return DeviceStatus.revoked;
    if (roots[m] == key || _approved(key, m, 'confirmar', now)) return DeviceStatus.confirmed;
    return DeviceStatus.pending;
  }
}
