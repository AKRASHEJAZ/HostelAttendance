import 'package:hostel_attendance/data/db/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

AppDatabase createTestDatabase() {
  sqfliteFfiInit();
  return AppDatabase(
    databaseFactoryOverride: databaseFactoryFfi,
    databaseNameOverride: inMemoryDatabasePath,
  );
}
