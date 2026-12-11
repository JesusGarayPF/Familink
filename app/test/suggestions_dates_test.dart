import 'package:image_picker/image_picker.dart' show XFile;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:intl/date_symbol_data_local.dart';
import 'package:red_familiar/ui/memories/timeline_grid.dart';

import 'chat_activity_test.dart' show sessionOf;
import 'features_test.dart' show Fam;

/// Una foto pequeñita distinta cada vez (para que no se tome por repetida).
XFile photo(int n) {
  final image = img.Image(width: 4, height: 4);
  img.fill(image, color: img.ColorRgb8(n * 20 % 255, 40, 90));
  return XFile.fromData(img.encodePng(image), name: 'foto$n.png');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() => initializeDateFormatting('es'));

  group('Fechas señaladas y cumpleaños', () {
    test('Para toda la familia o solo para algunas personas', () async {
      final f = await Fam.create();
      final r = f.repo;
      final marta = await f.addPerson('Marta');
      final martaS = await sessionOf(f, marta);
      final day = DateTime.now().add(const Duration(days: 10));
      await r.saveSpecialDate(
        f.s,
        title: 'Aniversario de boda',
        icon: 'aniversario',
        month: day.month,
        day: day.day,
        year: 2000,
      );
      await r.saveSpecialDate(f.s, title: 'Solo para mí', icon: 'otra', month: day.month, day: day.day, visibleTo: {});
      final month = DateTime(day.year, day.month);

      Future<List<String>> titles(String viewer) async => [
        for (final i in await r.watchMonth(f.s.family.id, month, viewerId: viewer).first)
          if (i.isSpecial) i.title,
      ];
      expect(await titles(f.s.person.id), containsAll(['Aniversario de boda', 'Solo para mí']));
      expect(await titles(martaS.person.id), ['Aniversario de boda'], reason: 'la otra no es para Marta');

      final anniversary = (await r.watchMonth(f.s.family.id, month, viewerId: marta).first).firstWhere(
        (i) => i.isSpecial,
      );
      expect(anniversary.turningAge, day.year - 2000);

      await r.deleteSpecialDate(f.s, anniversary.special!.id);
      expect(await titles(marta), isEmpty);
      await f.close();
    });

    test('El cumpleaños de alguien sin cuenta solo sale si se enciende', () async {
      final f = await Fam.create();
      final r = f.repo;
      final day = DateTime.now().add(const Duration(days: 4));
      await r.addPerson(f.s, name: 'Bisabuela', birthDate: DateTime(1930, day.month, day.day));
      final id = (await r.watchPersons(f.s.family.id).first).firstWhere((p) => p.person.name == 'Bisabuela').person.id;
      final month = DateTime(day.year, day.month);
      Future<bool> shown() async => (await r.watchMonth(f.s.family.id, month).first).any((i) => i.birthdayOf?.id == id);

      expect(await shown(), isFalse, reason: 'sin cuenta, apagado por defecto');
      await r.setShowBirthday(id, true);
      expect(await shown(), isTrue);
      await r.setShowBirthday(id, false);
      expect(await shown(), isFalse);
      await f.close();
    });

    test('Días con fechas en votación', () async {
      final f = await Fam.create();
      final next = DateTime(DateTime.now().year, DateTime.now().month + 1);
      await f.repo.createDatePoll(
        f.s,
        title: 'Comida',
        options: [DateTime(next.year, next.month, 3, 14), DateTime(next.year, next.month, 5, 14)],
        allDay: false,
      );
      expect(await f.repo.watchVotingDays(f.s.family.id, next).first, {
        DateTime(next.year, next.month, 3),
        DateTime(next.year, next.month, 5),
      });
      expect(await f.repo.watchVotingDays(f.s.family.id, DateTime(next.year, next.month + 1)).first, isEmpty);
      await f.close();
    });
  });

  group('Sugerencias', () {
    test('Solo decide quien creó la ficha (o un admin); al aceptar se aplica', () async {
      final f = await Fam.create();
      final r = f.repo;
      final marta = await f.addPerson('Marta');
      final martaS = await sessionOf(f, marta);
      final pablo = await f.addPerson('Pablo');
      final pabloS = await sessionOf(f, pablo);
      // Marta crea la ficha de la abuela.
      await r.addPerson(martaS, name: 'Abuela Rosa');
      final rosa = (await r.watchPersons(f.s.family.id).first).firstWhere((p) => p.person.name == 'Abuela Rosa');
      expect(rosa.person.createdByMembershipId, martaS.membership.id);

      await r.suggest(pabloS, targetKind: 'person', targetId: rosa.person.id, field: 'nickname', value: 'Yaya');
      await r.suggest(f.s, targetKind: 'person', targetId: rosa.person.id, field: 'nickname', value: 'Abu');
      final pending = await r.watchSuggestions('person', rosa.person.id).first;
      expect(pending.map((g) => g.value), ['Yaya', 'Abu']);

      expect(await r.canDecideSuggestion(pabloS, pending.first), isFalse);
      expect(await r.canDecideSuggestion(martaS, pending.first), isTrue, reason: 'la creó ella');
      expect(await r.canDecideSuggestion(f.s, pending.first), isTrue, reason: 'es admin');

      // Pablo no puede aceptarse la suya.
      await r.decideSuggestion(pabloS, pending.first, accept: true);
      expect((await r.watchSuggestions('person', rosa.person.id).first).length, 2);

      await r.decideSuggestion(martaS, pending.first, accept: true);
      final p = (await r.watchPersons(f.s.family.id).first).firstWhere((p) => p.person.id == rosa.person.id);
      expect(p.person.nickname, 'Yaya');
      expect(
        await r.watchSuggestions('person', rosa.person.id).first,
        isEmpty,
        reason: 'la otra sobre el mismo dato queda descartada',
      );
      await f.close();
    });

    test('Retirar la propia; la fecha de una foto la decide quien la subió', () async {
      final f = await Fam.create();
      final r = f.repo;
      final marta = await f.addPerson('Marta');
      final martaS = await sessionOf(f, marta);
      final m = (await r.importPhotos(f.s, [photo(1)])).media.single;

      expect(await r.canSetMediaDate(f.s, m.id), isTrue);
      expect(await r.canSetMediaDate(martaS, m.id), isFalse);
      await r.suggest(
        martaS,
        targetKind: 'media',
        targetId: m.id,
        field: 'date',
        value: '1998-08-01',
        precision: 'month',
      );
      await r.suggest(
        martaS,
        targetKind: 'media',
        targetId: m.id,
        field: 'date',
        value: '1999-08-01',
        precision: 'month',
      );
      var pending = await r.watchSuggestions('media', m.id).first;

      await r.withdrawSuggestion(f.s, pending.last); // no es suya: nada
      expect((await r.watchSuggestions('media', m.id).first).length, 2);
      await r.withdrawSuggestion(martaS, pending.last);
      pending = await r.watchSuggestions('media', m.id).first;
      expect(pending.single.value, '1998-08-01');

      await r.decideSuggestion(f.s, pending.single, accept: true);
      final after = (await r.mediaById(m.id))!;
      expect(after.memoryDate, DateTime(1998, 8, 1));
      expect(after.datePrecision, 'month');
      await f.close();
    });
  });

  group('Publicar sin perder nada', () {
    test('Borradores en este dispositivo', () async {
      final f = await Fam.create();
      expect(await f.repo.draft('publicacion'), isNull);
      await f.repo.saveDraft('publicacion', '{"texto":"Hola"}');
      expect(await f.repo.draft('publicacion'), '{"texto":"Hola"}');
      await f.repo.clearDraft('publicacion');
      expect(await f.repo.draft('publicacion'), isNull);
      await f.close();
    });

    test('Al descartar, solo se quitan las fotos que no se usan en ningún sitio', () async {
      final f = await Fam.create();
      final r = f.repo;
      final media = (await r.importPhotos(f.s, [photo(2), photo(3)])).media;
      await r.createPost(f.s, body: 'Playa', memoryDate: DateTime.now(), media: [media.first], taggedPersonIds: {});
      await r.discardUnusedMedia(media.map((m) => m.id));
      expect((await r.mediaById(media.first.id))!.deletedAt, isNull, reason: 'está en una publicación');
      expect((await r.mediaById(media.last.id))!.deletedAt, isNotNull);
      await f.close();
    });
  });

  test('Línea de tiempo: años, meses de más reciente a más antiguo, «Sin mes» y «Sin fecha»', () async {
    final f = await Fam.create();
    final r = f.repo;
    final media = (await r.importPhotos(f.s, [for (var i = 4; i < 9; i++) photo(i)])).media;
    await r.setMediaMemoryDate(media[0].id, DateTime(2020, 3, 2));
    await r.setMediaMemoryDate(media[1].id, DateTime(2020, 11, 5));
    await r.setMediaMemoryDate(media[2].id, DateTime(2020), precision: 'year');
    await r.setMediaMemoryDate(media[3].id, DateTime(1995, 7), precision: 'month');
    await r.setMediaMemoryDate(media[4].id, DateTime(2000), precision: 'unknown');
    final all = [for (final m in media) (await r.mediaById(m.id))!];

    final g = groupTimeline(all, []);
    expect(g.years.map((y) => y.year), [2020, 1995]);
    expect(g.years.first.months.keys.toList()..sort((a, b) => b.compareTo(a)), [11, 3]);
    expect(g.years.first.noMonth.length, 1);
    expect(g.undated.single.id, media[4].id);
    expect(fmtMonthOnly(3), 'Marzo');
    await f.close();
  });
}
