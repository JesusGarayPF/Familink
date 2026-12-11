// Acceso a datos de la app. Todas las pantallas leen y escriben por aquí.
//
// Los métodos `watch*` devuelven streams que se vuelven a emitir cuando
// cambia cualquiera de las tablas de las que dependen.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as pth;
import 'package:uuid/uuid.dart';

import '../sync/family_cipher.dart';
import '../sync/invite.dart';
import '../sync/role_guard.dart';
import '../sync/sync_store.dart';
import 'database.dart';
import 'file_store.dart';
import 'gramps.dart';
import 'mentions.dart';
import 'gedcom.dart';
import 'santa_draw.dart';

const _uuid = Uuid();

/// Reacción por defecto (doble toque, botón principal).
const defaultReaction = '❤️';
String newId() => _uuid.v4();

class Session {
  const Session(this.family, this.membership, this.person);
  final Family family;
  final Membership membership;
  final Person person;

  bool get isAdmin => membership.role == 'admin';

  /// Un admin ha quitado a esta persona de la familia de la app.
  bool get removed => membership.leftAt != null || person.treeOnly;

  @override
  bool operator ==(Object other) =>
      other is Session && other.family == family && other.membership == membership && other.person == person;

  @override
  int get hashCode => Object.hash(family, membership, person);
}

class PersonView {
  const PersonView(this.person, this.membership, {required this.hasAccount, required this.guardianIds});
  final Person person;
  final Membership membership;
  final bool hasAccount;
  final Set<String> guardianIds;
  bool get isAdmin => membership.role == 'admin';
}

class PostView {
  const PostView({
    required this.post,
    required this.author,
    required this.media,
    required this.tagged,
    required this.reactions,
    required this.reactedByMe,
    required this.comments,
    this.reactionCounts = const {},
    this.myReaction,
  });
  final Post post;
  final Person author;
  final List<MediaFile> media;
  final List<Person> tagged;
  final int reactions;
  final bool reactedByMe;
  final int comments;

  /// emoji -> cuántas personas han reaccionado así.
  final Map<String, int> reactionCounts;

  /// Mi reacción, si la hay.
  final String? myReaction;
}

class CommentView {
  const CommentView(this.comment, this.author, {this.reactions = const {}, this.myReaction});
  final Comment comment;
  final Person author;

  /// Reacción → cuántas (emoji o «sticker:<id>»).
  final Map<String, int> reactions;
  final String? myReaction;

  bool get isVoice => comment.audioPath != null;
}

/// Cada cuánto cambia la tarjeta de recuerdos (ajuste de cada persona).
enum MemoryEvery {
  day('Un día como hoy'),
  week('Esta semana, otros años'),
  month('Este mes, otros años');

  const MemoryEvery(this.title);
  final String title;

  static MemoryEvery parse(String? v) => values.where((e) => e.name == v).firstOrNull ?? MemoryEvery.day;
}

class MemoryItem {
  const MemoryItem(this.media, this.caption);
  final MediaFile media;

  /// El texto de la publicación en la que salió, si lo tiene.
  final String? caption;
}

class MemoryPick {
  const MemoryPick(this.label, this.items);

  /// «UN DÍA COMO HOY», «EL ÚLTIMO RECUERDO», «LA PRIMERA FOTO»…
  final String label;
  final List<MemoryItem> items;
}

/// Prefijo de las reacciones que son pegatinas de la familia.
const stickerPrefix = 'sticker:';

class AlbumView {
  const AlbumView(this.album, this.cover, this.count);
  final Album album;
  final MediaFile? cover;
  final int count;
}

class AlbumDetail {
  const AlbumDetail(this.album, this.media);
  final Album album;
  final List<MediaFile> media;
}

class CalendarItem {
  const CalendarItem({
    required this.date,
    required this.title,
    this.event,
    this.birthdayOf,
    this.turningAge,
    this.special,
  });
  final DateTime date;
  final String title;
  final FamilyEvent? event;
  final Person? birthdayOf;

  /// Años que cumple (o, en una fecha señalada con año, los que hace).
  final int? turningAge;

  /// Fecha señalada (aniversario, santo…).
  final SpecialDate? special;
  bool get isBirthday => birthdayOf != null;
  bool get isSpecial => special != null;
}

/// Quién ve una fecha señalada (null: toda la familia).
Set<String>? specialVisibleTo(SpecialDate d) =>
    d.visibleTo == null ? null : (jsonDecode(d.visibleTo!) as List).cast<String>().toSet();

bool canSeeSpecial(SpecialDate d, String? viewerId) {
  final who = specialVisibleTo(d);
  return who == null || viewerId == null || who.contains(viewerId);
}

/// Si el cumpleaños de una persona sale en el calendario: el de quien tiene
/// cuenta, sí; el de quien no, solo si se ha encendido el interruptor.
bool birthdayShown(Person p, {required bool hasAccount}) => !p.deceased && (p.showBirthday ?? hasAccount);

class EventDetail {
  const EventDetail(this.event, this.responses, {this.dateOptions = const []});
  final FamilyEvent event;

  /// personId → 'yes' | 'no' | 'maybe'
  final Map<String, String> responses;

  /// Si la fecha se vota: cada fecha posible y quién la ha votado.
  final List<DateChoice> dateOptions;

  /// Cuántas personas han votado alguna fecha.
  int get voters => {for (final o in dateOptions) ...o.voters}.length;
}

class DateChoice {
  const DateChoice(this.option, this.voters);
  final EventDateOption option;
  final Set<String> voters;
}

class MemberReel {
  const MemberReel(this.member, this.posts);
  final PersonView member;
  final List<PostView> posts;

  DateTime? get latest => posts.isEmpty ? null : posts.first.post.publishedAt;
  List<MediaFile> get thumbs => posts.expand((p) => p.media).take(8).toList();
}

/// Un elemento del muro de Inicio: publicación, plan o cumpleaños.
sealed class FeedEntry {
  const FeedEntry();
  DateTime get date;
}

class PostEntry extends FeedEntry {
  const PostEntry(this.view);
  final PostView view;
  @override
  DateTime get date => view.post.publishedAt;
}

class EventEntry extends FeedEntry {
  const EventEntry(this.event, this.going);
  final FamilyEvent event;
  final int going;
  @override
  DateTime get date => event.startsAt;
}

class BirthdayEntry extends FeedEntry {
  const BirthdayEntry(this.person, this.date, this.age);
  final Person person;
  @override
  final DateTime date;
  final int age;
}

class CapsuleEntry extends FeedEntry {
  const CapsuleEntry(this.view);
  final CapsuleView view;
  @override
  DateTime get date => view.capsule.opensAt;
}

/// A quién se invita a un plan: null si es a toda la familia.
Set<String>? inviteesOf(FamilyEvent e) {
  final raw = e.invitees;
  if (raw == null || raw.isEmpty) return null;
  return (jsonDecode(raw) as List).cast<String>().toSet();
}

/// Si una persona está invitada a un plan (o lo ha creado [creatorPersonId]).
bool isInvited(FamilyEvent e, String personId, {String? creatorPersonId}) {
  final who = inviteesOf(e);
  return who == null || who.contains(personId) || personId == creatorPersonId;
}

/// Un plan ha terminado (y ya no se puede responder ni cambiar) una hora
/// después de empezar si tiene hora, o al acabar su día si es de todo el día.
/// Los planes con la fecha por votar y los cancelados no «terminan».
bool planEnded(FamilyEvent e, [DateTime? now]) {
  if (e.dateOpen) return false;
  final n = now ?? DateTime.now();
  if (e.allDay) return e.startsAt.isBefore(DateTime(n.year, n.month, n.day));
  return !e.startsAt.isAfter(n.subtract(const Duration(hours: 1)));
}

class PlanEndedException implements Exception {
  const PlanEndedException();
  @override
  String toString() => 'Este plan ya ha terminado.';
}

String? _inviteesJson(Set<String>? ids) => ids == null ? null : jsonEncode(ids.toList()..sort());

class HomeData {
  const HomeData(this.upcoming, this.entries, {this.myResponses = const {}});

  /// Lo que se acerca en los próximos 45 días.
  final List<CalendarItem> upcoming;

  /// Mi respuesta a los planes próximos: id del plan → 'yes' | 'no' | 'maybe'.
  final Map<String, String> myResponses;

  /// Publicaciones, planes y cumpleaños pasados, del más reciente al más antiguo.
  final List<FeedEntry> entries;
}

class ImportResult {
  const ImportResult(this.media, this.duplicates);
  final List<MediaFile> media;
  final int duplicates;
}

class AppRepository {
  AppRepository(this.db, this.files, this.sync);

  final AppDatabase db;
  final FileStore files;
  final SyncStore sync;

  /// Se puede escuchar más de una vez (cada escucha va por su cuenta): una
  /// lista que se desplaza vuelve a crear sus filas con el mismo flujo, y con
  /// uno de una sola escucha se rompía (Ajustes se quedaba en gris).
  Stream<T> _watch<T>(Iterable<TableInfo> tables, Future<T> Function() load) => Stream.multi((out) {
    final sub = _watchOnce(tables, load).listen(out.add, onError: out.addError, onDone: out.close);
    out
      ..onPause = sub.pause
      ..onResume = sub.resume
      ..onCancel = sub.cancel;
  });

  Stream<T> _watchOnce<T>(Iterable<TableInfo> tables, Future<T> Function() load) async* {
    yield await load();
    await for (final _ in db.tableUpdates(TableUpdateQuery.onAllTables(tables))) {
      yield await load();
    }
  }

  Future<void> _audit(String membershipId, String action, [String? targetId]) => db
      .into(db.auditEntries)
      .insert(
        AuditEntriesCompanion.insert(
          id: newId(),
          membershipId: membershipId,
          action: action,
          targetId: Value(targetId),
          at: DateTime.now(),
        ),
      );

  // ---------------------------------------------------------------- Sesión

  Stream<Session?> watchSession() =>
      _watch([db.settings, db.families, db.memberships, db.persons], _loadSession).distinct();

  Future<Session?> _loadSession() async {
    final s = await (db.select(db.settings)..where((t) => t.name.equals('membershipId'))).getSingleOrNull();
    if (s == null) return null;
    final m = await (db.select(db.memberships)..where((t) => t.id.equals(s.content))).getSingleOrNull();
    if (m == null) return null;
    final p = await (db.select(db.persons)..where((t) => t.id.equals(m.personId))).getSingle();
    final f = await (db.select(db.families)..where((t) => t.id.equals(m.familyId))).getSingle();
    return Session(f, m, p);
  }

  Future<void> createFamily({required String familyName, required String personName, DateTime? birthDate}) async {
    final now = DateTime.now();
    final familyId = newId(), personId = newId(), membershipId = newId();
    await db.transaction(() async {
      await db.into(db.families).insert(FamiliesCompanion.insert(id: familyId, name: familyName, createdAt: now));
      await db
          .into(db.persons)
          .insert(PersonsCompanion.insert(id: personId, name: personName, birthDate: Value(birthDate), createdAt: now));
      await db.into(db.users).insert(UsersCompanion.insert(id: newId(), personId: personId, createdAt: now));
      await db
          .into(db.memberships)
          .insert(
            MembershipsCompanion.insert(
              id: membershipId,
              personId: personId,
              familyId: familyId,
              role: 'admin',
              joinedAt: now,
            ),
          );
      await _registerThisDevice();
      await sync.setSetting('familyId', familyId);
      await sync.setSetting('familyKey', base64Url.encode(FamilyCipher.newKey()));
      await db
          .into(db.settings)
          .insertOnConflictUpdate(SettingsCompanion.insert(name: 'membershipId', content: membershipId));
      await _audit(membershipId, 'crear_familia', familyId);
    });
    await prepareRoleGuard();
  }

  Future<void> _registerThisDevice() async {
    await db
        .into(db.devices)
        .insertOnConflictUpdate(
          DevicesCompanion.insert(
            id: await sync.deviceId(),
            name: Platform.isAndroid ? 'Móvil' : 'PC ${Platform.localHostname}',
          ),
        );
  }

  // --------------------------------------------------- Unirse e invitar

  /// Familias creadas antes de la sincronización no tenían clave.
  Future<void> ensureFamilyKey(Session s) async {
    if (await sync.setting('familyKey') != null) return;
    await sync.setSetting('familyId', s.family.id);
    await sync.setSetting('familyKey', base64Url.encode(FamilyCipher.newKey()));
    await _registerThisDevice();
  }

  /// Código para que [personId] se una desde otro dispositivo. [hello]: el
  /// nombre con el que se le saluda al entrar.
  Future<String> inviteCode(Session s, String personId, List<String> urls, {String? hello}) async {
    await ensureFamilyKey(s);
    return Invite(
      familyId: s.family.id,
      familyName: s.family.name,
      key: base64Url.decode((await sync.setting('familyKey'))!),
      personId: personId,
      urls: urls,
      hello: hello,
    ).encode();
  }

  /// Enlace general (solo admins): vale para cualquiera de la familia durante
  /// 7 días. Quien entra elige su ficha del árbol o crea una, y se avisa a
  /// los admins de cada entrada.
  Future<String> generalInviteCode(Session s, List<String> urls) async {
    await ensureFamilyKey(s);
    await _audit(s.membership.id, 'crear_enlace_general');
    return Invite(
      familyId: s.family.id,
      familyName: s.family.name,
      key: base64Url.decode((await sync.setting('familyKey'))!),
      personId: '',
      urls: urls,
      expiresAt: DateTime.now().add(Invite.generalLifetime),
    ).encode();
  }

  /// Guarda la invitación; los datos llegarán con la sincronización.
  Future<void> startJoin(Invite invite) async {
    await sync.setSetting('familyId', invite.familyId);
    await sync.setSetting('familyKey', base64Url.encode(invite.key));
    if (invite.isGeneral) {
      // Con el enlace general, la ficha se elige cuando lleguen los datos.
      await sync.setSetting('joinGeneral', '1');
    } else {
      await sync.setSetting('joinPersonId', invite.personId);
    }
    if (invite.hello != null) await sync.setSetting('joinHello', invite.hello!);
    await sync.setSetting('joinFamilyName', invite.familyName);
    for (final u in invite.urls) {
      await sync.addPeer(u);
    }
  }

  Future<void> cancelJoin() async {
    for (final k in ['familyId', 'familyKey', 'joinPersonId', 'joinFamilyName', 'joinGeneral', 'joinHello']) {
      await db.customStatement('DELETE FROM settings WHERE name = ?', [k]);
    }
    db.notifyUpdates({TableUpdate.onTable(db.settings)});
  }

  /// Nombre de la familia a la que se está uniendo este dispositivo.
  Stream<String?> watchPendingJoin() => _watch([db.settings], () async {
    if (await sync.setting('membershipId') != null) return null;
    if (await sync.setting('joinPersonId') == null && await sync.setting('joinGeneral') == null) return null;
    return sync.setting('joinFamilyName');
  });

  /// Con el enlace general: las fichas que pueden ser de quien entra (sin
  /// cuenta, vivas y que no se han quitado de la familia). Null si no se ha
  /// entrado con un enlace general.
  Stream<List<Person>?> watchJoinCandidates() =>
      _watch([db.settings, db.persons, db.memberships, db.users, db.auditEntries], () async {
        if (await sync.setting('joinGeneral') == null) return null;
        final familyId = await sync.setting('familyId');
        if (familyId == null) return null;
        final rows =
            await (db.select(db.persons).join([
                    innerJoin(db.memberships, db.memberships.personId.equalsExp(db.persons.id)),
                  ])
                  ..where(
                    db.memberships.familyId.equals(familyId) &
                        db.memberships.leftAt.isNull() &
                        db.persons.deceased.equals(false),
                  )
                  ..orderBy([OrderingTerm.asc(db.persons.name)]))
                .map((r) => r.readTable(db.persons))
                .get();
        final withAccount = (await db.select(db.users).get()).map((u) => u.personId).toSet();
        final removed = (await (db.select(
          db.auditEntries,
        )..where((t) => t.action.equals('quitar_de_la_familia'))).get()).map((a) => a.targetId).toSet();
        return [
          for (final p in rows)
            if (!withAccount.contains(p.id) && !removed.contains(p.id)) p,
        ];
      });

  /// Con el enlace general: «soy esta persona del árbol».
  Future<void> joinAs(String personId) async {
    final familyId = (await sync.setting('familyId'))!;
    final m = await (db.select(
      db.memberships,
    )..where((t) => t.personId.equals(personId) & t.familyId.equals(familyId) & t.leftAt.isNull())).getSingle();
    await (db.update(
      db.persons,
    )..where((t) => t.id.equals(personId))).write(const PersonsCompanion(treeOnly: Value(false)));
    await _audit(m.id, 'unirse_enlace', personId);
    await sync.setSetting('joinPersonId', personId);
    await db.customStatement("DELETE FROM settings WHERE name = 'joinGeneral'");
    await finishJoinIfReady();
  }

  /// Con el enlace general: «no estoy en el árbol»; se crea su ficha.
  Future<void> joinAsNew(String name) async {
    final familyId = (await sync.setting('familyId'))!;
    final now = DateTime.now();
    final personId = newId();
    await db.into(db.persons).insert(PersonsCompanion.insert(id: personId, name: name, createdAt: now));
    await db
        .into(db.memberships)
        .insert(
          MembershipsCompanion.insert(
            id: newId(),
            personId: personId,
            familyId: familyId,
            role: 'member',
            joinedAt: now,
          ),
        );
    await joinAs(personId);
  }

  /// Si ya han llegado los datos de la persona invitada, este dispositivo
  /// pasa a ser suyo.
  Future<bool> finishJoinIfReady() async {
    final personId = await sync.setting('joinPersonId');
    final familyId = await sync.setting('familyId');
    if (personId == null || familyId == null) return false;
    final m = await (db.select(
      db.memberships,
    )..where((t) => t.personId.equals(personId) & t.familyId.equals(familyId) & t.leftAt.isNull())).getSingleOrNull();
    if (m == null) return false;
    final hasUser = await (db.select(db.users)..where((t) => t.personId.equals(personId))).getSingleOrNull();
    if (hasUser == null) {
      await db.into(db.users).insert(UsersCompanion.insert(id: newId(), personId: personId, createdAt: DateTime.now()));
    }
    await _registerThisDevice();
    await db.customStatement("DELETE FROM settings WHERE name IN ('joinPersonId', 'joinFamilyName', 'joinHello')");
    // Al entrar se enseña la bienvenida («Tu sitio en la familia»).
    await db.into(db.settings).insertOnConflictUpdate(SettingsCompanion.insert(name: 'bienvenida', content: '1'));
    await db.into(db.settings).insertOnConflictUpdate(SettingsCompanion.insert(name: 'membershipId', content: m.id));
    return true;
  }

  Future<void> renameFamily(Session s, String name) async {
    await (db.update(db.families)..where((t) => t.id.equals(s.family.id))).write(FamiliesCompanion(name: Value(name)));
    await _audit(s.membership.id, 'renombrar_familia', s.family.id);
  }

  // -------------------------------------------------------------- Personas

  Stream<List<PersonView>> watchPersons(String familyId) =>
      _watch([db.persons, db.memberships, db.users, db.guardianships], () => _loadPersons(familyId));

  Future<List<PersonView>> _loadPersons(String familyId) async {
    final q = db.select(db.persons).join([innerJoin(db.memberships, db.memberships.personId.equalsExp(db.persons.id))])
      ..where(
        db.memberships.familyId.equals(familyId) & db.memberships.leftAt.isNull() & db.persons.treeOnly.equals(false),
      )
      ..orderBy([OrderingTerm.asc(db.persons.name)]);
    final rows = await q.get();
    final users = (await db.select(db.users).get()).map((u) => u.personId).toSet();
    final guardians = await db.select(db.guardianships).get();
    return [
      for (final r in rows)
        PersonView(
          r.readTable(db.persons),
          r.readTable(db.memberships),
          hasAccount: users.contains(r.readTable(db.persons).id),
          guardianIds: guardians.where((g) => g.wardId == r.readTable(db.persons).id).map((g) => g.guardianId).toSet(),
        ),
    ];
  }

  /// Foto de perfil: se guarda como archivo, sin entrar en el archivo familiar.
  /// Foto del grupo de chat (null: volver al icono).
  Future<void> setChatPhoto(String chatId, XFile? photo) async {
    final stored = photo == null ? null : await files.store(photo);
    await (db.update(
      db.chats,
    )..where((t) => t.id.equals(chatId))).write(ChatsCompanion(photoPath: Value(stored?.thumbPath)));
  }

  Future<void> setPersonPhoto(String personId, XFile photo) async {
    final stored = await files.store(photo);
    await (db.update(
      db.persons,
    )..where((t) => t.id.equals(personId))).write(PersonsCompanion(photoPath: Value(stored.thumbPath)));
  }

