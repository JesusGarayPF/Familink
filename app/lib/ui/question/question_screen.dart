import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../design.dart';
import '../memories/photo_viewer.dart';

const questionGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF4A6657), Color(0xFF557364)],
);

/// Saca ya otra pregunta para esta semana (propuesta o del banco) y la abre.
Future<void> askAnother(BuildContext context, WidgetRef ref) async {
  final ok = await confirmAction(
    context,
    title: '¿Sacar otra pregunta?',
    message:
        'Saldrá ahora la siguiente propuesta de la familia o, si no hay, una nueva. '
        'La verán todos.',
    action: 'Sacarla',
  );
  if (!ok) return;
  final id = await ref.read(repoProvider).askAnotherQuestion(ref.read(sessionProvider).requireValue!);
  if (context.mounted) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => QuestionScreen(questionId: id)));
  }
}

/// Cuántas preguntas salen cada semana (para toda la familia).
Future<void> chooseQuestionsPerWeek(BuildContext context, WidgetRef ref) async {
  final s = ref.read(sessionProvider).requireValue!;
  final now = s.family.questionsPerWeek;
  final n = await showDialog<int>(
    context: context,
    builder: (dialog) => SimpleDialog(
      title: const Text('Preguntas cada semana'),
      children: [
        for (final i in const [1, 2, 3])
          RadioListTile<int>(
            value: i,
            groupValue: now,
            title: Text(i == 1 ? 'Una' : (i == 2 ? 'Dos' : 'Tres')),
            onChanged: (v) => Navigator.pop(dialog, v),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Text('Primero salen las que propone la familia y, si no hay, unas generales.'),
        ),
      ],
    ),
  );
  if (n != null) await ref.read(repoProvider).setQuestionsPerWeek(s, n);
}

Future<void> proposeQuestion(BuildContext context, WidgetRef ref) async {
  final c = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => TextDiscardGuard(
      controllers: [c],
      child: AlertDialog(
        title: const Text('Proponer una pregunta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Saldrá un lunes, cuando le toque.'),
            const SizedBox(height: 12),
            TextField(
              controller: c,
              autofocus: true,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: '¿Cuál es tu recuerdo favorito del pueblo?'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Proponer')),
        ],
      ),
    ),
  );
  if (ok != true || c.text.trim().isEmpty) return;
  var text = c.text.trim();
  if (!text.startsWith('¿')) text = '¿$text';
  if (!text.endsWith('?')) text = '$text?';
  await ref.read(repoProvider).proposeQuestion(ref.read(sessionProvider).requireValue!, text);
  if (context.mounted) showMessage(context, 'Propuesta guardada. ¡Gracias!');
}

