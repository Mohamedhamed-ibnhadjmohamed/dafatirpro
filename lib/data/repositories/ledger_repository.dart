import '../database/db_helper.dart';
import '../database/app_database.dart';
import '../models/ledger.dart';
import '../../core/exceptions.dart';
import '../../core/logger_service.dart';

/// Repository de gestion des registres comptables.
class LedgerRepository {
  static const _tag = 'LedgerRepository';

  Future<int> insertLedger(Ledger ledger) async {
    try {
      final db = await DBHelper.database;
      return await db.insert(AppDatabase.ledgersTable, ledger.toMap());
    } catch (e, st) {
      LoggerService.instance.error('insertLedger failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de la création du cahier", stackTrace: st);
    }
  }

  Future<List<Ledger>> getLedgersByUser(int userId) async {
    try {
      final db = await DBHelper.database;
      final result = await db.query(
        AppDatabase.ledgersTable,
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      return result.map((e) => Ledger.fromMap(e)).toList();
    } catch (e, st) {
      LoggerService.instance.error('getLedgersByUser failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du chargement des cahiers", stackTrace: st);
    }
  }

  Future<Ledger?> getLedgerById(int id) async {
    try {
      final db = await DBHelper.database;
      final result = await db.query(
        AppDatabase.ledgersTable,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (result.isNotEmpty) return Ledger.fromMap(result.first);
      return null;
    } catch (e, st) {
      LoggerService.instance.error('getLedgerById failed', tag: _tag, error: e, stackTrace: st);
      throw NotFoundException("Cahier introuvable", stackTrace: st);
    }
  }

  Future<int> updateLedger(Ledger ledger) async {
    try {
      final db = await DBHelper.database;
      final map = ledger.toMap();
      map.remove('id');
      return await db.update(
        AppDatabase.ledgersTable,
        map,
        where: 'id = ?',
        whereArgs: [ledger.id],
      );
    } catch (e, st) {
      LoggerService.instance.error('updateLedger failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de la modification du cahier", stackTrace: st);
    }
  }

  Future<void> deleteLedger(int id) async {
    try {
      final db = await DBHelper.database;
      await db.transaction((txn) async {
        await txn.delete(
          AppDatabase.entriesTable,
          where: 'ledger_id = ?',
          whereArgs: [id],
        );
        final count = await txn.delete(
          AppDatabase.ledgersTable,
          where: 'id = ?',
          whereArgs: [id],
        );
        if (count == 0) throw Exception('Cahier introuvable (id=$id)');
      });
    } catch (e, st) {
      LoggerService.instance.error('deleteLedger failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de la suppression du cahier", stackTrace: st);
    }
  }
}
