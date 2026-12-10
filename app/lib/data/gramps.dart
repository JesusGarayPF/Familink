// Lector de archivos de Gramps (.gramps): XML, normalmente comprimido con
// gzip. Lee personas, familias, hechos (nacimiento, boda, entierro…),
// lugares y notas: todo lo que la app puede guardar del árbol.
import 'dart:convert';
import 'dart:io';

import 'package:xml/xml.dart';

class GrampsFact {
  GrampsFact(this.kind, {this.dateText, this.sortDate, this.exact, this.place, this.description});
  final String kind; // birth, death, marriage… o el tipo original
  final String? dateText; // «10 ene 1644», «hacia 1680»
  final String? sortDate; // «1644-01-10», «1680»
  final DateTime? exact; // solo si la fecha es completa y segura
  final String? place;
  final String? description;
}

class GrampsPerson {
  GrampsPerson(this.handle, this.id);
  final String handle;
  final String id; // I0001
  String name = '';
  String? gender;
  final facts = <GrampsFact>[];
  final notes = <String>[];

  bool get deceased => facts.any((f) => f.kind == 'death' || f.kind == 'burial');
  DateTime? get birth => facts.where((f) => f.kind == 'birth').map((f) => f.exact).whereType<DateTime>().firstOrNull;
}

class GrampsFamily {
  GrampsFamily(this.handle);
  final String handle;
  String? father;
  String? mother;
  final children = <String>[];
  final facts = <GrampsFact>[];
}

class GrampsTree {
  final persons = <String, GrampsPerson>{}; // por handle
  final families = <GrampsFamily>[];
}

/// Descomprime si hace falta (los .gramps suelen ir en gzip).
String grampsText(List<int> bytes) {
  final raw = bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b ? gzip.decode(bytes) : bytes;
  return utf8.decode(raw, allowMalformed: true);
}

bool looksLikeGramps(List<int> bytes) {
  try {
    return grampsText(bytes.length > 4096 && !(bytes[0] == 0x1f && bytes[1] == 0x8b) ? bytes.sublist(0, 4096) : bytes)
        .contains('gramps-project.org');
  } catch (_) {
    return false;
  }
}

const _kinds = {
  'Birth': 'birth',
  'Baptism': 'baptism',
  'Christening': 'baptism',
  'Death': 'death',
  'Burial': 'burial',
  'Cremation': 'burial',
  'Marriage': 'marriage',
  'Divorce': 'divorce',
  'Emigration': 'emigration',
  'Immigration': 'immigration',
  'Engagement': 'engagement',
  'Occupation': 'occupation',
  'Residence': 'residence',
};

const _monthsShort = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

/// «1644-01-10» → («10 ene 1644», fecha exacta); «1680» → «1680»;
/// «1901-03» o «1901-03-00» → «mar 1901».
(String, DateTime?) _formatIso(String val) {
  final parts = val.split('-');
  final y = int.tryParse(parts[0]);
  if (y == null || y == 0) return (val, null);
  final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  final d = parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;
  if (m < 1 || m > 12) return ('$y', null);
  if (d < 1) return ('${_monthsShort[m - 1]} $y', null);
  return ('$d ${_monthsShort[m - 1]} $y', DateTime(y, m, d));
}

/// Fecha de un evento de Gramps: <dateval>, <daterange>, <datespan> o
/// <datestr>. Devuelve (texto, para ordenar, exacta).
(String?, String?, DateTime?) _date(XmlElement event) {
  XmlElement? first(String tag) => event.findElements(tag).firstOrNull;
  final val = first('dateval');
  if (val != null) {
    final v = val.getAttribute('val') ?? '';
    final (text, exact) = _formatIso(v);
    final type = val.getAttribute('type'); // about, before, after
    final quality = val.getAttribute('quality'); // estimated, calculated
    final prefix = switch (type) { 'about' => 'hacia ', 'before' => 'antes de ', 'after' => 'después de ', _ => '' };
    final suffix = quality == null ? '' : ' (aprox.)';
    final sure = type == null && quality == null;
    return ('$prefix$text$suffix', v, sure ? exact : null);
  }
  for (final tag in ['daterange', 'datespan']) {
    final r = first(tag);
    if (r == null) continue;
    final a = _formatIso(r.getAttribute('start') ?? '').$1;
    final b = _formatIso(r.getAttribute('stop') ?? '').$1;
    return (tag == 'daterange' ? 'entre $a y $b' : 'de $a a $b', r.getAttribute('start'), null);
  }
  final str = first('datestr')?.getAttribute('val');
  return (str, null, null);
}

