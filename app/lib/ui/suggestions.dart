// Sugerir datos que fija otra persona: la fecha de una foto (la fija quien
// la subió) y los datos de un perfil sin cuenta (los fija quien lo creó).
// También «¿Algo no está bien?» para avisar de un error en el árbol.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../data/repository.dart';
import 'common.dart';
import 'design.dart';
import 'memory_date.dart';

/// Nombre de quien hizo algo, por su membresía.
String nameOfMembership(WidgetRef ref, String membershipId) {
  final people = ref.read(personsProvider).value ?? const <PersonView>[];
  final p = people.where((v) => v.membership.id == membershipId).firstOrNull;
  return p == null ? 'Alguien de la familia' : displayName(p.person);
}

const personFieldLabels = {
  'birthDate': 'Fecha de nacimiento',
  'nickname': 'Cómo le llamáis',
  'name': 'Nombre y apellidos',
  'gender': 'Género',
  'note': 'Algo de su historia',
};

String genderLabel(String? g) => switch (g) {
  'F' => 'Femenino',
  'M' => 'Masculino',
  _ => 'Prefiero no decirlo',
};

/// El valor de una sugerencia, en palabras.
String suggestionValue(Suggestion g) {
  if (g.targetKind == 'media' || g.field == 'birthDate') {
    final d = DateTime.tryParse(g.value);
    if (d == null) return g.value;
    return g.targetKind == 'media' ? fmtMemory(d, g.precision) : fmtDay(d);
  }
  if (g.field == 'gender') return genderLabel(g.value.isEmpty ? null : g.value);
  return g.value;
}

/// Sugerir otra fecha para una foto que subió otra persona.
Future<void> suggestMediaDate(BuildContext context, WidgetRef ref, MediaFile m) async {
  final picked = await pickMemoryDate(context, initial: m.memoryDate, precision: DatePrecision.of(m.datePrecision));
  if (picked == null) return;
  final (d, precision) = picked;
  final s = ref.read(sessionProvider).requireValue!;
  await ref
      .read(repoProvider)
      .suggest(
        s,
        targetKind: 'media',
        targetId: m.id,
        field: 'date',
        value: d.toIso8601String(),
        precision: precision.stored,
      );
  if (context.mounted) showMessage(context, 'Sugerencia enviada a ${nameOfMembership(ref, m.authorMembershipId)}');
}

/// Sugerir un dato de un perfil sin cuenta.
Future<void> suggestPersonData(BuildContext context, WidgetRef ref, Person p) async {
  final field = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
            child: Text('¿Qué quieres sugerir?', style: Theme.of(sheet).textTheme.titleLarge),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text('Lo verá quien creó el perfil, que lo aceptará o lo descartará.'),
          ),
          for (final e in personFieldLabels.entries)
            ListTile(title: Text(e.value), onTap: () => Navigator.pop(sheet, e.key)),
        ],
      ),
    ),
  );
  if (field == null || !context.mounted) return;
  String? value;
  switch (field) {
    case 'birthDate':
      final d = await showDatePicker(
        context: context,
        initialDate: p.birthDate ?? DateTime(1950),
        firstDate: DateTime(1800),
        lastDate: DateTime.now(),
        helpText: 'Fecha de nacimiento',
      );
      value = d?.toIso8601String();
    case 'gender':
      value = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (sheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final g in const ['F', 'M', ''])
                ListTile(title: Text(genderLabel(g.isEmpty ? null : g)), onTap: () => Navigator.pop(sheet, g)),
            ],
          ),
        ),
      );
    default:
      value = await askText(
        context,
        title: personFieldLabels[field]!,
        initial: switch (field) {
          'nickname' => p.nickname,
          'name' => p.name,
          _ => null,
        },
        multiline: field == 'note',
      );
  }
  if (value == null || !context.mounted) return;
  if (value.trim().isEmpty && field != 'gender') return;
  final s = ref.read(sessionProvider).requireValue!;
  await ref.read(repoProvider).suggest(s, targetKind: 'person', targetId: p.id, field: field, value: value);
  if (context.mounted) showMessage(context, 'Sugerencia enviada');
}

