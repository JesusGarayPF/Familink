// Reaccionar en el chat: al mantener pulsado un mensaje salen las
// reacciones de la familia, aunque ninguna otra pantalla las haya cargado
// antes (pasaba al abrir el chat sin pasar por Inicio).
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/data/database.dart';
import 'package:red_familiar/data/file_store.dart';
import 'package:red_familiar/data/providers.dart';
import 'package:red_familiar/data/repository.dart';
import 'package:red_familiar/notify/notifier.dart';
import 'package:red_familiar/sync/sync_store.dart';
import 'package:red_familiar/ui/chat/chat_screen.dart';

class _NoAlerts extends AlertService {
  _NoAlerts(super.store);
  @override
  bool get supported => false;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('mantener pulsado un mensaje deja reaccionar', (tester) async {
    await tester.runAsync(() => initializeDateFormatting('es'));
    Intl.defaultLocale = 'es';
    final tmp = await tester.runAsync(() => Directory.systemTemp.createTemp('reacciones'));
    final db = AppDatabase(NativeDatabase.memory());
    final files = FileStore(p.join(tmp!.path, 'archivo'));
    final store = SyncStore(db, files);
    final repo = AppRepository(db, files, store);
    late String chatId;
    late Session s;
    await tester.runAsync(() async {
      await repo.createFamily(familyName: 'Robles', personName: 'Daniel');
      s = (await repo.watchSession().first)!;
      chatId = (await repo.watchChats(s).first).first.chat.id;
      await repo.sendMessage(s, chatId, 'Hola a todos');
    });

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        fileStoreProvider.overrideWithValue(files),
        isNodeProvider.overrideWithValue(false),
        notifierProvider.overrideWithValue(_NoAlerts(store)),
      ],
      child: MaterialApp(
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Consumer(
          builder: (context, ref, _) =>
              ref.watch(sessionProvider).value == null ? const SizedBox() : ChatScreen(chatId: chatId),
        ),
      ),
    ));
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    await tester.longPress(find.text('Hola a todos'));
    await settle();
    await settle();
    expect(find.text('❤️'), findsOneWidget, reason: 'la fila de reacciones');
    await tester.tap(find.text('❤️'));
    await settle();
    final line = (await tester.runAsync(() => repo.watchChat(s, chatId).first))!.lines.last;
    expect([for (final r in line.reactions) r.kind], ['❤️']);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
