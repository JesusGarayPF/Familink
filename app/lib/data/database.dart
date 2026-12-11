// Modelo de datos local (SQLite vía Drift).
//
// Refleja el documento de alcance del MVP: Persona separada de Usuario,
// todo el contenido cuelga de una Familia a través de una Membresía, y el
// archivo físico (MediaFiles) va separado de dónde se usa (PostMedia,
// AlbumMedia) y de en qué dispositivos está (FileLocations).
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

part 'database.g.dart';

@DataClassName('Family')
class Families extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  // v15: cuántas preguntas salen cada semana (lo elige la familia).
  IntColumn get questionsPerWeek => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Person')
class Persons extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get nickname => text().nullable()();
  DateTimeColumn get birthDate => dateTime().nullable()();
  BoolColumn get deceased => boolean().withDefault(const Constant(false))();
  TextColumn get photoPath => text().nullable()();

  /// Solo está en el árbol genealógico (p. ej. un bisabuelo importado):
  /// no sale en el carrusel, ni en la lista de Familia, ni en avisos.
  BoolColumn get treeOnly => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  /// 'M', 'F' o null (sin dato). Lo usa el árbol para decir padre/madre.
  TextColumn get gender => text().nullable()();

  /// El nombre de pila, si se escribió aparte de los apellidos ([name] es
  /// siempre el nombre completo).
  TextColumn get givenName => text().nullable()();

  /// Notas de la historia familiar (p. ej. importadas de Gramps).
  TextColumn get notes => text().nullable()();

  /// Identificador de la persona en Gramps: al volver a importar el mismo
  /// árbol se reconoce a cada uno aunque haya cambiado el nombre.
  TextColumn get grampsRef => text().nullable()();

  /// v21: quién creó la ficha (para «Perfil creado por…»; null en las
  /// antiguas y en las importadas).
  TextColumn get createdByMembershipId => text().nullable()();

  /// v21: si su cumpleaños sale en el calendario. Null: sí para quien
  /// tiene cuenta, no para quien no la tiene.
  BoolColumn get showBirthday => boolean().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Hechos de la vida de una persona para el árbol: nacimiento, bautizo,
/// boda, fallecimiento, entierro… La fecha va como texto porque en
/// genealogía muchas son incompletas («hacia 1680», «marzo de 1901»).
@DataClassName('PersonFact')
/// Fecha señalada (aniversario de boda, el santo de la abuela, el día que
/// llegó el perro…): solo un aviso, se repite cada año.
@DataClassName('SpecialDate')
class SpecialDates extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get title => text()();

  /// Clave del icono (ver specialDateIcons).
  TextColumn get icon => text()();
  IntColumn get month => integer()();
  IntColumn get day => integer()();

  /// Año de origen, si se sabe (para «Hace 40 años»).
  IntColumn get year => integer().nullable()();
  TextColumn get note => text().nullable()();

  /// Quién la ve: lista JSON de ids de persona; null, toda la familia.
  TextColumn get visibleTo => text().nullable()();
  TextColumn get createdByMembershipId => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Sugerencia de un dato que solo puede fijar otra persona: la fecha de una
