import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/repository.dart';
import '../common.dart';
import '../design.dart';
import 'capsule_composer.dart';
import 'capsule_viewer.dart';

const capsuleGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF34312D), Color(0xFF5E5447), Color(0xFF9A7B58)],
);

/// «Se abre en 2 años y 3 meses».
String fmtUntil(DateTime d) {
  final now = DateTime.now();
  if (!d.isAfter(now)) return 'Ya se puede abrir';
  var months = (d.year - now.year) * 12 + d.month - now.month;
  if (d.day < now.day) months--;
  final years = months ~/ 12;
  final rest = months % 12;
  if (years > 0) {
    final y = years == 1 ? '1 año' : '$years años';
    return rest == 0 ? 'Se abre en $y' : 'Se abre en $y y ${rest == 1 ? '1 mes' : '$rest meses'}';
  }
  if (months > 0) return 'Se abre en ${months == 1 ? '1 mes' : '$months meses'}';
  final days = DateUtils.dateOnly(d).difference(DateUtils.dateOnly(now)).inDays;
  return days <= 0 ? 'Se abre hoy' : (days == 1 ? 'Se abre mañana' : 'Se abre en $days días');
}

void openCapsule(BuildContext context, String id) => Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => CapsuleViewer(capsuleId: id),
        transitionsBuilder: (_, a, __, child) => FadeTransition(
          opacity: a,
          child: ScaleTransition(scale: Tween(begin: 0.85, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)), child: child),
        ),
      ),
    );

class CapsulesTab extends ConsumerWidget {
  const CapsulesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      floatingActionButton: AboveNav(
        child: FloatingActionButton.extended(
          heroTag: 'nueva-capsula',
          icon: const Icon(Icons.hourglass_top),
          label: const Text('Nueva cápsula'),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CapsuleComposer())),
        ),
      ),
      body: ref.watch(capsulesProvider).ui((all) {
        final waiting = all.where((c) => !c.isOpen).toList();
        final opened = all.where((c) => c.isOpen && c.isForMe).toList().reversed.toList();
        if (waiting.isEmpty && opened.isEmpty) {
          return const EmptyState(
            icon: Icons.hourglass_empty,
            title: 'Ninguna cápsula todavía',
            message: 'Escribe un mensaje o guarda fotos que no se podrán ver hasta la fecha que elijas: '
                'un cumpleaños, una boda, dentro de diez años…',
          );
        }
        return ListView(
          padding: EdgeInsets.only(bottom: NavClearance.listBottom(context)),
          children: [
            if (waiting.isNotEmpty) const SectionTitle('Esperando'),
            for (final c in waiting) _CapsuleCard(c),
            if (opened.isNotEmpty) const SectionTitle('Abiertas'),
            for (final c in opened) _CapsuleCard(c),
          ],
        );
      }),
    );
  }
}

class _CapsuleCard extends StatelessWidget {
  const _CapsuleCard(this.c);
  final CapsuleView c;

  @override
  Widget build(BuildContext context) {
    final locked = !c.isOpen;
    final title = c.canSeeContent ? c.capsule.title : 'Cápsula de ${displayName(c.author)}';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Material(
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: capsuleGradient,
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
          ),
          child: InkWell(
            onTap: c.canSeeContent ? () => openCapsule(context, c.capsule.id) : null,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                    child: Icon(locked ? Icons.lock_clock : Icons.lock_open, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                          locked
                              ? '${fmtUntil(c.capsule.opensAt)} · ${fmtShort(c.capsule.opensAt)}'
                              : 'De ${displayName(c.author)} · abierta el ${fmtShort(c.capsule.opensAt)}',
                          style: const TextStyle(color: Color(0xF2FFFFFF), fontSize: 15),
                        ),
                        if (locked && c.isMine)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text('Solo tú la ves hasta entonces',
                                style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                          ),
                      ],
                    ),
                  ),
                  if (c.canSeeContent) const Icon(Icons.chevron_right, color: Colors.white70),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
