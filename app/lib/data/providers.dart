import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ui/design.dart' show Look;
import '../notify/notifier.dart';
import '../notify/notify_controller.dart';
import '../sync/node_server.dart';
import '../sync/role_guard.dart';
import '../sync/sync_service.dart';
import '../sync/sync_store.dart';
import '../update/update_check.dart';
import 'backup.dart';
import 'database.dart';
import 'file_store.dart';
import 'repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final fileStoreProvider = Provider<FileStore>((ref) => FileStore());

final syncStoreProvider = Provider<SyncStore>(
  (ref) => SyncStore(ref.watch(databaseProvider), ref.watch(fileStoreProvider)),
);

/// La versión de escritorio es un nodo familiar: guarda todo y hace de servidor.
final isNodeProvider = Provider<bool>((ref) => Platform.isWindows || Platform.isLinux || Platform.isMacOS);

final syncServiceProvider = Provider<SyncService>((ref) {
  final s = SyncService(ref.watch(syncStoreProvider), ref.watch(fileStoreProvider), isNode: ref.watch(isNodeProvider));
  ref.onDispose(s.dispose);
  return s;
});

final nodeServerProvider = Provider<NodeServer>((ref) {
  final server = NodeServer(ref.watch(syncServiceProvider));
  ref.onDispose(server.stop);
  return server;
});

/// Tamaño de letra elegido en Ajustes (1 = normal). Se suma al del sistema.
final textSizeProvider = StreamProvider<double>((ref) => ref.watch(repoProvider).watchTextSize());

/// Historias ya vistas en este dispositivo: personId → última vista.
final storiesSeenProvider = StreamProvider<Map<String, DateTime>>((ref) => ref.watch(repoProvider).watchStoriesSeen());

/// Aspecto de la app (Ajustes): automático, claro, oscuro o colorido.
final lookProvider = StreamProvider<Look>((ref) => ref.watch(repoProvider).watchSetting('aspecto').map(Look.parse));

/// Qué archivo de cada publicación sirve en este dispositivo: el APK en
/// Android y el instalador en Windows. Null donde no se publica nada.
String? get updateFileType => Platform.isAndroid ? '.apk' : (Platform.isWindows ? '.exe' : null);

/// Versión nueva de la app para descargar, si la hay (se publica en GitHub).
/// (En las pruebas se sustituye para no salir a internet.)
final updateProvider = FutureProvider<AppUpdate?>((ref) async {
  final type = updateFileType;
  if (type == null) return null;
  return checkForUpdate(ref.watch(syncStoreProvider), fileType: type);
});

/// La versión nueva que se ha dejado para luego (no se vuelve a avisar en Inicio).
final skippedUpdateProvider = StreamProvider<String?>(
  (ref) => ref.watch(repoProvider).watchSetting('version_aplazada'),
);

final repoProvider = Provider<AppRepository>(
  (ref) => AppRepository(ref.watch(databaseProvider), ref.watch(fileStoreProvider), ref.watch(syncStoreProvider)),
);

/// Con el enlace general: fichas entre las que elegir al entrar.
final joinCandidatesProvider = StreamProvider<List<Person>?>((ref) => ref.watch(repoProvider).watchJoinCandidates());

/// Nombre con el que saluda la invitación («¡Hola, Rosa!»).
final joinHelloProvider = StreamProvider<String?>((ref) => ref.watch(repoProvider).watchSetting('joinHello'));

/// Nombre de la familia a la que este dispositivo se está uniendo, si es el caso.
final pendingJoinProvider = StreamProvider<String?>((ref) => ref.watch(repoProvider).watchPendingJoin());

final sessionProvider = StreamProvider<Session?>((ref) => ref.watch(repoProvider).watchSession());

/// Solo se usa en pantallas que se muestran con una sesión ya creada.
Session _session(Ref ref) => ref.watch(sessionProvider).requireValue!;

final personsProvider = StreamProvider<List<PersonView>>(
  (ref) => ref.watch(repoProvider).watchPersons(_session(ref).family.id),
);

final adminDevicesProvider = StreamProvider<List<AdminDevice>>((ref) => ref.watch(repoProvider).watchAdminDevices());

/// ¿Puedo administrar desde este dispositivo? (su clave está confirmada)
final canSignProvider = StreamProvider<bool>((ref) => ref.watch(repoProvider).watchCanSign(_session(ref)));

final privateDetailProvider = StreamProvider.family<PrivateDetail?, String>(
  (ref, personId) => ref.watch(repoProvider).watchPrivate(personId),
);

final feedProvider = StreamProvider<List<PostView>>((ref) {
  final s = _session(ref);
  return ref.watch(repoProvider).watchFeed(s.family.id, s.membership.id);
});

final homeProvider = StreamProvider<HomeData>((ref) => ref.watch(repoProvider).watchHome(_session(ref)));

final dismissedHighlightsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(repoProvider).watchDismissedHighlights(),
);

