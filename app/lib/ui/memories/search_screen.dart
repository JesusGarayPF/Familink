import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../feed/post_card.dart';
import 'timeline_grid.dart';

/// Buscar recuerdos por texto o ver las fotos de una persona.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _query = TextEditingController();
  List<PostView>? _results;

  Future<void> _search() async {
    final q = _query.text.trim();
    if (q.isEmpty) return setState(() => _results = null);
    final s = ref.read(sessionProvider).requireValue!;
    final r = await ref.read(repoProvider).searchPosts(s.family.id, q, s.membership.id);
    if (mounted) setState(() => _results = r);
  }

  @override
  Widget build(BuildContext context) {
    final persons = ref.watch(personsProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _query,
              autofocus: true,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Buscar en lo que se ha contado',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: _search),
              ),
              onSubmitted: (_) => _search(),
            ),
          ),
          if (_results == null && persons.isNotEmpty) ...[
            const SectionTitle('Fotos de…'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final pv in persons)
                    ActionChip(
                      avatar: PersonAvatar(pv.person, radius: 12),
                      label: Text(displayName(pv.person)),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PersonPhotosScreen(personId: pv.person.id, name: displayName(pv.person))),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (_results != null && _results!.isEmpty)
            const EmptyState(icon: Icons.search_off, title: 'Nada por aquí', message: 'Prueba con otras palabras.'),
          for (final p in _results ?? const <PostView>[]) PostCard(p),
        ],
      ),
    );
  }
}

class PersonPhotosScreen extends StatelessWidget {
  const PersonPhotosScreen({super.key, required this.personId, required this.name});
  final String personId;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Fotos de $name')),
      body: TimelineGrid(
        personId: personId,
        emptyMessage: 'Cuando compartas fotos, marca quién sale para encontrarlas aquí.',
      ),
    );
  }
}
