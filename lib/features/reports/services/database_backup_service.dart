import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/services/app_notification_service.dart';
import '../../../data/db/app_database.dart';

class DatabaseBackupService {
  DatabaseBackupService(this._database);

  final AppDatabase _database;

  bool get isSupported => !kIsWeb;

  Future<String?> exportDatabase() async {
    _ensureSupported();

    final sourcePath = await _database.getDatabasePath();
    final sourceFile = File(sourcePath);

    if (!await sourceFile.exists()) {
      await _database.database;
    }

    await _database.close();

    try {
      final backupBytes = await sourceFile.readAsBytes();
      final outputPath = await FilePicker.saveFile(
        dialogTitle: 'Save backup',
        fileName: _buildBackupFileName(),
        type: FileType.custom,
        allowedExtensions: const ['db'],
        bytes: backupBytes,
      );

      if (outputPath == null) {
        return null;
      }

      final normalizedOutputPath = outputPath.endsWith('.db')
          ? outputPath
          : '$outputPath.db';

      final outputFile = File(normalizedOutputPath);
      if (!await outputFile.exists()) {
        await outputFile.writeAsBytes(backupBytes, flush: true);
      }

      return normalizedOutputPath;
    } finally {
      await _database.database;
    }
  }

  Future<String?> importDatabase() async {
    _ensureSupported();

    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['db'],
      allowMultiple: false,
      withData: true,
    );

    if (picked == null || picked.files.isEmpty) {
      return null;
    }

    final importedFile = await _resolveImportedFile(picked.files.single);
    final targetPath = await _database.getDatabasePath();
    final targetFile = File(targetPath);
    final backupDirectory = await getTemporaryDirectory();
    final backupPath = p.join(
      backupDirectory.path,
      'restore-safety-${DateTime.now().millisecondsSinceEpoch}.db',
    );
    final backupFile = File(backupPath);

    await _database.close();

    if (await targetFile.exists()) {
      await targetFile.copy(backupPath);
    }

    try {
      await importedFile.copy(targetPath);
      await _validateImportedDatabase();
      await AppNotificationService.instance.syncAll();
      return targetPath;
    } catch (_) {
      await _database.close();

      if (await backupFile.exists()) {
        await backupFile.copy(targetPath);
        await _database.database;
      }

      rethrow;
    } finally {
      if (await backupFile.exists()) {
        await backupFile.delete();
      }
    }
  }

  Future<File> _resolveImportedFile(PlatformFile platformFile) async {
    if (platformFile.path != null) {
      return File(platformFile.path!);
    }

    final bytes = platformFile.bytes;
    if (bytes == null) {
      throw Exception('Unable to read the selected backup file.');
    }

    final tempDirectory = await getTemporaryDirectory();
    final tempPath = p.join(
      tempDirectory.path,
      'import-${DateTime.now().millisecondsSinceEpoch}.db',
    );
    final tempFile = File(tempPath);
    await tempFile.writeAsBytes(bytes, flush: true);
    return tempFile;
  }

  Future<void> _validateImportedDatabase() async {
    final database = await _database.database;
    const requiredTables = {
      'rooms',
      'students',
      'room_assignments',
      'attendance_records',
    };

    final rows = await database.rawQuery(
      '''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
      ''',
    );

    final tableNames = rows
        .map((row) => row['name'])
        .whereType<String>()
        .toSet();

    if (!requiredTables.every(tableNames.contains)) {
      throw Exception('The selected file is not a valid app backup.');
    }
  }

  String _buildBackupFileName() {
    final now = DateTime.now();
    final year = now.year.toString().padLeft(4, '0');
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return 'hostel-attendance-$year$month$day-$hour$minute.db';
  }

  void _ensureSupported() {
    if (!isSupported) {
      throw UnsupportedError('Backup is not available on web builds.');
    }
  }
}
