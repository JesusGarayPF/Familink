import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:red_familiar/sync/sync_store.dart';

import 'features_test.dart' show Fam;

void main() {
  test('chat: un documento se guarda en el archivo y viaja a los demás', () async {
    final f = await Fam.create();
    final chatId = f.repo.familyChatId(f.s);
    await f.repo.watchChats(f.s).first; // crea el chat de la familia
    final src = File(p.join(f.tmp.path, 'Receta de la abuela.pdf'))..writeAsStringSync('%PDF-1.4 receta');

    await f.repo.sendDocument(f.s, chatId, sourcePath: src.path, name: 'Receta de la abuela.pdf');

    final line = (await f.repo.watchChat(f.s, chatId).first)!.lines.last;
    expect(line.isDocument, isTrue);
    expect(line.message.fileName, 'Receta de la abuela.pdf');
    expect(line.message.body, '📎 Receta de la abuela.pdf');
    expect(File(line.message.filePath!).readAsStringSync(), '%PDF-1.4 receta');
    expect(p.extension(line.message.filePath!), '.pdf');
    // El original sigue donde estaba (no es una grabación temporal).
    expect(src.existsSync(), isTrue);

    // Se descarga también en los móviles (sin originales de fotos).
    final files = await SyncStore(f.db, f.repo.files).referencedFiles(originals: false);
    expect(files.map((x) => x.name), contains(p.basename(line.message.filePath!)));
    await f.close();
  });
}
