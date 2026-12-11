import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