/// Ids de las publicaciones que he guardado.
final savedIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(repoProvider).watchSavedIds(_session(ref).person.id),
);

final savedPostsProvider = StreamProvider<List<PostView>>(
  (ref) => ref.watch(repoProvider).watchSavedPosts(_session(ref)),
);

final reelsProvider = StreamProvider<List<MemberReel>>((ref) => ref.watch(repoProvider).watchReels(_session(ref)));

final personPostsProvider = StreamProvider.family<List<PostView>, String>((ref, personId) {
  final s = _session(ref);
  return ref.watch(repoProvider).watchPersonPosts(s.family.id, personId, s.membership.id);
});

final postProvider = StreamProvider.family<PostView?, String>(
  (ref, id) => ref.watch(repoProvider).watchPost(id, _session(ref).membership.id),
);

final reactorsProvider = StreamProvider.family<List<(Person, String)>, String>(
  (ref, postId) => ref.watch(repoProvider).watchReactors(postId),
);

final commentsProvider = StreamProvider.family<List<CommentView>, String>(
  (ref, postId) => ref.watch(repoProvider).watchComments(postId, myMembershipId: _session(ref).membership.id),
);

/// Pegatinas de la familia.
final stickersProvider = StreamProvider<List<Sticker>>(
  (ref) => ref.watch(repoProvider).watchStickers(_session(ref).family.id),
);

/// Dónde está cada uno (solo quien lo comparte).
final locationsProvider = StreamProvider<List<(Person, PersonLocation)>>(
  (ref) => ref.watch(repoProvider).watchLocations(_session(ref).family.id),
);

/// Si una publicación de otra persona está en mi muro.
final onMyWallProvider = StreamProvider.family<bool, String>(
  (ref, postId) => ref.watch(repoProvider).watchOnMyWall(postId, _session(ref).person.id),
);

/// Archivo de fotos; con un personId, solo las de esa persona.
final timelineProvider = StreamProvider.family<List<MediaFile>, String?>(
  (ref, personId) => ref.watch(repoProvider).watchTimeline(_session(ref).family.id, personId: personId),
);

/// Ajuste local: cada cuánto cambia la tarjeta de recuerdos.
const memoryEverySetting = 'recuerdos_frecuencia';
final memoryEveryProvider = StreamProvider<MemoryEvery>(
  (ref) => ref.watch(repoProvider).watchSetting(memoryEverySetting).map(MemoryEvery.parse),
);

/// La tarjeta de recuerdos de Inicio.
final memoryPickProvider = StreamProvider<MemoryPick?>((ref) {
  final every = ref.watch(memoryEveryProvider).value ?? MemoryEvery.day;
  return ref.watch(repoProvider).watchMemories(_session(ref).family.id, every);
});

final onThisDayProvider = StreamProvider<List<MediaFile>>(
  (ref) => ref.watch(repoProvider).watchOnThisDay(_session(ref).family.id),
);

final albumsProvider = StreamProvider<List<AlbumView>>(
  (ref) => ref.watch(repoProvider).watchAlbums(_session(ref).family.id),
);

final albumProvider = StreamProvider.family<AlbumDetail?, String>((ref, id) => ref.watch(repoProvider).watchAlbum(id));

final calendarProvider = StreamProvider<List<CalendarItem>>(
  (ref) => ref.watch(repoProvider).watchCalendar(_session(ref).family.id, viewerId: _session(ref).person.id),
);

final eventProvider = StreamProvider.family<EventDetail?, String>((ref, id) => ref.watch(repoProvider).watchEvent(id));

final listsProvider = StreamProvider<List<ListSummary>>(
  (ref) => ref.watch(repoProvider).watchLists(_session(ref).family.id),
);

final listProvider = StreamProvider.family<ListDetail?, String>((ref, id) => ref.watch(repoProvider).watchList(id));

final multiPhotoMediaProvider = StreamProvider<Set<String>>((ref) => ref.watch(repoProvider).watchMultiPhotoMedia());

final capsulesProvider = StreamProvider<List<CapsuleView>>(
  (ref) => ref.watch(repoProvider).watchCapsules(_session(ref)),
);

final capsuleProvider = StreamProvider.family<CapsuleView?, String>(
  (ref, id) => ref.watch(repoProvider).watchCapsule(_session(ref), id),
);

/// Planes y cumpleaños de un mes (clave: día 1 del mes).
final monthProvider = StreamProvider.family<List<CalendarItem>, DateTime>(
  (ref, month) => ref.watch(repoProvider).watchMonth(_session(ref).family.id, month, viewerId: _session(ref).person.id),
);

final votingDaysProvider = StreamProvider.family<Set<DateTime>, DateTime>(
  (ref, month) => ref.watch(repoProvider).watchVotingDays(_session(ref).family.id, month),
);

