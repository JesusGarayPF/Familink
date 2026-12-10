// Fila de sugerencias al escribir «@» en el chat o en un comentario.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mentions.dart';
import '../data/providers.dart';
import 'common.dart';

class MentionBar extends ConsumerWidget {
  const MentionBar({super.key, required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final query = mentionQuery(value.text, value.selection.baseOffset);
        if (query == null) return const SizedBox.shrink();
        final me = ref.watch(sessionProvider).value?.person.id;
        final q = query.replaceAll(' ', ' ').toLowerCase();
        final people = [
          for (final pv in ref.watch(personsProvider).value ?? const [])
            if (pv.hasAccount && pv.person.id != me && !pv.person.deceased &&
                (displayName(pv.person).toLowerCase().contains(q) || pv.person.name.toLowerCase().contains(q)))
              pv.person,
        ];
        if (people.isEmpty) return const SizedBox.shrink();
        return SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            children: [
              for (final p in people)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    avatar: PersonAvatar(p, radius: 12),
                    label: Text(displayName(p)),
                    onPressed: () {
                      final (text, cursor) =
                          insertMention(value.text, value.selection.baseOffset, displayName(p));
                      controller.value = TextEditingValue(
                          text: text, selection: TextSelection.collapsed(offset: cursor));
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
