import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/sync/sync_store.dart';
import 'package:red_familiar/update/installer.dart';
import 'package:red_familiar/update/update_check.dart';
import 'package:red_familiar/version.dart';

void main() {
  test('la versión de la app coincide con la de pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final line = RegExp(r'^version:\s*([0-9.]+)', multiLine: true).firstMatch(pubspec)!;
    expect(appVersion, line[1]);
  });

  test('versiones: se leen del nombre de la publicación y se comparan', () {
    expect(parseVersion('Familink 0.1'), [0, 1, 0]);
    expect(parseVersion('Familink 0.2.3'), [0, 2, 3]);
    expect(parseVersion('Familink'), isNull);
    expect(isNewer([0, 2, 1], [0, 2, 0]), isTrue);
    expect(isNewer([0, 10, 0], [0, 9, 9]), isTrue);
    expect(isNewer([0, 2, 0], [0, 2, 0]), isFalse);
    expect(isNewer([0, 1, 0], [0, 2, 0]), isFalse);
  });

  test('la versión nueva se descarga entera, con su progreso; si se corta, falla', () async {
    final tmp = Directory.systemTemp.createTempSync('familia');
    final bytes = List<int>.generate(300000, (i) => i % 256);
    final ok = MockClient.streaming((req, _) async => http.StreamedResponse(
        Stream.fromIterable([bytes.sublist(0, 100000), bytes.sublist(100000)]), 200,
        contentLength: bytes.length));
    final seen = <double?>[];
    final f = await downloadUpdateFile(const AppUpdate('9.0.0', 'https://x/familink.apk'),
        client: ok, into: tmp, onProgress: seen.add);
    expect(await f.readAsBytes(), bytes);
    expect(seen.last, 1.0);

    final cut = MockClient.streaming((req, _) async => http.StreamedResponse(
        Stream.fromIterable([bytes.sublist(0, 100000)]), 200,
        contentLength: bytes.length));
    expect(downloadUpdateFile(const AppUpdate('9.0.0', 'https://x/familink.apk'), client: cut, into: tmp),
        throwsA(isA<HttpException>()));
  });

  test('cada dispositivo busca su archivo: el APK en el móvil y el instalador en el PC', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final store = SyncStore(db, FileStore(Directory.systemTemp.createTempSync('familia').path));
    final client = MockClient((_) async => http.Response(
        jsonEncode([
          {
            'name': 'Familink 9.0.0',
            'assets': [
              {'name': 'familink.apk', 'browser_download_url': 'https://x/familink.apk'},
              {'name': 'familink-instalador.exe', 'browser_download_url': 'https://x/familink-instalador.exe'},
            ],
          },
          // Una versión sin instalador de PC: el PC no la tiene en cuenta.
          {
            'name': 'Familink 9.1.0',
            'assets': [
              {'name': 'familink.apk', 'browser_download_url': 'https://x/nueva.apk'},
            ],
          },
        ]),
        200));
    final movil = await checkForUpdate(store, force: true, client: client);
    expect(movil?.version, '9.1.0');
    expect(movil?.url, 'https://x/nueva.apk');
    final pc = await checkForUpdate(store, force: true, client: client, fileType: '.exe');
    expect(pc?.version, '9.0.0');
    expect(pc?.url, 'https://x/familink-instalador.exe');
    await db.close();
  });
}
