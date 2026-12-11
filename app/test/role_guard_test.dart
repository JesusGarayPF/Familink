// Cambios de rol firmados (#80): nadie se hace admin sin que lo firme un
// dispositivo confirmado de un admin. Los dispositivos se pasan los cambios
// directamente (sin red).
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/sync/role_guard.dart';
import 'package:red_familiar/sync/sync_store.dart';

class _Device {
  _Device(Directory root, this.name)
    : db = AppDatabase(NativeDatabase.memory()),
      files = FileStore(p.join(root.path, name)) {
    store = SyncStore(db, files);
    repo = AppRepository(db, files, store);
  }
  final String name;
  final AppDatabase db;
  final FileStore files;
  late final SyncStore store;
  late final AppRepository repo;

  RoleGuard get guard => RoleGuard(store);

  /// Recibe todo lo que tiene [other].
  Future<void> pull(_Device other) async {
    await other.store.flush();
    await store.apply(await other.store.changesSince(await store.vector(), limit: 100000));
  }

  /// Se pone al día con [other], pasa a ser de [membershipId] y publica su clave.
  Future<void> joinAs(_Device other, String membershipId) async {
    await pull(other);
    await store.setSetting('membershipId', membershipId);
    await guard.afterFullSync(name);
  }

  Future<String> role(String membershipId) async => (await membership(membershipId)).role;

  Future<Membership> membership(String id) => (db.select(db.memberships)..where((t) => t.id.equals(id))).getSingle();

  Future<Session> session() async => (await repo.watchSession().first)!;

  Future<AdminDevice> device(String deviceName) async =>
      (await guard.adminDevices()).firstWhere((d) => d.deviceName == deviceName);

  /// Escribe el rol a mano, como haría una app modificada.
  Future<void> forgeRole(String membershipId, String role) => (db.update(
    db.memberships,
  )..where((t) => t.id.equals(membershipId))).write(MembershipsCompanion(role: Value(role)));

  Future<String> addMember(Session s, String name) async {
    final personId = newId(), membershipId = newId();
    await db.into(db.persons).insert(PersonsCompanion.insert(id: personId, name: name, createdAt: DateTime.now()));
    await db
        .into(db.memberships)
        .insert(
          MembershipsCompanion.insert(
            id: membershipId,
            personId: personId,
            familyId: s.family.id,
            role: 'member',
            joinedAt: DateTime.now(),
          ),
        );
    return membershipId;
  }
}

