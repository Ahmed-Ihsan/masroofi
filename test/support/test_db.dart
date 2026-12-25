import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:msrofy/data/db/database.dart';

/// A new database in memory. Closing streams at once leaves no timer pending
/// when a widget test ends.
AppDatabase testDb() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);
