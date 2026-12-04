// Lector mínimo de GEDCOM (5.5), el formato que exportan los programas de
// genealogía (Ancestry, MyHeritage, FamilySearch, Gramps…).
//
// Solo lee lo que la app usa: personas (nombre, nacimiento, fallecimiento)
// y familias (pareja e hijos).

class GedIndividual {
  GedIndividual(this.xref);
  final String xref;
  String name = '';
  DateTime? birth;
  bool deceased = false;
}

class GedFamily {
  String? husband;
  String? wife;
  final children = <String>[];
}

class Gedcom {
  final individuals = <String, GedIndividual>{};
  final families = <GedFamily>[];
}

const _months = {
  'JAN': 1, 'FEB': 2, 'MAR': 3, 'APR': 4, 'MAY': 5, 'JUN': 6, //
  'JUL': 7, 'AUG': 8, 'SEP': 9, 'OCT': 10, 'NOV': 11, 'DEC': 12,
};

/// Solo fechas completas (día, mes y año): una fecha a medias pondría un
/// cumpleaños falso. «ABT 1940», «1940» o «MAR 1940» se ignoran.
DateTime? parseGedcomDate(String raw) {
  final m = RegExp(r'^(\d{1,2})\s+([A-Z]{3})\s+(\d{3,4})$').firstMatch(raw.trim().toUpperCase());
  if (m == null) return null;
  final month = _months[m.group(2)];
  if (month == null) return null;
  return DateTime(int.parse(m.group(3)!), month, int.parse(m.group(1)!));
}

Gedcom parseGedcom(String content) {
  final ged = Gedcom();
  GedIndividual? ind;
  GedFamily? fam;
  String? event; // BIRT / DEAT en curso
  final line = RegExp(r'^\s*(\d+)\s+(@[^@]+@\s+)?(\S+)\s?(.*)$');

  for (final raw in content.split(RegExp(r'\r?\n'))) {
    final m = line.firstMatch(raw);
    if (m == null) continue;
    final level = int.parse(m.group(1)!);
    final xref = m.group(2)?.trim();
    final tag = m.group(3)!.toUpperCase();
    final value = m.group(4)!.trim();

    if (level == 0) {
      ind = null;
      fam = null;
      event = null;
      if (tag == 'INDI' && xref != null) {
        ind = ged.individuals[xref] = GedIndividual(xref);
      } else if (tag == 'FAM') {
        fam = GedFamily();
        ged.families.add(fam);
      }
      continue;
    }
    if (ind != null) {
      if (level == 1) {
        event = tag;
        if (tag == 'NAME' && ind.name.isEmpty) {
          // «Juan /García López/» -> «Juan García López»
          ind.name = value.replaceAll('/', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
        } else if (tag == 'DEAT') {
          ind.deceased = true;
        }
      } else if (level == 2 && tag == 'DATE' && event == 'BIRT') {
        ind.birth = parseGedcomDate(value);
      }
    } else if (fam != null && level == 1) {
      switch (tag) {
        case 'HUSB':
          fam.husband = value;
        case 'WIFE':
          fam.wife = value;
        case 'CHIL':
          fam.children.add(value);
      }
    }
  }
  return ged;
}