/// Las firmas llevan la hora en milisegundos: que no coincidan.
Future<void> _tick() => Future<void>.delayed(const Duration(milliseconds: 3));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory tmp;
  late _Device daniel, lucia, abuela;
  final extra = <_Device>[];
  late Session sDaniel;
  late String mDaniel, mLucia, mPablo;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('familia_roles');
    daniel = _Device(tmp, 'Móvil de Daniel');
    lucia = _Device(tmp, 'Móvil de Lucía');
    abuela = _Device(tmp, 'Tablet de Pablo');
    await daniel.repo.createFamily(familyName: 'Robles Prieto', personName: 'Daniel');
    // En las pruebas, el dispositivo se llama por su nombre.
    await daniel.db.customStatement("UPDATE device_keys SET device_name = 'Móvil de Daniel'");
    sDaniel = await daniel.session();
    mDaniel = sDaniel.membership.id;
    mLucia = await daniel.addMember(sDaniel, 'Lucía');
    mPablo = await daniel.addMember(sDaniel, 'Pablo');
    await lucia.joinAs(daniel, mLucia);
    await abuela.joinAs(daniel, mPablo);
    await daniel.pull(lucia);
    await daniel.pull(abuela);
  });
  tearDown(() async {
    for (final d in [daniel, lucia, abuela, ...extra]) {
      await d.db.close();
    }
    extra.clear();
    try {
      await tmp.delete(recursive: true);
    } catch (_) {}
  });

  Future<_Device> newDevice(String name, String membershipId) async {
    final d = _Device(tmp, name);
    extra.add(d);
    await d.joinAs(daniel, membershipId);
    return d;
  }

  test('una app modificada que se hace admin no convence a nadie', () async {
    await lucia.forgeRole(mLucia, 'admin');
    expect(await lucia.role(mLucia), 'admin'); // en su propio móvil, sí
    await daniel.pull(lucia);
    await abuela.pull(lucia);
    expect(await daniel.role(mLucia), 'member');
    expect(await abuela.role(mLucia), 'member');
    // Ni tampoco quitar el rol al admin.
    await lucia.forgeRole(mDaniel, 'member');
    await abuela.pull(lucia);
    expect(await abuela.role(mDaniel), 'admin');
  });

  test('una clave inventada a nombre del admin no vale', () async {
    // Lucía publica una clave suya como si fuera un móvil de Daniel y firma.
    await lucia.db.customStatement('UPDATE device_keys SET membership_id = ? WHERE id = ?', [
      mDaniel,
      await lucia.guard.ownKeyId(),
    ]);
    await expectLater(
      () => lucia.guard.grant(
        id: newId(),
        familyId: sDaniel.family.id,
        signerMembershipId: mDaniel,
        membershipId: mLucia,
        role: 'admin',
      ),
      throwsA(isA<SigningUnavailable>()),
    );
    await lucia.forgeRole(mLucia, 'admin');
    await abuela.pull(lucia);
    expect(await abuela.role(mLucia), 'member');
  });

  test('al hacer admin se confirman sus dispositivos, y desde ellos ya puede', () async {
    final keys = await daniel.repo.devicesOf(await daniel.membership(mLucia));
    expect(keys.map((k) => k.deviceName), ['Móvil de Lucía']);
    await daniel.repo.setRole(sDaniel, await daniel.membership(mLucia), 'admin', confirmKeys: [keys.single.keyId]);
    await lucia.pull(daniel);
    await abuela.pull(daniel);
    expect(await lucia.role(mLucia), 'admin');
    expect(await abuela.role(mLucia), 'admin');

    await _tick();
    await lucia.repo.setRole(await lucia.session(), await lucia.membership(mPablo), 'admin');
    await daniel.pull(lucia);
    await abuela.pull(lucia);
    expect(await daniel.role(mPablo), 'admin');
    expect(await abuela.role(mPablo), 'admin');
  });

  test('admin sin dispositivo confirmado: no puede hasta que otro admin lo confirma', () async {
    await daniel.repo.setRole(sDaniel, await daniel.membership(mLucia), 'admin');
    await lucia.pull(daniel);
    expect(await lucia.guard.canSign(mLucia), isFalse);
    await expectLater(
      () async => lucia.repo.setRole(await lucia.session(), await lucia.membership(mPablo), 'admin'),
      throwsA(isA<SigningUnavailable>()),
    );
    expect((await daniel.device('Móvil de Lucía')).status, DeviceStatus.pending);
    await _tick();
    await daniel.repo.approveDevice(sDaniel, await daniel.device('Móvil de Lucía'), confirm: true);
    await lucia.pull(daniel);
    expect(await lucia.guard.canSign(mLucia), isTrue);
  });

  test('móvil nuevo de un admin: se confirma desde el viejo; el perdido se da de baja', () async {
    final nuevo = await newDevice('Móvil nuevo de Daniel', mDaniel);
    await daniel.pull(nuevo);
    expect(await nuevo.guard.canSign(mDaniel), isFalse);
    // Le sale como pendiente al móvil viejo (también en Notificaciones).
    final activity = await daniel.repo.watchActivity(sDaniel).first;
    expect(activity.where((a) => a.kind == ActivityKind.adminDevice).map((a) => a.text), [
      'Tienes un dispositivo nuevo: «Móvil nuevo de Daniel»',
    ]);
    await _tick();
    await daniel.repo.approveDevice(sDaniel, await daniel.device('Móvil nuevo de Daniel'), confirm: true);
    await nuevo.pull(daniel);
    await abuela.pull(daniel);
    expect(await nuevo.guard.canSign(mDaniel), isTrue);

    // Pierde el viejo: lo da de baja desde el nuevo.
    await _tick();
    final sNuevo = await nuevo.session();
    await nuevo.repo.approveDevice(sNuevo, await nuevo.device('Móvil de Daniel'), confirm: false);
    await abuela.pull(nuevo);
    expect((await abuela.device('Móvil de Daniel')).status, DeviceStatus.revoked);

    // Quien tenga el viejo (sin enterarse de la baja) ya no convence a nadie.
    await _tick();
    await daniel.repo.setRole(sDaniel, await daniel.membership(mLucia), 'admin');
    await abuela.pull(daniel);
    expect(await abuela.role(mLucia), 'member');
    // El nuevo sí puede.
    await nuevo.repo.setRole(sNuevo, await nuevo.membership(mLucia), 'admin');
    await abuela.pull(nuevo);
    expect(await abuela.role(mLucia), 'admin');
  });

  test('si pierde su único dispositivo, otro admin confirma el nuevo', () async {
    final keys = await daniel.repo.devicesOf(await daniel.membership(mLucia));
    await daniel.repo.setRole(sDaniel, await daniel.membership(mLucia), 'admin', confirmKeys: [keys.single.keyId]);
    await lucia.pull(daniel);
    // Daniel pierde su móvil y entra en uno nuevo; Lucía lo confirma.
    final nuevo = await newDevice('Móvil nuevo de Daniel', mDaniel);
    await lucia.pull(nuevo);
    await _tick();
    await lucia.repo.approveDevice(await lucia.session(), await lucia.device('Móvil nuevo de Daniel'), confirm: true);
    await nuevo.pull(lucia);
    expect(await nuevo.guard.canSign(mDaniel), isTrue);
  });

  test('quien deja de ser admin ya no puede firmar', () async {
    final keys = await daniel.repo.devicesOf(await daniel.membership(mLucia));
    await daniel.repo.setRole(sDaniel, await daniel.membership(mLucia), 'admin', confirmKeys: [keys.single.keyId]);
    await lucia.pull(daniel);
    await abuela.pull(daniel);
    await _tick();
    await daniel.repo.setRole(sDaniel, await daniel.membership(mLucia), 'member');
    await abuela.pull(daniel);
    expect(await abuela.role(mLucia), 'member');

    // Lucía aún no se ha enterado y hace admin a Pablo: llega tarde.
    await _tick();
    await lucia.repo.setRole(await lucia.session(), await lucia.membership(mPablo), 'admin');
    await abuela.pull(lucia);
    expect(await abuela.role(mPablo), 'member');
  });

  test('si el cambio llega antes que su firma, se aplica cuando llega la firma', () async {
    await daniel.repo.setRole(sDaniel, await daniel.membership(mLucia), 'admin');
    await daniel.store.flush();
    final all = await daniel.store.changesSince(await abuela.store.vector(), limit: 100000);
    await abuela.store.apply([
      for (final c in all)
        if (c.tbl == 'memberships') c,
    ]);
    expect(await abuela.role(mLucia), 'member');
    await abuela.store.apply([
      for (final c in all)
        if (c.tbl != 'memberships') c,
    ]);
    expect(await abuela.role(mLucia), 'admin');
  });
}