/// Tarjeta de Inicio con la pregunta de esta semana.
class QuestionCard extends ConsumerWidget {
  const QuestionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(currentQuestionProvider).value;
    if (q == null) return const SizedBox.shrink();
    final n = q.answers.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 4),
      child: Material(
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(gradient: questionGradient),
          child: InkWell(
            onTap: () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => QuestionScreen(questionId: q.question.id))),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.forum_outlined, color: Colors.white70, size: 20),
                      SizedBox(width: 6),
                      Text(
                        'Pregunta de la semana',
                        style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    q.question.body,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final (_, person) in q.answers.take(5))
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Container(
                            padding: const EdgeInsets.all(1.5),
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: PersonAvatar(person, radius: 13),
                          ),
                        ),
                      if (n > 0) const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          n == 0 ? 'Nadie ha respondido todavía' : (n == 1 ? '1 respuesta' : '$n respuestas'),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                        child: Text(
                          q.answeredByMe ? 'Ver respuestas' : 'Responder',
                          style: const TextStyle(color: Color(0xFF4A6657), fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Una pregunta con sus respuestas. Desde aquí también se proponen y se
/// ven las de semanas anteriores.
class QuestionScreen extends ConsumerStatefulWidget {
  const QuestionScreen({super.key, required this.questionId});
  final String questionId;

  @override
  ConsumerState<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends ConsumerState<QuestionScreen> {
  final _answer = TextEditingController();
  XFile? _photo;
  bool _sending = false;

  Future<void> _pickPhoto() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2400, maxHeight: 2400);
    if (x != null && mounted) setState(() => _photo = x);
  }

  Future<void> _send() async {
    final text = _answer.text.trim();
    if ((text.isEmpty && _photo == null) || _sending) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(repoProvider)
          .answerQuestion(ref.read(sessionProvider).requireValue!, widget.questionId, text, photo: _photo);
      _answer.clear();
      if (mounted) {
        setState(() => _photo = null);
        FocusScope.of(context).unfocus();
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Respuesta a medio escribir (o con foto): preguntar antes de salir.
    final form = _form(context);
    return ListenableBuilder(
      listenable: _answer,
      builder: (_, _) => DiscardGuard(
        dirty: !_sending && (_answer.text.trim().isNotEmpty || _photo != null),
        title: '¿Descartar tu respuesta?',
        child: form,
      ),
    );
  }

  Widget _form(BuildContext context) {
    final session = ref.watch(sessionProvider).requireValue!;
    final proposals = ref.watch(proposalCountProvider).value ?? 0;
    final t = Theme.of(context).textTheme;
    return ref.watch(questionProvider(widget.questionId)).ui((q) {
      if (q == null) return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
      final isCurrent =
          q.question.weekStart != null &&
          DateUtils.isSameDay(q.question.weekStart, AppRepository.weekStartOf(DateTime.now()));
      return Scaffold(
        appBar: AppBar(
          title: Text(isCurrent ? 'Pregunta de la semana' : 'Semana del ${fmtShort(q.question.weekStart!)}'),
          actions: [
            IconButton(
              tooltip: 'Semanas anteriores',
              icon: const Icon(Icons.history),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PastQuestionsScreen())),
            ),
            PopupMenuButton<String>(
              tooltip: 'Más opciones',
              onSelected: (v) => v == 'otra' ? askAnother(context, ref) : chooseQuestionsPerWeek(context, ref),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'otra', child: Text('Sacar otra pregunta ahora')),
                PopupMenuItem(
                  value: 'cuantas',
                  child: Text('Preguntas cada semana: ${session.family.questionsPerWeek}'),
                ),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  Card(
                    margin: const EdgeInsets.all(16),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PREGUNTA',
                            style: mono(11, Tokens.of(context).textSoft, weight: FontWeight.w500, letterSpacing: 0.88),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            q.question.body,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                              letterSpacing: -0.24,
                            ),
                          ),
                          if (q.proposer != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Propuesta por ${displayName(q.proposer!)}',
                              style: mono(13, Tokens.of(context).textSoft),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (q.answers.isEmpty)
                    const Padding(padding: EdgeInsets.all(16), child: Text('Sé la primera persona en responder.')),
                  for (final (a, person) in q.answers)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PersonAvatar(person, radius: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(18),
                                  bottomLeft: Radius.circular(18),
                                  bottomRight: Radius.circular(18),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(displayName(person), style: t.titleSmall),
                                  if (a.mediaId != null) ...[const SizedBox(height: 6), _AnswerPhoto(a.mediaId!)],
                                  if (a.body.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(a.body, style: t.bodyLarge),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          if (a.authorMembershipId == session.membership.id || session.isAdmin)
                            IconButton(
                              tooltip: 'Borrar respuesta',
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () async {
                                final ok = await confirmAction(
                                  context,
                                  title: '¿Borrar la respuesta?',
                                  message: 'No se podrá recuperar.',
                                );
                                if (ok) await ref.read(repoProvider).deleteAnswer(a.id);
                              },
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (isCurrent)
                    Center(
                      child: TextButton.icon(
                        icon: const Icon(Icons.add_comment_outlined),
                        label: const Text('Sacar otra pregunta ahora'),
                        onPressed: () => askAnother(context, ref),
                      ),
                    ),
                  Center(
                    child: TextButton.icon(
                      icon: const Icon(Icons.lightbulb_outline),
                      label: Text(
                        proposals == 0
                            ? 'Proponer una pregunta para otra semana'
                            : 'Proponer una pregunta ($proposals en espera)',
                      ),
                      onPressed: () => proposeQuestion(context, ref),
                    ),
                  ),
                ],
              ),
            ),
            if (isCurrent)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 8, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_photo != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 8, bottom: 6),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(File(_photo!.path), width: 64, height: 64, fit: BoxFit.cover),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(child: Text('La foto irá con tu respuesta')),
                              IconButton(
                                tooltip: 'Quitar la foto',
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(() => _photo = null),
                              ),
                            ],
                          ),
                        ),
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Añadir una foto',
                            icon: const Icon(Icons.add_photo_alternate_outlined),
                            onPressed: _pickPhoto,
                          ),
                          Expanded(
                            child: TextField(
                              controller: _answer,
                              minLines: 1,
                              maxLines: 5,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: const InputDecoration(hintText: 'Tu respuesta'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            tooltip: 'Enviar',
                            icon: const Icon(Icons.send),
                            onPressed: _sending ? null : _send,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

/// La foto de una respuesta; al tocarla, a pantalla completa.
class _AnswerPhoto extends ConsumerWidget {
  const _AnswerPhoto(this.mediaId);
  final String mediaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(mediaProvider(mediaId)).value;
    if (m == null || m.deletedAt != null) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: 'Foto de la respuesta. Toca para verla en grande.',
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoViewer(media: [m]))),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(constraints: const BoxConstraints(maxHeight: 220), child: MediaThumb(m)),
        ),
      ),
    );
  }
}

class PastQuestionsScreen extends ConsumerWidget {
  const PastQuestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Semanas anteriores')),
      body: ref.watch(pastQuestionsProvider).ui((list) {
        if (list.isEmpty) {
          return const EmptyState(
            icon: Icons.history,
            title: 'Aún no hay',
            message: 'Las preguntas de semanas pasadas, con sus respuestas, se guardan aquí.',
          );
        }
        return ListView(
          children: [
            for (final q in list)
              ListTile(
                title: Text(q.question.body),
                subtitle: Text(
                  'Semana del ${fmtShort(q.question.weekStart!)} · '
                  '${q.answers.length == 1 ? '1 respuesta' : '${q.answers.length} respuestas'}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => QuestionScreen(questionId: q.question.id)),
                ),
              ),
          ],
        );
      }),
    );
  }
}
