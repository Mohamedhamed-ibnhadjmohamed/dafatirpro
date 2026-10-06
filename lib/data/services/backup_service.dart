import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import '../../core/exceptions.dart';
import '../../core/logger_service.dart';
import '../database/app_database.dart';
import '../database/db_helper.dart';

/// Service de sauvegarde et de restauration de la base de données.
class BackupService {
  static const _tag = 'BackupService';

  static Future<String> get _dbPath async {
    final dir = await getDatabasesPath();
    return p.join(dir, AppDatabase.dbName);
  }

  static Future<String> get _backupDir async {
    final dir = await getApplicationDocumentsDirectory();
    final backup = Directory(p.join(dir.path, 'dafatirpro_backups'));
    if (!await backup.exists()) {
      await backup.create(recursive: true);
    }
    return backup.path;
  }

  /// Exporte une copie de la base de données et la partage via le système.
  static Future<void> exportBackup() async {
    try {
      final dbPath = await _dbPath;
      await DBHelper.close();
      final backupDir = await _backupDir;
      final date = DateTime.now().toIso8601String().replaceAll(':', '-');
      final dest = p.join(backupDir, 'dafatirpro_backup_$date.db');
      await File(dbPath).copy(dest);
      await Share.shareXFiles(
        [XFile(dest)],
        subject: 'Sauvegarde DafatirPro - $date',
      );
    } catch (e, st) {
      LoggerService.instance.error('exportBackup failed', tag: _tag, error: e, stackTrace: st);
      throw BackupException("Erreur lors de l'export de la sauvegarde", stackTrace: st);
    }
  }

  /// Importe une sauvegarde en remplaçant la base de données courante.
  static Future<void> importBackup(String filePath) async {
    try {
      final dbPath = await _dbPath;
      await DBHelper.close();
      await File(filePath).copy(dbPath);
    } catch (e, st) {
      LoggerService.instance.error('importBackup failed', tag: _tag, error: e, stackTrace: st);
      throw BackupException("Erreur lors de la restauration", stackTrace: st);
    }
  }

  /// Liste toutes les sauvegardes disponibles, triées par date de modification.
  static Future<List<FileSystemEntity>> listBackups() async {
    try {
      final dir = await _backupDir;
      final d = Directory(dir);
      if (!await d.exists()) return [];
      final files = await d.list().toList();
      files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
      return files;
    } catch (e, st) {
      LoggerService.instance.error('listBackups failed', tag: _tag, error: e, stackTrace: st);
      throw BackupException("Erreur lors du listage des sauvegardes", stackTrace: st);
    }
  }
}
