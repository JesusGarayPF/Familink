import 'dart:ui';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import 'admin_devices_screen.dart';
import '../common.dart';
import '../feed/post_card.dart';
import '../feed/story_viewer.dart';
import '../lists/lists_screen.dart';
import '../memories/timeline_grid.dart';
import '../notify_settings_screen.dart';
import '../photo_crop.dart';
import '../stories/stories.dart';
import '../sync/invite_sheet.dart';
import '../tree/tree_screen.dart';
import '../suggestions.dart';
import 'person_form_screen.dart';

/// Perfil y muro de una persona: portada, foto, sus historias y
/// las pestañas Muro, Fotos y Ficha.
class PersonScreen extends ConsumerWidget {
  const PersonScreen({super.key, required this.personId});
  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final persons = ref.watch(personsProvider).value ?? const <PersonView>[];
    final pv = persons.where((p) => p.person.id == personId).firstOrNull;
    if (pv == null) return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());

    final p = pv.person;
    final isMe = p.id == session.person.id;
    // Un perfil sin cuenta lo edita quien lo creó (o un admin); los demás
    // sugieren datos.
    final creator = p.createdByMembershipId == session.membership.id;
    final canEdit =
        isMe || session.isAdmin || pv.guardianIds.contains(session.person.id) || (!pv.hasAccount && creator);
    final canSuggest = !canEdit && !pv.hasAccount;
    final posts = ref.watch(personPostsProvider(personId)).value ?? const <PostView>[];

    return DefaultTabController(
      // En mi perfil hay una pestaña más: lo que he guardado.
      length: isMe ? 4 : 3,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverOverlapAbsorber(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
              sliver: SliverAppBar(
                pinned: true,
                expandedHeight: 440,
                foregroundColor: Colors.white,
                backgroundColor: personColors(p).first,
                title: Text(isMe ? 'Tu perfil' : displayName(p)),
                actions: [
                  IconButton(
                    tooltip: 'Ver en el árbol',
                    icon: const Icon(Icons.account_tree_outlined),
                    onPressed: () =>
                        Navigator.push(context, MaterialPageRoute(builder: (_) => TreeScreen(centerId: p.id))),
                  ),
                  if (canSuggest)
                    IconButton(
                      tooltip: 'Sugerir un dato',
                      icon: const Icon(Icons.lightbulb_outline),
                      onPressed: () => suggestPersonData(context, ref, p),
                    ),
                  if (canEdit)
                    IconButton(
                      tooltip: 'Editar ficha',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () =>
                          Navigator.push(context, MaterialPageRoute(builder: (_) => PersonFormScreen(existing: pv))),
                    ),
                  if (session.isAdmin && !isMe)
                    PopupMenuButton<String>(
                      tooltip: 'Más opciones',
                      onSelected: (v) async {
                        if (v == 'remove') confirmRemoveFromFamily(context, ref, session, pv);
                        if (v == 'admin') {
                          final make = !pv.isAdmin;
                          final ok = await confirmAction(
                            context,
                            title: make
                                ? '¿Hacer a ${displayName(p)} administrador/a?'
                                : '¿Quitar a ${displayName(p)} de administrar?',
                            message: make
                                ? 'Podrá invitar y quitar personas, cambiar los ajustes de la familia y borrar lo que haga falta.'
                                : 'Seguirá en la familia como los demás.',
                          );
                          if (ok && context.mounted) {
                            await changeRole(context, ref, session, pv, make ? 'admin' : 'member');
                          }
                        }
                      },
                      itemBuilder: (_) => [
                        if (pv.hasAccount)
                          PopupMenuItem(
                            value: 'admin',
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.admin_panel_settings_outlined),
                              title: Text(pv.isAdmin ? 'Quitar de administrar' : 'Hacer administrador/a'),
                            ),
                          ),
                        PopupMenuItem(
                          value: 'remove',
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.person_remove_outlined, color: Theme.of(context).colorScheme.error),
                            title: Text('Quitar a ${displayName(p)} de la familia'),
                          ),
                        ),
                      ],
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  background: _ProfileHeader(pv: pv, posts: posts, canEdit: canEdit, isMe: isMe),
                ),
                bottom: TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  isScrollable: isMe,
                  tabAlignment: isMe ? TabAlignment.start : null,
                  tabs: [
                    const Tab(text: 'Muro'),
                    const Tab(text: 'Fotos'),
                    const Tab(text: 'Ficha'),
                    if (isMe) const Tab(text: 'Guardadas'),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _Injected(
                key: const PageStorageKey('muro'),
                slivers: [
                  if (posts.isEmpty)
                    SliverToBoxAdapter(
                      child: EmptyState(
                        icon: Icons.dynamic_feed_outlined,
                        title: 'Muro vacío',
                        message: isMe
                            ? 'Lo que compartas aparecerá aquí.'
                            : 'Aquí aparecerá lo que comparta ${displayName(p)} y aquello en lo que salga.',
                      ),
                    ),
                  SliverList.builder(itemCount: posts.length, itemBuilder: (_, i) => PostCard(posts[i])),
                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              ),
              Builder(
                builder: (context) => TimelineGrid(
                  key: const PageStorageKey('fotos'),
                  personId: personId,
                  leading: [SliverOverlapInjector(handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context))],
                  emptyMessage: 'Cuando compartáis fotos, marcad quién sale para encontrarlas aquí.',
                ),
              ),
              _Injected(
                key: const PageStorageKey('ficha'),
                slivers: [
                  SliverToBoxAdapter(
                    child: _Details(pv: pv, isMe: isMe, canDecide: session.isAdmin || creator, canSuggest: canSuggest),
                  ),
                ],
              ),
              if (isMe) const _Saved(key: PageStorageKey('guardadas')),
            ],
          ),
        ),
      ),
    );
  }
}