GrampsTree parseGramps(String xmlText) {
  final doc = XmlDocument.parse(xmlText);
  final root = doc.rootElement;
  Iterable<XmlElement> all(String section, String tag) =>
      root.findElements(section).expand((s) => s.findElements(tag));

  // Lugares: nombre + los que lo contienen («Villacé, León, España»).
  final placeName = <String, String>{};
  final placeParent = <String, String>{};
  for (final p in all('places', 'placeobj')) {
    final h = p.getAttribute('handle')!;
    placeName[h] = p.findElements('pname').firstOrNull?.getAttribute('value') ??
        p.findElements('ptitle').firstOrNull?.innerText ??
        '';
    final parent = p.findElements('placeref').firstOrNull?.getAttribute('hlink');
    if (parent != null) placeParent[h] = parent;
  }
  String? placeOf(String? h) {
    if (h == null) return null;
    final parts = <String>[];
    var cur = h;
    for (var i = 0; i < 8; i++) {
      final n = placeName[cur];
      if (n != null && n.isNotEmpty && !parts.contains(n)) parts.add(n);
      final up = placeParent[cur];
      if (up == null) break;
      cur = up;
    }
    return parts.isEmpty ? null : parts.join(', ');
  }

  final notes = <String, String>{
    for (final n in all('notes', 'note'))
      n.getAttribute('handle')!: n.findElements('text').firstOrNull?.innerText.trim() ?? '',
  };
  List<String> notesOf(XmlElement e) => [
        for (final r in e.findElements('noteref'))
          if ((notes[r.getAttribute('hlink')] ?? '').isNotEmpty) notes[r.getAttribute('hlink')]!,
      ];

  final events = <String, GrampsFact>{};
  for (final e in all('events', 'event')) {
    final type = e.findElements('type').firstOrNull?.innerText.trim() ?? '';
    final (text, sort, exact) = _date(e);
    final desc = [
      e.findElements('description').firstOrNull?.innerText.trim() ?? '',
      ...notesOf(e),
    ].where((t) => t.isNotEmpty).join('\n');
    events[e.getAttribute('handle')!] = GrampsFact(
      _kinds[type] ?? type,
      dateText: text,
      sortDate: sort,
      exact: exact,
      place: placeOf(e.findElements('place').firstOrNull?.getAttribute('hlink')),
      description: desc.isEmpty ? null : desc,
    );
  }

  final tree = GrampsTree();
  for (final p in all('people', 'person')) {
    final person = GrampsPerson(p.getAttribute('handle')!, p.getAttribute('id') ?? '');
    final g = p.findElements('gender').firstOrNull?.innerText.trim();
    person.gender = g == 'M' || g == 'F' ? g : null;
    final n = p.findElements('name').firstOrNull;
    if (n != null) {
      final first = n.findElements('first').firstOrNull?.innerText.trim() ?? '';
      final surnames = [
        for (final s in n.findElements('surname'))
          [s.getAttribute('prefix') ?? '', s.innerText.trim()].where((t) => t.isNotEmpty).join(' '),
      ].where((t) => t.isNotEmpty);
      person.name = [first, ...surnames].where((t) => t.isNotEmpty).join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    }
    for (final r in p.findElements('eventref')) {
      final role = r.getAttribute('role');
      final f = events[r.getAttribute('hlink')];
      if (f != null && (role == null || role == 'Primary')) person.facts.add(f);
    }
    person.notes.addAll(notesOf(p));
    tree.persons[person.handle] = person;
  }
  for (final f in all('families', 'family')) {
    final fam = GrampsFamily(f.getAttribute('handle')!)
      ..father = f.findElements('father').firstOrNull?.getAttribute('hlink')
      ..mother = f.findElements('mother').firstOrNull?.getAttribute('hlink');
    for (final c in f.findElements('childref')) {
      final h = c.getAttribute('hlink');
      if (h != null) fam.children.add(h);
    }
    for (final r in f.findElements('eventref')) {
      final e = events[r.getAttribute('hlink')];
      if (e != null) fam.facts.add(e);
    }
    tree.families.add(fam);
  }
  return tree;
}
