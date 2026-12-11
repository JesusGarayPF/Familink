import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/ui/common.dart';

/// Formulario de prueba: un texto y una casilla, con [FormChanges].
class _Form extends StatefulWidget {
  const _Form();
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _name = TextEditingController(text: 'Lucía');
  bool _on = false;
  final _changes = FormChanges();

  @override
  Widget build(BuildContext context) => DiscardGuard(
    dirty: _changes.dirty([_name, _on]),
    child: Scaffold(
      appBar: AppBar(title: const Text('Editar')),
      body: Column(
        children: [
          TextField(controller: _name, onChanged: (_) => setState(() {})),
          Switch(value: _on, onChanged: (v) => setState(() => _on = v)),
        ],
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester, Widget page) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page)),
          child: const Text('abrir'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sin cambios sale sin preguntar; con cambios pregunta y «Seguir» se queda', (tester) async {
    await _open(tester, const _Form());
    await _back(tester);
    expect(find.text('abrir'), findsOneWidget);

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await _back(tester);
    expect(find.text('Descartar'), findsOneWidget);
    await tester.tap(find.text('Seguir'));
    await tester.pumpAndSettle();
    expect(find.text('Editar'), findsOneWidget);

    // Volver a dejarlo como estaba ya no cuenta como cambio.
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await _back(tester);
    expect(find.text('abrir'), findsOneWidget);

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Lucía Robles');
    await tester.pump();
    await _back(tester);
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('ventana de edición: al tocar fuera con cambios pregunta', (tester) async {
    final c = TextEditingController(text: 'Lista de la compra');
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => TextDiscardGuard(
                controllers: [c],
                child: AlertDialog(
                  title: const Text('Renombrar'),
                  content: TextField(controller: c),
                ),
              ),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Lista de Navidad');
    await tester.pump();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Descartar'), findsOneWidget);
    await tester.tap(find.text('Descartar'));
    await tester.pumpAndSettle();
    expect(find.text('Renombrar'), findsNothing);
  });
}