/// CustomScrollView que respeta la cabecera fija del perfil.
class _Injected extends StatelessWidget {
  const _Injected({super.key, required this.slivers});
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverOverlapInjector(handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context)),
        ...slivers,
      ],
    );
  }
}

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader({required this.pv, required this.posts, required this.canEdit, required this.isMe});
  final PersonView pv;
  final List<PostView> posts;
  final bool canEdit;
  final bool isMe;

  Future<void> _changePhoto(BuildContext context, WidgetRef ref) async {
    final x = await pickAndCropPhoto(context, title: 'Foto de ${displayName(pv.person)}');
    if (x == null) return;
    await ref.read(repoProvider).setPersonPhoto(pv.person.id, x);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = pv.person;
    final cover = posts.expand((x) => x.media).firstOrNull;
    final photos = posts.expand((x) => x.media).length;
    final age = ageOf(p);
    final badges = [
      if (pv.isAdmin) 'Admin',
      if (p.deceased) 'En el recuerdo',
      if (!pv.hasAccount && !p.deceased) 'Sin cuenta',
    ];

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: BoxDecoration(gradient: personGradient(p))),
        if (cover != null)
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Opacity(opacity: 0.55, child: MediaThumb(cover)),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black26, personColors(p).first.withValues(alpha: 0.85)],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 52, 16, 56),
            // Si no cabe (pantalla pequeña o letra grande), se encoge en vez de desbordarse.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: canEdit ? () => _changePhoto(context, ref) : null,
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                          child: PersonAvatar(p, radius: 52),
                        ),
                        if (canEdit)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
                              ),
                              child: Icon(Icons.photo_camera, color: Theme.of(context).colorScheme.onPrimary, size: 18),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    p.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  if (p.nickname?.isNotEmpty ?? false)
                    Text('«${p.nickname}»', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                  if (badges.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final b in badges)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                            child: Text(
                              b,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Stat(value: '${posts.length}', label: posts.length == 1 ? 'publicación' : 'publicaciones'),
                      _Stat(value: '$photos', label: photos == 1 ? 'foto' : 'fotos'),
                      if (age != null && !p.deceased) _Stat(value: '$age', label: 'años'),
                    ],
                  ),
                  if (posts.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: personColors(p).first,
                        minimumSize: const Size(0, 48),
                      ),
                      icon: const Icon(Icons.play_circle_outline),
                      label: const Text('Ver sus historias'),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StoryViewer(reels: [MemberReel(pv, posts)], initialPersonId: p.id),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
          ),
          Text(label, style: const TextStyle(color: Color(0xF2FFFFFF), fontSize: 15)),
        ],
      ),
    );
  }
}

