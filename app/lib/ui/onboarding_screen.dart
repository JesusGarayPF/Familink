import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'common.dart';
import 'sync/backup_screen.dart';
import 'sync/join_screens.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _family = TextEditingController();
  final _name = TextEditingController();
  DateTime? _birth;
  bool _saving = false;

  bool get _valid => _family.text.trim().isNotEmpty && _name.text.trim().isNotEmpty;

  Future<void> _create() async {
    setState(() => _saving = true);
    try {
      await ref.read(repoProvider).createFamily(
            familyName: _family.text.trim(),
            personName: _name.text.trim(),
            birthDate: _birth,
          );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Icon(Icons.family_restroom, size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text('El archivo de tu familia', style: t.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Un sitio privado para guardar fotos, recuerdos y planes. '
              'Todo se queda en tu móvil.',
              style: t.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _family,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre de la familia',
                hintText: 'Por ejemplo: Familia García',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Tu nombre'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.cake_outlined),
              label: Text(_birth == null ? 'Tu cumpleaños (opcional)' : 'Cumpleaños: ${fmtDay(_birth!)}'),
              onPressed: () async {
                final d = await pickDate(context, _birth ?? DateTime(1980), help: 'Tu fecha de nacimiento');
                if (d != null) setState(() => _birth = d);
              },
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _valid && !_saving ? _create : null,
              child: _saving
                  ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3))
                  : const Text('Crear la familia'),
            ),
            const SizedBox(height: 16),
            Text(
              'Serás la primera persona administradora. Podrás añadir al resto '
              'de la familia después.',
              style: t.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 16),
            Text('¿Tu familia ya está en la app?', style: t.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.qr_code),
              label: const Text('Tengo un código de invitación'),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JoinScreen())),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              icon: const Icon(Icons.restore),
              label: const Text('Restaurar desde una copia'),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RestoreScreen())),
            ),
          ],
        ),
      ),
    );
  }
}
