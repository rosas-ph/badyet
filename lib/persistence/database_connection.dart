import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Opens a file-backed SQLite [QueryExecutor] for app runtime.
QueryExecutor openBadyetFileExecutor({String fileName = 'badyet_ledger.sqlite'}) {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, fileName));
    return NativeDatabase.createInBackground(file);
  });
}

/// Opens a file-backed SQLite [QueryExecutor] at an explicit [File] path.
QueryExecutor openBadyetExplicitFileExecutor(File file) {
  return NativeDatabase(file);
}

/// Opens an isolated in-memory SQLite [QueryExecutor] for fast host tests.
QueryExecutor openBadyetInMemoryExecutor() {
  return NativeDatabase.memory();
}