/// Sugerencias sin decidir sobre algo: 'media:<id>' o 'person:<id>'.
final suggestionsProvider = StreamProvider.family<List<Suggestion>, String>((ref, target) {
  final i = target.indexOf(':');
  return ref.watch(repoProvider).watchSuggestions(target.substring(0, i), target.substring(i + 1));
});

final mediaProvider = StreamProvider.family<MediaFile?, String>((ref, id) => ref.watch(repoProvider).watchMedia(id));

final specialDateProvider = StreamProvider.family<SpecialDate?, String>(
  (ref, id) => ref.watch(repoProvider).watchSpecialDate(id),
);

final backupProvider = Provider<BackupService>(
  (ref) => BackupService(
    ref.watch(databaseProvider),
    ref.watch(fileStoreProvider),
    ref.watch(syncStoreProvider),
    ref.watch(syncServiceProvider),
  ),
);

final notifierProvider = Provider<AlertService>((ref) => AlertService(ref.watch(syncStoreProvider)));

final notifyControllerProvider = Provider<NotifyController>((ref) {
  final c = NotifyController(ref.watch(repoProvider), ref.watch(notifierProvider));
  ref.onDispose(c.dispose);
  return c;
});

final reactionKindsProvider = StreamProvider<List<ReactionKind>>(
  (ref) => ref.watch(repoProvider).watchReactionKinds(_session(ref).family.id),
);

final currentQuestionProvider = StreamProvider<QuestionView?>(
  (ref) => ref.watch(repoProvider).watchCurrentQuestion(_session(ref)),
);

/// Todas las preguntas de esta semana (una o varias, según la familia).
final currentQuestionsProvider = StreamProvider<List<QuestionView>>(
  (ref) => ref.watch(repoProvider).watchCurrentQuestions(_session(ref)),
);

final questionProvider = StreamProvider.family<QuestionView?, String>(
  (ref, id) => ref.watch(repoProvider).watchQuestion(_session(ref), id),
);

final pastQuestionsProvider = StreamProvider<List<QuestionView>>(
  (ref) => ref.watch(repoProvider).watchPastQuestions(_session(ref)),
);

final proposalCountProvider = StreamProvider<int>(
  (ref) => ref.watch(repoProvider).watchProposalCount(_session(ref).family.id),
);

final santasProvider = StreamProvider<List<SantaView>>((ref) => ref.watch(repoProvider).watchSantas(_session(ref)));

final santaProvider = StreamProvider.family<SantaView?, String>(
  (ref, id) => ref.watch(repoProvider).watchSanta(_session(ref), id),
);

/// Historias habladas; con un personId, solo las de esa persona.
final storiesProvider = StreamProvider.family<List<StoryView>, String?>(
  (ref, narratorId) => ref.watch(repoProvider).watchStories(_session(ref).family.id, narratorId: narratorId),
);

final pendingClaimsProvider = StreamProvider<List<PersonClaim>>(
  (ref) => ref.watch(repoProvider).watchPendingClaims(_session(ref).family.id),
);

final seenCapsulesProvider = StreamProvider<Set<String>>((ref) => ref.watch(repoProvider).watchSeenCapsules());
final welcomeDismissedProvider = StreamProvider<bool>((ref) => ref.watch(repoProvider).watchWelcomeDismissed());

final treeProvider = StreamProvider<TreeData>((ref) => ref.watch(repoProvider).watchTree(_session(ref).family.id));

/// Novedades de los últimos 30 días (la campana de Inicio).
final activityProvider = StreamProvider<List<ActivityItem>>(
  (ref) => ref.watch(repoProvider).watchActivity(_session(ref)),
);

/// Cuándo se miró la campana por última vez en este dispositivo.
final inboxSeenProvider = StreamProvider<DateTime>((ref) => ref.watch(repoProvider).watchInboxSeen());

final readNoticesProvider = StreamProvider<Set<String>>((ref) => ref.watch(repoProvider).watchReadNotices());

/// Si un aviso de la campana está sin leer.
bool isUnread(ActivityItem a, DateTime? seen, Set<String> read) =>
    seen != null && a.at.isAfter(seen) && !read.contains(a.key);

final chatsProvider = StreamProvider<List<ChatSummary>>((ref) => ref.watch(repoProvider).watchChats(_session(ref)));

/// Fondo propio de una conversación (solo en este dispositivo).
final chatBackgroundProvider = StreamProvider.family<String?, String>(
  (ref, chatId) => ref.watch(repoProvider).watchChatBackground(chatId),
);

final chatMutedProvider = StreamProvider.family<DateTime?, String>(
  (ref, chatId) => ref.watch(repoProvider).watchChatMutedUntil(chatId),
);

final chatProvider = StreamProvider.family<ChatDetail?, String>(
  (ref, id) => ref.watch(repoProvider).watchChat(_session(ref), id),
);

final eventRemindersProvider = StreamProvider.family<Set<String>?, String>(
  (ref, id) => ref.watch(repoProvider).watchEventReminders(id),
);

/// La conversación que está abierta ahora: de ella no se avisa.
String? currentOpenChatId;
