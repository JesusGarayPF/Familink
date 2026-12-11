import 'dart:math' as math;
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/gramps.dart';
import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../people_picker.dart';
import '../family/person_form_screen.dart';
import '../family/person_screen.dart';
import '../sync/invite_sheet.dart';
import '../suggestions.dart';
import 'claim.dart';

String _years(Person p) {
  final b = p.birthDate?.year;
  if (p.deceased) return b == null ? 'En el recuerdo' : '$b – †';
  return b == null ? '' : 'n. $b';
}

/// Árbol genealógico interactivo, centrado en una persona.
class TreeScreen extends ConsumerStatefulWidget {
  const TreeScreen({super.key, this.centerId});
  final String? centerId;

  @override
  ConsumerState<TreeScreen> createState() => _TreeScreenState();
}

class _TreeScreenState extends ConsumerState<TreeScreen> {
  late String _center = widget.centerId ?? ref.read(sessionProvider).requireValue!.person.id;
  final _transform = TransformationController();

  void _recenter(String id) {
    setState(() => _center = id);
    _transform.value = Matrix4.identity();
  }

  Future<void> _import() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Elige el archivo del árbol (.gramps o .ged)',
      type: FileType.custom,
      allowedExtensions: const ['gramps', 'ged'],
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    final s0 = ref.read(sessionProvider).requireValue!;
    if (looksLikeGramps(bytes)) {
      GrampsTree g;
      try {
        g = parseGramps(grampsText(bytes));
      } catch (e) {
        if (mounted) showMessage(context, 'No se ha podido leer el archivo de Gramps: $e');
        return;
      }
      if (!mounted) return;
      final ok = await confirmAction(
        context,
        title: 'Importar ${g.persons.length} personas',
        message:
            'No se borra ni se cambia nada de lo que ya hay: a quien ya está se le añaden los datos '
            'que le falten (fechas, lugares, notas) y el resto entra en el árbol.',
        action: 'Importar',
      );
      if (!ok) return;
      final r = await ref.read(repoProvider).importGramps(s0, g);
      if (mounted) {
        showMessage(
          context,
          'Importado: ${r.created} personas nuevas, ${r.matched} ya estaban (${r.enriched} con datos nuevos), ${r.facts} fechas y lugares.',
        );
      }
      return;
    }
    String text;
    try {
      text = utf8.decode(bytes);
    } catch (_) {
      text = latin1.decode(bytes); // GEDCOM antiguos (ANSI)
    }
    final s = ref.read(sessionProvider).requireValue!;
    final r = await ref.read(repoProvider).importGedcom(s, text);
    if (mounted) {
      showMessage(context, 'Importado: ${r.created} personas nuevas, ${r.reused} ya estaban, ${r.links} parentescos.');
    }
  }

  /// Añadir un pariente: elegir a alguien que ya está o crear una persona.
  Future<void> _addRelative(TreeData tree, String kind) async {
    final s = ref.read(sessionProvider).requireValue!;
    final repo = ref.read(repoProvider);
    final title = switch (kind) {
      'parent' => 'Añadir padre o madre',
      'child' => 'Añadir hijo o hija',
      'sibling' => 'Añadir hermano o hermana',
      _ => 'Añadir pareja',
    };
    final candidates = tree.persons.values.where((p) => p.id != _center).toList()
      ..sort((a, b) => searchKey(a.name).compareTo(searchKey(b.name)));
    final choice = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => PersonSearchSheet(title: title, candidates: candidates, allowNew: true, subtitle: _years),
    );
    if (choice == null || !mounted) return;
    var other = choice;
    if (choice == '__nueva__') {
      final created = await _newPersonDialog(kind);
      if (created == null) return;
      // Quien se añade desde el árbol queda solo en el árbol. Darle cuenta en
      // la app es un paso aparte (mantener pulsado → «Crear su cuenta»).
      other = await repo.addTreePerson(
        s,
        name: '${created.given} ${created.surnames}'.trim(),
        givenName: created.given,
        gender: created.gender,
        birthDate: created.birth,
        deceased: created.deceased,
      );
    }
    switch (kind) {
      case 'parent':
        await repo.addRelationship(s, other, _center, 'parent');
        await _offerSiblings(tree, other);
      case 'child':
        await repo.addRelationship(s, _center, other, 'parent');
      case 'sibling':
        await repo.addSibling(s, tree, _center, other);
      default:
        await repo.addRelationship(s, _center, other, 'partner');
    }
  }

  /// Al añadir el padre o la madre de alguien que tiene hermanos apuntados,
  /// se ofrece ponerlo también como padre o madre de ellos.
  Future<void> _offerSiblings(TreeData tree, String parentId) async {
    final already = {for (final c in tree.childrenOf(parentId)) c.id};
    final siblings = [
      for (final p in tree.siblingsOf(_center))
        if (!already.contains(p.id) && p.id != parentId) p,
    ];
    if (siblings.isEmpty || !mounted) return;
    final parent = tree.persons[parentId]?.name ?? 'Esta persona';
    // Marcados los que aún tienen sitio para otro padre o madre; quien ya
    // tiene dos (un medio hermano, por ejemplo) se deja sin marcar.
    final chosen = {
      for (final p in siblings)
        if (tree.parentsOf(p.id).length < 2) p.id,
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('¿$parent también es padre o madre de…?'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final p in siblings)
                  CheckboxListTile(
                    value: chosen.contains(p.id),
                    title: Text(p.name),
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) => setState(() => v == true ? chosen.add(p.id) : chosen.remove(p.id)),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sí, enlazar')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final s = ref.read(sessionProvider).requireValue!;
    for (final id in chosen) {
      await ref.read(repoProvider).addRelationship(s, parentId, id, 'parent');
    }
  }

  /// Nombre, apellidos, género, nacimiento y si ya no está.
  Future<({String given, String surnames, String? gender, DateTime? birth, bool deceased})?> _newPersonDialog(
    String kind,
  ) async {
    final given = TextEditingController();
    final surnames = TextEditingController();
    String? gender;
    DateTime? birth;
    var deceased = false;
    return showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => TextDiscardGuard(
          controllers: [given, surnames],
          child: AlertDialog(
            title: const Text('Persona nueva'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: given,
                    autofocus: true,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                  ),
                  TextField(
                    controller: surnames,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Apellidos (opcional)'),
                  ),
                  const SizedBox(height: 12),
                  GenderChoice(value: gender, onChanged: (g) => setState(() => gender = g)),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.cake_outlined),
                    label: Text(birth == null ? 'Fecha de nacimiento (opcional)' : fmtDay(birth!)),
                    onPressed: () async {
                      final d = await pickDate(context, birth ?? DateTime(1950));
                      if (d != null) setState(() => birth = d);
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Ya no está con nosotros'),
                    value: deceased,
                    onChanged: (v) => setState(() => deceased = v),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Quedará solo en el árbol. Si más adelante quieres que use la app, mantenla pulsada '
                    'y elige «Crear su cuenta en la app».',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
              FilledButton(
                onPressed: () {
                  if (given.text.trim().isEmpty) return;
                  Navigator.pop(context, (
                    given: given.text.trim(),
                    surnames: surnames.text.trim(),
                    gender: gender,
                    birth: birth,
                    deceased: deceased,
                  ));
                },
                child: const Text('Añadir'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _personSheet(TreeData tree, Person p) async {
    final s = ref.read(sessionProvider).requireValue!;
    final rel = tree.between(_center, p.id);
    final claims = (ref.read(pendingClaimsProvider).value ?? const <PersonClaim>[]).where((c) => c.personId == p.id);
    final myClaim = claims.any((c) => c.claimantId == s.person.id);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: PersonAvatar(p, radius: 26),
                title: Text(p.name, style: Theme.of(sheet).textTheme.titleLarge),
                subtitle: Text(_years(p)),
              ),
              ListTile(
                leading: const Icon(Icons.center_focus_strong),
                title: const Text('Ver su árbol'),
                onTap: () {
                  Navigator.pop(sheet);
                  _recenter(p.id);
                },
              ),
              if (!p.treeOnly)
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Ver su perfil'),
                  onTap: () {
                    Navigator.pop(sheet);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => PersonScreen(personId: p.id)));
                  },
                ),
              if (s.isAdmin && p.treeOnly && !p.deceased)
                ListTile(
                  leading: const Icon(Icons.person_add_alt_1),
                  title: const Text('Crear su cuenta en la app'),
                  subtitle: const Text('Pasará a la familia de la app y podrás invitarle'),
                  onTap: () async {
                    Navigator.pop(sheet);
                    final ok = await confirmCreateAccount(context, p.name);
                    if (!ok || !mounted) return;
                    await ref.read(repoProvider).setTreeOnly(p.id, false);
                    if (mounted) await showInviteSheet(context, ref, p);
                  },
                ),
              if (s.isAdmin && !p.treeOnly && p.id != s.person.id)
                SwitchListTile(
                  secondary: const Icon(Icons.family_restroom),
                  title: const Text('También en la familia de la app'),
                  value: !p.treeOnly,
                  onChanged: (v) {
                    ref.read(repoProvider).setTreeOnly(p.id, !v);
                    Navigator.pop(sheet);
                  },
                ),
              if (p.treeOnly && p.id != s.person.id && !myClaim)
                ListTile(
                  leading: const Icon(Icons.how_to_reg_outlined),
                  title: const Text('Soy yo, reclamar ficha'),
                  subtitle: Text(
                    s.isAdmin
                        ? 'Se une con tu ficha sin perder nada'
                        : 'Un administrador lo revisa y se une con tu ficha',
                  ),
                  onTap: () {
                    Navigator.pop(sheet);
                    askClaim(context, ref, p);
                  },
                ),
              if (myClaim)
                const ListTile(
                  leading: Icon(Icons.hourglass_top),
                  title: Text('Has dicho que eres tú'),
                  subtitle: Text('Falta que lo apruebe quien creó la ficha o un administrador'),
                ),
              if (s.isAdmin || p.createdByMembershipId == s.membership.id)
                for (final c in claims.where((c) => c.claimantId != s.person.id))
                  ListTile(
                    leading: const Icon(Icons.fact_check_outlined),
                    title: Text(
                      '${tree.persons[c.claimantId] == null ? 'Alguien' : displayName(tree.persons[c.claimantId]!)} dice que es esta persona',
                    ),
                    subtitle: const Text('Revisar y aprobar'),
                    onTap: () {
                      Navigator.pop(sheet);
                      decideClaim(context, ref, c);
                    },
                  ),
              if (s.isAdmin)
                ListTile(
                  leading: const Icon(Icons.merge_type),
                  title: const Text('Es la misma persona que…'),
                  subtitle: const Text('Unir con otra ficha repetida'),
                  onTap: () {
                    Navigator.pop(sheet);
                    mergeWithPicker(context, ref, p);
                  },
                ),
              if (rel != null)
                ListTile(
                  leading: const Icon(Icons.link_off),
                  title: const Text('Quitar este parentesco'),
                  onTap: () async {
                    Navigator.pop(sheet);
                    await ref.read(repoProvider).removeRelationship(rel.id);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.report_outlined),
                title: const Text('¿Algo no está bien?'),
                subtitle: const Text('Avisa de un error en el árbol'),
                onTap: () {
                  Navigator.pop(sheet);
                  reportTreeProblem(context, ref, p);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Una llave por persona para saber dónde ha quedado su ficha y unirla con
  /// líneas a sus padres.
  final Map<String, GlobalKey> _nodeKeys = {};
  final _linesKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).requireValue!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Árbol genealógico'),
        actions: [
          if (_center != session.person.id)
            IconButton(
              tooltip: 'Volver a mí',
              icon: const Icon(Icons.my_location),
              onPressed: () => _recenter(session.person.id),
            ),
          if (session.isAdmin)
            IconButton(
              tooltip: 'Importar un árbol (Gramps o GEDCOM)',
              icon: const Icon(Icons.upload_file),
              onPressed: _import,
            ),
        ],
      ),
      body: ref.watch(treeProvider).ui((tree) {
        final center = tree.persons[_center];
        if (center == null) return const SizedBox.shrink();
        final layout = _familyLayout(tree, center);

        // Cada ficha dice qué es de la persona del centro («Tía», «Primo»…).
        // Si alguien saliera dos veces, solo la primera lleva llave (y líneas).
        final shown = <String>{};
        Widget node(Person p, {bool main = false, bool faded = false, String? role}) => _Node(
          p,
          key: shown.add(p.id) ? _nodeKeys.putIfAbsent(p.id, GlobalKey.new) : null,
          main: main,
          faded: faded,
          role: role == null ? null : kinshipName(role, p.gender),
          onTap: () => _recenter(p.id),
          onLongPress: () => _personSheet(tree, p),
        );
        Widget add(String label, String kind) => _AddNode(label, onTap: () => _addRelative(tree, kind));

        final rows = layout.lastRow - layout.firstRow + 1;
        return InteractiveViewer(
          transformationController: _transform,
          constrained: false,
          minScale: 0.3,
          maxScale: 2.5,
          boundaryMargin: const EdgeInsets.all(400),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                children: [
                  SizedBox(
                    width: layout.width * _slot,
                    height: (rows - 1) * _pitch + 170,
                    child: Stack(
                      key: _linesKey,
                      clipBehavior: Clip.none,
                      children: [
                        // Debajo de las fichas, una línea de cada persona a cada uno de
                        // sus padres que esté a la vista.
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _LinesPainter(
                              stack: _linesKey,
                              keys: _nodeKeys,
                              shown: shown,
                              parentsOf: (id) => [for (final p in tree.parentsOf(id)) p.id],
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                        ),
                        for (final c in layout.cells)
                          Positioned(
                            left: c.x * _slot - (c.kind == _CellKind.me ? 75 : 62),
                            top: (c.row - layout.firstRow) * _pitch,
                            child: switch (c.kind) {
                              _CellKind.me => node(c.person!, main: true),
                              _CellKind.heart => const Padding(
                                padding: EdgeInsets.only(left: 49, top: 56),
                                child: Icon(Icons.favorite, size: 26, color: Color(0xFFB0643F)),
                              ),
                              _CellKind.add => add(c.label!, c.addKind!),
                              _ => node(c.person!, faded: c.faded, role: c.role),
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Toca a alguien para ver su árbol · mantén pulsado para más opciones · pellizca para acercar',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  /// Ancho de cada hueco y alto de cada generación, en píxeles.
  static const _slot = 164.0;
  static const _pitch = 210.0;

  /// Coloca el árbol por familias, como en los árboles de Gramps: cada
  /// pareja encima de sus hijos. Filas: 0 abuelos, 1 padres y tíos, 2 la
  /// persona (con hermanos, pareja y primos), 3 hijos, 4 nietos. A la
  /// izquierda la familia de un padre (sus hermanos con sus hijos) y a la
  /// derecha la del otro. Las posiciones van en huecos (x es el centro).
  _Layout _familyLayout(TreeData tree, Person center) {
    final cells = <_Cell>[];
    final taken = <String>{center.id};
    List<Person> fresh(Iterable<Person> people) => [
      for (final p in people)
        if (taken.add(p.id)) p,
    ];

    final parents = fresh(tree.parentsOf(center.id));
    final siblings = fresh(tree.siblingsOf(center.id));
    final partners = fresh(tree.partnersOf(center.id));
    final children = fresh(tree.childrenOf(center.id));
    final grandkids = {for (final c in children) c.id: fresh(tree.childrenOf(c.id))};
    final left = parents.isNotEmpty ? parents[0] : null;
    final right = parents.length > 1 ? parents[1] : null;
    final leftGrand = left == null ? <Person>[] : fresh(tree.parentsOf(left.id));
    final rightGrand = right == null ? <Person>[] : fresh(tree.parentsOf(right.id));

    // Cada tío con su pareja arriba y sus hijos (primos) debajo.
    List<({List<Person> top, List<Person> kids})> unitsOf(Person? parent) {
      if (parent == null) return const [];
      final out = <({List<Person> top, List<Person> kids})>[];
      for (final u in fresh(tree.siblingsOf(parent.id))) {
        final top = [u, ...fresh(tree.partnersOf(u.id))];
        out.add((top: top, kids: fresh([for (final t in top) ...tree.childrenOf(t.id)])));
      }
      return out;
    }

    final leftUnits = unitsOf(left);
    final rightUnits = unitsOf(right);

    var cursor = 0.0;
    void row(List<_Cell> items, double start) {
      for (final (i, c) in items.indexed) {
        cells.add(c.at(start + i + 0.5));
      }
    }

    void unit(({List<Person> top, List<Person> kids}) u) {
      final w = math.max(u.top.length, u.kids.length).toDouble();
      row([for (final t in u.top) _Cell.person(t, 1, role: 'Tío', faded: true)], cursor + (w - u.top.length) / 2);
      row([for (final k in u.kids) _Cell.person(k, 2, role: 'Primo', faded: true)], cursor + (w - u.kids.length) / 2);
      cursor += w;
    }

    final leftStart = cursor;
    for (final u in leftUnits.reversed) {
      unit(u);
    }

    // El centro: padres, la persona con hermanos y pareja, hijos y nietos.
    final me = [
      _Cell.add('Hermano o hermana', 'sibling', 2),
      for (final s in siblings) _Cell.person(s, 2, role: 'Hermano', faded: true),
      _Cell.me(center),
      for (final p in partners) ...[_Cell.heart(), _Cell.person(p, 2, role: 'Pareja')],
      if (partners.isEmpty) _Cell.add('Pareja', 'partner', 2),
    ];
    // El corazón no ocupa hueco: va entre la persona y su pareja.
    final meSlots = me.where((c) => c.kind != _CellKind.heart).length;
    double kidWidth(Person c) => math.max(1, grandkids[c.id]!.length).toDouble();
    final childrenWidth = children.fold(0.0, (a, c) => a + kidWidth(c)) + 1;
    final centerStart = cursor;
    final centerWidth = [2.0, meSlots.toDouble(), childrenWidth].reduce(math.max);
    final mid = centerStart + centerWidth / 2;

    // Padres (o el hueco para añadirlos), juntos en el medio.
    final parentRow = [
      if (left != null) _Cell.person(left, 1, role: 'Padre'),
      if (right != null) _Cell.person(right, 1, role: 'Padre'),
      if (parents.length < 2) _Cell.add('Padre o madre', 'parent', 1),
    ];
    row(parentRow, mid - parentRow.length / 2);

    var x = centerStart + (centerWidth - meSlots) / 2;
    double? meX;
    final partnerXs = <double>[];
    for (final c in me) {
      if (c.kind == _CellKind.heart) {
        cells.add(c.at(x)); // en el borde entre las dos fichas
        continue;
      }
      cells.add(c.at(x + 0.5));
      if (c.kind == _CellKind.me) meX = x + 0.5;
      if (c.role == 'Pareja') partnerXs.add(x + 0.5);
      x += 1;
    }

    // Hijos debajo de la persona y su pareja; cada nieto, debajo de su padre.
    final anchor = [meX!, ...partnerXs].reduce((a, b) => a + b) / (1 + partnerXs.length);
    var kx = (anchor - childrenWidth / 2).clamp(centerStart, centerStart + centerWidth - childrenWidth);
    for (final c in children) {
      final w = kidWidth(c);
      cells.add(_Cell.person(c, 3, role: 'Hijo').at(kx + w / 2));
      row([
        for (final g in grandkids[c.id]!) _Cell.person(g, 4, role: 'Nieto'),
      ], kx + (w - grandkids[c.id]!.length) / 2);
      kx += w;
    }
    cells.add(_Cell.add('Hijo o hija', 'child', 3).at(kx + 0.5));
    cursor = centerStart + centerWidth;

    for (final u in rightUnits) {
      unit(u);
    }

    // Abuelos encima de la familia de cada padre, sin pasar del medio.
    double xOf(Person? p) => p == null ? mid : cells.firstWhere((c) => c.person?.id == p.id).x;
    if (leftGrand.isNotEmpty) {
      final from = leftUnits.isEmpty ? xOf(left) : leftStart + 0.5;
      final c = math.min((from + xOf(left)) / 2, mid - leftGrand.length / 2);
      row([for (final g in leftGrand) _Cell.person(g, 0, role: 'Abuelo')], c - leftGrand.length / 2);
    }
    if (rightGrand.isNotEmpty) {
      final to = rightUnits.isEmpty ? xOf(right) : cursor - 0.5;
      final c = math.max((xOf(right) + to) / 2, mid + rightGrand.length / 2);
      row([for (final g in rightGrand) _Cell.person(g, 0, role: 'Abuelo')], c - rightGrand.length / 2);
    }

    // Todo a la vista: que nada quede a la izquierda del principio.
    final minX = cells.map((c) => c.x).reduce(math.min) - 0.5;
    final maxX = cells.map((c) => c.x).reduce(math.max) + 0.5;
    return _Layout(
      [for (final c in cells) c.at(c.x - minX)],
      width: maxX - minX,
      firstRow: cells.map((c) => c.row).reduce(math.min),
      lastRow: cells.map((c) => c.row).reduce(math.max),
    );
  }
}

enum _CellKind { person, me, add, heart }

/// Una ficha del árbol colocada: su fila y el centro de su hueco.
class _Cell {
  const _Cell._(
    this.kind,
    this.row, {
    this.person,
    this.role,
    this.faded = false,
    this.label,
    this.addKind,
    this.x = 0,
  });
  _Cell.person(Person p, int row, {String? role, bool faded = false})
    : this._(_CellKind.person, row, person: p, role: role, faded: faded);
  _Cell.me(Person p) : this._(_CellKind.me, 2, person: p);
  _Cell.add(String label, String kind, int row) : this._(_CellKind.add, row, label: label, addKind: kind);
  _Cell.heart() : this._(_CellKind.heart, 2);

  final _CellKind kind;
  final int row;
  final double x;
  final Person? person;
  final String? role;
  final bool faded;
  final String? label;
  final String? addKind;

  _Cell at(double x) =>
      _Cell._(kind, row, person: person, role: role, faded: faded, label: label, addKind: addKind, x: x);
}

class _Layout {
  const _Layout(this.cells, {required this.width, required this.firstRow, required this.lastRow});
  final List<_Cell> cells;
  final double width;
  final int firstRow;
  final int lastRow;
}

Future<bool> confirmCreateAccount(BuildContext context, String name) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Crear la cuenta de $name?'),
        content: const Text(
          'Aparecerá en la lista de Familia, en el carrusel y en los cumpleaños, y podrás darle '
          'un código de invitación para que entre desde su móvil.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Crear cuenta')),
        ],
      ),
    ) ??
    false;

/// Dibuja, de cada padre o madre a su hijo, una línea en escuadra: baja
/// desde debajo de la ficha del padre, cruza y entra por arriba en la del
/// hijo. Las posiciones se leen de las fichas ya colocadas.
class _LinesPainter extends CustomPainter {
  _LinesPainter({
    required this.stack,
    required this.keys,
    required this.shown,
    required this.parentsOf,
    required this.color,
  });
  final GlobalKey stack;
  final Map<String, GlobalKey> keys;

  /// Quién tiene ficha a la vista (se llena al construir las fichas, antes
  /// de pintar).
  final Set<String> shown;
  final List<String> Function(String id) parentsOf;
  final Color color;

  Rect? _rect(String id, RenderBox origin) {
    final box = keys[id]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero, ancestor: origin) & box.size;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final origin = stack.currentContext?.findRenderObject();
    if (origin is! RenderBox) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final links = [
      for (final child in shown)
        for (final parent in parentsOf(child))
          if (shown.contains(parent)) (parent, child),
    ];
    // Los padres de un mismo hijo se juntan a la misma altura, aunque sus
    // fichas no midan lo mismo.
    final lowest = <String, double>{};
    for (final (parent, child) in links) {
      final a = _rect(parent, origin);
      if (a != null) lowest[child] = math.max(lowest[child] ?? a.bottom, a.bottom);
    }
    for (final (parent, child) in links) {
      final a = _rect(parent, origin);
      final b = _rect(child, origin);
      if (a == null || b == null || b.top <= a.bottom) continue;
      final from = a.bottomCenter;
      final to = b.topCenter;
      // El codo, en el hueco que hay bajo la fila de los padres.
      final elbow = math.min(lowest[child]! + 18, to.dy - 6);
      canvas.drawPath(
        Path()
          ..moveTo(from.dx, from.dy)
          ..lineTo(from.dx, elbow)
          ..lineTo(to.dx, elbow)
          ..lineTo(to.dx, to.dy),
        paint,
      );
    }
  }

  // Las fichas pueden moverse sin que cambie nada de esto: se repinta siempre.
  @override
  bool shouldRepaint(_LinesPainter old) => true;
}

class _Node extends StatelessWidget {
  const _Node(
    this.person, {
    super.key,
    required this.onTap,
    required this.onLongPress,
    this.main = false,
    this.faded = false,
    this.role,
  });
  final Person person;

  /// Qué es de la persona del centro: «Abuela», «Tío», «Prima»…
  final String? role;
  final bool main;
  final bool faded;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Opacity(
      opacity: faded ? 0.6 : 1,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          width: main ? 150 : 124,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: main ? personGradient(person) : null,
            color: main ? null : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
            boxShadow: main ? const [BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 4))] : null,
          ),
          child: Column(
            children: [
              if (role != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    role!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant),
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(color: main ? Colors.white : Colors.transparent, shape: BoxShape.circle),
                child: PersonAvatar(person, radius: main ? 30 : 24),
              ),
              const SizedBox(height: 6),
              Text(
                person.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w700, color: main ? Colors.white : null),
              ),
              if (_years(person).isNotEmpty)
                Text(
                  _years(person),
                  style: TextStyle(fontSize: 12, color: main ? Colors.white70 : scheme.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddNode extends StatelessWidget {
  const _AddNode(this.label, {required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: 124,
        constraints: const BoxConstraints(minHeight: 110),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: scheme.outline, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, color: scheme.primary, size: 30),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