/// Su lista de deseos. La crea uno mismo, o un admin o tutor para quien no
/// tiene cuenta (un niño, un abuelo sin móvil).
/// Mis publicaciones guardadas (solo las veo yo, en todos mis dispositivos).
class _Saved extends ConsumerWidget {
  const _Saved({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedPostsProvider).value ?? const <PostView>[];
    return _Injected(
      slivers: [
        if (saved.isEmpty)
          const SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.bookmark_border,
              title: 'Nada guardado todavía',
              message: 'Pulsa «Guardar» en una publicación para tenerla siempre a mano aquí. Solo la ves tú.',
            ),
          ),
        SliverList.builder(
          itemCount: saved.length,
          itemBuilder: (_, i) => PostCard(saved[i], key: ValueKey(saved[i].post.id)),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}

class _WishesTile extends ConsumerWidget {
  const _WishesTile({required this.pv, required this.isMe});
  final PersonView pv;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final p = pv.person;
    final wishes = (ref.watch(listsProvider).value ?? const <ListSummary>[])
        .where((l) => l.isWishes && l.list.ownerPersonId == p.id)
        .firstOrNull;
    if (wishes != null) {
      return ListTile(
        leading: const Icon(Icons.card_giftcard),
        title: Text(isMe ? 'Mis deseos' : 'Sus deseos'),
        subtitle: Text(wishes.total == 1 ? '1 deseo' : '${wishes.total} deseos'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => openList(context, wishes.list.id),
      );
    }
    final canCreate =
        !p.deceased && (isMe || (!pv.hasAccount && (session.isAdmin || pv.guardianIds.contains(session.person.id))));
    if (!canCreate) return const SizedBox.shrink();
    return ListTile(
      leading: const Icon(Icons.card_giftcard),
      title: Text(isMe ? 'Crear mi lista de deseos' : 'Crear su lista de deseos'),
      subtitle: const Text('Los demás reservan el regalo sin que se entere'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => openWishes(context, ref, p),
    );
  }
}

/// Lo que se sabe de su vida (nacimiento, boda, entierro…) y sus notas,
/// normalmente importado de un árbol de Gramps.
class _FamilyHistory extends ConsumerWidget {
  const _FamilyHistory({required this.person});
  final Person person;

  static const _labels = {
    'birth': ('Nacimiento', Icons.child_friendly_outlined),
    'baptism': ('Bautizo', Icons.water_drop_outlined),
    'marriage': ('Boda', Icons.favorite_border),
    'divorce': ('Divorcio', Icons.heart_broken_outlined),
    'death': ('Fallecimiento', Icons.local_florist_outlined),
    'burial': ('Entierro', Icons.park_outlined),
    'emigration': ('Emigró', Icons.flight_takeoff),
    'immigration': ('Llegó', Icons.flight_land),
    'engagement': ('Compromiso', Icons.diamond_outlined),
    'occupation': ('Oficio', Icons.work_outline),
    'residence': ('Vivió en', Icons.home_outlined),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(treeProvider).value;
    return StreamBuilder<List<PersonFact>>(
      stream: ref.watch(repoProvider).watchFacts(person.id),
      builder: (context, snap) {
        final facts = snap.data ?? const <PersonFact>[];
        final notes = person.notes?.trim() ?? '';
        if (facts.isEmpty && notes.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('Su historia en el árbol'),
            for (final f in facts)
              ListTile(
                leading: Icon(_labels[f.kind]?.$2 ?? Icons.history_edu_outlined),
                title: Text(
                  [
                    _labels[f.kind]?.$1 ?? f.kind,
                    if (f.withPersonId != null && tree?.persons[f.withPersonId] != null)
                      'con ${tree!.persons[f.withPersonId]!.name}',
                    if (f.dateText != null) '· ${f.dateText}',
                  ].join(' '),
                ),
                subtitle: f.place == null && f.description == null
                    ? null
                    : Text([if (f.place != null) f.place!, if (f.description != null) f.description!].join('\n')),
              ),
            if (notes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(notes, style: Theme.of(context).textTheme.bodyLarge),
              ),
          ],
        );
      },
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.pv, required this.isMe, required this.canDecide, required this.canSuggest});
  final PersonView pv;
  final bool isMe;

  /// Quien edita la ficha: acepta o descarta lo que sugieren los demás.
  final bool canDecide;
  final bool canSuggest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).requireValue!;
    final p = pv.person;
    final age = ageOf(p);
    final canSeePrivate = isMe || session.isAdmin || pv.guardianIds.contains(session.person.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        if (p.birthDate != null)
          ListTile(
            leading: const Icon(Icons.cake_outlined),
            title: Text('Nació el ${fmtDay(p.birthDate!)}'),
            subtitle: age != null && !p.deceased ? Text('$age años') : null,
          ),
        ListTile(
          leading: const Icon(Icons.event_available_outlined),
          title: Text('En la familia desde el ${fmtDay(pv.membership.joinedAt)}'),
        ),
        if (!pv.hasAccount && p.createdByMembershipId != null)
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(
              p.createdByMembershipId == session.membership.id
                  ? 'Perfil creado por ti'
                  : 'Perfil creado por ${nameOfMembership(ref, p.createdByMembershipId!)}',
            ),
            subtitle: canSuggest ? const Text('Si sabes algún dato, sugiérelo y lo revisará') : null,
          ),
        if (!pv.hasAccount && !p.deceased && canDecide)
          SwitchListTile(
            secondary: const Icon(Icons.cake_outlined),
            title: const Text('Su cumpleaños en el calendario'),
            subtitle: const Text('Como no tiene cuenta, no sale si no lo enciendes'),
            value: p.showBirthday ?? false,
            onChanged: (v) => ref.read(repoProvider).setShowBirthday(p.id, v),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SuggestionList(targetKind: 'person', targetId: p.id, canDecide: canDecide),
        ),
        if (canSuggest)
          ListTile(
            leading: const Icon(Icons.lightbulb_outline),
            title: const Text('Sugerir un dato'),
            subtitle: const Text('Una fecha, cómo le llamáis, algo de su historia…'),
            onTap: () => suggestPersonData(context, ref, p),
          ),
        ListTile(
          leading: const Icon(Icons.report_outlined),
          title: const Text('¿Algo no está bien?'),
          subtitle: const Text('Avisa de un error en su ficha o en el árbol'),
          onTap: () => reportTreeProblem(context, ref, p),
        ),
        _FamilyHistory(person: p),
        if (session.isAdmin && !isMe && pv.hasAccount)
          SwitchListTile(
            secondary: const Icon(Icons.admin_panel_settings_outlined),
            title: const Text('Administra la familia'),
            value: pv.isAdmin,
            onChanged: (v) => changeRole(context, ref, session, pv, v ? 'admin' : 'member'),
          ),
        if (session.isAdmin && !isMe && !p.deceased)
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: Text('Avisos de ${displayName(p)}'),
            subtitle: const Text('Elegir qué avisos le llegan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NotifySettingsScreen(person: p))),
          ),
        if (session.isAdmin && !pv.hasAccount && !p.deceased)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: FilledButton.tonalIcon(
              icon: const Icon(Icons.qr_code_2),
              label: Text('Invitar a ${displayName(p)} a la app'),
              onPressed: () => showInviteSheet(context, ref, p),
            ),
          ),
        _WishesTile(pv: pv, isMe: isMe),
        SectionTitle(
          'Sus historias habladas',
          trailing: p.deceased
              ? null
              : TextButton.icon(
                  icon: const Icon(Icons.mic),
                  label: const Text('Grabar'),
                  onPressed: () =>
                      Navigator.push(context, MaterialPageRoute(builder: (_) => RecordStoryScreen(narratorId: p.id))),
                ),
        ),
        StoriesTab(narratorId: p.id, embedded: true),
        if (canSeePrivate) _PrivateSection(personId: p.id),
        if (session.isAdmin && !isMe)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                side: BorderSide(color: Theme.of(context).colorScheme.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.person_remove_outlined),
              label: Text('Quitar a ${displayName(p)} de la familia'),
              onPressed: () => confirmRemoveFromFamily(context, ref, session, pv),
            ),
          ),
        const SizedBox(height: 32),
      ],
    );
  }
}

