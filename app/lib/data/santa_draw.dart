import 'dart:math';

/// Sorteo del amigo invisible.
///
/// Devuelve quién regala a quién (regalador -> receptor) de forma que nadie
/// se toca a sí mismo ni a alguien con quien está excluido (en los dos
/// sentidos). Devuelve null si con esas exclusiones es imposible.
///
/// No hace falta que el número de personas sea par: no se forman parejas,
/// sino una cadena (A regala a B, B a C, C a A…), así que vale con tres,
/// cinco o los que sean.
///
/// Busca de forma exhaustiva (con orden aleatorio), así que si dice que es
/// imposible, lo es de verdad.
Map<String, String>? drawSecretSanta(
  List<String> participants, {
  Set<(String, String)> exclusions = const {},
  Random? random,
}) {
  if (participants.length < 2) return null;
  final rnd = random ?? Random.secure();
  bool forbidden(String a, String b) =>
      a == b || exclusions.contains((a, b)) || exclusions.contains((b, a));

  final options = {
    for (final g in participants) g: [for (final r in participants) if (!forbidden(g, r)) r]..shuffle(rnd),
  };
  // Primero quien tiene menos opciones: la búsqueda acaba enseguida.
  final givers = [...participants]..shuffle(rnd);
  givers.sort((a, b) => options[a]!.length.compareTo(options[b]!.length));
  final result = <String, String>{};
  final taken = <String>{};

  bool assign(int i) {
    if (i == givers.length) return true;
    final g = givers[i];
    for (final r in options[g]!) {
      if (taken.contains(r)) continue;
      result[g] = r;
      taken.add(r);
      if (assign(i + 1)) return true;
      taken.remove(r);
      result.remove(g);
    }
    return false;
  }

  return assign(0) ? Map.of(result) : null;
}

/// ¿Se puede sortear con estas exclusiones?
bool santaPossible(List<String> participants, Set<(String, String)> exclusions) =>
    drawSecretSanta(participants, exclusions: exclusions, random: Random(1)) != null;
