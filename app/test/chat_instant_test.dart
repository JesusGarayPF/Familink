// El PC contesta a la petición en espera de un móvil en cuanto hay algo
// nuevo: así los mensajes llegan al instante.
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:red_familiar/sync/sync_service.dart';

import 'features_test.dart' show Fam;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('la espera termina en cuanto hay un cambio, y si no, al acabar el tiempo', () async {
    final f = await Fam.create();
    final store = f.repo.sync;
    final sync = SyncService(store, store.files, isNode: true);
    await store.flush();
    final have = await store.vector();

    // Sin novedades: contesta «nada» al acabar el plazo.
    final quiet = Stopwatch()..start();
    expect(await sync.answerWait({'have': have}, max: const Duration(milliseconds: 300)), {'changed': false});
    expect(quiet.elapsedMilliseconds, greaterThanOrEqualTo(250));

    // Alguien escribe mientras el móvil espera: contesta enseguida.
    final waiting = Stopwatch()..start();
    final answer = sync.answerWait({'have': have}, max: const Duration(seconds: 10));
    await Future.delayed(const Duration(milliseconds: 100));
    await f.repo.createEvent(f.s, title: 'Cena', startsAt: DateTime.now().add(const Duration(days: 1)), allDay: true);
    await store.flush();
    expect(await answer, {'changed': true});
    expect(waiting.elapsedMilliseconds, lessThan(2000));

    // Si el móvil ya iba por detrás, contesta sin esperar.
    expect(await sync.answerWait({'have': have}, max: const Duration(seconds: 10)), {'changed': true});
    expect(await sync.answerWait({'have': await store.vector()}, max: const Duration(milliseconds: 50)),
        {'changed': false});
    await f.close();
  });
}
