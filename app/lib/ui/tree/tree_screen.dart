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
      builder: (sheet) => _RelativeSheet(title: title, candidates: candidates),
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
        final parents = tree.parentsOf(_center);
        final grandparents = [for (final p in parents) ...tree.parentsOf(p.id)];
        final partners = tree.partnersOf(_center);
        final siblings = tree.siblingsOf(_center);
        final children = tree.childrenOf(_center);
        final grandchildren = [for (final c in children) ...tree.childrenOf(c.id)];
        final uncles = tree.auntsUnclesOf(_center);
        final cousins = tree.cousinsOf(_center);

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
              child: Stack(
                key: _linesKey,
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
                  Column(
                    children: [
                      if (grandparents.isNotEmpty) ...[
                        _Generation('Abuelos', [for (final g in grandparents) node(g, role: 'Abuelo')]),
                        const _Link(),
                      ],
                      _Side([
                        _Generation('Padres', [
                          for (final p in parents) node(p, role: 'Padre'),
                          if (parents.length < 2) add('Padre o madre', 'parent'),
                        ]),
                        if (uncles.isNotEmpty)
                          _Generation('Tíos', [for (final t in uncles) node(t, faded: true, role: 'Tío')]),
                      ]),
                      const _Link(),
                      _Side([
                        _Generation('', [
                          add('Hermano o hermana', 'sibling'),
                          for (final s in siblings) node(s, faded: true, role: 'Hermano'),
                          node(center, main: true),
                          for (final p in partners) ...[
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 2),
                              child: Icon(Icons.favorite, color: Color(0xFFB0643F)),
                            ),
                            node(p, role: 'Pareja'),
                          ],
                          if (partners.isEmpty) add('Pareja', 'partner'),
                        ]),
                        if (cousins.isNotEmpty)
                          _Generation('Primos', [for (final c in cousins) node(c, faded: true, role: 'Primo')]),
                      ]),
                      const _Link(),
                      _Generation('Hijos', [
                        for (final c in children) node(c, role: 'Hijo'),
                        add('Hijo o hija', 'child'),
                      ]),
                      if (grandchildren.isNotEmpty) ...[
                        const _Link(),
                        _Generation('Nietos', [for (final g in grandchildren) node(g, role: 'Nieto')]),
                      ],
                      const SizedBox(height: 32),
                      Text(
                        'Toca a alguien para ver su árbol · mantén pulsado para más opciones · pellizca para acercar',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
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

class _Generation extends StatelessWidget {
  const _Generation(this.label, this.children);
  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            // Con el fondo de la pantalla, para que las líneas pasen por detrás.
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [for (final c in children) Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: c)],
        ),
      ],
    );
  }
}

/// Grupos de la misma generación uno al lado del otro (padres y tíos;
/// la persona con sus hermanos y los primos), separados por una línea.
class _Side extends StatelessWidget {
  const _Side(this.groups);
  final List<Widget> groups;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (final (i, g) in groups.indexed) ...[
        if (i > 0)
          Container(
            width: 1,
            height: 120,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        g,
      ],
    ],
  );
}

class _Link extends StatelessWidget {
  const _Link();

  // Solo el hueco entre generaciones: las líneas las dibuja [_LinesPainter].
  @override
  Widget build(BuildContext context) => const SizedBox(height: 40);
}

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

/// Hoja para elegir el pariente: «Persona nueva» y, debajo, quien ya está en
/// el árbol, con un buscador (en árboles grandes la lista es muy larga).
class _RelativeSheet extends StatefulWidget {
  const _RelativeSheet({required this.title, required this.candidates});
  final String title;
  final List<Person> candidates;

  @override
  State<_RelativeSheet> createState() => _RelativeSheetState();
}

class _RelativeSheetState extends State<_RelativeSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final found = widget.candidates.where((p) => personMatches(p, _q)).toList();
    final media = MediaQuery.of(context);
    return Padding(
      // Que el teclado no tape la lista.
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        child: SizedBox(
          height: (media.size.height - media.viewInsets.bottom - media.padding.top - 48).clamp(
            240.0,
            media.size.height * 0.75,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(title: Text(widget.title, style: Theme.of(context).textTheme.titleLarge)),
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_add_alt_1)),
                title: const Text('Persona nueva'),
                onTap: () => Navigator.pop(context, '__nueva__'),
              ),
              if (widget.candidates.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      labelText: 'O busca a alguien del árbol',
                      hintText: 'Nombre o apellido',
                    ),
                    onChanged: (v) => setState(() => _q = v),
                  ),
                ),
              Expanded(
                child: found.isEmpty && _q.trim().isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No hay nadie en el árbol con «${_q.trim()}». Si es alguien nuevo, toca «Persona nueva».',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        itemCount: found.length,
                        itemBuilder: (_, i) {
                          final p = found[i];
                          final years = _years(p);
                          return ListTile(
                            leading: PersonAvatar(p),
                            title: Text(p.name),
                            subtitle: years.isEmpty ? null : Text(years),
                            onTap: () => Navigator.pop(context, p.id),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
