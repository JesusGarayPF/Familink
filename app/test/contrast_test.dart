import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'contrast.dart';

void main() {
  Future<List<String>> check(WidgetTester tester, Color fg, Color bg) async {
    await tester.pumpWidget(RepaintBoundary(
      key: const ValueKey('r'),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: bg,
          child: Center(child: Text('Escuchar', style: TextStyle(color: fg, fontSize: 30))),
        ),
      ),
    ));
    return invisibleTexts(tester, tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('r'))));
  }

  testWidgets('El detector de contraste ve lo blanco sobre blanco y deja pasar lo legible', (tester) async {
    expect(await check(tester, Colors.white, Colors.white), hasLength(1));
    expect(await check(tester, const Color(0xFFF2F2F2), Colors.white), hasLength(1));
    expect(await check(tester, const Color(0xFF1E1E1C), Colors.white), isEmpty);
    expect(await check(tester, Colors.white, const Color(0xFF2B2B2B)), isEmpty);
  });
}