  /// Publicaciones del muro de una persona: las suyas y las de otros que
  /// ella ha añadido a su muro (por ejemplo, una en la que la etiquetan).
  /// Que la etiqueten no basta: se le avisa y ella decide.
  Future<List<PostView>> _personPosts(String familyId, String personId, String myMembershipId) async {
    final mids = await (db.select(db.memberships)..where((t) => t.personId.equals(personId))).map((m) => m.id).get();
    final tagged = await (db.select(
      db.wallShares,
    )..where((t) => t.personId.equals(personId))).map((t) => t.postId).get();
    final posts =
        await (db.select(db.posts)
              ..where(
                (t) =>
                    t.familyId.equals(familyId) &
                    t.deletedAt.isNull() &
                    (t.authorMembershipId.isIn(mids) | t.id.isIn(tagged)),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.publishedAt)]))
            .get();
    return [for (final p in posts) await _postView(p, myMembershipId)];
  }

  Stream<List<PostView>> watchPersonPosts(String familyId, String personId, String myMembershipId) =>
      _watch(_postTables, () => _personPosts(familyId, personId, myMembershipId));

  /// Carrusel de Inicio: una tarjeta por miembro, con sus publicaciones.
  /// Primero tú, luego quien ha publicado más recientemente.
  Stream<List<MemberReel>> watchReels(Session s) => _watch([..._postTables, db.memberships, db.users], () async {
    final persons = await _loadPersons(s.family.id);
    final reels = [
      for (final pv in persons) MemberReel(pv, await _personPosts(s.family.id, pv.person.id, s.membership.id)),
    ];
    reels.sort((a, b) {
      if (a.member.person.id == s.person.id) return -1;
      if (b.member.person.id == s.person.id) return 1;
      final la = a.latest, lb = b.latest;
      if (la == null && lb == null) return a.member.person.name.compareTo(b.member.person.name);
      if (la == null) return 1;
      if (lb == null) return -1;
      return lb.compareTo(la);
    });
    return reels;
  });

  Future<void> addPerson(
    Session s, {
    required String name,
    String? nickname,
    DateTime? birthDate,
    bool deceased = false,
    bool iAmGuardian = false,
    String? givenName,
    String? gender,
    bool? showBirthday,
  }) async {
    final now = DateTime.now();
    final personId = newId();
    await db.transaction(() async {
      await db
          .into(db.persons)
          .insert(
            PersonsCompanion.insert(
              id: personId,
              name: name,
              nickname: Value(nickname),
              birthDate: Value(birthDate),
              deceased: Value(deceased),
              givenName: Value(givenName),
              gender: Value(gender),
              showBirthday: Value(showBirthday),
              createdByMembershipId: Value(s.membership.id),
              createdAt: now,
            ),
          );
      await db
          .into(db.memberships)
          .insert(
            MembershipsCompanion.insert(
              id: newId(),
              personId: personId,
              familyId: s.family.id,
              role: 'member',
              joinedAt: now,
            ),
          );
      if (iAmGuardian) {
        await db
            .into(db.guardianships)
            .insert(GuardianshipsCompanion.insert(guardianId: s.person.id, wardId: personId));
      }
      await _audit(s.membership.id, 'añadir_persona', personId);
    });
  }

  Future<void> updatePerson(Session s, Person person, {required bool iAmGuardian}) async {
    await db.transaction(() async {
      await db.update(db.persons).replace(person);
      final g = GuardianshipsCompanion.insert(guardianId: s.person.id, wardId: person.id);
      if (iAmGuardian) {
        await db.into(db.guardianships).insertOnConflictUpdate(g);
      } else {
        await (db.delete(
          db.guardianships,
        )..where((t) => t.guardianId.equals(s.person.id) & t.wardId.equals(person.id))).go();
      }
    });
  }

  /// Cambia el rol y, al hacer admin, confirma los dispositivos [confirmKeys]
  /// de esa persona. Lanza [SigningUnavailable] si este dispositivo no puede
  /// firmar.
  Future<void> setRole(Session s, Membership m, String role, {List<String> confirmKeys = const []}) async {
    final guard = RoleGuard(sync);
    await db.transaction(() async {
      // Las notas firmadas van primero: los demás solo aceptan el cambio con ellas.
      await guard.grant(
        id: newId(),
        familyId: s.family.id,
        signerMembershipId: s.membership.id,
        membershipId: m.id,
        role: role,
      );
      for (final k in confirmKeys) {
        await guard.approve(
          id: newId(),
          signerMembershipId: s.membership.id,
          keyId: k,
          membershipId: m.id,
          confirm: true,
        );
      }
      await (db.update(db.memberships)..where((t) => t.id.equals(m.id))).write(MembershipsCompanion(role: Value(role)));
    });
    await _audit(s.membership.id, 'cambiar_rol:$role', m.id);
  }

  /// Confirma (o da de baja) un dispositivo de un admin. Lanza
  /// [SigningUnavailable].
  Future<void> approveDevice(Session s, AdminDevice d, {required bool confirm}) async {
    await RoleGuard(sync).approve(
      id: newId(),
      signerMembershipId: s.membership.id,
      keyId: d.keyId,
      membershipId: d.membershipId,
      confirm: confirm,
    );
    await _audit(s.membership.id, confirm ? 'confirmar_dispositivo' : 'baja_dispositivo', d.membershipId);
  }

  Stream<List<AdminDevice>> watchAdminDevices() =>
      _watch([db.deviceKeys, db.keyApprovals, db.roleGrants, db.memberships], RoleGuard(sync).adminDevices);

  /// ¿Puedo administrar desde este dispositivo?
  Stream<bool> watchCanSign(Session s) => _watch([
    db.deviceKeys,
    db.keyApprovals,
    db.roleGrants,
    db.memberships,
  ], () => RoleGuard(sync).canSign(s.membership.id));

  Future<List<({String keyId, String deviceName, DateTime createdAt})>> devicesOf(Membership m) =>
      RoleGuard(sync).keysOf(m.id);

  /// Empieza a vigilar los cambios de rol y publica la clave de aquí.
  Future<void> prepareRoleGuard() async {
    try {
      await RoleGuard(sync).afterFullSync(thisDeviceName());
    } catch (_) {}
  }

  Stream<PrivateDetail?> watchPrivate(String personId) => _watch([db.privateDetails], () {
    return (db.select(db.privateDetails)..where((t) => t.personId.equals(personId))).getSingleOrNull();
  });

  Future<void> savePrivate(PrivateDetailsCompanion data) => db.into(db.privateDetails).insertOnConflictUpdate(data);

  // ------------------------------------------------------------- Archivos

  Future<ImportResult> importPhotos(Session s, List<XFile> picked) async {
    final out = <MediaFile>[];
    var duplicates = 0;
    final deviceId = await sync.deviceId();
    for (final x in picked) {
      final stored = await files.store(x);
      final existing = await (db.select(db.mediaFiles)..where((t) => t.sha256.equals(stored.hash))).getSingleOrNull();
      if (existing != null) {
        duplicates++;
        out.add(existing);
        continue;
      }
      final now = DateTime.now();
      final media = await db
          .into(db.mediaFiles)
          .insertReturning(
            MediaFilesCompanion.insert(
              id: newId(),
              familyId: s.family.id,
              authorMembershipId: s.membership.id,
              sha256: stored.hash,
              mimeType: stored.mimeType,
              sizeBytes: stored.sizeBytes,
              capturedAt: Value(stored.capturedAt),
              memoryDate: stored.capturedAt ?? now,
              createdAt: now,
              originalPath: stored.originalPath,
              thumbPath: stored.thumbPath,
            ),
          );
      await db
          .into(db.fileLocations)
          .insertOnConflictUpdate(
            FileLocationsCompanion.insert(mediaId: media.id, deviceId: deviceId, verifiedAt: now),
          );
      out.add(media);
    }
    return ImportResult(out, duplicates);
  }

  /// Fotos recién preparadas que al final no se publican: se quitan si no
  /// están en ninguna otra parte (publicación, álbum, chat, respuesta o
  /// cápsula).
  Future<void> discardUnusedMedia(Iterable<String> ids) async {
    for (final id in ids) {
      final used = await db
          .customSelect(
            'SELECT 1 FROM post_media WHERE media_id = ?1 '
            'UNION SELECT 1 FROM album_media WHERE media_id = ?1 '
            'UNION SELECT 1 FROM chat_messages WHERE media_id = ?1 '
            'UNION SELECT 1 FROM question_answers WHERE media_id = ?1 '
            'UNION SELECT 1 FROM capsule_media WHERE media_id = ?1 LIMIT 1',
            variables: [Variable(id)],
          )
          .get();
      if (used.isEmpty) {
        await (db.update(
          db.mediaFiles,
        )..where((t) => t.id.equals(id))).write(MediaFilesCompanion(deletedAt: Value(DateTime.now())));
      }
    }
  }

  /// Borradores en este dispositivo (lo escrito que aún no se ha
  /// publicado), por clave.
  Future<String?> draft(String key) => sync.setting('borrador:$key');
  Future<void> saveDraft(String key, String value) => sync.setSetting('borrador:$key', value);
  Future<void> clearDraft(String key) => (db.delete(db.settings)..where((t) => t.name.equals('borrador:$key'))).go();

  /// Cambia la fecha del recuerdo de una foto. [precision]: vacío si se
  /// sabe el día; 'month', 'year' o 'unknown' si no.
  Future<void> setMediaMemoryDate(String mediaId, DateTime date, {String? precision}) =>
      (db.update(db.mediaFiles)..where((t) => t.id.equals(mediaId))).write(
        MediaFilesCompanion(memoryDate: Value(date), datePrecision: Value(precision)),
      );

  // ----------------------------------------------------------- Sugerencias

  Stream<MediaFile?> watchMedia(String id) => _watch([db.mediaFiles], () => mediaById(id));

  Future<MediaFile?> mediaById(String id) =>
      (db.select(db.mediaFiles)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Quien fija la fecha de una foto: quien la subió.
  Future<bool> canSetMediaDate(Session s, String mediaId) async {
    final m = await (db.select(db.mediaFiles)..where((t) => t.id.equals(mediaId))).getSingleOrNull();
    return m != null && m.authorMembershipId == s.membership.id;
  }

  /// Sugiere un dato: la fecha de una foto ([targetKind] 'media', [field]
  /// 'date'), un dato de una ficha ('person': 'birthDate', 'nickname',
  /// 'name', 'gender', 'note') o un aviso de error en el árbol ('person',
  /// 'report', con el texto en [value]).
  Future<String> suggest(
    Session s, {
    required String targetKind,
    required String targetId,
    required String field,
    required String value,
    String? precision,
  }) async {
    final id = newId();
    await db
        .into(db.suggestions)
        .insert(
          SuggestionsCompanion.insert(
            id: id,
            familyId: s.family.id,
            targetKind: targetKind,
            targetId: targetId,
            field: field,
            value: value.trim(),
            precision: Value(precision),
            authorMembershipId: s.membership.id,
            createdAt: DateTime.now(),
            status: 'pendiente',
          ),
        );
    return id;
  }

  /// Sugerencias sin decidir sobre algo (las más antiguas primero).
  Stream<List<Suggestion>> watchSuggestions(String targetKind, String targetId) => _watch(
    [db.suggestions],
    () =>
        (db.select(db.suggestions)
              ..where(
                (t) => t.targetKind.equals(targetKind) & t.targetId.equals(targetId) & t.status.equals('pendiente'),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get(),
  );

  /// Quien la hizo la retira.
  Future<void> withdrawSuggestion(Session s, Suggestion g) async {
    if (g.authorMembershipId != s.membership.id) return;
    await (db.update(db.suggestions)..where((t) => t.id.equals(g.id))).write(
      SuggestionsCompanion(
        status: const Value('retirada'),
        decidedAt: Value(DateTime.now()),
        decidedByMembershipId: Value(s.membership.id),
      ),
    );
  }

  Future<bool> canDecideSuggestion(Session s, Suggestion g) =>
      g.targetKind == 'media' ? canSetMediaDate(s, g.targetId) : canDecidePerson(s, g.targetId);

  /// Quien decide la acepta (y se aplica) o la descarta. Al aceptar una
  /// fecha de foto, las otras sugerencias de esa foto quedan descartadas.
  Future<void> decideSuggestion(Session s, Suggestion g, {required bool accept}) async {
    if (!await canDecideSuggestion(s, g)) return;
    final now = DateTime.now();
    await db.transaction(() async {
      if (accept) await _applySuggestion(g);
      await (db.update(db.suggestions)..where((t) => t.id.equals(g.id))).write(
        SuggestionsCompanion(
          status: Value(accept ? 'aceptada' : 'descartada'),
          decidedAt: Value(now),
          decidedByMembershipId: Value(s.membership.id),
        ),
      );
      if (accept && g.field != 'report') {
        await (db.update(db.suggestions)..where(
              (t) =>
                  t.targetKind.equals(g.targetKind) &
                  t.targetId.equals(g.targetId) &
                  t.field.equals(g.field) &
                  t.status.equals('pendiente'),
            ))
            .write(
              SuggestionsCompanion(
                status: const Value('descartada'),
                decidedAt: Value(now),
                decidedByMembershipId: Value(s.membership.id),
              ),
            );
      }
    });
  }

  Future<void> _applySuggestion(Suggestion g) async {
    if (g.field == 'report') return;
    if (g.targetKind == 'media') {
      final d = DateTime.tryParse(g.value);
      if (d != null) await setMediaMemoryDate(g.targetId, d, precision: g.precision);
      return;
    }
    final w = db.update(db.persons)..where((t) => t.id.equals(g.targetId));
    switch (g.field) {
      case 'birthDate':
        final d = DateTime.tryParse(g.value);
        if (d != null) await w.write(PersonsCompanion(birthDate: Value(d)));
      case 'nickname':
        await w.write(PersonsCompanion(nickname: Value(g.value.isEmpty ? null : g.value)));
      case 'name':
        if (g.value.isNotEmpty) await w.write(PersonsCompanion(name: Value(g.value), givenName: const Value(null)));
      case 'gender':
        await w.write(PersonsCompanion(gender: Value(g.value.isEmpty ? null : g.value)));
      case 'note':
        final p = await (db.select(db.persons)..where((t) => t.id.equals(g.targetId))).getSingleOrNull();
        final old = p?.notes?.trim() ?? '';
        await w.write(PersonsCompanion(notes: Value(old.isEmpty ? g.value : '$old\n\n${g.value}')));
    }
  }

  /// Sugerencias pendientes que me toca decidir.
  Future<List<Suggestion>> _suggestionsToDecide(Session s, {DateTime? since}) async {
    final q = db.select(db.suggestions)..where((t) => t.familyId.equals(s.family.id) & t.status.equals('pendiente'));
    if (since != null) q.where((t) => t.createdAt.isBiggerThanValue(since));
    return [
      for (final g in await q.get())
        if (g.authorMembershipId != s.membership.id && await canDecideSuggestion(s, g)) g,
    ];
  }

  /// Fotos del archivo familiar, de la más reciente a la más antigua por
  /// fecha del recuerdo. Con [personId], solo las de esa persona.
  Stream<List<MediaFile>> watchTimeline(String familyId, {String? personId}) =>
      _watch([db.mediaFiles, db.tags, db.postMedia, db.capsules, db.capsuleMedia, db.chatMessages], () async {
        final hidden = await _sealedMediaIds();
        final q = db.select(db.mediaFiles)
          ..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.memoryDate)]);
        if (personId != null) {
          final ids = await _mediaIdsOfPerson(personId);
          q.where((t) => t.id.isIn(ids));
        }
        return (await q.get()).where((m) => !hidden.contains(m.id)).toList();
      });

  /// Fotos que forman parte de una publicación con varias (para marcarlas
  /// en la cuadrícula).
  Stream<Set<String>> watchMultiPhotoMedia() => _watch([db.postMedia], () async {
    final rows = await db
        .customSelect(
          'SELECT media_id FROM post_media WHERE post_id IN '
          '(SELECT post_id FROM post_media GROUP BY post_id HAVING COUNT(*) > 1)',
        )
        .map((r) => r.read<String>('media_id'))
        .get();
    return rows.toSet();
  });

  Future<Set<String>> _mediaIdsOfPerson(String personId) async {
    final tags = await (db.select(db.tags)..where((t) => t.personId.equals(personId))).get();
    final ids = tags.map((t) => t.mediaId).whereType<String>().toSet();
    final postIds = tags.map((t) => t.postId).whereType<String>().toList();
    if (postIds.isNotEmpty) {
      final links = await (db.select(db.postMedia)..where((t) => t.postId.isIn(postIds))).get();
      ids.addAll(links.map((l) => l.mediaId));
    }
    return ids;
  }

  /// Fotos de este mismo día y mes en años anteriores.
  Stream<List<MediaFile>> watchOnThisDay(String familyId) =>
      _watch([db.mediaFiles, db.capsules, db.capsuleMedia], () async {
        final now = DateTime.now();
        final hidden = await _sealedMediaIds();
        final all =
            await (db.select(db.mediaFiles)
                  ..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())
                  ..orderBy([(t) => OrderingTerm.desc(t.memoryDate)]))
                .get();
        return all
            .where(
              (m) =>
                  !hidden.contains(m.id) &&
                  m.datePrecision == null &&
                  m.memoryDate.month == now.month &&
                  m.memoryDate.day == now.day &&
                  m.memoryDate.year < now.year,
            )
            .toList();
      });

  /// La tarjeta de recuerdos de Inicio. Primero, lo de otros años en esta
  /// fecha (día, semana o mes, según el ajuste de cada uno); si no hay, el
  /// último recuerdo cuyo aniversario ya ha pasado; y si la familia aún no
  /// tiene un año en la app, la primera foto que se subió.
  Stream<MemoryPick?> watchMemories(String familyId, MemoryEvery every) =>
      _watch([db.mediaFiles, db.capsules, db.capsuleMedia, db.postMedia, db.posts], () async {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final hidden = await _sealedMediaIds();
        final all =
            (await (db.select(db.mediaFiles)
                      ..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())
                      ..orderBy([(t) => OrderingTerm.desc(t.memoryDate)]))
                    .get())
                .where((m) => !hidden.contains(m.id))
                .toList();
        if (all.isEmpty) return null;
        final past = all.where(
          (m) => m.memoryDate.year < now.year && m.datePrecision != 'unknown' && m.datePrecision != 'year',
        );
        int daysFromToday(MediaFile m) =>
            DateTime(now.year, m.memoryDate.month, m.memoryDate.day).difference(today).inDays;
        final exact = past.where((m) => m.datePrecision == null);
        List<MediaFile> found;
        String label;
        switch (every) {
          case MemoryEvery.day:
            found = exact.where((m) => daysFromToday(m) == 0).toList();
            label = 'UN DÍA COMO HOY';
          case MemoryEvery.week:
            found = exact.where((m) => daysFromToday(m).abs() <= 3).toList();
            label = 'ESTA SEMANA, OTROS AÑOS';
          case MemoryEvery.month:
            found = past.where((m) => m.memoryDate.month == now.month).toList();
            label = 'ESTE MES, OTROS AÑOS';
        }
        if (found.isEmpty && exact.isNotEmpty) {
          // El último aniversario que ya ha pasado (este año o el anterior).
          DateTime anniversary(MediaFile m) {
            final a = DateTime(now.year, m.memoryDate.month, m.memoryDate.day);
            return a.isAfter(today) ? DateTime(now.year - 1, m.memoryDate.month, m.memoryDate.day) : a;
          }

          final last = exact.map(anniversary).reduce((a, b) => a.isAfter(b) ? a : b);
          found = exact.where((m) => anniversary(m) == last).toList();
          label = 'EL ÚLTIMO RECUERDO';
        }
        if (found.isEmpty) {
          final first = all.reduce((a, b) => a.createdAt.isBefore(b.createdAt) ? a : b);
          found = [first];
          label = 'LA PRIMERA FOTO';
        }
        found = found.take(10).toList();
        final captions = <String, String>{};
        final links = await (db.select(db.postMedia).join([
          innerJoin(db.posts, db.posts.id.equalsExp(db.postMedia.postId)),
        ])..where(db.postMedia.mediaId.isIn([for (final m in found) m.id]) & db.posts.deletedAt.isNull())).get();
        for (final r in links) {
          final body = r.readTable(db.posts).body.trim();
          if (body.isNotEmpty) captions[r.readTable(db.postMedia).mediaId] = body.split('\n').first;
        }
        return MemoryPick(label, [for (final m in found) MemoryItem(m, captions[m.id])]);
      });

  // --------------------------------------------------------- Publicaciones

  Future<void> createPost(
    Session s, {
    required String body,
    required DateTime memoryDate,
    required List<MediaFile> media,
    required Set<String> taggedPersonIds,
    String? datePrecision,
  }) async {
    final now = DateTime.now();
    final postId = newId();
    await db.transaction(() async {
      await db
          .into(db.posts)
          .insert(
            PostsCompanion.insert(
              id: postId,
              familyId: s.family.id,
              authorMembershipId: s.membership.id,
              body: Value(body),
              memoryDate: memoryDate,
              publishedAt: now,
              datePrecision: Value(datePrecision),
            ),
          );
      for (final (i, m) in media.indexed) {
        await db
            .into(db.postMedia)
            .insertOnConflictUpdate(PostMediaCompanion.insert(postId: postId, mediaId: m.id, position: i));
        // Sin fecha de captura, la foto toma la fecha del recuerdo.
        if (m.capturedAt == null) await setMediaMemoryDate(m.id, memoryDate, precision: datePrecision);
      }
      for (final personId in taggedPersonIds) {
        await db.into(db.tags).insert(TagsCompanion.insert(id: newId(), personId: personId, postId: Value(postId)));
      }
    });
  }

  Stream<List<PostView>> watchFeed(String familyId, String myMembershipId) =>
      _watch(_postTables, () => _loadFeed(familyId, myMembershipId));

  Future<List<PostView>> _loadFeed(String familyId, String myMembershipId) async {
    final posts =
        await (db.select(db.posts)
              ..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.publishedAt)])
              ..limit(200))
            .get();
    return [for (final p in posts) await _postView(p, myMembershipId)];
  }

  /// Doble toque: da la reacción principal de la familia; nunca la quita.
  Future<void> like(String postId, String membershipId, {String kind = defaultReaction}) => db
      .into(db.reactions)
      .insert(
        ReactionsCompanion.insert(
          postId: postId,
          membershipId: membershipId,
          kind: Value(kind),
          createdAt: DateTime.now(),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  /// Elegir una reacción concreta. Repetir la misma la quita.
  Future<void> react(String postId, String membershipId, String kind) async {
    final existing = await (db.select(
      db.reactions,
    )..where((t) => t.postId.equals(postId) & t.membershipId.equals(membershipId))).getSingleOrNull();
    if (existing != null && existing.kind == kind) {
      await db.delete(db.reactions).delete(existing);
    } else {
      await db
          .into(db.reactions)
          .insertOnConflictUpdate(
            ReactionsCompanion.insert(
              postId: postId,
              membershipId: membershipId,
              kind: Value(kind),
              createdAt: DateTime.now(),
            ),
          );
    }
  }

  /// Quién ha reaccionado y con qué.
  /// Quién ha reaccionado a una publicación y con qué, al momento.
  Stream<List<(Person, String)>> watchReactors(String postId) =>
      _watch([db.reactions, db.persons], () => reactionsOf(postId));

  Future<List<(Person, String)>> reactionsOf(String postId) async {
    final rows = await (db.select(db.reactions)..where((t) => t.postId.equals(postId))).get();
    return [for (final r in rows) (await _personOfMembership(r.membershipId), r.kind)];
  }

  // ------------------------------------------- Reacciones de la familia

  static const _defaultKinds = [
    ('❤️', 'Me encanta'),
    ('😂', 'Qué risa'),
    ('😮', '¡Hala!'),
    ('🥹', 'Qué emoción'),
    ('👏', 'Bravo'),
    ('🙏', 'Gracias'),
  ];

  /// Las reacciones de la familia. La primera vez se crean las de serie,
  /// con ids fijos para que dos dispositivos no las dupliquen.
  Stream<List<ReactionKind>> watchReactionKinds(String familyId) => _watch([db.reactionKinds], () async {
    var kinds = await _kinds(familyId);
    final any = await (db.select(db.reactionKinds)..where((t) => t.familyId.equals(familyId))).get();
    if (any.isEmpty) {
      for (final (i, (emoji, label)) in _defaultKinds.indexed) {
        await db
            .into(db.reactionKinds)
            .insertOnConflictUpdate(
              ReactionKindsCompanion.insert(
                id: '$familyId-reaccion-$i',
                familyId: familyId,
                emoji: emoji,
                label: label,
                position: i,
              ),
            );
      }
      kinds = await _kinds(familyId);
    }
    return kinds;
  });

  Future<List<ReactionKind>> _kinds(String familyId) =>
      (db.select(db.reactionKinds)
            ..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .get();

  Future<void> saveReactionKind(Session s, {String? id, required String emoji, required String label}) async {
    if (id != null) {
      await (db.update(
        db.reactionKinds,
      )..where((t) => t.id.equals(id))).write(ReactionKindsCompanion(emoji: Value(emoji), label: Value(label)));
    } else {
      final count = (await _kinds(s.family.id)).length;
      await db
          .into(db.reactionKinds)
          .insert(
            ReactionKindsCompanion.insert(
              id: newId(),
              familyId: s.family.id,
              emoji: emoji,
              label: label,
              position: count + 100,
            ),
          );
    }
    await _audit(s.membership.id, 'editar_reacciones');
  }

  /// Quitar una reacción del juego de la familia. Las ya dadas se conservan.
  Future<void> deleteReactionKind(Session s, String id) async {
    await (db.update(
      db.reactionKinds,
    )..where((t) => t.id.equals(id))).write(ReactionKindsCompanion(deletedAt: Value(DateTime.now())));
    await _audit(s.membership.id, 'quitar_reaccion', id);
  }

  Stream<PostView?> watchPost(String postId, String myMembershipId) => _watch(_postTables, () async {
    final p = await (db.select(db.posts)..where((t) => t.id.equals(postId))).getSingleOrNull();
    if (p == null || p.deletedAt != null) return null;
    return _postView(p, myMembershipId);
  });

  Future<List<PostView>> searchPosts(String familyId, String query, String myMembershipId) async {
    final posts =
        await (db.select(db.posts)
              ..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull() & t.body.like('%$query%'))
              ..orderBy([(t) => OrderingTerm.desc(t.memoryDate)]))
            .get();
    return [for (final p in posts) await _postView(p, myMembershipId)];
  }

  List<TableInfo> get _postTables => [
    db.posts,
    db.postMedia,
    db.mediaFiles,
    db.tags,
    db.reactions,
    db.comments,
    db.persons,
    db.wallShares,
  ];

  /// Persona de cada membresía de la familia (también de quien ya salió),
  /// en una sola consulta.
  Future<Map<String, Person>> _membershipPeople(String familyId) async {
    final rows = await (db.select(db.memberships).join([
      innerJoin(db.persons, db.persons.id.equalsExp(db.memberships.personId)),
    ])..where(db.memberships.familyId.equals(familyId))).get();
    return {for (final r in rows) r.readTable(db.memberships).id: r.readTable(db.persons)};
  }

  Future<Person> _personOfMembership(String membershipId) async {
    final m = await (db.select(db.memberships)..where((t) => t.id.equals(membershipId))).getSingle();
    return (db.select(db.persons)..where((t) => t.id.equals(m.personId))).getSingle();
  }

  Future<PostView> _postView(Post p, String myMembershipId) async {
    final media =
        await (db.select(db.postMedia).join([
                innerJoin(db.mediaFiles, db.mediaFiles.id.equalsExp(db.postMedia.mediaId)),
              ])
              ..where(db.postMedia.postId.equals(p.id))
              ..orderBy([OrderingTerm.asc(db.postMedia.position)]))
            .map((r) => r.readTable(db.mediaFiles))
            .get();
    final tagged = await (db.select(db.tags).join([
      innerJoin(db.persons, db.persons.id.equalsExp(db.tags.personId)),
    ])..where(db.tags.postId.equals(p.id))).map((r) => r.readTable(db.persons)).get();
    final reactions = await (db.select(db.reactions)..where((t) => t.postId.equals(p.id))).get();
    final comments = await (db.select(db.comments)..where((t) => t.postId.equals(p.id) & t.deletedAt.isNull())).get();
    return PostView(
      post: p,
      author: await _personOfMembership(p.authorMembershipId),
      media: media,
      tagged: tagged,
      reactions: reactions.length,
      reactedByMe: reactions.any((r) => r.membershipId == myMembershipId),
      comments: comments.length,
      reactionCounts: {
        for (final k in reactions.map((r) => r.kind).toSet()) k: reactions.where((r) => r.kind == k).length,
      },
      myReaction: reactions.where((r) => r.membershipId == myMembershipId).firstOrNull?.kind,
    );
  }

  Future<void> toggleReaction(String postId, String membershipId) async {
    final existing = await (db.select(
      db.reactions,
    )..where((t) => t.postId.equals(postId) & t.membershipId.equals(membershipId))).getSingleOrNull();
    if (existing != null) {
      await db.delete(db.reactions).delete(existing);
    } else {
      await db
          .into(db.reactions)
          .insert(ReactionsCompanion.insert(postId: postId, membershipId: membershipId, createdAt: DateTime.now()));
    }
  }

  Future<void> deletePost(Session s, String postId) async {
    await (db.update(
      db.posts,
    )..where((t) => t.id.equals(postId))).write(PostsCompanion(deletedAt: Value(DateTime.now())));
    await _audit(s.membership.id, 'borrar_publicacion', postId);
  }

  Future<void> restorePost(Session s, String postId) async {
    await (db.update(db.posts)..where((t) => t.id.equals(postId))).write(const PostsCompanion(deletedAt: Value(null)));
    await _audit(s.membership.id, 'restaurar_publicacion', postId);
  }

  Stream<List<CommentView>> watchComments(String postId, {String? myMembershipId}) =>
      _watch([db.comments, db.persons, db.memberships, db.commentReactions], () async {
        final comments =
            await (db.select(db.comments)
                  ..where((t) => t.postId.equals(postId) & t.deletedAt.isNull())
                  ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
                .get();
        final reactions = comments.isEmpty
            ? const <CommentReaction>[]
            : await (db.select(
                db.commentReactions,
              )..where((t) => t.commentId.isIn([for (final c in comments) c.id]))).get();
        return [
          for (final c in comments)
            CommentView(
              c,
              await _personOfMembership(c.authorMembershipId),
              reactions: {
                for (final r in reactions.where((r) => r.commentId == c.id))
                  r.kind: reactions.where((x) => x.commentId == c.id && x.kind == r.kind).length,
              },
              myReaction: reactions
                  .where((r) => r.commentId == c.id && r.membershipId == myMembershipId)
                  .firstOrNull
                  ?.kind,
            ),
        ];
      });

  /// Comentario de voz.
  Future<void> addVoiceComment(Session s, String postId, {required String recordedPath, required int seconds}) async {
    final (_, path) = await files.storeAudio(recordedPath);
    await db
        .into(db.comments)
        .insert(
          CommentsCompanion.insert(
            id: newId(),
            postId: postId,
            authorMembershipId: s.membership.id,
            body: voiceNoteText,
            audioPath: Value(path),
            audioSeconds: Value(seconds),
            createdAt: DateTime.now(),
          ),
        );
  }

  /// Reaccionar a un comentario; la misma otra vez la quita.
  Future<void> reactComment(String commentId, String membershipId, String kind) async {
    final existing = await (db.select(
      db.commentReactions,
    )..where((t) => t.commentId.equals(commentId) & t.membershipId.equals(membershipId))).getSingleOrNull();
    if (existing != null && existing.kind == kind) {
      await db.delete(db.commentReactions).delete(existing);
    } else {
      await db
          .into(db.commentReactions)
          .insertOnConflictUpdate(
            CommentReactionsCompanion.insert(
              commentId: commentId,
              membershipId: membershipId,
              kind: kind,
              createdAt: DateTime.now(),
            ),
          );
    }
  }

  // ------------------------------------------------- Pegatinas

  Stream<List<Sticker>> watchStickers(String familyId) => _watch([db.stickers], () async {
    return (db.select(db.stickers)
          ..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  });

  /// Guarda una pegatina ya dibujada (PNG). Devuelve su id.
  Future<String> addSticker(Session s, {required String name, required List<int> png}) async {
    final path = await files.storeSticker(png);
    final id = newId();
    await db
        .into(db.stickers)
        .insert(
          StickersCompanion.insert(
            id: id,
            familyId: s.family.id,
            name: name,
            photoPath: path,
            createdByMembershipId: s.membership.id,
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  /// Quién puede borrar una pegatina: quien la creó o un administrador.
  bool canDeleteSticker(Session s, Sticker st) => st.createdByMembershipId == s.membership.id || s.isAdmin;

  /// Borra una pegatina (se puede deshacer con [restoreSticker]). Las
  /// reacciones ya dadas con ella se quedan, con un icono en su lugar.
  Future<void> deleteSticker(Session s, String id) async {
    final st = await (db.select(db.stickers)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (st == null) return;
    if (!canDeleteSticker(s, st)) throw StateError('Solo quien creó la pegatina o un administrador puede borrarla');
    await (db.update(
      db.stickers,
    )..where((t) => t.id.equals(id))).write(StickersCompanion(deletedAt: Value(DateTime.now())));
  }

  Future<void> restoreSticker(String id) =>
      (db.update(db.stickers)..where((t) => t.id.equals(id))).write(const StickersCompanion(deletedAt: Value(null)));

  // ------------------------------------------------- Localizador

  /// Posiciones compartidas por la familia, de la más reciente a la más antigua.
  Stream<List<(Person, PersonLocation)>> watchLocations(String familyId) =>
      _watch([db.personLocations, db.persons, db.memberships], () async {
        final people = {for (final pv in await _loadPersons(familyId)) pv.person.id: pv.person};
        final rows = await (db.select(db.personLocations)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).get();
        return [
          for (final r in rows)
            if (people[r.personId] != null) (people[r.personId]!, r),
        ];
      });

  Future<void> saveMyLocation(String personId, double lat, double lng, double? accuracy) => db
      .into(db.personLocations)
      .insertOnConflictUpdate(
        PersonLocationsCompanion.insert(
          personId: personId,
          latitude: lat,
          longitude: lng,
          accuracy: Value(accuracy),
          updatedAt: DateTime.now(),
        ),
      );

  /// Dejar de compartir: se borra la posición de todos los dispositivos.
  Future<void> forgetMyLocation(String personId) =>
      (db.delete(db.personLocations)..where((t) => t.personId.equals(personId))).go();

  // ------------------------------------------------- Mi muro

  /// Añadir (o quitar) de mi muro una publicación de otra persona.
  Future<void> setOnMyWall(String postId, String personId, bool on) async {
    if (on) {
      await db
          .into(db.wallShares)
          .insertOnConflictUpdate(
            WallSharesCompanion.insert(postId: postId, personId: personId, createdAt: DateTime.now()),
          );
    } else {
      await (db.delete(db.wallShares)..where((t) => t.postId.equals(postId) & t.personId.equals(personId))).go();
    }
  }

  Stream<bool> watchOnMyWall(String postId, String personId) => _watch([db.wallShares], () async {
    final row = await (db.select(
      db.wallShares,
    )..where((t) => t.postId.equals(postId) & t.personId.equals(personId))).getSingleOrNull();
    return row != null;
  });

  Future<void> addComment(Session s, String postId, String body) => db
      .into(db.comments)
      .insert(
        CommentsCompanion.insert(
          id: newId(),
          postId: postId,
          authorMembershipId: s.membership.id,
          body: body,
          createdAt: DateTime.now(),
        ),
      );

  Future<void> deleteComment(String commentId) => (db.update(
    db.comments,
  )..where((t) => t.id.equals(commentId))).write(CommentsCompanion(deletedAt: Value(DateTime.now())));

  // --------------------------------------------------------------- Álbumes

  Future<String> createAlbum(Session s, String title, {required bool collaborative}) async {
    final id = newId();
    await db
        .into(db.albums)
        .insert(
          AlbumsCompanion.insert(
            id: id,
            familyId: s.family.id,
            authorMembershipId: s.membership.id,
            title: title,
            collaborative: Value(collaborative),
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Stream<List<AlbumView>> watchAlbums(String familyId) => _watch([db.albums, db.albumMedia, db.mediaFiles], () async {
    final albums =
        await (db.select(db.albums)
              ..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    return [
      for (final a in albums)
        await () async {
          final media = await _albumMedia(a);
          return AlbumView(a, media.isEmpty ? null : media.first, media.length);
        }(),
    ];
  });

  Stream<AlbumDetail?> watchAlbum(String albumId) => _watch([db.albums, db.albumMedia, db.mediaFiles], () async {
    final a = await (db.select(db.albums)..where((t) => t.id.equals(albumId))).getSingleOrNull();
    if (a == null || a.deletedAt != null) return null;
    return AlbumDetail(a, await _albumMedia(a));
  });

  Future<List<MediaFile>> _albumMedia(Album a) {
    final q =
        db.select(db.albumMedia).join([innerJoin(db.mediaFiles, db.mediaFiles.id.equalsExp(db.albumMedia.mediaId))])
          ..where(db.albumMedia.albumId.equals(a.id) & db.mediaFiles.deletedAt.isNull())
          ..orderBy([
            a.sortMode == 'manual'
                ? OrderingTerm.asc(db.albumMedia.position)
                : OrderingTerm.asc(db.mediaFiles.memoryDate),
          ]);
    return q.map((r) => r.readTable(db.mediaFiles)).get();
  }

  Future<void> addToAlbum(Session s, String albumId, Iterable<String> mediaIds) async {
    final last =
        await (db.select(db.albumMedia)
              ..where((t) => t.albumId.equals(albumId))
              ..orderBy([(t) => OrderingTerm.desc(t.position)])
              ..limit(1))
            .getSingleOrNull();
    var pos = (last?.position ?? -1) + 1;
    await db.batch((b) {
      for (final id in mediaIds) {
        b.insert(
          db.albumMedia,
          AlbumMediaCompanion.insert(
            albumId: albumId,
            mediaId: id,
            position: pos++,
            addedByMembershipId: s.membership.id,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<void> removeFromAlbum(String albumId, String mediaId) =>
      (db.delete(db.albumMedia)..where((t) => t.albumId.equals(albumId) & t.mediaId.equals(mediaId))).go();

  /// Borra el álbum, no las fotos: siguen en Recuerdos.
  Future<void> deleteAlbum(Session s, String albumId) async {
    await (db.update(
      db.albums,
    )..where((t) => t.id.equals(albumId))).write(AlbumsCompanion(deletedAt: Value(DateTime.now())));
    await _audit(s.membership.id, 'borrar_album', albumId);
  }

  // ------------------------------------------------------------ Calendario

  Future<void> createEvent(
    Session s, {
    required String title,
    String? location,
    String? notes,
    required DateTime startsAt,
    required bool allDay,
    Set<String>? invitees,
  }) => db
      .into(db.events)
      .insert(
        EventsCompanion.insert(
          id: newId(),
          familyId: s.family.id,
          title: title,
          location: Value(location),
          notes: Value(notes),
          startsAt: startsAt,
          allDay: Value(allDay),
          createdByMembershipId: s.membership.id,
          createdAt: DateTime.now(),
          invitees: Value(_inviteesJson(invitees)),
        ),
      );

  Future<void> updateEvent(
    Session s,
    String eventId, {
    required String title,
    String? location,
    String? notes,
    required DateTime startsAt,
    required bool allDay,
    Set<String>? invitees,
  }) async {
    // Si cambia la fecha o el sitio, se guarda lo de antes para enseñarlo
    // tachado junto a lo nuevo (las respuestas se mantienen).
    final old = await (db.select(db.events)..where((t) => t.id.equals(eventId))).getSingle();
    if (planEnded(old)) throw const PlanEndedException();
    // La base de datos guarda segundos: se compara a esa precisión.
    int secs(DateTime d) => d.millisecondsSinceEpoch ~/ 1000;
    final dateChanged = secs(old.startsAt) != secs(startsAt) || old.allDay != allDay;
    final placeChanged = (old.location ?? '') != (location ?? '');
    await (db.update(db.events)..where((t) => t.id.equals(eventId))).write(
      EventsCompanion(
        title: Value(title),
        location: Value(location),
        notes: Value(notes),
        startsAt: Value(startsAt),
        allDay: Value(allDay),
        invitees: Value(_inviteesJson(invitees)),
        updatedAt: Value(DateTime.now()),
        updatedByMembershipId: Value(s.membership.id),
        previousStartsAt: dateChanged && !old.dateOpen ? Value(old.startsAt) : const Value.absent(),
        previousLocation: placeChanged ? Value(old.location ?? '') : const Value.absent(),
      ),
    );
  }

  /// Cancelar un plan: sigue en el calendario, tachado, y se avisa a los
  /// invitados. Se puede volver a activar.
  Future<void> setEventCancelled(Session s, String eventId, bool cancelled, {String? note}) async {
    await _ensureNotEnded(eventId);
    final now = DateTime.now();
    await (db.update(db.events)..where((t) => t.id.equals(eventId))).write(
      EventsCompanion(
        cancelledAt: Value(cancelled ? now : null),
        cancelNote: Value(cancelled && (note?.trim().isNotEmpty ?? false) ? note!.trim() : null),
        updatedAt: Value(now),
        updatedByMembershipId: Value(s.membership.id),
      ),
    );
    await _audit(s.membership.id, cancelled ? 'cancelar_plan' : 'reactivar_plan', eventId);
  }

  Future<void> deleteEvent(Session s, String eventId) async {
    await (db.update(
      db.events,
    )..where((t) => t.id.equals(eventId))).write(EventsCompanion(deletedAt: Value(DateTime.now())));
    await _audit(s.membership.id, 'borrar_evento', eventId);
  }

  /// Próximos 12 meses: eventos, cumpleaños calculados de las fichas y
  /// fechas señaladas (las que puede ver [viewerId]).
  Stream<List<CalendarItem>> watchCalendar(String familyId, {String? viewerId}) => _watch([
    db.events,
    db.persons,
    db.memberships,
    db.users,
    db.specialDates,
  ], () => _loadCalendar(familyId, viewerId: viewerId));

  /// Días de [month] que son fechas posibles de un plan que aún se vota.
  Stream<Set<DateTime>> watchVotingDays(String familyId, DateTime month) =>
      _watch([db.events, db.eventDateOptions], () async {
        final from = DateTime(month.year, month.month);
        final to = DateTime(month.year, month.month + 1);
        final q =
            db.select(db.eventDateOptions).join([
              innerJoin(db.events, db.events.id.equalsExp(db.eventDateOptions.eventId)),
            ])..where(
              db.events.familyId.equals(familyId) &
                  db.events.dateOpen.equals(true) &
                  db.events.deletedAt.isNull() &
                  db.events.cancelledAt.isNull() &
                  db.eventDateOptions.startsAt.isBiggerOrEqualValue(from) &
                  db.eventDateOptions.startsAt.isSmallerThanValue(to),
            );
        return {
          for (final r in await q.get())
            (() {
              final d = r.readTable(db.eventDateOptions).startsAt;
              return DateTime(d.year, d.month, d.day);
            })(),
        };
      });

  // ------------------------------------------------------- Fechas señaladas

  Future<List<SpecialDate>> _loadSpecialDates(String familyId, String? viewerId) async => [
    for (final d in await (db.select(
      db.specialDates,
    )..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())).get())
      if (canSeeSpecial(d, viewerId)) d,
  ];

  Stream<SpecialDate?> watchSpecialDate(String id) => _watch([
    db.specialDates,
  ], () => (db.select(db.specialDates)..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull());

  /// Crea o cambia una fecha señalada. [visibleTo] null: toda la familia
  /// (si no, quien la crea la ve siempre).
  Future<String> saveSpecialDate(
    Session s, {
    String? id,
    required String title,
    required String icon,
    required int month,
    required int day,
    int? year,
    String? note,
    Set<String>? visibleTo,
  }) async {
    final who = visibleTo == null ? null : jsonEncode(({...visibleTo, s.person.id}.toList())..sort());
    final clean = (note?.trim().isEmpty ?? true) ? null : note!.trim();
    if (id == null) {
      id = newId();
      await db
          .into(db.specialDates)
          .insert(
            SpecialDatesCompanion.insert(
              id: id,
              familyId: s.family.id,
              title: title.trim(),
              icon: icon,
              month: month,
              day: day,
              year: Value(year),
              note: Value(clean),
              visibleTo: Value(who),
              createdByMembershipId: s.membership.id,
              createdAt: DateTime.now(),
            ),
          );
    } else {
      await (db.update(db.specialDates)..where((t) => t.id.equals(id!))).write(
        SpecialDatesCompanion(
          title: Value(title.trim()),
          icon: Value(icon),
          month: Value(month),
          day: Value(day),
          year: Value(year),
          note: Value(clean),
          visibleTo: Value(who),
        ),
      );
    }
    return id;
  }

  Future<void> deleteSpecialDate(Session s, String id) async {
    await (db.update(
      db.specialDates,
    )..where((t) => t.id.equals(id))).write(SpecialDatesCompanion(deletedAt: Value(DateTime.now())));
    await _audit(s.membership.id, 'borrar_fecha_senalada', id);
  }

  /// Interruptor «Su cumpleaños en el calendario» (null: lo de siempre).
  Future<void> setShowBirthday(String personId, bool? show) =>
      (db.update(db.persons)..where((t) => t.id.equals(personId))).write(PersonsCompanion(showBirthday: Value(show)));

  /// Muro de Inicio: lo próximo arriba, y debajo publicaciones, planes y
  /// cumpleaños ya pasados, mezclados por fecha.
  Stream<HomeData> watchHome(Session s) => _watch(
    [..._postTables, db.events, db.attendances, db.memberships, db.capsules, db.capsuleRecipients, db.capsuleMedia],
    () async {
      final now = DateTime.now();
      final calendar = await _loadCalendar(s.family.id, viewerId: s.person.id);
      final upcoming = calendar.where((c) => c.date.isBefore(now.add(const Duration(days: 45)))).toList();

      final entries = <FeedEntry>[for (final p in await _loadFeed(s.family.id, s.membership.id)) PostEntry(p)];
      final since = now.subtract(const Duration(days: 365));
      final past =
          await (db.select(db.events)..where(
                (t) =>
                    t.familyId.equals(s.family.id) &
                    t.deletedAt.isNull() &
                    t.cancelledAt.isNull() &
                    t.startsAt.isSmallerThanValue(now) &
                    t.startsAt.isBiggerOrEqualValue(since),
              ))
              .get();
      for (final e in past) {
        final going = await (db.select(
          db.attendances,
        )..where((t) => t.eventId.equals(e.id) & t.response.equals('yes'))).get();
        entries.add(EventEntry(e, going.length));
      }
      // Cumpleaños pasados desde que existe la familia en la app.
      final from = s.family.createdAt.isAfter(since) ? s.family.createdAt : since;
      for (final pv in await _loadPersons(s.family.id)) {
        final b = pv.person.birthDate;
        if (b == null || pv.person.deceased) continue;
        for (final year in [now.year - 1, now.year]) {
          final d = DateTime(year, b.month, b.day);
          if (!d.isBefore(DateTime(from.year, from.month, from.day)) && d.isBefore(now)) {
            entries.add(BirthdayEntry(pv.person, d, year - b.year));
          }
        }
      }
      // Cápsulas que ya se han abierto: solo en el muro de quien iba
      // dirigida (si era para toda la familia, en el de todos).
      for (final c in await _loadCapsules(s)) {
        if (c.isOpen && c.isAddressedToMe && c.capsule.opensAt.isAfter(since)) entries.add(CapsuleEntry(c));
      }
      entries.sort((a, b) => b.date.compareTo(a.date));
      final upcomingIds = [
        for (final c in upcoming)
          if (c.event != null) c.event!.id,
      ];
      final mine = upcomingIds.isEmpty
          ? const <Attendance>[]
          : await (db.select(
              db.attendances,
            )..where((t) => t.personId.equals(s.person.id) & t.eventId.isIn(upcomingIds))).get();
      return HomeData(upcoming, entries, myResponses: {for (final a in mine) a.eventId: a.response});
    },
  );

  // --------------------------------------------------------------- Ajustes

  /// Un ajuste de este dispositivo.
  /// Los vídeos de antes llevaban un rectángulo oscuro de miniatura: donde
  /// esté el vídeo original, se le pone su primer fotograma (y llega a todos
  /// con la sincronización, porque cambia el nombre de la miniatura).
  Future<void> refreshVideoThumbs() async {
    try {
      final rows = await (db.select(
        db.mediaFiles,
      )..where((t) => t.mimeType.like('video/%') & t.thumbPath.like('%-v.jpg').not())).get();
      for (final m in rows) {
        if (!await File(m.originalPath).exists()) continue;
        final frame = await files.videoFrame(m.originalPath, m.sha256);
        if (frame == null) continue;
        await (db.update(
          db.mediaFiles,
        )..where((t) => t.id.equals(m.id))).write(MediaFilesCompanion(thumbPath: Value(frame)));
      }
    } catch (_) {
      // Se vuelve a intentar al abrir la app otra vez.
    }
  }

  Stream<String?> watchSetting(String name) => _watch([db.settings], () => sync.setting(name));

  /// Hasta dónde he visto las historias de cada persona (solo en este
  /// dispositivo): personId → fecha de la última publicación vista.
  Stream<Map<String, DateTime>> watchStoriesSeen() => _watch([db.settings], () async {
    final rows = await (db.select(db.settings)..where((t) => t.name.like('historia_vista:%'))).get();
    return {
      for (final r in rows)
        if (DateTime.tryParse(r.content) != null) r.name.substring('historia_vista:'.length): DateTime.parse(r.content),
    };
  });

  Future<void> markStorySeen(String personId, DateTime latest) async {
    final key = 'historia_vista:$personId';
    final before = DateTime.tryParse(await sync.setting(key) ?? '');
    if (before != null && !latest.isAfter(before)) return;
    await sync.setSetting(key, latest.toIso8601String());
  }

  /// Tamaño de letra de la app: 1 normal, 1.15 grande, 1.3 muy grande.
  Stream<double> watchTextSize() =>
      _watch([db.settings], () async => double.tryParse(await sync.setting('tamano_letra') ?? '') ?? 1.0);

  Future<void> setTextSize(double factor) => sync.setSetting('tamano_letra', '$factor');

  // ------------------------------------------------------------ Destacados

  /// Tarjetas de «Destacados» que se han quitado en este dispositivo.
  Stream<Set<String>> watchDismissedHighlights() => _watch([db.settings], () async {
    final v = await sync.setting('destacados_quitados');
    return v == null ? <String>{} : (jsonDecode(v) as List).cast<String>().toSet();
  });

  Future<void> dismissHighlight(String key) async {
    final v = await sync.setting('destacados_quitados');
    final keys = v == null ? <String>[] : (jsonDecode(v) as List).cast<String>();
    keys.add(key);
    // Solo hacen falta los recientes: los viejos ya no van a volver a salir.
    final keep = keys.length > 200 ? keys.sublist(keys.length - 200) : keys;
    await sync.setSetting('destacados_quitados', jsonEncode(keep));
  }

  Future<void> restoreHighlight(String key) async {
    final v = await sync.setting('destacados_quitados');
    if (v == null) return;
    final keys = (jsonDecode(v) as List).cast<String>()..remove(key);
    await sync.setSetting('destacados_quitados', jsonEncode(keys));
  }

  // ------------------------------------------------------------- Guardadas

  /// Las publicaciones que guarda cada persona son un ajuste suyo
  /// («guardada:<id>»): se ven en todos sus dispositivos y no en los demás.
  Stream<Set<String>> watchSavedIds(String personId) => _watch([db.personSettings], () async {
    final rows = await (db.select(
      db.personSettings,
    )..where((t) => t.personId.equals(personId) & t.name.like('guardada:%'))).get();
    return {for (final r in rows) r.name.substring('guardada:'.length)};
  });

  Future<void> setSaved(String personId, String postId, bool saved) async {
    if (saved) {
      await db
          .into(db.personSettings)
          .insertOnConflictUpdate(
            PersonSettingsCompanion.insert(
              personId: personId,
              name: 'guardada:$postId',
              content: DateTime.now().toIso8601String(),
            ),
          );
    } else {
      await (db.delete(
        db.personSettings,
      )..where((t) => t.personId.equals(personId) & t.name.equals('guardada:$postId'))).go();
    }
  }

  /// Mis publicaciones guardadas, de la última que guardé a la primera.
  Stream<List<PostView>> watchSavedPosts(Session s) => _watch([..._postTables, db.personSettings], () async {
    final rows =
        await (db.select(db.personSettings)
              ..where((t) => t.personId.equals(s.person.id) & t.name.like('guardada:%'))
              ..orderBy([(t) => OrderingTerm.desc(t.content)]))
            .get();
    final views = <PostView>[];
    for (final r in rows) {
      final id = r.name.substring('guardada:'.length);
      final p = await (db.select(db.posts)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (p != null && p.deletedAt == null) views.add(await _postView(p, s.membership.id));
    }
    return views;
  });

  /// Todo lo de un mes (pasado o futuro): planes y cumpleaños.
  Stream<List<CalendarItem>> watchMonth(String familyId, DateTime month, {String? viewerId}) =>
      _watch([db.events, db.persons, db.memberships, db.users, db.specialDates], () async {
        final from = DateTime(month.year, month.month);
        final to = DateTime(month.year, month.month + 1);
        final events =
            await (db.select(db.events)..where(
                  (t) =>
                      t.familyId.equals(familyId) &
                      t.deletedAt.isNull() &
                      t.startsAt.isBiggerOrEqualValue(from) &
                      t.startsAt.isSmallerThanValue(to),
                ))
                .get();
        final items = <CalendarItem>[for (final e in events) CalendarItem(date: e.startsAt, title: e.title, event: e)];
        for (final d in await _loadSpecialDates(familyId, viewerId)) {
          if (d.month != month.month || (d.year != null && d.year! > month.year)) continue;
          items.add(
            CalendarItem(
              date: DateTime(month.year, d.month, d.day),
              title: d.title,
              special: d,
              turningAge: d.year == null ? null : month.year - d.year!,
            ),
          );
        }
        for (final pv in await _loadPersons(familyId)) {
          final p = pv.person;
          final b = p.birthDate;
          if (b == null ||
              !birthdayShown(p, hasAccount: pv.hasAccount) ||
              b.month != month.month ||
              b.year > month.year) {
            continue;
          }
          items.add(
            CalendarItem(
              date: DateTime(month.year, b.month, b.day),
              title: 'Cumpleaños de ${p.nickname?.isNotEmpty == true ? p.nickname : p.name}',
              birthdayOf: p,
              turningAge: month.year - b.year,
            ),
          );
        }
        items.sort((a, b) => a.date.compareTo(b.date));
        return items;
      });

  Future<List<CalendarItem>> _loadCalendar(String familyId, {String? viewerId}) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final until = DateTime(today.year + 1, today.month, today.day);
    final ended = now.subtract(const Duration(hours: 1));
    // Pasada la medianoche, el plan de las 23:30 sigue una hora más.
    final from = ended.isBefore(today) ? ended : today;
    final events =
        await (db.select(db.events)..where(
              (t) =>
                  t.familyId.equals(familyId) &
                  t.deletedAt.isNull() &
                  t.startsAt.isBiggerOrEqualValue(from) &
                  t.startsAt.isSmallerThanValue(until),
            ))
            .get();
    // Un plan con hora deja de estar «próximamente» una hora después de
    // empezar (no tienen hora de fin); los de todo el día, al acabar el día.
    final items = <CalendarItem>[
      for (final e in events)
        if (!planEnded(e, now)) CalendarItem(date: e.startsAt, title: e.title, event: e),
    ];
    final persons =
        await (db.select(db.persons).join([innerJoin(db.memberships, db.memberships.personId.equalsExp(db.persons.id))])
              ..where(
                db.memberships.familyId.equals(familyId) &
                    db.memberships.leftAt.isNull() &
                    db.persons.treeOnly.equals(false),
              ))
            .map((r) => r.readTable(db.persons))
            .get();
    final users = (await db.select(db.users).get()).map((u) => u.personId).toSet();
    for (final d in await _loadSpecialDates(familyId, viewerId)) {
      var next = DateTime(today.year, d.month, d.day);
      if (next.isBefore(today)) next = DateTime(today.year + 1, d.month, d.day);
      if (d.year != null && next.year < d.year!) continue;
      items.add(
        CalendarItem(date: next, title: d.title, special: d, turningAge: d.year == null ? null : next.year - d.year!),
      );
    }
    for (final p in persons) {
      final b = p.birthDate;
      if (b == null || !birthdayShown(p, hasAccount: users.contains(p.id))) continue;
      var next = DateTime(today.year, b.month, b.day);
      if (next.isBefore(today)) next = DateTime(today.year + 1, b.month, b.day);
      items.add(
        CalendarItem(
          date: next,
          title: 'Cumpleaños de ${p.nickname?.isNotEmpty == true ? p.nickname : p.name}',
          birthdayOf: p,
          turningAge: next.year - b.year,
        ),
      );
    }
    items.sort((a, b) => a.date.compareTo(b.date));
    return items;
  }

  Stream<EventDetail?> watchEvent(String eventId) =>
      _watch([db.events, db.attendances, db.eventDateOptions, db.eventDateVotes], () async {
        final e = await (db.select(db.events)..where((t) => t.id.equals(eventId))).getSingleOrNull();
        if (e == null || e.deletedAt != null) return null;
        final att = await (db.select(db.attendances)..where((t) => t.eventId.equals(eventId))).get();
        final choices = <DateChoice>[];
        if (e.dateOpen) {
          final options =
              await (db.select(db.eventDateOptions)
                    ..where((t) => t.eventId.equals(eventId))
                    ..orderBy([(t) => OrderingTerm.asc(t.startsAt)]))
                  .get();
          final votes = options.isEmpty
              ? const <EventDateVote>[]
              : await (db.select(
                  db.eventDateVotes,
                )..where((t) => t.optionId.isIn([for (final o in options) o.id]))).get();
          for (final o in options) {
            choices.add(
              DateChoice(o, {
                for (final v in votes)
                  if (v.optionId == o.id) v.personId,
              }),
            );
          }
        }
        return EventDetail(e, {for (final a in att) a.personId: a.response}, dateOptions: choices);
      });

  /// Plan con la fecha por decidir: se proponen varias y la familia vota.
  /// La fecha del plan es la primera propuesta hasta que se elija una.
  Future<String> createDatePoll(
    Session s, {
    required String title,
    String? location,
    String? notes,
    required List<DateTime> options,
    required bool allDay,
    Set<String>? invitees,
  }) async {
    final sorted = [...options]..sort();
    final id = newId();
    await db.transaction(() async {
      await db
          .into(db.events)
          .insert(
            EventsCompanion.insert(
              id: id,
              familyId: s.family.id,
              title: title,
              location: Value(location),
              notes: Value(notes),
              startsAt: sorted.first,
              allDay: Value(allDay),
              createdByMembershipId: s.membership.id,
              createdAt: DateTime.now(),
              invitees: Value(_inviteesJson(invitees)),
              dateOpen: const Value(true),
            ),
          );
      for (final d in sorted) {
        await db
            .into(db.eventDateOptions)
            .insert(EventDateOptionsCompanion.insert(id: newId(), eventId: id, startsAt: d, createdAt: DateTime.now()));
      }
    });
    return id;
  }

  /// Marca o desmarca una fecha posible (se pueden votar varias).
  Future<void> voteDate(String optionId, String personId, bool on) async {
    if (on) {
      await db
          .into(db.eventDateVotes)
          .insertOnConflictUpdate(
            EventDateVotesCompanion.insert(optionId: optionId, personId: personId, createdAt: DateTime.now()),
          );
    } else {
      await (db.delete(
        db.eventDateVotes,
      )..where((t) => t.optionId.equals(optionId) & t.personId.equals(personId))).go();
    }
  }

  /// Quien organiza elige la fecha: el plan pasa a tener fecha fija.
  Future<void> chooseDate(Session s, String eventId, String optionId) async {
    final o = await (db.select(db.eventDateOptions)..where((t) => t.id.equals(optionId))).getSingle();
    await (db.update(db.events)..where((t) => t.id.equals(eventId))).write(
      EventsCompanion(
        startsAt: Value(o.startsAt),
        dateOpen: const Value(false),
        updatedAt: Value(DateTime.now()),
        updatedByMembershipId: Value(s.membership.id),
      ),
    );
    await _audit(s.membership.id, 'elegir_fecha', eventId);
  }

  /// Lanza [PlanEndedException] si el plan ya ha terminado.
  Future<void> _ensureNotEnded(String eventId) async {
    final e = await (db.select(db.events)..where((t) => t.id.equals(eventId))).getSingleOrNull();
    if (e != null && planEnded(e)) throw const PlanEndedException();
  }

  Future<void> setAttendance(String eventId, String personId, String response) async {
    await _ensureNotEnded(eventId);
    await db
        .into(db.attendances)
        .insertOnConflictUpdate(
          AttendancesCompanion.insert(
            eventId: eventId,
            personId: personId,
            response: response,
            updatedAt: DateTime.now(),
          ),
        );
  }

  /// Deshacer una respuesta: vuelve a quedar «sin responder» (o a la de antes).
  Future<void> undoAttendance(String eventId, String personId, String? previous) async {
    await _ensureNotEnded(eventId);
    if (previous == null) {
      await (db.delete(db.attendances)..where((t) => t.eventId.equals(eventId) & t.personId.equals(personId))).go();
    } else {
      await setAttendance(eventId, personId, previous);
    }
  }

  // ---------------------------------------------------------------- Listas

  Stream<List<ListSummary>> watchLists(String familyId) => _watch([db.familyLists, db.listItems, db.persons], () async {
    final lists =
        await (db.select(db.familyLists)
              ..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .get();
    return [
      for (final l in lists)
        await () async {
          final items = await (db.select(
            db.listItems,
          )..where((t) => t.listId.equals(l.id) & t.deletedAt.isNull())).get();
          final owner = l.ownerPersonId == null
              ? null
              : await (db.select(db.persons)..where((t) => t.id.equals(l.ownerPersonId!))).getSingleOrNull();
          return ListSummary(l, owner, items.length, items.where((i) => i.done).length);
        }(),
    ];
  });

  Stream<ListDetail?> watchList(String listId) => _watch([db.familyLists, db.listItems, db.persons], () async {
    final l = await (db.select(db.familyLists)..where((t) => t.id.equals(listId))).getSingleOrNull();
    if (l == null || l.deletedAt != null) return null;
    final items =
        await (db.select(db.listItems)
              ..where((t) => t.listId.equals(listId) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.done), (t) => OrderingTerm.asc(t.position)]))
            .get();
    final owner = l.ownerPersonId == null
        ? null
        : await (db.select(db.persons)..where((t) => t.id.equals(l.ownerPersonId!))).getSingleOrNull();
    return ListDetail(l, owner, items);
  });

  Future<String> createList(
    Session s,
    String title, {
    String kind = 'normal',
    String? ownerPersonId,
    String? eventId,
  }) async {
    final id = newId();
    await db
        .into(db.familyLists)
        .insert(
          FamilyListsCompanion.insert(
            id: id,
            familyId: s.family.id,
            authorMembershipId: s.membership.id,
            title: title,
            kind: Value(kind),
            ownerPersonId: Value(ownerPersonId),
            eventId: Value(eventId),
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Future<void> renameList(String listId, String title) =>
      (db.update(db.familyLists)..where((t) => t.id.equals(listId))).write(FamilyListsCompanion(title: Value(title)));

  Future<void> deleteList(Session s, String listId) async {
    await (db.update(
      db.familyLists,
    )..where((t) => t.id.equals(listId))).write(FamilyListsCompanion(deletedAt: Value(DateTime.now())));
    await _audit(s.membership.id, 'borrar_lista', listId);
  }

  Future<void> restoreList(String listId) => (db.update(
    db.familyLists,
  )..where((t) => t.id.equals(listId))).write(const FamilyListsCompanion(deletedAt: Value(null)));

  Future<void> addItem(Session s, String listId, String body, {String? note}) async {
    final last =
        await (db.select(db.listItems)
              ..where((t) => t.listId.equals(listId))
              ..orderBy([(t) => OrderingTerm.desc(t.position)])
              ..limit(1))
            .getSingleOrNull();
    await db
        .into(db.listItems)
        .insert(
          ListItemsCompanion.insert(
            id: newId(),
            listId: listId,
            body: body,
            note: Value(note),
            position: (last?.position ?? -1) + 1,
            createdByMembershipId: s.membership.id,
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<void> updateItem(ListItem item) => db.update(db.listItems).replace(item);

  Future<void> deleteItem(String itemId) => (db.update(
    db.listItems,
  )..where((t) => t.id.equals(itemId))).write(ListItemsCompanion(deletedAt: Value(DateTime.now())));

  Future<void> restoreItem(String itemId) => (db.update(
    db.listItems,
  )..where((t) => t.id.equals(itemId))).write(const ListItemsCompanion(deletedAt: Value(null)));

  /// Borra de una vez lo ya hecho (p. ej. tras volver de la compra).
  Future<void> clearDone(String listId) =>
      (db.update(db.listItems)..where((t) => t.listId.equals(listId) & t.done.equals(true) & t.deletedAt.isNull()))
          .write(ListItemsCompanion(deletedAt: Value(DateTime.now())));

  // --------------------------------------------------------------- Cápsulas

  Future<void> saveCapsule(
    Session s, {
    String? id,
    required String title,
    required String message,
    required DateTime opensAt,
    required List<MediaFile> media,
    required Set<String> recipientIds,
  }) async {
    final capsuleId = id ?? newId();
    await db.transaction(() async {
      await db
          .into(db.capsules)
          .insertOnConflictUpdate(
            CapsulesCompanion.insert(
              id: capsuleId,
              familyId: s.family.id,
              authorMembershipId: s.membership.id,
              title: title,
              message: Value(message),
              opensAt: opensAt,
              createdAt: DateTime.now(),
            ),
          );
      await (db.delete(db.capsuleRecipients)..where((t) => t.capsuleId.equals(capsuleId))).go();
      for (final p in recipientIds) {
        await db
            .into(db.capsuleRecipients)
            .insert(CapsuleRecipientsCompanion.insert(capsuleId: capsuleId, personId: p));
      }
      await (db.delete(db.capsuleMedia)..where((t) => t.capsuleId.equals(capsuleId))).go();
      for (final (i, m) in media.indexed) {
        await db
            .into(db.capsuleMedia)
            .insert(CapsuleMediaCompanion.insert(capsuleId: capsuleId, mediaId: m.id, position: i));
      }
    });
  }

  /// Cancelar una cápsula antes de que se abra.
  Future<void> cancelCapsule(Session s, String capsuleId) async {
    await (db.update(
      db.capsules,
    )..where((t) => t.id.equals(capsuleId))).write(CapsulesCompanion(deletedAt: Value(DateTime.now())));
    await _audit(s.membership.id, 'cancelar_capsula', capsuleId);
  }

  Stream<List<CapsuleView>> watchCapsules(Session s) =>
      _watch([db.capsules, db.capsuleRecipients, db.capsuleMedia, db.mediaFiles, db.persons], () => _loadCapsules(s));

  Stream<CapsuleView?> watchCapsule(Session s, String id) =>
      watchCapsules(s).map((all) => all.where((c) => c.capsule.id == id).firstOrNull);

  Future<List<CapsuleView>> _loadCapsules(Session s) async {
    final rows =
        await (db.select(db.capsules)
              ..where((t) => t.familyId.equals(s.family.id) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.opensAt)]))
            .get();
    return [
      for (final c in rows)
        CapsuleView(
          capsule: c,
          author: await _personOfMembership(c.authorMembershipId),
          recipients: await (db.select(db.capsuleRecipients).join([
            innerJoin(db.persons, db.persons.id.equalsExp(db.capsuleRecipients.personId)),
          ])..where(db.capsuleRecipients.capsuleId.equals(c.id))).map((r) => r.readTable(db.persons)).get(),
          media:
              await (db.select(db.capsuleMedia).join([
                      innerJoin(db.mediaFiles, db.mediaFiles.id.equalsExp(db.capsuleMedia.mediaId)),
                    ])
                    ..where(db.capsuleMedia.capsuleId.equals(c.id))
                    ..orderBy([OrderingTerm.asc(db.capsuleMedia.position)]))
                  .map((r) => r.readTable(db.mediaFiles))
                  .get(),
          isMine: c.authorMembershipId == s.membership.id,
          myPersonId: s.person.id,
        ),
    ];
  }

  // ------------------------------------------------- Pregunta de la semana

  /// Lunes a las 00:00 de la semana de [d].
  static DateTime weekStartOf(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  static String _weekKey(DateTime monday) =>
      '${monday.year}-${monday.month.toString().padLeft(2, '0')}-${monday.day.toString().padLeft(2, '0')}';

  /// La primera pregunta de esta semana (la de siempre).
  Stream<QuestionView?> watchCurrentQuestion(Session s) =>
      watchCurrentQuestions(s).map((l) => l.isEmpty ? null : l.first);

  /// Las preguntas de esta semana: tantas como haya elegido la familia y,
  /// además, las que se hayan pedido de más («Otra pregunta»). Las que
  /// faltan se crean con la propuesta más antigua de la familia o, si no
  /// hay, con una del banco que aún no haya salido. El id depende de la
  /// semana, así dos dispositivos no crean dos preguntas.
  Stream<List<QuestionView>> watchCurrentQuestions(Session s) =>
      _watch([db.weeklyQuestions, db.questionAnswers, db.persons, db.families], () async {
        final monday = weekStartOf(DateTime.now());
        final family = await (db.select(db.families)..where((t) => t.id.equals(s.family.id))).getSingleOrNull();
        final count = (family?.questionsPerWeek ?? 1).clamp(1, 3);
        final base = '${s.family.id}-semana-${_weekKey(monday)}';
        for (var i = 0; i < count; i++) {
          final id = i == 0 ? base : '$base-$i';
          final exists = await (db.select(db.weeklyQuestions)..where((t) => t.id.equals(id))).getSingleOrNull();
          if (exists == null) await _newQuestion(s, id, monday, slot: i);
        }
        final rows =
            await (db.select(db.weeklyQuestions)
                  ..where((t) => t.familyId.equals(s.family.id) & t.weekStart.equals(monday) & t.deletedAt.isNull())
                  ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
                .get();
        // Las de la semana en su orden; las pedidas de más, detrás.
        int rank(WeeklyQuestion q) {
          if (q.id == base) return 0;
          final m = RegExp(r'-semana-[\d-]+-(\d)$').firstMatch(q.id);
          return m != null && q.id.startsWith(base) ? int.parse(m.group(1)!) : 10;
        }

        rows.sort((a, b) {
          final r = rank(a).compareTo(rank(b));
          return r != 0 ? r : a.createdAt.compareTo(b.createdAt);
        });
        return [
          for (final q in rows)
            if (rank(q) < count || rank(q) == 10) await _questionView(q, s),
        ];
      });

  /// Crea una pregunta de esta semana: la propuesta más antigua de la
  /// familia (que se gasta) o una del banco que no haya salido aún.
  Future<void> _newQuestion(Session s, String id, DateTime monday, {int slot = 0}) async {
    final proposal =
        await (db.select(db.weeklyQuestions)
              ..where((t) => t.familyId.equals(s.family.id) & t.weekStart.isNull() & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    var body = proposal?.body;
    if (body == null) {
      final used = (await (db.select(
        db.weeklyQuestions,
      )..where((t) => t.familyId.equals(s.family.id))).get()).map((q) => q.body).toSet();
      final weekNumber = monday.difference(DateTime(2024, 1, 1)).inDays ~/ 7;
      final start = weekNumber * 3 + slot;
      body = questionBank[start % questionBank.length];
      for (var k = 0; k < questionBank.length; k++) {
        final candidate = questionBank[(start + k) % questionBank.length];
        if (!used.contains(candidate)) {
          body = candidate;
          break;
        }
      }
    }
    await db
        .into(db.weeklyQuestions)
        .insertOnConflictUpdate(
          WeeklyQuestionsCompanion.insert(
            id: id,
            familyId: s.family.id,
            body: body!,
            weekStart: Value(monday),
            proposedByMembershipId: Value(proposal?.proposedByMembershipId),
            createdAt: DateTime.now(),
          ),
        );
    if (proposal != null) {
      await (db.update(
        db.weeklyQuestions,
      )..where((t) => t.id.equals(proposal.id))).write(WeeklyQuestionsCompanion(deletedAt: Value(DateTime.now())));
    }
  }

  /// «Otra pregunta»: saca ya la siguiente (propuesta o del banco) para
  /// esta semana. Devuelve su id.
  Future<String> askAnotherQuestion(Session s) async {
    final id = newId();
    await _newQuestion(s, id, weekStartOf(DateTime.now()), slot: 7);
    return id;
  }

  /// Cuántas preguntas salen cada semana (de 1 a 3), para toda la familia.
  Future<void> setQuestionsPerWeek(Session s, int n) => (db.update(
    db.families,
  )..where((t) => t.id.equals(s.family.id))).write(FamiliesCompanion(questionsPerWeek: Value(n.clamp(1, 3))));

  Stream<QuestionView?> watchQuestion(Session s, String id) =>
      _watch([db.weeklyQuestions, db.questionAnswers, db.persons], () async {
        final q = await (db.select(db.weeklyQuestions)..where((t) => t.id.equals(id))).getSingleOrNull();
        return q == null ? null : _questionView(q, s);
      });

  /// Preguntas de semanas anteriores, de la más reciente a la más antigua.
  Stream<List<QuestionView>> watchPastQuestions(Session s) => _watch(
    [db.weeklyQuestions, db.questionAnswers, db.persons],
    () async {
      final monday = weekStartOf(DateTime.now());
      final rows =
          await (db.select(db.weeklyQuestions)
                ..where(
                  (t) =>
                      t.familyId.equals(s.family.id) & t.weekStart.isNotNull() & t.weekStart.isSmallerThanValue(monday),
                )
                ..orderBy([(t) => OrderingTerm.desc(t.weekStart)]))
              .get();
      return [for (final q in rows) await _questionView(q, s)];
    },
  );

  Future<QuestionView> _questionView(WeeklyQuestion q, Session s) async {
    final answers =
        await (db.select(db.questionAnswers)
              ..where((t) => t.questionId.equals(q.id) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();
    return QuestionView(
      q,
      [for (final a in answers) (a, await _personOfMembership(a.authorMembershipId))],
      proposer: q.proposedByMembershipId == null ? null : await _personOfMembership(q.proposedByMembershipId!),
      answeredByMe: answers.any((a) => a.authorMembershipId == s.membership.id),
    );
  }

  /// Responder, con texto, con una foto o con las dos cosas.
  Future<void> answerQuestion(Session s, String questionId, String body, {XFile? photo}) async {
    String? mediaId;
    if (photo != null) mediaId = (await importPhotos(s, [photo])).media.firstOrNull?.id;
    await db
        .into(db.questionAnswers)
        .insert(
          QuestionAnswersCompanion.insert(
            id: newId(),
            questionId: questionId,
            authorMembershipId: s.membership.id,
            body: body,
            createdAt: DateTime.now(),
            mediaId: Value(mediaId),
          ),
        );
  }

  Future<void> deleteAnswer(String answerId) => (db.update(
    db.questionAnswers,
  )..where((t) => t.id.equals(answerId))).write(QuestionAnswersCompanion(deletedAt: Value(DateTime.now())));

  /// Proponer una pregunta para una próxima semana.
  Future<void> proposeQuestion(Session s, String body) => db
      .into(db.weeklyQuestions)
      .insert(
        WeeklyQuestionsCompanion.insert(
          id: newId(),
          familyId: s.family.id,
          body: body,
          proposedByMembershipId: Value(s.membership.id),
          createdAt: DateTime.now(),
        ),
      );

  Stream<int> watchProposalCount(String familyId) => _watch([db.weeklyQuestions], () async {
    final rows = await (db.select(
      db.weeklyQuestions,
    )..where((t) => t.familyId.equals(familyId) & t.weekStart.isNull() & t.deletedAt.isNull())).get();
    return rows.length;
  });

  // -------------------------------------------------------- Amigo invisible

  Future<String> createSanta(
    Session s, {
    required String title,
    String? budget,
    DateTime? exchangeDate,
    String? eventId,
  }) async {
    final id = newId();
    await db
        .into(db.secretSantas)
        .insert(
          SecretSantasCompanion.insert(
            id: id,
            familyId: s.family.id,
            title: title,
            budget: Value(budget),
            exchangeDate: Value(exchangeDate),
            eventId: Value(eventId),
            createdByMembershipId: s.membership.id,
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Stream<List<SantaView>> watchSantas(Session s) =>
      _watch([db.secretSantas, db.santaParticipants, db.santaExclusions, db.santaAssignments, db.persons], () async {
        final rows =
            await (db.select(db.secretSantas)
                  ..where((t) => t.familyId.equals(s.family.id) & t.deletedAt.isNull())
                  ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
                .get();
        return [for (final d in rows) await _santaView(d, s)];
      });

  Stream<SantaView?> watchSanta(Session s, String id) =>
      watchSantas(s).map((all) => all.where((d) => d.draw.id == id).firstOrNull);

  Future<SantaView> _santaView(SecretSanta d, Session s) async {
    final participants = await (db.select(db.santaParticipants).join([
      innerJoin(db.persons, db.persons.id.equalsExp(db.santaParticipants.personId)),
    ])..where(db.santaParticipants.drawId.equals(d.id))).map((r) => r.readTable(db.persons)).get();
    final exclusions = await (db.select(db.santaExclusions)..where((t) => t.drawId.equals(d.id))).get();
    final assignments = await (db.select(db.santaAssignments)..where((t) => t.drawId.equals(d.id))).get();
    return SantaView(
      draw: d,
      participants: participants,
      exclusions: {for (final e in exclusions) (e.personA, e.personB)},
      assignments: {for (final a in assignments) a.giverPersonId: a.receiverPersonId},
    );
  }

  Future<void> setSantaParticipant(String drawId, String personId, bool included) async {
    if (included) {
      await db
          .into(db.santaParticipants)
          .insertOnConflictUpdate(SantaParticipantsCompanion.insert(drawId: drawId, personId: personId));
    } else {
      await (db.delete(db.santaParticipants)..where((t) => t.drawId.equals(drawId) & t.personId.equals(personId))).go();
    }
  }

  Future<void> addSantaExclusion(String drawId, String a, String b) => db
      .into(db.santaExclusions)
      .insertOnConflictUpdate(SantaExclusionsCompanion.insert(drawId: drawId, personA: a, personB: b));

  Future<void> removeSantaExclusion(String drawId, String a, String b) =>
      (db.delete(db.santaExclusions)..where(
            (t) =>
                t.drawId.equals(drawId) &
                ((t.personA.equals(a) & t.personB.equals(b)) | (t.personA.equals(b) & t.personB.equals(a))),
          ))
          .go();

  /// Hace el sorteo (o lo repite). Devuelve false si es imposible con las
  /// exclusiones puestas.
  Future<bool> runSantaDraw(Session s, String drawId) async {
    final view = await _santaView(await (db.select(db.secretSantas)..where((t) => t.id.equals(drawId))).getSingle(), s);
    final result = drawSecretSanta([for (final p in view.participants) p.id], exclusions: view.exclusions);
    if (result == null) return false;
    await db.transaction(() async {
      await (db.delete(db.santaAssignments)..where((t) => t.drawId.equals(drawId))).go();
      for (final e in result.entries) {
        await db
            .into(db.santaAssignments)
            .insert(SantaAssignmentsCompanion.insert(drawId: drawId, giverPersonId: e.key, receiverPersonId: e.value));
      }
      await (db.update(
        db.secretSantas,
      )..where((t) => t.id.equals(drawId))).write(SecretSantasCompanion(drawnAt: Value(DateTime.now())));
    });
    await _audit(s.membership.id, 'sorteo_amigo_invisible', drawId);
    return true;
  }

  Future<void> deleteSanta(Session s, String drawId) async {
    await (db.update(
      db.secretSantas,
    )..where((t) => t.id.equals(drawId))).write(SecretSantasCompanion(deletedAt: Value(DateTime.now())));
    await _audit(s.membership.id, 'borrar_amigo_invisible', drawId);
  }

  // ------------------------------------------------- Historias habladas

  Stream<List<StoryView>> watchStories(String familyId, {String? narratorId}) =>
      _watch([db.voiceStories, db.persons, db.memberships], () async {
        final q = db.select(db.voiceStories)
          ..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
        if (narratorId != null) q.where((t) => t.narratorPersonId.equals(narratorId));
        final rows = await q.get();
        return [
          for (final st in rows)
            StoryView(
              st,
              await (db.select(db.persons)..where((t) => t.id.equals(st.narratorPersonId))).getSingle(),
              await _personOfMembership(st.recordedByMembershipId),
            ),
        ];
      });

  Future<void> saveStory(
    Session s, {
    required String narratorId,
    required String prompt,
    required String recordedPath,
    required int durationSeconds,
  }) async {
    final (hash, path) = await files.storeAudio(recordedPath);
    await db
        .into(db.voiceStories)
        .insert(
          VoiceStoriesCompanion.insert(
            id: newId(),
            familyId: s.family.id,
            narratorPersonId: narratorId,
            recordedByMembershipId: s.membership.id,
            prompt: prompt,
            sha256: hash,
            audioPath: path,
            durationSeconds: durationSeconds,
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<void> deleteStory(Session s, String id) async {
    await (db.update(
      db.voiceStories,
    )..where((t) => t.id.equals(id))).write(VoiceStoriesCompanion(deletedAt: Value(DateTime.now())));
    await _audit(s.membership.id, 'borrar_historia', id);
  }

  Future<void> restoreStory(String id) => (db.update(
    db.voiceStories,
  )..where((t) => t.id.equals(id))).write(const VoiceStoriesCompanion(deletedAt: Value(null)));

  // -------------------------------------------------- Árbol genealógico

  /// Todas las personas de la familia (también las solo del árbol) y sus
  /// parentescos.
  Stream<TreeData> watchTree(String familyId) => _watch([db.persons, db.memberships, db.relationships], () async {
    final persons =
        await (db.select(db.persons).join([innerJoin(db.memberships, db.memberships.personId.equalsExp(db.persons.id))])
              ..where(db.memberships.familyId.equals(familyId) & db.memberships.leftAt.isNull()))
            .map((r) => r.readTable(db.persons))
            .get();
    final rels = await (db.select(
      db.relationships,
    )..where((t) => t.familyId.equals(familyId) & t.deletedAt.isNull())).get();
    return TreeData({for (final p in persons) p.id: p}, rels);
  });

  /// Crea una persona que solo está en el árbol (o también en la familia
  /// de la app si [treeOnly] es false). Devuelve su id.
  Future<String> addTreePerson(
    Session s, {
    required String name,
    DateTime? birthDate,
    bool deceased = false,
    bool treeOnly = true,
    String? givenName,
    String? gender,
  }) async {
    final now = DateTime.now();
    final id = newId();
    await db
        .into(db.persons)
        .insert(
          PersonsCompanion.insert(
            id: id,
            name: name,
            givenName: Value(givenName),
            gender: Value(gender),
            birthDate: Value(birthDate),
            deceased: Value(deceased),
            treeOnly: Value(treeOnly),
            createdByMembershipId: Value(s.membership.id),
            createdAt: now,
          ),
        );
    await db
        .into(db.memberships)
        .insert(
          MembershipsCompanion.insert(id: newId(), personId: id, familyId: s.family.id, role: 'member', joinedAt: now),
        );
    return id;
  }

  /// Hermanos: si ya se conocen los padres de [personId], el hermano pasa a
  /// ser hijo de esos mismos padres; si no, se guarda como «hermanos»
  /// directamente (cuando luego se añadan los padres, se pueden enlazar).
  Future<void> addSibling(Session s, TreeData tree, String personId, String siblingId) async {
    final parents = tree.parentsOf(personId);
    if (parents.isEmpty) {
      await addRelationship(s, personId, siblingId, 'sibling');
      return;
    }
    for (final p in parents) {
      await addRelationship(s, p.id, siblingId, 'parent');
    }
  }

  /// [kind]: 'parent' = [a] es padre o madre de [b]; 'partner' = pareja;
  /// 'sibling' = hermanos (sin padres conocidos).
  Future<void> addRelationship(Session s, String a, String b, String kind) async {
    if (a == b) return;
    final existing =
        await (db.select(db.relationships)..where(
              (t) =>
                  t.familyId.equals(s.family.id) &
                  t.deletedAt.isNull() &
                  t.kind.equals(kind) &
                  ((t.personA.equals(a) & t.personB.equals(b)) |
                      (kind != 'parent' ? (t.personA.equals(b) & t.personB.equals(a)) : const Constant(false))),
            ))
            .get();
    if (existing.isNotEmpty) return;
    await db
        .into(db.relationships)
        .insert(
          RelationshipsCompanion.insert(
            id: newId(),
            familyId: s.family.id,
            personA: a,
            personB: b,
            kind: kind,
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<void> removeRelationship(String id) => (db.update(
    db.relationships,
  )..where((t) => t.id.equals(id))).write(RelationshipsCompanion(deletedAt: Value(DateTime.now())));

  // ------------------------------------------------- «Soy yo» y unir fichas

  /// Peticiones «Soy yo» sin decidir de la familia.
  Stream<List<PersonClaim>> watchPendingClaims(String familyId) => _watch(
    [db.personClaims],
    () =>
        (db.select(db.personClaims)
              ..where((t) => t.familyId.equals(familyId) & t.status.equals('pendiente'))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get(),
  );

  /// Quien entra en la app dice que una ficha del árbol (p. ej. importada
  /// de Gramps) es la suya. Si es admin se unen al momento; si no, queda
  /// pendiente hasta que un admin lo apruebe. Devuelve si ya se han unido.
  Future<bool> claimPerson(Session s, String personId) async {
    if (personId == s.person.id) return false;
    if (s.isAdmin) {
      await mergePersons(s, keepId: s.person.id, goneId: personId);
      return true;
    }
    final already =
        await (db.select(db.personClaims)..where(
              (t) => t.personId.equals(personId) & t.claimantId.equals(s.person.id) & t.status.equals('pendiente'),
            ))
            .get();
    if (already.isEmpty) {
      await db
          .into(db.personClaims)
          .insert(
            PersonClaimsCompanion.insert(
              id: newId(),
              familyId: s.family.id,
              personId: personId,
              claimantId: s.person.id,
              createdAt: DateTime.now(),
              status: 'pendiente',
            ),
          );
    }
    return false;
  }

  /// Quien decide sobre una ficha: quien la creó o, si no se sabe (fichas
  /// antiguas o importadas) o ya no está, un admin. Las fichas con cuenta
  /// son de su dueño.
  Future<bool> canDecidePerson(Session s, String personId) async {
    if (s.isAdmin) return true;
    final p = await (db.select(db.persons)..where((t) => t.id.equals(personId))).getSingleOrNull();
    return p != null && p.createdByMembershipId == s.membership.id;
  }

  /// Un admin, o quien creó la ficha, aprueba o rechaza un «Soy yo».
  Future<void> decideClaim(Session s, PersonClaim c, {required bool approve}) async {
    if (!await canDecidePerson(s, c.personId)) return;
    if (approve) await mergePersons(s, keepId: c.claimantId, goneId: c.personId, authorized: true);
    await (db.update(db.personClaims)..where((t) => t.id.equals(c.id))).write(
      PersonClaimsCompanion(
        status: Value(approve ? 'aprobada' : 'rechazada'),
        decidedAt: Value(DateTime.now()),
        decidedByMembershipId: Value(s.membership.id),
      ),
    );
  }

  /// Une dos fichas que son la misma persona sin perder nada: [goneId]
  /// pasa todo a [keepId] (parentescos, historia, etiquetas, fotos en las
  /// que sale…) y le completa los datos que le falten; después sale del
  /// árbol. Lo que [keepId] ya tenía no se cambia.
  Future<void> mergePersons(
    Session s, {
    required String keepId,
    required String goneId,
    bool authorized = false,
  }) async {
    if (!(s.isAdmin || authorized) || keepId == goneId) return;
    final keep = await (db.select(db.persons)..where((t) => t.id.equals(keepId))).getSingleOrNull();
    final gone = await (db.select(db.persons)..where((t) => t.id.equals(goneId))).getSingleOrNull();
    if (keep == null || gone == null) return;
    Future<Membership?> membershipOf(String id) => (db.select(
      db.memberships,
    )..where((t) => t.personId.equals(id) & t.familyId.equals(s.family.id) & t.leftAt.isNull())).getSingleOrNull();
    final keepM = await membershipOf(keepId);
    final goneM = await membershipOf(goneId);
    // Solo se une una ficha sin cuenta: a quien ya usa la app no se le
    // quita la suya.
    final goneUser = await (db.select(db.users)..where((t) => t.personId.equals(goneId))).getSingleOrNull();
    if (goneUser != null) return;
    String? both(String? a, String? b) => (a ?? '').isEmpty
        ? b
        : (b ?? '').isEmpty || a!.contains(b!)
        ? a
        : '$a\n\n$b';

    await db.transaction(() async {
      await (db.update(db.persons)..where((t) => t.id.equals(keepId))).write(
        PersonsCompanion(
          nickname: keep.nickname == null && gone.nickname != null ? Value(gone.nickname) : const Value.absent(),
          birthDate: keep.birthDate == null && gone.birthDate != null ? Value(gone.birthDate) : const Value.absent(),
          photoPath: keep.photoPath == null && gone.photoPath != null ? Value(gone.photoPath) : const Value.absent(),
          gender: keep.gender == null && gone.gender != null ? Value(gone.gender) : const Value.absent(),
          notes: both(keep.notes, gone.notes) != keep.notes
              ? Value(both(keep.notes, gone.notes))
              : const Value.absent(),
          grampsRef: keep.grampsRef == null && gone.grampsRef != null ? Value(gone.grampsRef) : const Value.absent(),
          // Si cualquiera de las dos estaba en la familia de la app (no solo
          // en el árbol), la que queda también lo está.
          treeOnly: keep.treeOnly && !gone.treeOnly ? const Value(false) : const Value.absent(),
          showBirthday: keep.showBirthday == null && gone.showBirthday != null
              ? Value(gone.showBirthday)
              : const Value.absent(),
        ),
      );
      if (keepM == null && goneM != null) {
        await db
            .into(db.memberships)
            .insert(
              MembershipsCompanion.insert(
                id: newId(),
                personId: keepId,
                familyId: s.family.id,
                role: goneM.role,
                joinedAt: goneM.joinedAt,
              ),
            );
      }
      if (keep.grampsRef == null && gone.grampsRef != null) {
        await (db.update(
          db.persons,
        )..where((t) => t.id.equals(goneId))).write(const PersonsCompanion(grampsRef: Value(null)));
      }

      // Todo lo que apuntaba a la ficha que se va pasa a la que queda.
      // Columnas de persona: person_id, *_person_id, person_a/b,
      // guardian_id y ward_id; de membresía: membership_id y
      // *_membership_id. Si choca con algo que ya tenía (p. ej. la misma
      // etiqueta en la misma foto), se queda lo suyo.
      const personCols = {'person_a', 'person_b', 'guardian_id', 'ward_id', 'claimant_id'};
      for (final t in db.allTables) {
        final table = t.actualTableName;
        if (table == 'persons' || table == 'memberships' || table == 'users' || table == 'person_claims') continue;
        for (final c in t.$columns) {
          final col = c.name;
          final isPerson = col == 'person_id' || col.endsWith('_person_id') || personCols.contains(col);
          final isMembership = col == 'membership_id' || col.endsWith('_membership_id');
          if (isPerson) {
            await db.customUpdate(
              'UPDATE OR IGNORE $table SET $col = ? WHERE $col = ?',
              variables: [Variable(keepId), Variable(goneId)],
              updates: {t},
            );
          } else if (isMembership && keepM != null && goneM != null) {
            await db.customUpdate(
              'UPDATE OR IGNORE $table SET $col = ? WHERE $col = ?',
              variables: [Variable(keepM.id), Variable(goneM.id)],
              updates: {t},
            );
          }
        }
      }

      // Parentescos repetidos o consigo mismo tras unir: se quitan.
      final rels =
          await (db.select(db.relationships)
                ..where(
                  (t) =>
                      t.familyId.equals(s.family.id) &
                      t.deletedAt.isNull() &
                      (t.personA.equals(keepId) | t.personB.equals(keepId)),
                )
                ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
              .get();
      final seen = <String>{};
      for (final r in rels) {
        final pair = r.kind == 'parent' ? '${r.personA}>${r.personB}' : ([r.personA, r.personB]..sort()).join('-');
        if (r.personA == r.personB || !seen.add('${r.kind}:$pair')) {
          await removeRelationship(r.id);
        }
      }

      // Sale del árbol y de la familia (la fila se conserva).
      if (goneM != null) {
        await (db.update(
          db.memberships,
        )..where((t) => t.id.equals(goneM.id))).write(MembershipsCompanion(leftAt: Value(DateTime.now())));
      }
      // Otras peticiones sobre la misma ficha quedan resueltas.
      await (db.update(db.personClaims)..where((t) => t.personId.equals(goneId) & t.status.equals('pendiente'))).write(
        PersonClaimsCompanion(
          status: const Value('aprobada'),
          decidedAt: Value(DateTime.now()),
          decidedByMembershipId: Value(s.membership.id),
        ),
      );
    });
    await _audit(s.membership.id, 'unir_fichas', '$goneId>$keepId');
  }

  /// Un admin quita a alguien de la familia de la app. Lo que publicó se
  /// conserva (con su nombre). Si está enlazado en el árbol, sigue en el
  /// árbol como persona sin cuenta; si no, desaparece de la familia.
  Future<void> removeFromFamily(Session s, PersonView pv) async {
    if (!s.isAdmin || pv.person.id == s.person.id) return;
    final now = DateTime.now();
    final personId = pv.person.id;
    await db.transaction(() async {
      final inTree =
          await (db.select(db.relationships)..where(
                (t) =>
                    t.familyId.equals(s.family.id) &
                    t.deletedAt.isNull() &
                    (t.personA.equals(personId) | t.personB.equals(personId)),
              ))
              .get();
      if (inTree.isNotEmpty) {
        await (db.update(
          db.persons,
        )..where((t) => t.id.equals(personId))).write(const PersonsCompanion(treeOnly: Value(true)));
        if (pv.membership.role != 'member') {
          await RoleGuard(sync).grant(
            id: newId(),
            familyId: s.family.id,
            signerMembershipId: s.membership.id,
            membershipId: pv.membership.id,
            role: 'member',
          );
        }
        await (db.update(
          db.memberships,
        )..where((t) => t.id.equals(pv.membership.id))).write(const MembershipsCompanion(role: Value('member')));
      } else {
        await (db.update(
          db.memberships,
        )..where((t) => t.id.equals(pv.membership.id))).write(MembershipsCompanion(leftAt: Value(now)));
      }
      await (db.delete(db.users)..where((t) => t.personId.equals(personId))).go();
      await (db.update(
        db.chatMembers,
      )..where((t) => t.personId.equals(personId) & t.leftAt.isNull())).write(ChatMembersCompanion(leftAt: Value(now)));
    });
    await _audit(s.membership.id, 'quitar_de_la_familia', personId);
  }

  Future<void> setTreeOnly(String personId, bool treeOnly) =>
      (db.update(db.persons)..where((t) => t.id.equals(personId))).write(PersonsCompanion(treeOnly: Value(treeOnly)));

  /// Importa un archivo GEDCOM. Reutiliza a quien ya está en la familia
  /// (mismo nombre completo) y crea al resto solo en el árbol.
  /// Importa un árbol de Gramps sin quitar nada: a quien ya está se le
  /// completan los datos que le falten (nunca se cambia lo que hay), los
  /// demás se añaden al árbol y los parentescos se suman a los existentes.
  ///
  /// Para reconocer a alguien: primero su identificador de Gramps (si ya se
  /// importó antes); si no, el nombre (completo, o el de la app contenido en
  /// el de Gramps: «Ana Robles» en «Ana Robles Prieto») con una fecha de
  /// nacimiento compatible, y solo si hay un único candidato.
  Future<GrampsImportResult> importGramps(Session s, GrampsTree g) async {
    final tree = await watchTree(s.family.id).first;
    final persons = {
      for (final p in await (db.select(db.persons)..where((t) => t.id.isIn(tree.persons.keys))).get()) p.id: p,
    };
    List<String> tokens(String x) =>
        _plain(x).split(' ').where((t) => t.isNotEmpty && t != 'de' && t != 'del' && t != 'la' && t != 'y').toList();
    final fileNameCount = <String, int>{};
    for (final gp in g.persons.values) {
      fileNameCount.update(_plain(gp.name), (v) => v + 1, ifAbsent: () => 1);
    }
    final idOf = <String, String>{};
    final taken = <String>{};
    final byRef = {
      for (final p in persons.values)
        if (p.grampsRef != null) p.grampsRef!: p.id,
    };
    var created = 0, enriched = 0, matched = 0, links = 0, facts = 0;

    bool compatible(Person p, GrampsPerson gp, {required bool strict}) {
      final a = p.birthDate, b = gp.birth;
      if (a != null && b != null) return a.year == b.year && a.month == b.month && a.day == b.day;
      return !strict;
    }

    String? findExisting(GrampsPerson gp) {
      final ref = byRef[gp.handle];
      if (ref != null && !taken.contains(ref)) return ref;
      final want = tokens(gp.name);
      if (want.isEmpty) return null;
      final repeatedInFile = (fileNameCount[_plain(gp.name)] ?? 0) > 1;
      final candidates = <Person>[];
      for (final p in persons.values) {
        if (taken.contains(p.id) || (p.grampsRef != null && p.grampsRef != gp.handle)) continue;
        final have = tokens(p.name);
        final nick = p.nickname == null ? const <String>[] : tokens(p.nickname!);
        bool fits(List<String> mine) => mine.length >= 2 && mine.first == want.first && mine.every(want.contains);
        if (!(fits(have) || fits(nick))) continue;
        if (compatible(p, gp, strict: repeatedInFile)) candidates.add(p);
      }
      if (candidates.length != 1) return null;
      // Si el nombre de la app es corto y en el archivo hay otro con quien
      // también encaja, mejor no arriesgarse.
      final c = candidates.single;
      final others = g.persons.values.where(
        (o) => o != gp && tokens(c.name).every(tokens(o.name).contains) && tokens(o.name).first == tokens(c.name).first,
      );
      if (others.isNotEmpty && !compatible(c, gp, strict: true)) return null;
      return c.id;
    }

    await db.transaction(() async {
      for (final gp in g.persons.values) {
        if (gp.name.isEmpty) continue;
        final existing = findExisting(gp);
        if (existing != null) {
          taken.add(existing);
          idOf[gp.handle] = existing;
          matched++;
          final p = persons[existing]!;
          final update = PersonsCompanion(
            birthDate: p.birthDate == null && gp.birth != null ? Value(gp.birth) : const Value.absent(),
            deceased: !p.deceased && gp.deceased ? const Value(true) : const Value.absent(),
            gender: p.gender == null && gp.gender != null ? Value(gp.gender) : const Value.absent(),
            notes: (p.notes ?? '').isEmpty && gp.notes.isNotEmpty ? Value(gp.notes.join('\n\n')) : const Value.absent(),
            grampsRef: p.grampsRef == null ? Value(gp.handle) : const Value.absent(),
          );
          if (update.toColumns(false).isNotEmpty) {
            await (db.update(db.persons)..where((t) => t.id.equals(existing))).write(update);
            if (update.toColumns(false).keys.any((k) => k != 'gramps_ref')) enriched++;
          }
        } else {
          final id = await addTreePerson(s, name: gp.name, birthDate: gp.birth, deceased: gp.deceased);
          await (db.update(db.persons)..where((t) => t.id.equals(id))).write(
            PersonsCompanion(
              gender: Value(gp.gender),
              notes: Value(gp.notes.isEmpty ? null : gp.notes.join('\n\n')),
              grampsRef: Value(gp.handle),
            ),
          );
          idOf[gp.handle] = id;
          taken.add(id);
          created++;
        }
      }

      // Hechos: cada uno con un id fijo, así reimportar no los duplica.
      final now = DateTime.now();
      Future<void> addFact(String personId, String key, GrampsFact f, {String? withId}) async {
        final factId = 'gramps:$key:$personId';
        // Ya está (también si su ficha se unió a otra y el id dice la vieja).
        final dup =
            await (db.select(db.personFacts)
                  ..where((t) => t.id.equals(factId) | (t.id.like('gramps:$key:%') & t.personId.equals(personId)))
                  ..limit(1))
                .getSingleOrNull();
        if (dup != null) return;
        await db
            .into(db.personFacts)
            .insert(
              PersonFactsCompanion.insert(
                id: factId,
                personId: personId,
                kind: f.kind,
                dateText: Value(f.dateText),
                sortDate: Value(f.sortDate),
                place: Value(f.place),
                description: Value(f.description),
                withPersonId: Value(withId),
                createdAt: now,
              ),
            );
        facts++;
      }

      for (final gp in g.persons.values) {
        final id = idOf[gp.handle];
        if (id == null) continue;
        for (final (i, f) in gp.facts.indexed) {
          await addFact(id, '${gp.handle}:$i', f);
        }
      }
      for (final fam in g.families) {
        final parents = [fam.father, fam.mother].map((h) => idOf[h]).whereType<String>().toList();
        if (parents.length == 2) {
          await addRelationship(s, parents[0], parents[1], 'partner');
          links++;
          for (final (i, f) in fam.facts.indexed) {
            await addFact(parents[0], '${fam.handle}:$i', f, withId: parents[1]);
            await addFact(parents[1], '${fam.handle}:$i', f, withId: parents[0]);
          }
        }
        for (final c in fam.children) {
          final child = idOf[c];
          if (child == null) continue;
          for (final parent in parents) {
            await addRelationship(s, parent, child, 'parent');
            links++;
          }
        }
      }
    });
    await _audit(s.membership.id, 'importar_gramps', '$created/$matched');
    return GrampsImportResult(created: created, matched: matched, enriched: enriched, links: links, facts: facts);
  }

  static String _plain(String x) => x
      .toLowerCase()
      .replaceAll(RegExp('[áàä]'), 'a')
      .replaceAll(RegExp('[éèë]'), 'e')
      .replaceAll(RegExp('[íìï]'), 'i')
      .replaceAll(RegExp('[óòö]'), 'o')
      .replaceAll(RegExp('[úùü]'), 'u')
      .replaceAll(RegExp(r'[^a-zñç0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  Stream<List<PersonFact>> watchFacts(String personId) => _watch([db.personFacts], () {
    return (db.select(db.personFacts)
          ..where((t) => t.personId.equals(personId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortDate)]))
        .get();
  });

  Future<GedcomImportResult> importGedcom(Session s, String content) async {
    final ged = parseGedcom(content);
    final tree = await watchTree(s.family.id).first;
    String norm(String x) => x
        .toLowerCase()
        .replaceAll(RegExp('[áàä]'), 'a')
        .replaceAll(RegExp('[éèë]'), 'e')
        .replaceAll(RegExp('[íìï]'), 'i')
        .replaceAll(RegExp('[óòö]'), 'o')
        .replaceAll(RegExp('[úùü]'), 'u')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final byName = {for (final p in tree.persons.values) norm(p.name): p.id};
    final idOf = <String, String>{};
    var created = 0, reused = 0, links = 0;
    await db.transaction(() async {
      for (final ind in ged.individuals.values) {
        if (ind.name.isEmpty) continue;
        final existing = byName[norm(ind.name)];
        if (existing != null) {
          idOf[ind.xref] = existing;
          reused++;
        } else {
          idOf[ind.xref] = await addTreePerson(s, name: ind.name, birthDate: ind.birth, deceased: ind.deceased);
          byName[norm(ind.name)] = idOf[ind.xref]!;
          created++;
        }
      }
      for (final fam in ged.families) {
        final parents = [fam.husband, fam.wife].whereType<String>().map((x) => idOf[x]).whereType<String>().toList();
        if (parents.length == 2) {
          await addRelationship(s, parents[0], parents[1], 'partner');
          links++;
        }
        for (final c in fam.children) {
          final child = idOf[c];
          if (child == null) continue;
          for (final parent in parents) {
            await addRelationship(s, parent, child, 'parent');
            links++;
          }
        }
      }
    });
    await _audit(s.membership.id, 'importar_gedcom');
    return GedcomImportResult(created, reused, links);
  }

  // ------------------------------------------------------------ Novedades

  /// Lo que han hecho otros y me afecta, desde [since]: publicaciones,
  /// comentarios en lo mío, planes nuevos o cambiados y quién se apunta a
  /// mis planes. Sirve para la bandeja de «Novedades» y para los avisos.
  Future<List<ActivityItem>> loadActivity(Session s, DateTime since, {int limit = 80}) async {
    final me = s.membership.id;
    final out = <ActivityItem>[];
    final people = <String, Person>{};
    Future<Person> who(String membershipId) async => people[membershipId] ??= await _personOfMembership(membershipId);

    final posts =
        await (db.select(db.posts)..where(
              (t) =>
                  t.familyId.equals(s.family.id) &
                  t.deletedAt.isNull() &
                  t.authorMembershipId.equals(me).not() &
                  t.publishedAt.isBiggerThanValue(since),
            ))
            .get();
    // Donde me etiquetan, el aviso es otro: que salgo y que puedo
    // añadirla a mi muro.
    final taggedMe = (await (db.select(
      db.tags,
    )..where((t) => t.personId.equals(s.person.id) & t.postId.isNotNull())).map((t) => t.postId!).get()).toSet();
    for (final p in posts) {
      if (taggedMe.contains(p.id)) {
        out.add(
          ActivityItem(
            'etiqueta:${p.id}',
            ActivityKind.tagged,
            p.publishedAt,
            await who(p.authorMembershipId),
            'te ha etiquetado en una publicación',
            detail: 'Ábrela si quieres añadirla a tu muro',
            targetId: p.id,
          ),
        );
        continue;
      }
      final n = (await (db.select(db.postMedia)..where((t) => t.postId.equals(p.id))).get()).length;
      final what = n == 0
          ? 'ha publicado'
          : n == 1
          ? 'ha compartido una foto'
          : 'ha compartido $n fotos';
      out.add(
        ActivityItem(
          'post:${p.id}',
          ActivityKind.post,
          p.publishedAt,
          await who(p.authorMembershipId),
          what,
          detail: p.body.isEmpty ? null : p.body,
          targetId: p.id,
        ),
      );
    }

    for (final (c, post) in await newCommentsOnMyPosts(s, since)) {
      out.add(
        ActivityItem(
          'comentario:${c.comment.id}',
          ActivityKind.comment,
          c.comment.createdAt,
          c.author,
          'ha comentado tu publicación',
          detail: c.comment.body,
          targetId: post.id,
        ),
      );
    }

    // Me mencionan («@María») en un comentario de otra publicación.
    final myNames = [s.person.name, if (s.person.nickname != null) s.person.nickname!];
    final others =
        await (db.select(db.comments).join([innerJoin(db.posts, db.posts.id.equalsExp(db.comments.postId))])..where(
              db.posts.authorMembershipId.equals(s.membership.id).not() &
                  db.comments.authorMembershipId.equals(s.membership.id).not() &
                  db.comments.deletedAt.isNull() &
                  db.comments.body.like('%@%') &
                  db.comments.createdAt.isBiggerThanValue(since),
            ))
            .get();
    for (final r in others) {
      final c = r.readTable(db.comments);
      if (!mentionsName(c.body, myNames)) continue;
      out.add(
        ActivityItem(
          'mencion:${c.id}',
          ActivityKind.mention,
          c.createdAt,
          await _personOfMembership(c.authorMembershipId),
          'te ha mencionado en un comentario',
          detail: c.body.replaceAll('\u00A0', ' '),
          targetId: c.postId,
        ),
      );
    }

    final events =
        await (db.select(db.events)..where(
              (t) =>
                  t.familyId.equals(s.family.id) &
                  t.deletedAt.isNull() &
                  (t.createdAt.isBiggerThanValue(since) | t.updatedAt.isBiggerThanValue(since)),
            ))
            .get();
    for (final e in events) {
      // De los planes a los que no me invitan no me llegan avisos (los veo
      // igual en el calendario).
      if (!isInvited(e, s.person.id) && e.createdByMembershipId != me) continue;
      final when =
          '${fmtWeekdayShort(e.startsAt)} ${e.startsAt.day}/${e.startsAt.month}'
          '${e.allDay ? '' : ' a las ${e.startsAt.hour}:${e.startsAt.minute.toString().padLeft(2, '0')}'}';
      if (e.cancelledAt != null && e.cancelledAt!.isAfter(since)) {
        if (e.updatedByMembershipId != null && e.updatedByMembershipId != me) {
          out.add(
            ActivityItem(
              'plan-cancelado:${e.id}:${e.cancelledAt!.millisecondsSinceEpoch}',
              ActivityKind.eventChanged,
              e.cancelledAt!,
              await who(e.updatedByMembershipId!),
              'ha cancelado el plan ${e.title}',
              detail: when,
              targetId: e.id,
            ),
          );
        }
      } else if (e.createdAt.isAfter(since) && e.createdByMembershipId != me) {
        out.add(
          ActivityItem(
            'plan:${e.id}',
            ActivityKind.event,
            e.createdAt,
            await who(e.createdByMembershipId),
            'ha propuesto un plan: ${e.title}',
            detail: when,
            targetId: e.id,
          ),
        );
      } else if (e.updatedAt != null &&
          e.updatedAt!.isAfter(since) &&
          e.updatedByMembershipId != null &&
          e.updatedByMembershipId != me) {
        out.add(
          ActivityItem(
            'plan-cambio:${e.id}:${e.updatedAt!.millisecondsSinceEpoch}',
            ActivityKind.eventChanged,
            e.updatedAt!,
            await who(e.updatedByMembershipId!),
            'ha cambiado el plan ${e.title}',
            detail: when,
            targetId: e.id,
          ),
        );
      }
    }

    final answers =
        await (db.select(db.attendances).join([innerJoin(db.events, db.events.id.equalsExp(db.attendances.eventId))])
              ..where(
                db.events.createdByMembershipId.equals(me) &
                    db.events.deletedAt.isNull() &
                    db.attendances.personId.equals(s.person.id).not() &
                    db.attendances.updatedAt.isBiggerThanValue(since),
              ))
            .get();
    for (final r in answers) {
      final a = r.readTable(db.attendances);
      final e = r.readTable(db.events);
      final p = await (db.select(db.persons)..where((t) => t.id.equals(a.personId))).getSingleOrNull();
      if (p == null) continue;
      final verb = switch (a.response) {
        'yes' => 'va a ir a',
        'no' => 'no puede ir a',
        _ => 'quizá vaya a',
      };
      out.add(
        ActivityItem(
          'asistencia:${e.id}:${a.personId}:${a.response}',
          ActivityKind.attendance,
          a.updatedAt,
          p,
          '$verb ${e.title}',
          targetId: e.id,
        ),
      );
    }

    if (s.isAdmin) {
      final joins = await (db.select(
        db.auditEntries,
      )..where((t) => t.action.equals('unirse_enlace') & t.at.isBiggerThanValue(since))).get();
      for (final j in joins) {
        final p = await (db.select(db.persons)..where((t) => t.id.equals(j.targetId ?? ''))).getSingleOrNull();
        if (p == null || p.id == s.person.id) continue;
        out.add(
          ActivityItem(
            'unido:${j.id}',
            ActivityKind.joined,
            j.at,
            p,
            'ha entrado en la familia con el enlace general',
            detail: 'Comprueba que es quien dice ser',
            targetId: p.id,
          ),
        );
      }
    }

    {
      // A los admins y a quien creó la ficha que se reclama.
      final claims =
          await (db.select(db.personClaims)..where(
                (t) =>
                    t.familyId.equals(s.family.id) &
                    t.status.equals('pendiente') &
                    t.createdAt.isBiggerThanValue(since),
              ))
              .get();
      for (final c in claims) {
        final who = await (db.select(db.persons)..where((t) => t.id.equals(c.claimantId))).getSingleOrNull();
        final tree = await (db.select(db.persons)..where((t) => t.id.equals(c.personId))).getSingleOrNull();
        if (who == null || tree == null) continue;
        final mine = tree.createdByMembershipId == s.membership.id;
        if (!s.isAdmin && !mine) continue;
        out.add(
          ActivityItem(
            'reclama:${c.id}',
            ActivityKind.claim,
            c.createdAt,
            who,
            mine ? 'dice que es «${tree.name}», la ficha que creaste' : 'dice que es «${tree.name}» en el árbol',
            detail: 'Compruébalo y apruébalo para unir las dos fichas',
            targetId: c.id,
          ),
        );
      }
    }

    // Dispositivos de admins por confirmar: a los admins que pueden hacerlo.
    if (s.isAdmin) {
      final guard = RoleGuard(sync);
      if (await guard.canSign(s.membership.id)) {
        for (final d in await guard.adminDevices()) {
          if (d.status != DeviceStatus.pending || d.isThis) continue;
          final m = await (db.select(db.memberships)..where((t) => t.id.equals(d.membershipId))).getSingleOrNull();
          final who = m == null
              ? null
              : await (db.select(db.persons)..where((t) => t.id.equals(m.personId))).getSingleOrNull();
          if (who == null) continue;
          final mine = d.membershipId == s.membership.id;
          out.add(
            ActivityItem(
              'dispositivo:${d.keyId}',
              ActivityKind.adminDevice,
              d.createdAt,
              who,
              mine
                  ? 'Tienes un dispositivo nuevo: «${d.deviceName}»'
                  : 'administra desde un dispositivo nuevo: «${d.deviceName}»',
              detail: mine ? 'Confírmalo si es tuyo' : 'Confírmalo si es suyo, para que pueda administrar desde él',
              targetId: d.keyId,
            ),
          );
        }
      }
    }

    // Sugerencias que me toca decidir (fechas de mis fotos, datos de las
    // fichas que creé, avisos de errores en el árbol).
    for (final g in await _suggestionsToDecide(s, since: since)) {
      final author = await who(g.authorMembershipId);
      final (text, detail) = switch ((g.targetKind, g.field)) {
        ('media', _) => ('sugiere otra fecha para tu foto', 'Elige cuál es la buena'),
        (_, 'report') => ('dice que algo no está bien en el árbol', g.value),
        _ => ('sugiere un dato para una ficha que creaste', 'Acéptalo o descártalo'),
      };
      out.add(
        ActivityItem(
          'sugerencia:${g.id}',
          ActivityKind.suggestion,
          g.createdAt,
          author,
          text,
          detail: detail,
          targetId: '${g.targetKind}:${g.targetId}',
        ),
      );
    }
    // Lo que se ha decidido sobre lo que sugerí.
    final decided =
        await (db.select(db.suggestions)..where(
              (t) =>
                  t.familyId.equals(s.family.id) &
                  t.authorMembershipId.equals(me) &
                  t.status.isIn(const ['aceptada', 'descartada']) &
                  t.decidedAt.isBiggerThanValue(since),
            ))
            .get();
    for (final g in decided) {
      if (g.decidedByMembershipId == null || g.decidedByMembershipId == me) continue;
      out.add(
        ActivityItem(
          'sugerencia-decidida:${g.id}',
          ActivityKind.suggestion,
          g.decidedAt!,
          await who(g.decidedByMembershipId!),
          g.field == 'report'
              ? 'ha revisado lo que avisaste del árbol'
              : g.status == 'aceptada'
              ? 'ha aceptado tu sugerencia'
              : 'ha preferido dejarlo como estaba',
          targetId: '${g.targetKind}:${g.targetId}',
        ),
      );
    }

    // Cápsulas selladas por otros para mí o para toda la familia.
    final capsules =
        await (db.select(db.capsules)..where(
              (t) =>
                  t.familyId.equals(s.family.id) &
                  t.deletedAt.isNull() &
                  t.authorMembershipId.equals(me).not() &
                  t.createdAt.isBiggerThanValue(since),
            ))
            .get();
    for (final c in capsules) {
      final to = await (db.select(db.capsuleRecipients)..where((t) => t.capsuleId.equals(c.id))).get();
      if (to.isNotEmpty && !to.any((r) => r.personId == s.person.id)) continue;
      out.add(
        ActivityItem(
          'capsula:${c.id}',
          ActivityKind.capsule,
          c.createdAt,
          await who(c.authorMembershipId),
          'ha sellado una cápsula ${to.isEmpty ? 'para todos' : 'para ti'}',
          detail: 'Se abre el ${c.opensAt.day}/${c.opensAt.month}/${c.opensAt.year}',
          targetId: c.id,
        ),
      );
    }

    // Álbumes y listas nuevos de otros.
    final albums =
        await (db.select(db.albums)..where(
              (t) =>
                  t.familyId.equals(s.family.id) &
                  t.deletedAt.isNull() &
                  t.authorMembershipId.equals(me).not() &
                  t.createdAt.isBiggerThanValue(since),
            ))
            .get();
    for (final a in albums) {
      out.add(
        ActivityItem(
          'album:${a.id}',
          ActivityKind.album,
          a.createdAt,
          await who(a.authorMembershipId),
          'ha creado el álbum ${a.title}',
          targetId: a.id,
        ),
      );
    }
    final lists =
        await (db.select(db.familyLists)..where(
              (t) =>
                  t.familyId.equals(s.family.id) &
                  t.deletedAt.isNull() &
                  t.authorMembershipId.equals(me).not() &
                  t.createdAt.isBiggerThanValue(since),
            ))
            .get();
    for (final l in lists) {
      out.add(
        ActivityItem(
          'lista:${l.id}',
          ActivityKind.list,
          l.createdAt,
          await who(l.authorMembershipId),
          'ha creado la lista ${l.title}',
          targetId: l.id,
        ),
      );
    }

    // Respuestas a las preguntas que propuse.
    final qAnswers =
        await (db.select(db.questionAnswers).join([
              innerJoin(db.weeklyQuestions, db.weeklyQuestions.id.equalsExp(db.questionAnswers.questionId)),
            ])..where(
              db.weeklyQuestions.proposedByMembershipId.equals(me) &
                  db.questionAnswers.authorMembershipId.equals(me).not() &
                  db.questionAnswers.deletedAt.isNull() &
                  db.questionAnswers.createdAt.isBiggerThanValue(since),
            ))
            .get();
    for (final r in qAnswers) {
      final a = r.readTable(db.questionAnswers);
      out.add(
        ActivityItem(
          'respuesta:${a.id}',
          ActivityKind.question,
          a.createdAt,
          await who(a.authorMembershipId),
          'ha respondido a tu pregunta',
          detail: a.body.isEmpty && a.mediaId != null ? '📷 Una foto' : a.body,
          targetId: a.questionId,
        ),
      );
    }

    // Reacciones a mis publicaciones (solo en la campana, sin aviso del móvil).
    final reactions =
        await (db.select(db.reactions).join([innerJoin(db.posts, db.posts.id.equalsExp(db.reactions.postId))])..where(
              db.posts.authorMembershipId.equals(me) &
                  db.posts.deletedAt.isNull() &
                  db.reactions.membershipId.equals(me).not() &
                  db.reactions.createdAt.isBiggerThanValue(since),
            ))
            .get();
    for (final r in reactions) {
      final x = r.readTable(db.reactions);
      out.add(
        ActivityItem(
          'reaccion:${x.postId}:${x.membershipId}',
          ActivityKind.reaction,
          x.createdAt,
          await who(x.membershipId),
          'ha reaccionado a tu publicación',
          detail: x.kind.startsWith(stickerPrefix) ? 'Con una pegatina' : x.kind,
          targetId: x.postId,
        ),
      );
    }

    // Cumpleaños de hoy y de mañana.
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    for (final pv in await watchPersons(s.family.id).first) {
      final p = pv.person;
      final b = p.birthDate;
      if (b == null || p.deceased || p.id == s.person.id) continue;
      for (final (days, word) in [(0, 'hoy'), (1, 'mañana')]) {
        final d = today.add(Duration(days: days));
        if (b.month != d.month || b.day != d.day) continue;
        out.add(
          ActivityItem(
            'cumple:${p.id}:${d.year}:$days',
            ActivityKind.birthday,
            today,
            p,
            'cumple años $word',
            targetId: p.id,
          ),
        );
      }
    }

    out.sort((a, b) => b.at.compareTo(a.at));
    return out.take(limit).toList();
  }

  Stream<List<ActivityItem>> watchActivity(Session s) => _watch([
    db.deviceKeys,
    db.keyApprovals,
    db.roleGrants,
    db.posts,
    db.postMedia,
    db.comments,
    db.events,
    db.attendances,
    db.auditEntries,
    db.personClaims,
    db.capsules,
    db.albums,
    db.familyLists,
    db.questionAnswers,
    db.reactions,
    db.persons,
    db.suggestions,
  ], () => loadActivity(s, DateTime.now().subtract(const Duration(days: 30))));

  Stream<DateTime> watchInboxSeen() => _watch([db.settings], () async {
    final raw = await sync.setting('bandeja_vista');
    return raw == null ? DateTime.fromMillisecondsSinceEpoch(0) : DateTime.parse(raw);
  });

  /// Cápsulas abiertas que ya he visto en este dispositivo (Inicio deja de
  /// enseñar «Ya puedes abrir la cápsula»).
  Stream<Set<String>> watchSeenCapsules() =>
      watchSetting('capsulas_vistas')
          .map((raw) => raw == null ? <String>{} : (jsonDecode(raw) as List).cast<String>().toSet());

  Future<void> markCapsuleSeen(String id) async {
    final raw = await sync.setting('capsulas_vistas');
    final seen = raw == null ? <String>{} : (jsonDecode(raw) as List).cast<String>().toSet();
    if (seen.add(id)) await sync.setSetting('capsulas_vistas', jsonEncode(seen.toList()));
  }

  /// La tarjeta de bienvenida de Inicio: hasta que publicas algo o tocas
  /// «Más tarde».
  Stream<bool> watchWelcomeDismissed() => watchSetting('bienvenida_cerrada').map((v) => v != null);
  Future<void> dismissWelcome() => sync.setSetting('bienvenida_cerrada', DateTime.now().toIso8601String());

  /// «Marcar como leídas»: todo lo anterior a ahora queda leído.
  Future<void> markInboxSeen() async {
    await sync.setSetting('bandeja_vista', DateTime.now().toIso8601String());
    await sync.setSetting('avisos_leidos', '[]');
  }

  /// Avisos abiertos uno a uno (los demás siguen sin leer).
  Stream<Set<String>> watchReadNotices() =>
      watchSetting('avisos_leidos')
          .map((raw) => raw == null ? <String>{} : (jsonDecode(raw) as List).cast<String>().toSet());

  Future<void> markNoticeRead(String key) async {
    final raw = await sync.setting('avisos_leidos');
    final read = raw == null ? <String>{} : (jsonDecode(raw) as List).cast<String>().toSet();
    if (read.add(key)) await sync.setSetting('avisos_leidos', jsonEncode(read.toList()));
  }

  // ------------------------------------------------------------------ Chat

  /// El chat de toda la familia existe siempre: se crea la primera vez que
  /// alguien lo abre, con un id fijo para que todos los dispositivos
  /// coincidan en el mismo aunque lo creen a la vez.
  String familyChatId(Session s) => 'familia-${s.family.id}';

  /// Solo se escribe si falta: hasta un «insert or ignore» que no inserta
  /// nada avisa de un cambio en la tabla, y quien vigila los chats (que
  /// llama a esto al cargar) volvería a cargar sin parar.
  Future<void> _ensureFamilyChat(Session s) async {
    final exists = await (db.select(db.chats)..where((t) => t.id.equals(familyChatId(s)))).getSingleOrNull();
    if (exists != null) return;
    await db
        .into(db.chats)
        .insert(
          ChatsCompanion.insert(
            id: familyChatId(s),
            familyId: s.family.id,
            title: 'Toda la familia',
            emoji: const Value('🏡'),
            kind: 'family',
            createdByMembershipId: s.membership.id,
            createdAt: s.family.createdAt,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<bool> _inChat(Chat c, String personId) async {
    if (c.kind == 'family') return true;
    final m = await (db.select(
      db.chatMembers,
    )..where((t) => t.chatId.equals(c.id) & t.personId.equals(personId) & t.leftAt.isNull())).getSingleOrNull();
    return m != null;
  }

  Future<DateTime> _chatReadAt(String chatId) async {
    final raw = await sync.setting('chat_leido:$chatId');
    return raw == null ? DateTime.fromMillisecondsSinceEpoch(0) : DateTime.parse(raw);
  }

  /// Marca la conversación como leída en este dispositivo y, con [s], lo
  /// comparte para que quien escribió vea los ticks azules.
  Future<void> markChatRead(String chatId, {Session? s}) async {
    final now = DateTime.now();
    await sync.setSetting('chat_leido:$chatId', now.toIso8601String());
    if (s == null) return;
    final mine = await (db.select(
      db.chatReads,
    )..where((t) => t.chatId.equals(chatId) & t.personId.equals(s.person.id))).getSingleOrNull();
    // Solo si hay algo nuevo que marcar: cada escritura viaja a los demás.
    final last = await _lastFromOthers(s, chatId);
    if (mine?.readAt != null && (last == null || !mine!.readAt!.isBefore(last))) return;
    await db
        .into(db.chatReads)
        .insertOnConflictUpdate(
          ChatReadsCompanion.insert(chatId: chatId, personId: s.person.id, deliveredAt: Value(now), readAt: Value(now)),
        );
  }

  Future<DateTime?> _lastFromOthers(Session s, String chatId) async {
    final m =
        await (db.select(db.chatMessages)
              ..where((t) => t.chatId.equals(chatId) & t.authorMembershipId.equals(s.membership.id).not())
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
              ..limit(1))
            .getSingleOrNull();
    return m?.createdAt;
  }

  /// Apunta que los mensajes ya han llegado a este dispositivo (el segundo
  /// tick de quien los escribió).
  Future<void> markChatsDelivered(Session s) async {
    final chats = await (db.select(
      db.chats,
    )..where((t) => t.familyId.equals(s.family.id) & t.deletedAt.isNull())).get();
    final now = DateTime.now();
    for (final c in chats) {
      if (!await _inChat(c, s.person.id)) continue;
      final last = await _lastFromOthers(s, c.id);
      if (last == null) continue;
      final mine = await (db.select(
        db.chatReads,
      )..where((t) => t.chatId.equals(c.id) & t.personId.equals(s.person.id))).getSingleOrNull();
      if (mine?.deliveredAt != null && !mine!.deliveredAt!.isBefore(last)) continue;
      await db
          .into(db.chatReads)
          .insertOnConflictUpdate(
            ChatReadsCompanion.insert(chatId: c.id, personId: s.person.id, deliveredAt: Value(now)),
          );
    }
  }

  /// Hasta cuándo ha llegado y han leído *todos* los demás de la
  /// conversación (null si alguien aún nada).
  Future<({DateTime? delivered, DateTime? read, bool alone})> _receipts(Session s, Chat c) async {
    // Solo cuentan quienes tienen la app (una cuenta con dispositivos): las
    // fichas sin cuenta, los niños y las personas del árbol nunca leen, y con
    // ellas el mensaje se quedaba siempre en un tick.
    final withApp =
        (await (db.select(db.users).join([
                  innerJoin(db.memberships, db.memberships.personId.equalsExp(db.users.personId)),
                  innerJoin(db.persons, db.persons.id.equalsExp(db.users.personId)),
                ])..where(
                  db.memberships.familyId.equals(s.family.id) &
                      db.memberships.leftAt.isNull() &
                      db.persons.deceased.equals(false) &
                      db.users.personId.equals(s.person.id).not(),
                ))
                .map((r) => r.readTable(db.users).personId)
                .get())
            .toSet();
    final List<String> others;
    if (c.kind == 'family') {
      others = withApp.toList();
    } else {
      others =
          await (db.select(db.chatMembers)
                  ..where((t) => t.chatId.equals(c.id) & t.leftAt.isNull() & t.personId.equals(s.person.id).not()))
                .map((m) => m.personId)
                .get()
            ..retainWhere(withApp.contains);
    }
    if (others.isEmpty) return (delivered: null, read: null, alone: true);
    final rows = {
      for (final r in await (db.select(db.chatReads)..where((t) => t.chatId.equals(c.id))).get()) r.personId: r,
    };
    DateTime? least(DateTime? Function(ChatRead) f) {
      DateTime? out;
      for (final p in others.toSet()) {
        final r = rows[p];
        final v = r == null ? null : f(r);
        if (v == null) return null;
        if (out == null || v.isBefore(out)) out = v;
      }
      return out;
    }

    return (delivered: least((r) => r.deliveredAt ?? r.readAt), read: least((r) => r.readAt), alone: false);
  }

  /// Fondo propio de una conversación, solo en este dispositivo:
  /// «color:AARRGGBB» o «foto:ruta». null = el de siempre.
  Stream<String?> watchChatBackground(String chatId) => _watch([db.settings], () => sync.setting('chat_fondo:$chatId'));

  Future<void> setChatBackgroundColor(String chatId, int? argb) => argb == null
      ? (db.delete(db.settings)..where((t) => t.name.equals('chat_fondo:$chatId'))).go()
      : sync.setSetting('chat_fondo:$chatId', 'color:${argb.toRadixString(16)}');

  /// Silenciar una conversación en este móvil: sin avisos hasta [until]
  /// (null = siempre). Solo afecta a quien la silencia.
  Future<void> muteChat(String chatId, {DateTime? until}) =>
      sync.setSetting('chat_silencio:$chatId', until == null ? 'siempre' : until.toIso8601String());

  Future<void> unmuteChat(String chatId) =>
      (db.delete(db.settings)..where((t) => t.name.equals('chat_silencio:$chatId'))).go();

  /// Hasta cuándo está silenciada (o null si no lo está). «Siempre» se
  /// devuelve como [chatMutedForever].
  Future<DateTime?> chatMutedUntil(String chatId, {DateTime? now}) async {
    final v = await sync.setting('chat_silencio:$chatId');
    if (v == null) return null;
    final until = v == 'siempre' ? chatMutedForever : DateTime.tryParse(v);
    if (until == null || !until.isAfter(now ?? DateTime.now())) return null;
    return until;
  }

  Stream<DateTime?> watchChatMutedUntil(String chatId) => _watch([db.settings], () => chatMutedUntil(chatId));

  Future<void> setChatBackgroundPhoto(String chatId, String sourcePath) async {
    // Fuera del archivo familiar: el fondo no se comparte con nadie.
    final dir = Directory(pth.join(pth.dirname(await files.baseDir()), 'fondos'));
    await dir.create(recursive: true);
    // Nombre nuevo cada vez: así la imagen no se queda en la caché.
    final target = pth.join(dir.path, '$chatId-${DateTime.now().millisecondsSinceEpoch}${pth.extension(sourcePath)}');
    await File(sourcePath).copy(target);
    final old = await sync.setting('chat_fondo:$chatId');
    await sync.setSetting('chat_fondo:$chatId', 'foto:$target');
    if (old != null && old.startsWith('foto:')) {
      final f = File(old.substring(5));
      if (await f.exists()) await f.delete();
    }
  }

  /// Reenvía un mensaje (texto, foto, nota de voz o documento) a otras
  /// conversaciones. La foto y los archivos no se copian: se comparten.
  Future<void> forwardMessage(Session s, String messageId, Set<String> chatIds) =>
      forwardMessages(s, [messageId], chatIds);

  /// Reenvía varios mensajes, en el orden dado (el primero, el más antiguo).
  /// La base de datos guarda segundos: cada uno va un segundo detrás del
  /// anterior para que lleguen en ese orden.
  Future<void> forwardMessages(Session s, List<String> messageIds, Set<String> chatIds) async {
    final byId = {
      for (final m in await (db.select(db.chatMessages)..where((t) => t.id.isIn(messageIds))).get()) m.id: m,
    };
    final originals = [for (final id in messageIds) ?byId[id]];
    final last = DateTime.now();
    await db.transaction(() async {
      for (final (i, m) in originals.indexed) {
        final now = last.subtract(Duration(seconds: originals.length - 1 - i));
        for (final chatId in chatIds) {
          await db
              .into(db.chatMessages)
              .insert(
                ChatMessagesCompanion.insert(
                  id: newId(),
                  chatId: chatId,
                  authorMembershipId: s.membership.id,
                  body: m.body,
                  mediaId: Value(m.mediaId),
                  audioPath: Value(m.audioPath),
                  audioSeconds: Value(m.audioSeconds),
                  filePath: Value(m.filePath),
                  fileName: Value(m.fileName),
                  forwarded: const Value(true),
                  createdAt: now,
                ),
              );
        }
      }
    });
  }

  Future<List<ChatSummary>> _loadChats(Session s) async {
    await _ensureFamilyChat(s);
    await markChatsDelivered(s);
    final chats = await (db.select(
      db.chats,
    )..where((t) => t.familyId.equals(s.family.id) & t.deletedAt.isNull())).get();
    final out = <ChatSummary>[];
    for (final c in chats) {
      if (!await _inChat(c, s.person.id)) continue;
      final last =
          await (db.select(db.chatMessages)
                ..where((t) => t.chatId.equals(c.id) & t.deletedAt.isNull())
                ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
                ..limit(1))
              .getSingleOrNull();
      final readAt = await _chatReadAt(c.id);
      final unread =
          await (db.selectOnly(db.chatMessages)
                ..addColumns([db.chatMessages.id.count()])
                ..where(
                  db.chatMessages.chatId.equals(c.id) &
                      db.chatMessages.deletedAt.isNull() &
                      db.chatMessages.authorMembershipId.equals(s.membership.id).not() &
                      db.chatMessages.createdAt.isBiggerThanValue(readAt),
                ))
              .map((r) => r.read(db.chatMessages.id.count()) ?? 0)
              .getSingle();
      final members = c.kind == 'family'
          ? <Person>[]
          : await (db.select(db.persons).join([
                  innerJoin(db.chatMembers, db.chatMembers.personId.equalsExp(db.persons.id)),
                ])..where(db.chatMembers.chatId.equals(c.id) & db.chatMembers.leftAt.isNull()))
                .map((r) => r.readTable(db.persons))
                .get();
      out.add(
        ChatSummary(
          c,
          last == null ? null : ChatLine(last, await _personOfMembership(last.authorMembershipId)),
          unread,
          members,
        ),
      );
    }
    // La familia primero; luego, lo que tenga mensajes más recientes.
    out.sort((a, b) {
      if (a.chat.kind != b.chat.kind) return a.chat.kind == 'family' ? -1 : 1;
      final da = a.last?.message.createdAt ?? a.chat.createdAt;
      final dbb = b.last?.message.createdAt ?? b.chat.createdAt;
      return dbb.compareTo(da);
    });
    return out;
  }

  Stream<List<ChatSummary>> watchChats(Session s) =>
      _watch([db.chats, db.chatMembers, db.chatMessages, db.settings], () => _loadChats(s));

  Stream<int> watchUnreadChats(Session s) => watchChats(s).map((l) => l.fold<int>(0, (n, c) => n + c.unread));

  /// Cuántos mensajes se cargan al abrir una conversación (los últimos).
  static const chatWindow = 300;

  Stream<ChatDetail?> watchChat(Session s, String chatId, {int limit = chatWindow}) => _watch(
    [db.chats, db.chatMembers, db.chatMessages, db.chatReactions, db.chatReads, db.persons, db.mediaFiles],
    () async {
      final c = await (db.select(db.chats)..where((t) => t.id.equals(chatId))).getSingleOrNull();
      if (c == null || c.deletedAt != null) return null;
      // Solo los últimos mensajes, y todo lo demás en pocas consultas
      // juntas: antes se leía la conversación entera, con varias consultas
      // por mensaje, cada vez que llegaba uno nuevo.
      final rows =
          (await (db.select(db.chatMessages)
                    ..where((t) => t.chatId.equals(chatId))
                    ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
                    ..limit(limit))
                  .get())
              .reversed
              .toList();
      final byId = {for (final m in rows) m.id: m};
      final missingReplies = {
        for (final m in rows)
          if (m.replyToId != null && !byId.containsKey(m.replyToId)) m.replyToId!,
      };
      // El fijado, aunque sea antiguo.
      final pinId = c.pinnedMessageId;
      if (pinId != null && !byId.containsKey(pinId)) missingReplies.add(pinId);
      if (missingReplies.isNotEmpty) {
        for (final m in await (db.select(db.chatMessages)..where((t) => t.id.isIn(missingReplies))).get()) {
          byId[m.id] = m;
        }
      }
      final mediaIds = {
        for (final m in rows)
          if (m.mediaId != null) m.mediaId!,
      };
      final media = mediaIds.isEmpty
          ? const <String, MediaFile>{}
          : {for (final f in await (db.select(db.mediaFiles)..where((t) => t.id.isIn(mediaIds))).get()) f.id: f};
      final who = await _membershipPeople(s.family.id);
      final reactions = <String, List<ChatReaction>>{};
      final ids = [for (final m in rows) m.id];
      for (var i = 0; i < ids.length; i += 500) {
        final part = ids.sublist(i, (i + 500).clamp(0, ids.length));
        for (final r
            in await (db.select(db.chatReactions)
                  ..where((t) => t.messageId.isIn(part))
                  ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
                .get()) {
          (reactions[r.messageId] ??= []).add(r);
        }
      }
      for (final id in {
        for (final m in byId.values) m.authorMembershipId,
        for (final l in reactions.values) ...l.map((r) => r.membershipId),
      }) {
        if (!who.containsKey(id)) who[id] = await _personOfMembership(id);
      }
      Person author(String membershipId) => who[membershipId]!;
      final lines = <ChatLine>[];
      for (final m in rows) {
        final reply = m.replyToId == null ? null : byId[m.replyToId];
        lines.add(
          ChatLine(
            m,
            author(m.authorMembershipId),
            media: m.mediaId == null ? null : media[m.mediaId],
            replyTo: reply == null ? null : ChatLine(reply, author(reply.authorMembershipId)),
            reactions: [
              for (final r in reactions[m.id] ?? const <ChatReaction>[])
                if (who[r.membershipId] != null)
                  (kind: r.kind, who: who[r.membershipId]!, mine: r.membershipId == s.membership.id),
            ],
          ),
        );
      }
      final members = c.kind == 'family'
          ? <Person>[]
          : await (db.select(db.persons).join([
                  innerJoin(db.chatMembers, db.chatMembers.personId.equalsExp(db.persons.id)),
                ])..where(db.chatMembers.chatId.equals(c.id) & db.chatMembers.leftAt.isNull()))
                .map((r) => r.readTable(db.persons))
                .get();
      final pinMsg = pinId == null ? null : byId[pinId];
      return ChatDetail(
        c,
        lines,
        members,
        receipts: await _receipts(s, c),
        pinned: pinMsg == null || pinMsg.deletedAt != null ? null : ChatLine(pinMsg, author(pinMsg.authorMembershipId)),
      );
    },
  );

  Future<String> createGroup(
    Session s, {
    required String title,
    required String emoji,
    required Set<String> personIds,
  }) async {
    final id = newId();
    final now = DateTime.now();
    await db.transaction(() async {
      await db
          .into(db.chats)
          .insert(
            ChatsCompanion.insert(
              id: id,
              familyId: s.family.id,
              title: title,
              emoji: Value(emoji),
              kind: 'group',
              createdByMembershipId: s.membership.id,
              createdAt: now,
            ),
          );
      for (final p in {...personIds, s.person.id}) {
        await db.into(db.chatMembers).insert(ChatMembersCompanion.insert(chatId: id, personId: p, joinedAt: now));
      }
    });
    return id;
  }

  Future<void> updateGroup(
    String chatId, {
    required String title,
    required String emoji,
    required Set<String> personIds,
  }) async {
    final now = DateTime.now();
    await db.transaction(() async {
      await (db.update(
        db.chats,
      )..where((t) => t.id.equals(chatId))).write(ChatsCompanion(title: Value(title), emoji: Value(emoji)));
      final current = await (db.select(db.chatMembers)..where((t) => t.chatId.equals(chatId))).get();
      for (final m in current) {
        final keep = personIds.contains(m.personId);
        if (keep && m.leftAt != null) {
          await db.update(db.chatMembers).replace(m.copyWith(leftAt: const Value(null), joinedAt: now));
        } else if (!keep && m.leftAt == null) {
          await db.update(db.chatMembers).replace(m.copyWith(leftAt: Value(now)));
        }
      }
      for (final p in personIds.difference(current.map((m) => m.personId).toSet())) {
        await db.into(db.chatMembers).insert(ChatMembersCompanion.insert(chatId: chatId, personId: p, joinedAt: now));
      }
    });
  }

  Future<void> leaveGroup(Session s, String chatId) =>
      (db.update(db.chatMembers)..where((t) => t.chatId.equals(chatId) & t.personId.equals(s.person.id))).write(
        ChatMembersCompanion(leftAt: Value(DateTime.now())),
      );

  Future<void> deleteGroup(Session s, String chatId) async {
    await (db.update(
      db.chats,
    )..where((t) => t.id.equals(chatId))).write(ChatsCompanion(deletedAt: Value(DateTime.now())));
    await _audit(s.membership.id, 'borrar_grupo', chatId);
  }

  Future<void> sendMessage(Session s, String chatId, String body, {XFile? photo, String? replyToId}) async {
    String? mediaId;
    if (photo != null) {
      final r = await importPhotos(s, [photo]);
      mediaId = r.media.firstOrNull?.id;
    }
    await db
        .into(db.chatMessages)
        .insert(
          ChatMessagesCompanion.insert(
            id: newId(),
            chatId: chatId,
            authorMembershipId: s.membership.id,
            body: body,
            mediaId: Value(mediaId),
            replyToId: Value(replyToId),
            createdAt: DateTime.now(),
          ),
        );
    await markChatRead(chatId, s: s);
  }

  /// Reacciona a un mensaje. La misma reacción otra vez la quita; otra
  /// distinta la cambia.
  Future<void> reactToMessage(Session s, String messageId, String kind) async {
    final current = await (db.select(
      db.chatReactions,
    )..where((t) => t.messageId.equals(messageId) & t.membershipId.equals(s.membership.id))).getSingleOrNull();
    if (current?.kind == kind) {
      await (db.delete(
        db.chatReactions,
      )..where((t) => t.messageId.equals(messageId) & t.membershipId.equals(s.membership.id))).go();
      return;
    }
    await db
        .into(db.chatReactions)
        .insertOnConflictUpdate(
          ChatReactionsCompanion.insert(
            messageId: messageId,
            membershipId: s.membership.id,
            kind: kind,
            createdAt: DateTime.now(),
          ),
        );
  }

  /// Nota de voz. El texto es para las versiones antiguas de la app y los
  /// avisos, que no saben de audios.
  Future<void> sendVoiceMessage(
    Session s,
    String chatId, {
    required String recordedPath,
    required int seconds,
    String? replyToId,
  }) async {
    final (_, path) = await files.storeAudio(recordedPath);
    await db
        .into(db.chatMessages)
        .insert(
          ChatMessagesCompanion.insert(
            id: newId(),
            chatId: chatId,
            authorMembershipId: s.membership.id,
            body: voiceNoteText,
            audioPath: Value(path),
            audioSeconds: Value(seconds),
            replyToId: Value(replyToId),
            createdAt: DateTime.now(),
          ),
        );
    await markChatRead(chatId, s: s);
  }

  /// Documento (PDF, Word, hoja de cálculo…). El texto «📎 nombre» es para
  /// las versiones antiguas de la app y los avisos.
  Future<void> sendDocument(
    Session s,
    String chatId, {
    required String sourcePath,
    required String name,
    String? replyToId,
  }) async {
    final path = await files.storeDocument(sourcePath);
    await db
        .into(db.chatMessages)
        .insert(
          ChatMessagesCompanion.insert(
            id: newId(),
            chatId: chatId,
            authorMembershipId: s.membership.id,
            body: '📎 $name',
            filePath: Value(path),
            fileName: Value(name),
            replyToId: Value(replyToId),
            createdAt: DateTime.now(),
          ),
        );
    await markChatRead(chatId, s: s);
  }

  Future<void> deleteMessage(String id) => (db.update(
    db.chatMessages,
  )..where((t) => t.id.equals(id))).write(ChatMessagesCompanion(deletedAt: Value(DateTime.now())));

  /// Cambiar el texto de un mensaje propio (sale «editado»).
  Future<void> editMessage(Session s, String id, String body) async {
    final text = body.trim();
    if (text.isEmpty) return;
    await (db.update(db.chatMessages)
          ..where((t) => t.id.equals(id) & t.authorMembershipId.equals(s.membership.id) & t.deletedAt.isNull()))
        .write(ChatMessagesCompanion(body: Value(text), editedAt: Value(DateTime.now())));
  }

  /// Fija un mensaje arriba de la conversación, para todos (o lo quita, con
  /// null). Solo uno a la vez.
  Future<void> pinMessage(String chatId, String? messageId) =>
      (db.update(db.chats)..where((t) => t.id.equals(chatId))).write(ChatsCompanion(pinnedMessageId: Value(messageId)));

  /// Mensajes de otros en mis conversaciones desde [since] (para avisos).
  Future<List<(Chat, ChatLine)>> newChatMessages(Session s, DateTime since) async {
    final rows =
        await (db.select(db.chatMessages).join([innerJoin(db.chats, db.chats.id.equalsExp(db.chatMessages.chatId))])
              ..where(
                db.chats.familyId.equals(s.family.id) &
                    db.chats.deletedAt.isNull() &
                    db.chatMessages.deletedAt.isNull() &
                    db.chatMessages.authorMembershipId.equals(s.membership.id).not() &
                    db.chatMessages.createdAt.isBiggerThanValue(since),
              )
              ..orderBy([OrderingTerm.asc(db.chatMessages.createdAt)]))
            .get();
    final out = <(Chat, ChatLine)>[];
    for (final r in rows) {
      final c = r.readTable(db.chats);
      final m = r.readTable(db.chatMessages);
      if (!await _inChat(c, s.person.id)) continue;
      if (m.createdAt.isBefore(await _chatReadAt(c.id))) continue;
      out.add((c, ChatLine(m, await _personOfMembership(m.authorMembershipId))));
    }
    return out;
  }

  /// Recordatorios elegidos para un plan en este dispositivo (null = los
  /// de siempre).
  Future<Set<String>?> eventReminders(String eventId) async {
    final raw = await sync.setting('recordar:$eventId');
    return raw == null ? null : raw.split(',').where((x) => x.isNotEmpty).toSet();
  }

  /// [kinds] null = los de siempre; vacío = ninguno.
  Future<void> setEventReminders(String eventId, Set<String>? kinds) async {
    if (kinds == null) {
      await (db.delete(db.settings)..where((t) => t.name.equals('recordar:$eventId'))).go();
    } else {
      await sync.setSetting('recordar:$eventId', kinds.join(','));
    }
  }

  Stream<Set<String>?> watchEventReminders(String eventId) => _watch([db.settings], () => eventReminders(eventId));

  /// Todos los recordatorios personalizados de este dispositivo.
  Future<Map<String, Set<String>>> allEventReminders() async {
    final rows = await (db.select(db.settings)..where((t) => t.name.like('recordar:%'))).get();
    return {
      for (final r in rows)
        r.name.substring('recordar:'.length): r.content.split(',').where((x) => x.isNotEmpty).toSet(),
    };
  }

  // ---------------------------------------------------------------- Avisos

  /// Planes a los que esta persona ya ha dicho si va.
  Future<Set<String>> answeredEventIds(String personId) async => (await (db.select(
    db.attendances,
  )..where((t) => t.personId.equals(personId))).get()).map((a) => a.eventId).toSet();

  /// Comentarios de otros en mis publicaciones posteriores a [since].
  Future<List<(CommentView, Post)>> newCommentsOnMyPosts(Session s, DateTime since) async {
    final q = db.select(db.comments).join([innerJoin(db.posts, db.posts.id.equalsExp(db.comments.postId))])
      ..where(
        db.posts.authorMembershipId.equals(s.membership.id) &
            db.comments.authorMembershipId.equals(s.membership.id).not() &
            db.comments.deletedAt.isNull() &
            db.comments.createdAt.isBiggerThanValue(since),
      )
      ..orderBy([OrderingTerm.asc(db.comments.createdAt)]);
    final rows = await q.get();
    return [
      for (final r in rows)
        (
          CommentView(r.readTable(db.comments), await _personOfMembership(r.readTable(db.comments).authorMembershipId)),
          r.readTable(db.posts),
        ),
    ];
  }

  /// Fotos guardadas en cápsulas que aún no se han abierto: no deben
  /// aparecer en Recuerdos ni en «Un día como hoy».
  Future<Set<String>> _sealedMediaIds() async {
    final now = DateTime.now();
    final q = db.select(db.capsuleMedia).join([
      innerJoin(db.capsules, db.capsules.id.equalsExp(db.capsuleMedia.capsuleId)),
    ])..where(db.capsules.opensAt.isBiggerThanValue(now) | db.capsules.deletedAt.isNotNull());
    final hidden = (await q.map((r) => r.readTable(db.capsuleMedia).mediaId).get()).toSet();
    // Las fotos enviadas por el chat se quedan en el chat: no salen en
    // Recuerdos salvo que alguien las publique o las meta en un álbum.
    final chat = await db
        .customSelect(
          'SELECT media_id FROM chat_messages WHERE media_id IS NOT NULL '
          'AND media_id NOT IN (SELECT media_id FROM post_media) '
          'AND media_id NOT IN (SELECT media_id FROM album_media)',
        )
        .map((r) => r.read<String>('media_id'))
        .get();
    return hidden..addAll(chat);
  }
}

/// Nombre de un parentesco según el género de la persona: «Tío», «Tía» o
/// «Tío o tía» si no se sabe. [role] es la forma en masculino.
String kinshipName(String role, String? gender) {
  const feminine = {
    'Abuelo': 'Abuela',
    'Padre': 'Madre',
    'Hermano': 'Hermana',
    'Tío': 'Tía',
    'Primo': 'Prima',
    'Hijo': 'Hija',
    'Nieto': 'Nieta',
    'Sobrino': 'Sobrina',
    'Pareja': 'Pareja',
  };
  final f = feminine[role] ?? role;
  if (gender == 'F') return f;
  if (gender == 'M' || f == role) return role;
  return '$role o ${f.toLowerCase()}';
}

class TreeData {
  const TreeData(this.persons, this.relationships);
  final Map<String, Person> persons;
  final List<Relationship> relationships;

  List<Person> _ids(Iterable<String> ids) => [
    for (final id in ids)
      if (persons[id] != null) persons[id]!,
  ];

  List<Person> parentsOf(String id) =>
      _ids(relationships.where((r) => r.kind == 'parent' && r.personB == id).map((r) => r.personA));
  List<Person> childrenOf(String id) =>
      _ids(relationships.where((r) => r.kind == 'parent' && r.personA == id).map((r) => r.personB));
  List<Person> partnersOf(String id) => _ids(
    relationships
        .where((r) => r.kind == 'partner' && (r.personA == id || r.personB == id))
        .map((r) => r.personA == id ? r.personB : r.personA),
  );

  /// Hermanos: comparten padre o madre, o se apuntaron como hermanos (y
  /// los hermanos de mis hermanos también lo son).
  List<Person> siblingsOf(String id) {
    final out = <String>{};
    final pending = [id];
    final seen = <String>{};
    while (pending.isNotEmpty) {
      final x = pending.removeLast();
      if (!seen.add(x)) continue;
      final found = <String>{
        for (final p in parentsOf(x)) ...childrenOf(p.id).map((c) => c.id),
        for (final r in relationships.where((r) => r.kind == 'sibling' && (r.personA == x || r.personB == x)))
          r.personA == x ? r.personB : r.personA,
      };
      out.addAll(found);
      pending.addAll(found);
    }
    out.remove(id);
    return _ids(out);
  }

  /// Tíos: hermanos de los padres y sus parejas (sin los propios padres).
  List<Person> auntsUnclesOf(String id) {
    final parents = {for (final p in parentsOf(id)) p.id};
    final out = <String>{};
    for (final p in parents) {
      for (final s in siblingsOf(p)) {
        out.add(s.id);
        out.addAll(partnersOf(s.id).map((x) => x.id));
      }
    }
    out.removeAll(parents);
    out.remove(id);
    return _ids(out);
  }

  /// Primos: hijos de los tíos (sin los hermanos ni uno mismo).
  List<Person> cousinsOf(String id) {
    final skip = {id, ...siblingsOf(id).map((p) => p.id)};
    final out = <String>{
      for (final t in auntsUnclesOf(id))
        for (final c in childrenOf(t.id))
          if (!skip.contains(c.id)) c.id,
    };
    return _ids(out);
  }

  Relationship? between(String a, String b) =>
      relationships.where((r) => (r.personA == a && r.personB == b) || (r.personA == b && r.personB == a)).firstOrNull;
}

class GrampsImportResult {
  const GrampsImportResult({
    required this.created,
    required this.matched,
    required this.enriched,
    required this.links,
    required this.facts,
  });
  final int created; // personas nuevas en el árbol
  final int matched; // ya estaban
  final int enriched; // de las que estaban, cuántas ganaron datos
  final int links; // parentescos revisados (los repetidos no se duplican)
  final int facts; // hechos nuevos (nacimientos, bodas, entierros…)
}

class GedcomImportResult {
  const GedcomImportResult(this.created, this.reused, this.links);
  final int created;
  final int reused;
  final int links;
}

class StoryView {
  const StoryView(this.story, this.narrator, this.recordedBy);
  final VoiceStory story;
  final Person narrator;
  final Person recordedBy;
}

/// Preguntas para animar a contar. Pensadas para los mayores.
const storyPrompts = [
  '¿Cómo os conocisteis?',
  '¿Cómo era la casa donde creciste?',
  '¿A qué jugabas de pequeño?',
  '¿Cuál fue tu primer trabajo?',
  '¿Cómo fue el día de tu boda?',
  '¿Qué recuerdas de tus abuelos?',
  '¿Cómo se celebraban las fiestas en el pueblo?',
  '¿Qué receta te enseñó tu madre?',
  '¿Cuál es el viaje que más recuerdas?',
  '¿Qué te hubiera gustado saber a nuestra edad?',
  '¿Cómo era un día normal cuando eras joven?',
  '¿Qué canción cantabais en casa?',
  '¿Cuál es el momento más feliz de tu vida?',
  '¿Qué travesura hiciste que nadie sabe?',
];

class SantaView {
  const SantaView({
    required this.draw,
    required this.participants,
    required this.exclusions,
    required this.assignments,
  });
  final SecretSanta draw;
  final List<Person> participants;
  final Set<(String, String)> exclusions;

  /// regalador -> receptor. Solo se enseña a cada uno lo suyo.
  final Map<String, String> assignments;

  bool get drawn => draw.drawnAt != null && assignments.isNotEmpty;
  Person? receiverOf(String giverId) {
    final id = assignments[giverId];
    return id == null ? null : participants.where((p) => p.id == id).firstOrNull;
  }
}

class QuestionView {
  const QuestionView(this.question, this.answers, {this.proposer, required this.answeredByMe});
  final WeeklyQuestion question;
  final List<(QuestionAnswer, Person)> answers;
  final Person? proposer;
  final bool answeredByMe;
}

/// Preguntas para cuando nadie de la familia ha propuesto una.
const questionBank = [
  '¿Qué comida de la abuela debería ser patrimonio nacional?',
  '¿Cuál es el mejor viaje que habéis hecho en familia?',
  '¿Qué canción os recuerda a un verano concreto?',
  '¿Qué travesura de pequeño nunca llegó a saberse?',
  '¿Cuál es el plato que mejor te sale?',
  '¿Qué consejo de un abuelo sigues aplicando?',
  '¿Qué película habéis visto más veces en casa?',
  '¿Cuál era tu juguete favorito de pequeño?',
  '¿Qué tradición familiar no te gustaría que se perdiera?',
  '¿Cuál es la anécdota de familia que más se cuenta en las cenas?',
  '¿A qué olía la casa de los abuelos?',
  '¿Qué querías ser de mayor cuando tenías diez años?',
  '¿Cuál ha sido la Navidad más especial que recuerdas?',
  '¿Qué lugar te gustaría visitar con toda la familia?',
  '¿Quién de la familia cuenta mejor los chistes?',
  '¿Qué objeto de la familia guardarías para siempre?',
  '¿Cuál fue tu primer trabajo y qué aprendiste?',
  '¿Qué receta familiar te gustaría aprender a hacer?',
  '¿Qué te hace sentir en casa?',
  '¿Cuál es tu recuerdo más antiguo?',
  '¿Qué palabra o expresión solo se dice en nuestra familia?',
  '¿Qué es lo más valiente que has hecho?',
  '¿Qué libro o historia te marcó de pequeño?',
  '¿Qué harías un domingo perfecto?',
  '¿Qué mote tenías de pequeño y por qué?',
  '¿Qué te enseñaron tus padres sin darse cuenta?',
  '¿Cómo os conocisteis los mayores de la familia?',
  '¿Qué foto antigua de la familia te gustaría volver a ver?',
  '¿Qué es lo que más te ha hecho reír este año?',
  '¿A quién de la familia admiras y por qué?',
];

class ListSummary {
  const ListSummary(this.list, this.owner, this.total, this.done);
  final FamilyList list;
  final Person? owner;
  final int total;
  final int done;
  bool get isWishes => list.kind == 'wishes';
}

class ListDetail {
  const ListDetail(this.list, this.owner, this.items);
  final FamilyList list;
  final Person? owner;
  final List<ListItem> items;
  bool get isWishes => list.kind == 'wishes';
}

class CapsuleView {
  const CapsuleView({
    required this.capsule,
    required this.author,
    required this.recipients,
    required this.media,
    required this.isMine,
    required this.myPersonId,
  });
  final Capsule capsule;
  final Person author;

  /// Vacía = para toda la familia.
  final List<Person> recipients;
  final List<MediaFile> media;
  final bool isMine;
  final String myPersonId;

  bool get isOpen => !capsule.opensAt.isAfter(DateTime.now());
  bool get isForMe => isAddressedToMe || isMine;

  /// Va dirigida a mí (o a toda la familia), sin contar que la escribí yo.
  bool get isAddressedToMe => recipients.isEmpty || recipients.any((p) => p.id == myPersonId);

  /// Antes de abrirse, solo el autor ve el contenido.
  bool get canSeeContent => isMine || (isOpen && isForMe);
}

enum ActivityKind {
  post,
  comment,
  event,
  eventChanged,
  attendance,
  joined,
  tagged,
  mention,
  claim,
  capsule,
  album,
  list,
  birthday,
  question,
  reaction,
  suggestion,
  adminDevice,
}

/// Una novedad de la bandeja: «Ana ha comentado tu publicación».
class ActivityItem {
  const ActivityItem(this.key, this.kind, this.at, this.who, this.text, {this.detail, this.targetId});

  /// Clave estable: no se avisa dos veces de lo mismo.
  final String key;
  final ActivityKind kind;
  final DateTime at;
  final Person who;
  final String text;
  final String? detail;
  final String? targetId;
}

/// Texto de una nota de voz (lo ven las versiones antiguas y los avisos).
const voiceNoteText = '🎤 Nota de voz';

class ChatLine {
  const ChatLine(this.message, this.author, {this.media, this.replyTo, this.reactions = const []});
  final ChatMessage message;
  final Person author;
  final MediaFile? media;
  final ChatLine? replyTo;

  /// Reacciones al mensaje: (emoji, quién, si es mía).
  final List<({String kind, Person who, bool mine})> reactions;

  bool get isVoice => message.audioPath != null;
  bool get isDocument => message.filePath != null;
}

/// Silenciada «para siempre».
final chatMutedForever = DateTime(9999);

class ChatSummary {
  const ChatSummary(this.chat, this.last, this.unread, this.members);
  final Chat chat;
  final ChatLine? last;
  final int unread;
  final List<Person> members;
}

class ChatDetail {
  const ChatDetail(
    this.chat,
    this.lines,
    this.members, {
    this.receipts = (delivered: null, read: null, alone: true),
    this.pinned,
  });
  final Chat chat;
  final List<ChatLine> lines;
  final List<Person> members;

  /// El mensaje fijado arriba, si hay.
  final ChatLine? pinned;

  /// Hasta cuándo ha llegado y han leído todos los demás.
  final ({DateTime? delivered, DateTime? read, bool alone}) receipts;

  /// 1 = enviado, 2 = ha llegado a todos, 3 = lo han visto todos.
  int ticksFor(ChatMessage m) {
    if (receipts.alone) return 1;
    bool upTo(DateTime? t) => t != null && !t.isBefore(m.createdAt);
    if (upTo(receipts.read)) return 3;
    if (upTo(receipts.delivered)) return 2;
    return 1;
  }
}

String fmtWeekdayShort(DateTime d) => const ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'][d.weekday - 1];