/// foto (la fija quien la subió) o un dato de un perfil sin cuenta (lo fija
/// quien lo creó). También los avisos de «¿Algo no está bien?» del árbol.
@DataClassName('Suggestion')
class Suggestions extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();

  /// 'media' (una foto) o 'person' (una ficha).
  TextColumn get targetKind => text()();
  TextColumn get targetId => text()();

  /// 'date' (fecha de la foto), 'birthDate', 'nickname', 'name', 'gender',
  /// 'deathDate', 'note' o 'report' (algo está mal en el árbol).
  TextColumn get field => text()();

  /// El valor propuesto (fechas en ISO; con [precision] como en Posts).
  TextColumn get value => text()();
  TextColumn get precision => text().nullable()();
  TextColumn get authorMembershipId => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// 'pendiente', 'aceptada', 'descartada' o 'retirada'.
  TextColumn get status => text()();
  DateTimeColumn get decidedAt => dateTime().nullable()();
  TextColumn get decidedByMembershipId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class PersonFacts extends Table {
  TextColumn get id => text()();
  TextColumn get personId => text()();

  /// birth, baptism, marriage, divorce, death, burial, emigration u otro
  /// texto libre (el tipo tal como venía).
  TextColumn get kind => text()();

  /// Fecha legible («10 ene 1644», «hacia 1680») y otra para ordenar
  /// («1644-01-10»).
  TextColumn get dateText => text().nullable()();
  TextColumn get sortDate => text().nullable()();
  TextColumn get place => text().nullable()();
  TextColumn get description => text().nullable()();

  /// Con quién (en una boda, la pareja).
  TextColumn get withPersonId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// «Soy yo»: alguien dice que una ficha del árbol es la suya. Un admin lo
/// aprueba y las dos fichas se unen sin perder nada (ver
/// `Repository.mergePersons`).
@DataClassName('PersonClaim')
class PersonClaims extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();

  /// La ficha del árbol que se reclama.
  TextColumn get personId => text()();

  /// Quien la reclama (su ficha de la app).
  TextColumn get claimantId => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// 'pendiente', 'aprobada' o 'rechazada'.
  TextColumn get status => text()();
  DateTimeColumn get decidedAt => dateTime().nullable()();
  TextColumn get decidedByMembershipId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Datos personales restringidos: solo los ven la propia persona, sus
/// tutores y los admins.
@DataClassName('PrivateDetail')
class PrivateDetails extends Table {
  TextColumn get personId => text()();
  TextColumn get allergies => text().nullable()();
  TextColumn get sizes => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get phone => text().nullable()();

  @override
  Set<Column> get primaryKey => {personId};
}

/// Una persona con cuenta. Las personas sin fila aquí no tienen cuenta
/// (bebés, abuelos sin móvil, fallecidos).
@DataClassName('AppUser')
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get personId => text().unique()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Persona dentro de una familia. Nunca se borra: se da de baja (leftAt),
/// así la autoría histórica se conserva.
@DataClassName('Membership')
class Memberships extends Table {
  TextColumn get id => text()();
  TextColumn get personId => text()();
  TextColumn get familyId => text()();
  TextColumn get role => text()(); // 'admin' | 'member'
  DateTimeColumn get joinedAt => dateTime()();
  DateTimeColumn get leftAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// v22: clave con la que firma cada dispositivo (Ed25519; el id es la clave
/// pública en base64). La privada no sale del dispositivo. Para que sirva
/// para administrar, otro dispositivo de admin tiene que confirmarla
/// (`key_approvals`), salvo la primera de cada admin de partida.
@DataClassName('DeviceKey')
class DeviceKeys extends Table {
  TextColumn get id => text()();
  TextColumn get membershipId => text()();
  TextColumn get deviceName => text()();
  IntColumn get createdAt => integer()(); // milisegundos

  @override
  Set<Column> get primaryKey => {id};
}

/// v22: «este dispositivo es de Fulano» (confirmar) o «ya no vale» (baja),
/// firmado por un dispositivo de admin.
@DataClassName('KeyApproval')
class KeyApprovals extends Table {
  TextColumn get id => text()();
  TextColumn get keyId => text()();
  TextColumn get membershipId => text()(); // de quién es el dispositivo
  TextColumn get action => text()(); // 'confirmar' | 'baja'
  TextColumn get signerMembershipId => text()();
  TextColumn get signerKeyId => text()();
  TextColumn get signature => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// v22: «Fulano es admin (o deja de serlo)», firmado por un dispositivo de
/// admin. Sin una de estas, nadie acepta un cambio de rol (ver
/// `sync/role_guard.dart`).
@DataClassName('RoleGrant')
class RoleGrants extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get membershipId => text()();
  TextColumn get role => text()();
  TextColumn get signerMembershipId => text()();
  TextColumn get signerKeyId => text()();
  TextColumn get signature => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Guardianship')
class Guardianships extends Table {
  TextColumn get guardianId => text()();
  TextColumn get wardId => text()();

  @override
  Set<Column> get primaryKey => {guardianId, wardId};
}

@DataClassName('Device')
class Devices extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isThisDevice => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Post')
class Posts extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get authorMembershipId => text()();
  TextColumn get body => text().withDefault(const Constant(''))();
  DateTimeColumn get memoryDate => dateTime()();
  DateTimeColumn get publishedAt => dateTime()();
  DateTimeColumn get editedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  // v12: cuánto se sabe de la fecha del recuerdo: 'month' (vale el mes),
  // 'year' (solo el año) o 'unknown' (no se sabe). Vacío: el día exacto.
  TextColumn get datePrecision => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// El archivo físico. Tres fechas: captura (EXIF), recuerdo (editable)
/// y subida (createdAt).
@DataClassName('MediaFile')
class MediaFiles extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get authorMembershipId => text()();
  TextColumn get sha256 => text().unique()();
  TextColumn get mimeType => text()();
  IntColumn get sizeBytes => integer()();
  DateTimeColumn get capturedAt => dateTime().nullable()();
  DateTimeColumn get memoryDate => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get originalPath => text()();
  TextColumn get thumbPath => text()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  // v12: como en Posts.
  TextColumn get datePrecision => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PostMediaLink')
class PostMedia extends Table {
  TextColumn get postId => text()();
  TextColumn get mediaId => text()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {postId, mediaId};
}

/// Dónde existe una copia física de cada archivo.
@DataClassName('FileLocation')
class FileLocations extends Table {
  TextColumn get mediaId => text()();
  TextColumn get deviceId => text()();
  DateTimeColumn get verifiedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {mediaId, deviceId};
}

@DataClassName('Album')
class Albums extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get authorMembershipId => text()();
  TextColumn get title => text()();
  BoolColumn get collaborative => boolean().withDefault(const Constant(true))();
  TextColumn get sortMode => text().withDefault(const Constant('date'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AlbumMediaLink')
class AlbumMedia extends Table {
  TextColumn get albumId => text()();
  TextColumn get mediaId => text()();
  IntColumn get position => integer()();
  TextColumn get addedByMembershipId => text()();

  @override
  Set<Column> get primaryKey => {albumId, mediaId};
}

@DataClassName('Tag')
class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get personId => text()();
  TextColumn get postId => text().nullable()();
  TextColumn get mediaId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Comment')
class Comments extends Table {
  TextColumn get id => text()();
  TextColumn get postId => text()();
  TextColumn get authorMembershipId => text()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  // v15: comentarios de voz.
  TextColumn get audioPath => text().nullable()();
  IntColumn get audioSeconds => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Reacción a un comentario (v15): una por membresía; puede ser un emoji o
/// una pegatina de la familia («sticker:<id>»).
@DataClassName('CommentReaction')
class CommentReactions extends Table {
  TextColumn get commentId => text()();
  TextColumn get membershipId => text()();
  TextColumn get kind => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {commentId, membershipId};
}

/// Pegatina hecha por alguien de la familia (v15), para reaccionar.
@DataClassName('Sticker')
class Stickers extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get name => text()();
  TextColumn get photoPath => text()();
  TextColumn get createdByMembershipId => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Última posición que una persona comparte con la familia (v15). Solo
/// existe mientras ella tiene activado «Compartir mi ubicación».
@DataClassName('PersonLocation')
class PersonLocations extends Table {
  TextColumn get personId => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get accuracy => real().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {personId};
}

/// Publicación de otra persona que alguien añade a su muro (v15): por
/// ejemplo, una en la que la han etiquetado.
@DataClassName('WallShare')
class WallShares extends Table {
  TextColumn get postId => text()();
  TextColumn get personId => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {postId, personId};
}

/// Una reacción por membresía y publicación. [kind] es el emoji elegido
/// entre las reacciones de la familia.
@DataClassName('Reaction')
class Reactions extends Table {
  TextColumn get postId => text()();
  TextColumn get membershipId => text()();
  TextColumn get kind => text().withDefault(const Constant('❤️'))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {postId, membershipId};
}

@DataClassName('FamilyEvent')
class Events extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get title => text()();
  TextColumn get location => text().nullable()();
  DateTimeColumn get startsAt => dateTime()();
  BoolColumn get allDay => boolean().withDefault(const Constant(false))();
  TextColumn get createdByMembershipId => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  // v9: detalles del plan y última edición (para avisar de cambios).
  TextColumn get notes => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  TextColumn get updatedByMembershipId => text().nullable()();
  // v12: a quién se invita (lista JSON de ids de persona; vacío: a toda la
  // familia) y cuándo se canceló (el plan sigue visible, tachado).
  TextColumn get invitees => text().nullable()();
  DateTimeColumn get cancelledAt => dateTime().nullable()();
  // v15: lo de antes de un cambio (se ve tachado junto a lo nuevo), la nota
  // de quien lo cancela y si la fecha aún se está votando.
  DateTimeColumn get previousStartsAt => dateTime().nullable()();
  TextColumn get previousLocation => text().nullable()();
  TextColumn get cancelNote => text().nullable()();
  BoolColumn get dateOpen => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Attendance')
class Attendances extends Table {
  TextColumn get eventId => text()();
  TextColumn get personId => text()();
  TextColumn get response => text()(); // 'yes' | 'no' | 'maybe'
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {eventId, personId};
}

@DataClassName('AuditEntry')
class AuditEntries extends Table {
  TextColumn get id => text()();
  TextColumn get membershipId => text()();
  TextColumn get action => text()();
  TextColumn get targetId => text().nullable()();
  DateTimeColumn get at => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Lista compartida: la compra, la maleta, tareas… o una lista de deseos
/// de una persona (kind = 'wishes', ownerPersonId = de quién son).
@DataClassName('FamilyList')
class FamilyLists extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get authorMembershipId => text()();
  TextColumn get title => text()();
  TextColumn get kind => text().withDefault(const Constant('normal'))();
  TextColumn get ownerPersonId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// v11: el plan al que pertenece («Qué lleva cada uno» de una comida).
  TextColumn get eventId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ListItem')
class ListItems extends Table {
  TextColumn get id => text()();
  TextColumn get listId => text()();
  TextColumn get body => text()();
  TextColumn get note => text().nullable()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  TextColumn get assigneePersonId => text().nullable()();

  /// Solo en listas de deseos: quién se encarga del regalo. El dueño de la
  /// lista no lo ve.
  TextColumn get reservedByPersonId => text().nullable()();
  IntColumn get position => integer()();
  TextColumn get createdByMembershipId => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cápsula del tiempo: mensaje y fotos que no se ven hasta [opensAt].
/// Antes de abrirse solo su autor ve contenido y destinatarios.
@DataClassName('Capsule')
class Capsules extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get authorMembershipId => text()();
  TextColumn get title => text()();
  TextColumn get message => text().withDefault(const Constant(''))();
  DateTimeColumn get opensAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Sin filas = para toda la familia.
@DataClassName('CapsuleRecipient')
class CapsuleRecipients extends Table {
  TextColumn get capsuleId => text()();
  TextColumn get personId => text()();

  @override
  Set<Column> get primaryKey => {capsuleId, personId};
}

@DataClassName('CapsuleMediaLink')
class CapsuleMedia extends Table {
  TextColumn get capsuleId => text()();
  TextColumn get mediaId => text()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {capsuleId, mediaId};
}

/// Las reacciones que usa cada familia (las elige y edita un admin).
@DataClassName('ReactionKind')
class ReactionKinds extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get emoji => text()();
  TextColumn get label => text()();
  IntColumn get position => integer()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Pregunta de la semana. Con [weekStart] = la semana en la que sale;
/// sin él, es una propuesta de alguien de la familia que espera su turno.
@DataClassName('WeeklyQuestion')
class WeeklyQuestions extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get body => text()();
  DateTimeColumn get weekStart => dateTime().nullable()();
  TextColumn get proposedByMembershipId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('QuestionAnswer')
class QuestionAnswers extends Table {
  TextColumn get id => text()();
  TextColumn get questionId => text()();
  TextColumn get authorMembershipId => text()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// v21: una foto con la respuesta (un MediaFile).
  TextColumn get mediaId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Amigo invisible: un sorteo de regalos entre participantes.
@DataClassName('SecretSanta')
class SecretSantas extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get title => text()();
  TextColumn get budget => text().nullable()();
  DateTimeColumn get exchangeDate => dateTime().nullable()();
  TextColumn get createdByMembershipId => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get drawnAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  /// v11: el plan en el que se intercambian los regalos (Nochebuena).
  TextColumn get eventId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SantaParticipant')
class SantaParticipants extends Table {
  TextColumn get drawId => text()();
  TextColumn get personId => text()();

  @override
  Set<Column> get primaryKey => {drawId, personId};
}

/// Parejas que no pueden tocarse entre sí (p. ej. un matrimonio).
@DataClassName('SantaExclusion')
class SantaExclusions extends Table {
  TextColumn get drawId => text()();
  TextColumn get personA => text()();
  TextColumn get personB => text()();

  @override
  Set<Column> get primaryKey => {drawId, personA, personB};
}

/// Resultado del sorteo. La app solo enseña a cada uno su fila.
@DataClassName('SantaAssignment')
class SantaAssignments extends Table {
  TextColumn get drawId => text()();
  TextColumn get giverPersonId => text()();
  TextColumn get receiverPersonId => text()();

  @override
  Set<Column> get primaryKey => {drawId, giverPersonId};
}

/// Historia hablada: alguien (a menudo un abuelo) cuenta algo y se graba.
@DataClassName('VoiceStory')
class VoiceStories extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get narratorPersonId => text()();
  TextColumn get recordedByMembershipId => text()();
  TextColumn get prompt => text()();
  TextColumn get sha256 => text()();
  TextColumn get audioPath => text()();
  IntColumn get durationSeconds => integer()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Conversación. kind = 'family' (toda la familia; no tiene lista de
/// miembros) o 'group' (solo quien está en ChatMembers), al estilo de las
/// comunidades de WhatsApp.
@DataClassName('Chat')
class Chats extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get title => text()();
  TextColumn get emoji => text().withDefault(const Constant('💬'))();
  TextColumn get photoPath => text().nullable()(); // foto del grupo (miniatura)
  TextColumn get kind => text()();
  TextColumn get createdByMembershipId => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  // v22: mensaje fijado arriba de la conversación (para todos).
  TextColumn get pinnedMessageId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ChatMember')
class ChatMembers extends Table {
  TextColumn get chatId => text()();
  TextColumn get personId => text()();
  DateTimeColumn get joinedAt => dateTime()();
  DateTimeColumn get leftAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {chatId, personId};
}

@DataClassName('ChatMessage')
class ChatMessages extends Table {
  TextColumn get id => text()();
  TextColumn get chatId => text()();
  TextColumn get authorMembershipId => text()();
  TextColumn get body => text()();
  TextColumn get mediaId => text().nullable()(); // foto adjunta
  TextColumn get replyToId => text().nullable()();
  // Nota de voz (en el archivo, como las historias habladas).
  TextColumn get audioPath => text().nullable()();
  IntColumn get audioSeconds => integer().nullable()();
  // v14: documento adjunto (PDF, Word…): ruta en el archivo y su nombre.
  TextColumn get filePath => text().nullable()();
  TextColumn get fileName => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  // v20: copiado de otra conversación («Reenviado»).
  BoolColumn get forwarded => boolean().withDefault(const Constant(false))();
  // v22: cuándo lo cambió su autor («editado»).
  DateTimeColumn get editedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Hasta cuándo le han llegado y ha leído cada persona una conversación
/// (v20). Sirve para los ticks: uno, enviado; dos, ha llegado a todos;
/// dos azules, lo han visto todos.
@DataClassName('ChatRead')
class ChatReads extends Table {
  TextColumn get chatId => text()();
  TextColumn get personId => text()();
  DateTimeColumn get deliveredAt => dateTime().nullable()();
  DateTimeColumn get readAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {chatId, personId};
}

/// Fecha posible de un plan cuya fecha se vota (v15).
@DataClassName('EventDateOption')
class EventDateOptions extends Table {
  TextColumn get id => text()();
  TextColumn get eventId => text()();
  DateTimeColumn get startsAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Voto de una persona a una fecha posible (puede votar varias).
@DataClassName('EventDateVote')
class EventDateVotes extends Table {
  TextColumn get optionId => text()();
  TextColumn get personId => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {optionId, personId};
}

/// Reacción a un mensaje del chat (una por persona; tocar otra la cambia).
@DataClassName('ChatReaction')
class ChatReactions extends Table {
  TextColumn get messageId => text()();
  TextColumn get membershipId => text()();
  TextColumn get kind => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {messageId, membershipId};
}

/// Parentesco. kind = 'parent' (A es padre o madre de B), 'partner' o
/// 'sibling' (hermanos sin padres conocidos en el árbol).
@DataClassName('Relationship')
class Relationships extends Table {
  TextColumn get id => text()();
  TextColumn get familyId => text()();
  TextColumn get personA => text()();
  TextColumn get personB => text()();
  TextColumn get kind => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Nodos familiares: equipos de escritorio de los admins que hacen de
/// servidor y guardan la copia maestra. Se sincroniza, así cada móvil
/// aprende solo a qué direcciones conectarse.
@DataClassName('FamilyNode')
class Nodes extends Table {
  TextColumn get id => text()(); // id del dispositivo
  TextColumn get name => text()();
  TextColumn get urls => text()(); // lista JSON de direcciones
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Ajustes de cada persona (p. ej. qué avisos quiere). Se sincronizan: son
/// los mismos en todos sus dispositivos y un admin puede cambiarlos.
@DataClassName('PersonSetting')
class PersonSettings extends Table {
  TextColumn get personId => text()();
  TextColumn get name => text()();
  TextColumn get content => text()();

  @override
  Set<Column> get primaryKey => {personId, name};
}

/// Ajustes de este dispositivo. Nunca se sincroniza.
@DataClassName('Setting')
class Settings extends Table {
  TextColumn get name => text()();
  TextColumn get content => text()();

  @override
  Set<Column> get primaryKey => {name};
}

@DriftDatabase(
  tables: [
    DeviceKeys,
    KeyApprovals,
    RoleGrants,
    SpecialDates,
    Suggestions,
    ChatReads,
    PersonClaims,
    PersonFacts,
    PersonLocations,
    CommentReactions,
    Stickers,
    WallShares,
    EventDateOptions,
    EventDateVotes,
    Families,
    Persons,
    PrivateDetails,
    Users,
    Memberships,
    Guardianships,
    Devices,
    Posts,
    MediaFiles,
    PostMedia,
    FileLocations,
    Albums,
    AlbumMedia,
    Tags,
    Comments,
    Reactions,
    Events,
    Attendances,
    AuditEntries,
    Nodes,
    FamilyLists,
    ListItems,
    Capsules,
    CapsuleRecipients,
    CapsuleMedia,
    ReactionKinds,
    WeeklyQuestions,
    QuestionAnswers,
    SecretSantas,
    SantaParticipants,
    SantaExclusions,
    SantaAssignments,
    VoiceStories,
    Relationships,
    Chats,
    ChatMembers,
    ChatMessages,
    ChatReactions,
    PersonSettings,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'familia',
              native: const DriftNativeOptions(shareAcrossIsolates: true, setup: _setupConnection),
            ),
      );

  /// Si otra conexión (la tarea de fondo de Android) está escribiendo, se
  /// espera en vez de fallar con «database is locked».
  static void _setupConnection(CommonDatabase db) {
    db.execute('PRAGMA busy_timeout = 15000');
  }

  /// Añade la columna solo si falta (la migración se puede repetir).
  Future<void> _addColumn(Migrator m, TableInfo table, GeneratedColumn column) async {
    final cols = await customSelect('PRAGMA table_info(${table.actualTableName})').get();
    if (cols.any((r) => r.read<String>('name') == column.name)) return;
    try {
      await m.addColumn(table, column);
    } catch (e) {
      // Otra conexión la acaba de añadir (comprobar y añadir no es atómico).
      if (!'$e'.contains('duplicate column')) rethrow;
    }
  }

  /// Crea la tabla solo si falta.
  Future<void> _createTable(Migrator m, TableInfo table) async {
    final found = await customSelect(
      "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable.withString(table.actualTableName)],
    ).getSingleOrNull();
    if (found != null) return;
    try {
      await m.createTable(table);
    } catch (e) {
      if (!'$e'.contains('already exists')) rethrow;
    }
  }

  @override
  int get schemaVersion => 22;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await _createTable(m, nodes);
      if (from < 3) {
        for (final TableInfo t in [familyLists, listItems, capsules, capsuleRecipients, capsuleMedia]) {
          await _createTable(m, t);
        }
      }
      if (from < 4) {
        await _addColumn(m, reactions, reactions.kind);
        await _createTable(m, reactionKinds);
      }
      if (from < 5) {
        await _createTable(m, weeklyQuestions);
        await _createTable(m, questionAnswers);
      }
      if (from < 6) {
        for (final TableInfo t in [secretSantas, santaParticipants, santaExclusions, santaAssignments]) {
          await _createTable(m, t);
        }
      }
      if (from < 7) await _createTable(m, voiceStories);
      if (from < 8) {
        await _addColumn(m, persons, persons.treeOnly);
        await _createTable(m, relationships);
      }
      if (from < 9) {
        await _addColumn(m, events, events.notes);
        await _addColumn(m, events, events.updatedAt);
        await _addColumn(m, events, events.updatedByMembershipId);
        for (final TableInfo t in [chats, chatMembers, chatMessages]) {
          await _createTable(m, t);
        }
      }
      if (from < 10) {
        await _createTable(m, personSettings);
        await _addColumn(m, chats, chats.photoPath);
      }
      if (from < 11) {
        await _addColumn(m, familyLists, familyLists.eventId);
        await _addColumn(m, secretSantas, secretSantas.eventId);
      }
      if (from < 12) {
        await _addColumn(m, posts, posts.datePrecision);
        await _addColumn(m, mediaFiles, mediaFiles.datePrecision);
        await _addColumn(m, events, events.invitees);
        await _addColumn(m, events, events.cancelledAt);
      }
      if (from < 13) {
        await _addColumn(m, chatMessages, chatMessages.audioPath);
        await _addColumn(m, chatMessages, chatMessages.audioSeconds);
        await _createTable(m, chatReactions);
      }
      if (from < 14) {
        await _addColumn(m, chatMessages, chatMessages.filePath);
        await _addColumn(m, chatMessages, chatMessages.fileName);
      }
      // v16 repite lo de v15 sin fallar si ya está: alguna compilación de
      // prueba llegó a v15 sin todas las tablas, y en Android la tarea de
      // fondo puede abrir la base de datos a la vez que la app.
      if (from < 16) {
        await _addColumn(m, families, families.questionsPerWeek);
        await _addColumn(m, events, events.previousStartsAt);
        await _addColumn(m, events, events.previousLocation);
        await _addColumn(m, events, events.cancelNote);
        await _addColumn(m, events, events.dateOpen);
        await _addColumn(m, comments, comments.audioPath);
        await _addColumn(m, comments, comments.audioSeconds);
        await _createTable(m, commentReactions);
        await _createTable(m, stickers);
        await _createTable(m, wallShares);
        await _createTable(m, personLocations);
        await _createTable(m, eventDateOptions);
        await _createTable(m, eventDateVotes);
      }
      if (from < 17) {
        await _addColumn(m, persons, persons.gender);
        await _addColumn(m, persons, persons.notes);
        await _addColumn(m, persons, persons.grampsRef);
        await _createTable(m, personFacts);
      }
      if (from < 18) await _createTable(m, personClaims);
      if (from < 19) {
        await _addColumn(m, persons, persons.givenName);
      }
      if (from < 20) {
        await _addColumn(m, chatMessages, chatMessages.forwarded);
        await _createTable(m, chatReads);
      }
      if (from < 21) {
        await _addColumn(m, persons, persons.createdByMembershipId);
        await _addColumn(m, persons, persons.showBirthday);
        await _addColumn(m, questionAnswers, questionAnswers.mediaId);
        await _createTable(m, specialDates);
        await _createTable(m, suggestions);
      }
      if (from < 22) {
        await _addColumn(m, chats, chats.pinnedMessageId);
        await _addColumn(m, chatMessages, chatMessages.editedAt);
        await _createTable(m, deviceKeys);
        await _createTable(m, keyApprovals);
        await _createTable(m, roleGrants);
      }
    },
    beforeOpen: (_) async {
      // Para abrir un chat largo sin leer todos sus mensajes.
      await customStatement('CREATE INDEX IF NOT EXISTS idx_chat_messages_chat ON chat_messages (chat_id, created_at)');
      await ensureSyncSchema(this);
    },
  );
}

/// Tablas que nunca salen del dispositivo.
const localOnlyTables = {'settings'};

/// Crea (si faltan) las tablas del registro de cambios y los disparadores
/// que apuntan cada fila tocada en `sync_pending`. Mientras se aplican
/// cambios recibidos, `sync_flag.applying = 1` y los disparadores callan.
Future<void> ensureSyncSchema(GeneratedDatabase db) async {
  const ddl = [
    'CREATE TABLE IF NOT EXISTS sync_changes (origin TEXT NOT NULL, seq INTEGER NOT NULL, '
        'hlc TEXT NOT NULL, tbl TEXT NOT NULL, pk TEXT NOT NULL, data TEXT, PRIMARY KEY (origin, seq))',
    'CREATE TABLE IF NOT EXISTS sync_versions (tbl TEXT NOT NULL, pk TEXT NOT NULL, hlc TEXT NOT NULL, '
        'PRIMARY KEY (tbl, pk))',
    'CREATE TABLE IF NOT EXISTS sync_pending (tbl TEXT NOT NULL, pk TEXT NOT NULL, PRIMARY KEY (tbl, pk))',
    'CREATE TABLE IF NOT EXISTS sync_flag (id INTEGER PRIMARY KEY CHECK (id = 1), applying INTEGER NOT NULL)',
    'INSERT OR IGNORE INTO sync_flag VALUES (1, 0)',
    'UPDATE sync_flag SET applying = 0',
    'CREATE TABLE IF NOT EXISTS sync_peers (url TEXT PRIMARY KEY, last_ok INTEGER, last_error TEXT)',
  ];
  for (final s in ddl) {
    await db.customStatement(s);
  }
  for (final t in db.allTables) {
    final name = t.actualTableName;
    if (localOnlyTables.contains(name)) continue;
    final pk = t.$primaryKey.map((c) => c.name).toList();
    for (final (event, ref) in [('INSERT', 'NEW'), ('UPDATE', 'NEW'), ('DELETE', 'OLD')]) {
      final keys = pk.map((c) => '$ref.$c').join(', ');
      // Versión 1 usaba «INSERT OR IGNORE», pero dentro de un disparador
      // SQLite aplica la regla de conflicto de la sentencia exterior (p. ej.
      // un upsert) y fallaba. Se sustituye por una comprobación explícita.
      await db.customStatement('DROP TRIGGER IF EXISTS sync_${event.toLowerCase()}_$name');
      await db.customStatement(
        'CREATE TRIGGER IF NOT EXISTS sync2_${event.toLowerCase()}_$name AFTER $event ON $name '
        'WHEN (SELECT applying FROM sync_flag) = 0 BEGIN '
        "INSERT INTO sync_pending SELECT '$name', json_array($keys) "
        "WHERE NOT EXISTS (SELECT 1 FROM sync_pending WHERE tbl = '$name' AND pk = json_array($keys)); END",
      );
    }
  }
  // Lo que ya existía antes de la sincronización entra una sola vez.
  final done = await db.customSelect("SELECT 1 FROM settings WHERE name = 'sync_backfilled'").getSingleOrNull();
  if (done == null) {
    for (final t in db.allTables) {
      final name = t.actualTableName;
      if (localOnlyTables.contains(name)) continue;
      final keys = t.$primaryKey.map((c) => c.name).join(', ');
      await db.customStatement("INSERT OR IGNORE INTO sync_pending SELECT '$name', json_array($keys) FROM $name");
    }
    await db.customStatement("INSERT OR REPLACE INTO settings VALUES ('sync_backfilled', '1')");
  }
}
