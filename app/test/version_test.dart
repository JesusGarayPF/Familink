import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
}
