import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'common.dart';

/// Cuánto se sabe de la fecha de un recuerdo. En la base de datos, el día
/// exacto se guarda vacío (así son todas las fotos de antes de la v12).
enum DatePrecision {
  day('Sé el día'),
  month('Sé el mes'),
  year('Solo el año'),
  unknown('No lo sé');

  const DatePrecision(this.label);
  final String label;

  static DatePrecision of(String? value) =>
      DatePrecision.values.where((p) => p.name == value && p != DatePrecision.day).firstOrNull ?? DatePrecision.day;

  /// Lo que se guarda en la columna `datePrecision`.
  String? get stored => this == DatePrecision.day ? null : name;
}

/// La fecha de un recuerdo según lo que se sabe: «12 de marzo de 1995»,
/// «marzo de 1995», «1995» o «sin fecha».
String fmtMemory(DateTime d, String? precision) => switch (DatePrecision.of(precision)) {
      DatePrecision.day => fmtDay(d),
      DatePrecision.month => DateFormat("MMMM 'de' y", 'es').format(d),
      DatePrecision.year => '${d.year}',
      DatePrecision.unknown => 'sin fecha',
    };

/// Si un recuerdo es «de otra época»: se subió más de un mes después de
/// pasar, o no se sabe el día exacto.
bool isOldMemory(DateTime memory, DateTime published, String? precision) =>
    DatePrecision.of(precision) != DatePrecision.day || published.difference(memory).inDays > 31;

/// Hoja «¿Cuándo fue?»: el día, solo el mes, solo el año o «No lo sé».
/// Devuelve la fecha (el día 1 si solo se sabe el mes; el 1 de enero si
/// solo el año) y la precisión, o null si se cancela.
Future<(DateTime, DatePrecision)?> pickMemoryDate(
  BuildContext context, {
  required DateTime initial,
  DatePrecision precision = DatePrecision.day,
}) {
  var date = initial;
  var prec = precision;
  final now = DateTime.now();
  final years = [for (var y = now.year; y >= 1900; y--) y];
  final months = [for (var m = 1; m <= 12; m++) DateFormat('MMMM', 'es').format(DateTime(2000, m))];

  return showModalBottomSheet<(DateTime, DatePrecision)>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setState) {
        final t = Theme.of(sheet).textTheme;
        Widget monthField() => DropdownButtonFormField<int>(
              initialValue: date.month,
              decoration: const InputDecoration(labelText: 'Mes'),
              items: [
                for (var m = 1; m <= 12; m++) DropdownMenuItem(value: m, child: Text(months[m - 1])),
              ],
              onChanged: (m) => setState(() => date = DateTime(date.year, m!, 1)),
            );
        Widget yearField() => DropdownButtonFormField<int>(
              initialValue: years.contains(date.year) ? date.year : now.year,
              decoration: const InputDecoration(labelText: 'Año'),
              menuMaxHeight: 360,
              items: [for (final y in years) DropdownMenuItem(value: y, child: Text('$y'))],
              onChanged: (y) => setState(() => date = DateTime(y!, date.month, prec == DatePrecision.day ? date.day : 1)),
            );
        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + MediaQuery.viewInsetsOf(sheet).bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('¿Cuándo fue?', style: t.titleLarge)),
                    IconButton(
                      tooltip: 'Cerrar',
                      iconSize: 28,
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(sheet),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in DatePrecision.values)
                      ChoiceChip(
                        label: Text(p.label),
                        selected: prec == p,
                        onSelected: (_) => setState(() => prec = p),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                switch (prec) {
                  DatePrecision.day => OutlinedButton.icon(
                      icon: const Icon(Icons.event_outlined),
                      label: Text(fmtDay(date)),
                      onPressed: () async {
                        final d = await pickDate(sheet, date, help: '¿Qué día fue?');
                        if (d != null) setState(() => date = d);
                      },
                    ),
                  DatePrecision.month => Row(
                      children: [
                        Expanded(child: monthField()),
                        const SizedBox(width: 12),
                        Expanded(child: yearField()),
                      ],
                    ),
                  DatePrecision.year => yearField(),
                  DatePrecision.unknown => Text(
                      'Irá a «Sin fecha», en Recuerdos. Cualquiera de la familia podrá ponérsela cuando se acuerde.',
                      style: t.bodyLarge,
                    ),
                },
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () {
                    final value = switch (prec) {
                      DatePrecision.day => DateTime(date.year, date.month, date.day),
                      DatePrecision.month => DateTime(date.year, date.month, 1),
                      DatePrecision.year => DateTime(date.year, 1, 1),
                      DatePrecision.unknown => date,
                    };
                    Navigator.pop(sheet, (value, prec));
                  },
                  child: const Text('Listo'),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