/// «¿Algo no está bien?»: avisar de un error en el árbol (un parentesco,
/// una fecha, alguien que falta…). Lo ven quien creó la ficha y los admins.
Future<void> reportTreeProblem(BuildContext context, WidgetRef ref, Person p) async {
  final text = await askText(
    context,
    title: '¿Algo no está bien?',
    hint: 'Por ejemplo: «La abuela Carmen es hermana de Pepe, no su prima»',
    message:
        'Cuéntalo con tus palabras. Lo verá quien creó la ficha de ${displayName(p)} y quien administra la familia.',
    multiline: true,
    action: 'Enviar',
  );
  if (text == null || text.trim().isEmpty || !context.mounted) return;
  final s = ref.read(sessionProvider).requireValue!;
  await ref.read(repoProvider).suggest(s, targetKind: 'person', targetId: p.id, field: 'report', value: text);
  if (context.mounted) showMessage(context, 'Aviso enviado. ¡Gracias!');
}

/// Pide un texto en un diálogo. Null si se cancela.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String? initial,
  String? hint,
  String? message,
  bool multiline = false,
  String action = 'Sugerir',
}) {
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (dialog) => TextDiscardGuard(
      controllers: [c],
      child: AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (message != null) ...[Text(message), const SizedBox(height: 12)],
            TextField(
              controller: c,
              autofocus: true,
              minLines: multiline ? 3 : 1,
              maxLines: multiline ? 6 : 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: hint),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialog, c.text), child: Text(action)),
        ],
      ),
    ),
  );
}

/// Las sugerencias sin decidir sobre algo, cada una con quién la hizo.
/// Quien decide puede aceptar o descartar; quien la hizo, retirarla.
class SuggestionList extends ConsumerWidget {
  const SuggestionList({
    super.key,
    required this.targetKind,
    required this.targetId,
    required this.canDecide,
    this.dark = false,
  });
  final String targetKind;
  final String targetId;

  /// Si quien mira es quien decide (quien subió la foto o creó la ficha).
  final bool canDecide;

  /// Sobre fondo negro (el visor de fotos).
  final bool dark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(suggestionsProvider('$targetKind:$targetId')).value ?? const <Suggestion>[];
    if (list.isEmpty) return const SizedBox.shrink();
    final s = ref.watch(sessionProvider).requireValue!;
    final k = Tokens.of(context);
    final text = dark ? Colors.white : k.text;
    final soft = dark ? Colors.white70 : k.textSoft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in list)
          Builder(
            builder: (context) {
              final mine = g.authorMembershipId == s.membership.id;
              final title = switch ((g.targetKind, g.field)) {
                ('media', _) => suggestionValue(g),
                (_, 'report') => g.value,
                _ => '${personFieldLabels[g.field] ?? g.field}: ${suggestionValue(g)}',
              };
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 16, color: text)),
                    Text(
                      '${g.field == 'report' ? 'Avisado' : 'Sugerida'} por ${mine ? 'ti' : nameOfMembership(ref, g.authorMembershipId)} · ${fmtRelative(g.createdAt)}',
                      style: mono(13, soft),
                    ),
                    if (canDecide || mine)
                      Wrap(
                        spacing: 8,
                        children: [
                          if (canDecide && !mine)
                            TextButton(
                              style: TextButton.styleFrom(foregroundColor: text),
                              onPressed: () => ref.read(repoProvider).decideSuggestion(s, g, accept: true),
                              child: Text(g.field == 'report' ? 'Ya está arreglado' : 'Aceptar'),
                            ),
                          if (canDecide && !mine)
                            TextButton(
                              style: TextButton.styleFrom(foregroundColor: soft),
                              onPressed: () => ref.read(repoProvider).decideSuggestion(s, g, accept: false),
                              child: Text(g.field == 'report' ? 'No hace falta' : 'Descartar'),
                            ),
                          if (mine)
                            TextButton(
                              style: TextButton.styleFrom(foregroundColor: soft),
                              onPressed: () => ref.read(repoProvider).withdrawSuggestion(s, g),
                              child: const Text('Retirar'),
                            ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}
