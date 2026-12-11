import 'dart:math' as math;
import 'dart:ui';

import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/ui/common.dart';
import 'package:red_familiar/ui/feed/sticker_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'features_test.dart' show Fam;

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  group('Planes terminados', () {
    test('Cuándo termina un plan', () {
      final now = DateTime(2026, 12, 11, 18);
      FamilyEvent ev(DateTime at, {bool allDay = false, bool dateOpen = false}) => FamilyEvent(
        id: 'e',
        familyId: 'f',
        title: 'Cena',
        startsAt: at,
        allDay: allDay,
        dateOpen: dateOpen,
        createdByMembershipId: 'm',
        createdAt: now,
      );
      expect(planEnded(ev(DateTime(2026, 12, 11, 17, 30)), now), isFalse, reason: 'empezó hace media hora');
      expect(planEnded(ev(DateTime(2026, 12, 11, 16, 30)), now), isTrue);
      expect(planEnded(ev(DateTime(2026, 12, 11), allDay: true), now), isFalse, reason: 'el día aún no ha acabado');
      expect(planEnded(ev(DateTime(2026, 12, 10), allDay: true), now), isTrue);
      expect(planEnded(ev(DateTime(2026, 12, 1), dateOpen: true), now), isFalse, reason: 'la fecha está por votar');
    });

    test('Un plan terminado no admite respuestas ni cambios', () async {
      final f = await Fam.create();
      final r = f.repo;
      await r.createEvent(
        f.s,
        title: 'Comida',
        startsAt: DateTime.now().subtract(const Duration(hours: 3)),
        allDay: false,
      );
      final e = await f.db.select(f.db.events).getSingle();
      await expectLater(r.setAttendance(e.id, f.s.person.id, 'yes'), throwsA(isA<PlanEndedException>()));
      await expectLater(r.undoAttendance(e.id, f.s.person.id, null), throwsA(isA<PlanEndedException>()));
      await expectLater(
        r.updateEvent(f.s, e.id, title: 'Comida', startsAt: DateTime.now().add(const Duration(days: 1)), allDay: false),
        throwsA(isA<PlanEndedException>()),
      );
      await expectLater(r.setEventCancelled(f.s, e.id, true), throwsA(isA<PlanEndedException>()));
      expect(await f.db.select(f.db.attendances).get(), isEmpty);
      // Borrarlo sí se puede.
      await r.deleteEvent(f.s, e.id);
      await f.close();
    });

    test('Un plan que aún no ha terminado se responde y se cambia', () async {
      final f = await Fam.create();
      final r = f.repo;
      await r.createEvent(f.s, title: 'Cena', startsAt: DateTime.now().add(const Duration(days: 2)), allDay: false);
      final e = await f.db.select(f.db.events).getSingle();
      await r.setAttendance(e.id, f.s.person.id, 'yes');
      await r.updateEvent(f.s, e.id, title: 'Cena de Navidad', startsAt: e.startsAt, allDay: false);
      expect((await f.db.select(f.db.attendances).getSingle()).response, 'yes');
      await f.close();
    });
  });

  group('Silenciar una conversación', () {
    test('8 horas, una semana o siempre; y quitar el silencio', () async {
      final f = await Fam.create();
      final r = f.repo;
      await r.watchChats(f.s).first; // crea el chat de la familia
      final chat = r.familyChatId(f.s);
      expect(await r.chatMutedUntil(chat), isNull);

      final in8h = DateTime.now().add(const Duration(hours: 8));
      await r.muteChat(chat, until: in8h);
      expect(await r.chatMutedUntil(chat), isNotNull);
      expect(await r.chatMutedUntil(chat, now: in8h.add(const Duration(minutes: 1))), isNull, reason: 'ya pasó');

      await r.muteChat(chat);
      expect(await r.chatMutedUntil(chat), chatMutedForever);
      expect(await r.chatMutedUntil(chat, now: DateTime(2100)), chatMutedForever);

      await r.unmuteChat(chat);
      expect(await r.chatMutedUntil(chat), isNull);
      await f.close();
    });

    test('«Silenciada hasta…» en palabras', () {
      final now = DateTime(2026, 12, 11, 10);
      expect(fmtMutedUntil(DateTime(2026, 12, 11, 18, 5), now: now), 'las 18:05');
      expect(fmtMutedUntil(DateTime(2026, 12, 12, 2), now: now), 'mañana a las 2:00');
      expect(fmtMutedUntil(DateTime(2026, 12, 18, 10), now: now), 'el 18 de diciembre a las 10:00');
    });
  });

  group('Texto de las pegatinas', () {
    const size = Size.square(260);
    StickerStyle style({Offset at = defaultTextAt, double scale = 1, double angle = 0}) => StickerStyle(
      round: true,
      text: '¡Olé!',
      font: StickerFont.bold,
      color: const Color(0xFFFFFFFF),
      source: Rect.zero,
      textAt: at,
      textScale: scale,
      textAngle: angle,
    );

    test('Se toca el texto donde está, aunque se haya movido o girado', () {
      expect(hitsStickerText(size, style(), const Offset(130, 0.82 * 260)), isTrue);
      expect(hitsStickerText(size, style(), const Offset(130, 40)), isFalse, reason: 'arriba está la foto');
      expect(hitsStickerText(size, style(at: const Offset(0.5, 0.2)), const Offset(130, 52)), isTrue);
      // Girado 90°: el texto queda en vertical.
      final upright = style(at: const Offset(0.5, 0.5), angle: math.pi / 2);
      expect(hitsStickerText(size, upright, const Offset(130, 130 - 45)), isTrue);
      expect(hitsStickerText(size, upright, const Offset(130 - 70, 130)), isFalse);
      // Más grande, se alcanza desde más lejos.
      expect(hitsStickerText(size, style(at: const Offset(0.5, 0.5)), const Offset(130 + 120, 130)), isFalse);
      expect(
        hitsStickerText(size, style(at: const Offset(0.5, 0.5), scale: 2.5), const Offset(130 + 120, 130)),
        isTrue,
      );
    });

    test('El giro va en pasos de 15° y vuelve a recto', () {
      var a = 0.0;
      for (var i = 0; i < 24; i++) {
        a = normalizeAngle(a + math.pi / 12);
      }
      expect(a.abs(), lessThan(1e-6));
      expect(normalizeAngle(3 * math.pi / 2), closeTo(-math.pi / 2, 1e-9));
      expect(clampTextAt(const Offset(1.4, -0.2)), const Offset(1, 0));
    });
  });
}
