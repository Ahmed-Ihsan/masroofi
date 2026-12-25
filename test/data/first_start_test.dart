import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/data/db/database.dart';

final class _Killed implements Exception {
  const _Killed();
}

/// Stops once the categories are written, before creation is complete.
class _KilledWhileCreating extends AppDatabase {
  _KilledWhileCreating(super.e);

  @override
  Future<void> batch(FutureOr<void> Function(Batch batch) runInBatch) async {
    await super.batch(runInBatch);
    throw const _Killed();
  }
}

/// Stops after creation, before Drift marks the database as created.
class _KilledAfterCreating extends AppDatabase {
  _KilledAfterCreating(super.e);

  @override
  MigrationStrategy get migration {
    final created = super.migration.onCreate;
    return MigrationStrategy(
      onCreate: (m) async {
        await created(m);
        throw const _Killed();
      },
    );
  }
}

void main() {
  late File file;

  setUp(() {
    final folder = Directory.systemTemp.createTempSync('msrofy_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    file = File('${folder.path}/msrofy.sqlite');
  });

  Future<void> expectNextStartWorks(AppDatabase killed) async {
    await expectLater(
      killed.select(killed.settings).get(),
      throwsA(isA<_Killed>()),
    );
    await killed.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(await db.select(db.settings).get(), hasLength(1));
    expect(await db.select(db.categories).get(), hasLength(17));
  }

  test('opens after being killed while creating the database', () async {
    await expectNextStartWorks(_KilledWhileCreating(NativeDatabase(file)));
  });

  test('opens after being killed right after creating it', () async {
    await expectNextStartWorks(_KilledAfterCreating(NativeDatabase(file)));
  });

  test('creates and reopens a file in a background isolate', () async {
    Future<Object?> pragma(AppDatabase db, String name) async =>
        (await db.customSelect('PRAGMA $name').getSingle()).data[name];

    // The app opens its database this way, in AppDatabase.open.
    for (final start in ['first', 'second']) {
      final db = AppDatabase(NativeDatabase.createInBackground(file));
      expect(await db.select(db.settings).get(), hasLength(1), reason: start);
      expect(
        await db.select(db.categories).get(),
        hasLength(17),
        reason: start,
      );
      expect(await pragma(db, 'user_version'), db.schemaVersion);
      expect(await pragma(db, 'foreign_keys'), 1);
      // Not a SqliteException: the error comes from the other isolate.
      await expectLater(
        db.customStatement('INSERT INTO settings (id) VALUES (2)'),
        throwsA(isA<DriftRemoteException>()),
      );
      await db.close();
    }
  });
}