/// Datos restringidos: alergias, tallas, dirección y teléfono.
class _PrivateSection extends ConsumerWidget {
  const _PrivateSection({required this.personId});
  final String personId;

  Future<void> _edit(BuildContext context, WidgetRef ref, PrivateDetail? d) async {
    final fields = {
      'Alergias': TextEditingController(text: d?.allergies),
      'Tallas': TextEditingController(text: d?.sizes),
      'Dirección': TextEditingController(text: d?.address),
      'Teléfono': TextEditingController(text: d?.phone),
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => TextDiscardGuard(
        controllers: [...fields.values],
        child: AlertDialog(
          title: const Text('Datos privados'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final e in fields.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: e.value,
                      decoration: InputDecoration(labelText: e.key),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Guardar')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    Value<String?> v(String k) => Value(fields[k]!.text.trim().isEmpty ? null : fields[k]!.text.trim());
    await ref
        .read(repoProvider)
        .savePrivate(
          PrivateDetailsCompanion(
            personId: Value(personId),
            allergies: v('Alergias'),
            sizes: v('Tallas'),
            address: v('Dirección'),
            phone: v('Teléfono'),
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(privateDetailProvider(personId)).value;
    final rows = {'Alergias': d?.allergies, 'Tallas': d?.sizes, 'Dirección': d?.address, 'Teléfono': d?.phone}
      ..removeWhere((_, v) => v == null || v.isEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          'Datos privados',
          trailing: TextButton(onPressed: () => _edit(context, ref, d), child: const Text('Editar')),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('Solo los ven esta persona, sus tutores y quien administra la familia.'),
        ),
        if (rows.isEmpty)
          const ListTile(title: Text('Nada apuntado todavía.'))
        else
          for (final e in rows.entries) ListTile(title: Text(e.key), subtitle: Text(e.value!)),
      ],
    );
  }
}

/// Pregunta y, si se confirma, quita a [pv] de la familia de la app (solo
/// admins). Después vuelve atrás: su ficha ya no tiene sentido.
Future<void> confirmRemoveFromFamily(BuildContext context, WidgetRef ref, Session session, PersonView pv) async {
  final name = displayName(pv.person);
  final ok = await confirmAction(
    context,
    title: '¿Quitar a $name?',
    message:
        'Dejará de aparecer en Familia, en los chats y en los cumpleaños, y perderá su cuenta. '
        'Lo que haya publicado se conserva. Si está en el árbol genealógico, seguirá ahí.',
    action: 'Quitar',
  );
  if (!ok || !context.mounted) return;
  // Quitar a un admin le quita el rol: eso va firmado.
  if (pv.isAdmin) {
    if (!await signedAction(context, () => ref.read(repoProvider).removeFromFamily(session, pv))) return;
  } else {
    await ref.read(repoProvider).removeFromFamily(session, pv);
  }
  if (!context.mounted) return;
  showMessage(context, '$name ya no está en la familia de la app');
  Navigator.maybePop(context);
}

/// Cambia el rol (con huella). Al hacer admin, pregunta qué dispositivos
/// suyos se confirman.
Future<void> changeRole(BuildContext context, WidgetRef ref, Session session, PersonView pv, String role) async {
  final repo = ref.read(repoProvider);
  var keys = const <String>[];
  if (role == 'admin') {
    final picked = await pickDevicesToConfirm(context, displayName(pv.person), await repo.devicesOf(pv.membership));
    if (picked == null) return;
    keys = picked;
  }
  if (!context.mounted) return;
  await signedAction(context, () => repo.setRole(session, pv.membership, role, confirmKeys: keys));
}
