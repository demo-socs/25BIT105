import 'dart:io';

File _resolveDbFile() {
  final baseDir = Directory(
    '${Directory.systemTemp.path}${Platform.pathSeparator}capora_db',
  );
  if (!baseDir.existsSync()) {
    baseDir.createSync(recursive: true);
  }
  return File('${baseDir.path}${Platform.pathSeparator}capora_store.json');
}

Future<String?> readDbStore() async {
  final file = _resolveDbFile();
  if (await file.exists()) {
    return file.readAsString();
  }
  return null;
}

Future<void> writeDbStore(String content) async {
  final file = _resolveDbFile();
  await file.writeAsString(content, flush: true);
}

Future<void> deleteDbStore() async {
  final file = _resolveDbFile();
  if (await file.exists()) {
    await file.delete();
  }
}
