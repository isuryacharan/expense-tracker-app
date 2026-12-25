import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

const _fileName = 'transactions.db';
const _keyName = 'database_key';

/// By default the plugin erases everything it holds after a read error, which would lose the key.
const _storage = FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: false));

/// The database exists but its key is gone, so the saved transactions can't be read.
class DatabaseKeyMissing implements Exception {}

/// Null when there is no database yet and [mayCreate] is false.
Future<AppDatabase?> openAppDatabase({bool mayCreate = true}) async {
  final file = await _databaseFile();
  var key = await _storage.read(key: _keyName);
  if (key == null) {
    if (file.existsSync()) throw DatabaseKeyMissing();
    if (!mayCreate) return null;
    key = createDatabaseKey();
    await _storage.write(key: _keyName, value: key);
  }
  return AppDatabase(encryptedExecutor(file, key));
}

/// Deletes the saved transactions and their key. SMS transactions can be imported again.
Future<void> deleteAppDatabase() async {
  final file = await _databaseFile();
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final part = File('${file.path}$suffix');
    if (part.existsSync()) part.deleteSync();
  }
  await _storage.delete(key: _keyName);
}

Future<File> _databaseFile() async =>
    File(p.join((await getApplicationSupportDirectory()).path, _fileName));

/// 256 random bits as hex.
String createDatabaseKey() {
  final random = Random.secure();
  return [for (var i = 0; i < 32; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0')]
      .join();
}

/// Opens [file] on a background isolate.
QueryExecutor encryptedExecutor(File file, String key) {
  if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(key)) {
    throw ArgumentError('The key must be 64 hex digits');
  }
  return NativeDatabase.createInBackground(
    file,
    setup: (database) {
      // Plain SQLite ignores the key without an error, so make sure this build can encrypt.
      if (database.select('PRAGMA cipher').isEmpty) {
        throw StateError('This build of SQLite cannot encrypt');
      }
      database.execute("PRAGMA key = '$key'");
      // The app and its background work can both have the file open.
      database.execute('PRAGMA busy_timeout = 10000');
      // The key is only checked on the first read.
      database.select('SELECT count(*) FROM sqlite_master');
    },
  );
}
