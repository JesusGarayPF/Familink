import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../data/repository.dart';
import 'common.dart';

/// Hoja para elegir personas de la familia: «A toda la familia» o una
/// lista con casillas. Quien elige va siempre. Devuelve null si se cierra
/// sin elegir; si no, `(who: null)` para toda la familia o el conjunto.
Future<({Set<String>? who})?> pickPeople(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String allLabel,
  String? allSubtitle,
  Set<String>? current,
}) async {
  final s = ref.read(sessionProvider).requireValue!;
  final persons = (ref.read(personsProvider).value ?? const <PersonView>[])
      .where((p) => !p.person.deceased && !p.person.treeOnly)
      .toList();
  var all = current == null;
  final chosen = {...?current, s.person.id};
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setState) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * 0.85),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                child: Row(
                  children: [
                    Expanded(child: Text(title, style: Theme.of(sheet).textTheme.titleLarge)),
                    IconButton(
                      tooltip: 'Cerrar',
                      iconSize: 28,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(sheet),
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                title: Text(allLabel),
                subtitle: allSubtitle == null ? null : Text(allSubtitle),
                value: all,
                onChanged: (v) => setState(() => all = v),
              ),
              if (!all)
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final pv in persons)
                        CheckboxListTile(
                          secondary: PersonAvatar(pv.person, radius: 18),
                          title: Text(
                            pv.person.id == s.person.id ? '${displayName(pv.person)} (tú)' : displayName(pv.person),
                          ),
                          value: chosen.contains(pv.person.id),
                          onChanged: pv.person.id == s.person.id
                              ? null
                              : (v) => setState(() => v! ? chosen.add(pv.person.id) : chosen.remove(pv.person.id)),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(onPressed: () => Navigator.pop(sheet, true), child: const Text('Listo')),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (ok != true) return null;
  return (who: all ? null : chosen);
}

/// Hoja para elegir a alguien del árbol con un buscador (en árboles grandes
/// la lista es muy larga). Devuelve su id; con [allowNew], arriba sale
/// «Persona nueva», que devuelve `'__nueva__'`.
class PersonSearchSheet extends StatefulWidget {
  const PersonSearchSheet({
    super.key,
    required this.title,
    required this.candidates,
    this.allowNew = false,
    this.subtitle,
  });
  final String title;
  final List<Person> candidates;
  final bool allowNew;

  /// Lo que sale debajo del nombre (años, por ejemplo).
  final String Function(Person)? subtitle;

  @override
  State<PersonSearchSheet> createState() => _PersonSearchSheetState();
}

class _PersonSearchSheetState extends State<PersonSearchSheet> {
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
              if (widget.allowNew)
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
                    autofocus: !widget.allowNew,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      labelText: widget.allowNew ? 'O busca a alguien del árbol' : 'Busca a alguien del árbol',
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
                          widget.allowNew
                              ? 'No hay nadie en el árbol con «${_q.trim()}». Si es alguien nuevo, toca «Persona nueva».'
                              : 'No hay nadie en el árbol con «${_q.trim()}».',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        itemCount: found.length,
                        itemBuilder: (_, i) {
                          final p = found[i];
                          final sub = widget.subtitle?.call(p) ?? '';
                          return ListTile(
                            leading: PersonAvatar(p),
                            title: Text(p.name),
                            subtitle: sub.isEmpty ? null : Text(sub),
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
