import '../database/db_helper.dart';
import '../database/app_database.dart';
import '../models/entry.dart';
import '../../core/exceptions.dart';
import '../../core/logger_service.dart';

// Références aux noms d'enums pour les requêtes SQL brutes
// À mettre à jour si EntryType.income.name ou EntryType.expense.name change
const _entryTypeIncome = 'income';
const _entryTypeExpense = 'expense';

/// Repository de gestion des écritures comptables.
class EntryRepository {
  static const _tag = 'EntryRepository';
  static const int pageSize = 20;

  Future<int> insertEntry(Entry entry) async {
    try {
      final db = await DBHelper.database;
      return await db.insert(AppDatabase.entriesTable, entry.toMap());
    } catch (e, st) {
      LoggerService.instance.error('insertEntry failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de l'ajout de l'écriture", stackTrace: st);
    }
  }

  Future<List<Entry>> getEntriesByLedger(int ledgerId) async {
    try {
      final db = await DBHelper.database;
      final result = await db.query(
        AppDatabase.entriesTable,
        where: 'ledger_id = ?',
        whereArgs: [ledgerId],
        orderBy: 'date DESC',
      );
      return result.map((e) => Entry.fromMap(e)).toList();
    } catch (e, st) {
      LoggerService.instance.error('getEntriesByLedger failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du chargement des écritures", stackTrace: st);
    }
  }

  Future<List<Entry>> getEntriesByLedgerPaginated(
    int ledgerId, {
    int limit = pageSize,
    int offset = 0,
  }) async {
    try {
      final db = await DBHelper.database;
      final result = await db.query(
        AppDatabase.entriesTable,
        where: 'ledger_id = ?',
        whereArgs: [ledgerId],
        orderBy: 'date DESC',
        limit: limit,
        offset: offset,
      );
      return result.map((e) => Entry.fromMap(e)).toList();
    } catch (e, st) {
      LoggerService.instance.error('getEntriesByLedgerPaginated failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du chargement des écritures", stackTrace: st);
    }
  }

  Future<int> getEntriesCountByLedger(int ledgerId) async {
    try {
      final db = await DBHelper.database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as cnt FROM ${AppDatabase.entriesTable} WHERE ledger_id = ?',
        [ledgerId],
      );
      return (result.first['cnt'] as int?) ?? 0;
    } catch (e, st) {
      LoggerService.instance.error('getEntriesCountByLedger failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du comptage des écritures", stackTrace: st);
    }
  }

  Future<double> getBalanceByLedger(int ledgerId) async {
    try {
      final db = await DBHelper.database;
      final result = await db.rawQuery(
        "SELECT COALESCE(SUM(CASE WHEN type='$_entryTypeIncome' THEN amount ELSE -amount END), 0) as bal "
        "FROM ${AppDatabase.entriesTable} WHERE ledger_id = ?",
        [ledgerId],
      );
      return (result.first['bal'] as num?)?.toDouble() ?? 0;
    } catch (e, st) {
      LoggerService.instance.error('getBalanceByLedger failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du calcul du solde", stackTrace: st);
    }
  }

  Future<double> getIncomeByLedger(int ledgerId) async {
    try {
      final db = await DBHelper.database;
      final result = await db.rawQuery(
        "SELECT COALESCE(SUM(amount), 0) as inc FROM ${AppDatabase.entriesTable} "
        "WHERE ledger_id = ? AND type = '$_entryTypeIncome'",
        [ledgerId],
      );
      return (result.first['inc'] as num?)?.toDouble() ?? 0;
    } catch (e, st) {
      LoggerService.instance.error('getIncomeByLedger failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du calcul des revenus", stackTrace: st);
    }
  }

  Future<double> getExpenseByLedger(int ledgerId) async {
    try {
      final db = await DBHelper.database;
      final result = await db.rawQuery(
        "SELECT COALESCE(SUM(amount), 0) as exp FROM ${AppDatabase.entriesTable} "
        "WHERE ledger_id = ? AND type = '$_entryTypeExpense'",
        [ledgerId],
      );
      return (result.first['exp'] as num?)?.toDouble() ?? 0;
    } catch (e, st) {
      LoggerService.instance.error('getExpenseByLedger failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du calcul des dépenses", stackTrace: st);
    }
  }

  Future<Map<String, double>> getExpensesByCategory(int userId) async {
    try {
      final db = await DBHelper.database;
      final result = await db.rawQuery(
        "SELECT e.category, COALESCE(SUM(e.amount), 0) as total FROM ${AppDatabase.entriesTable} e "
        "INNER JOIN ${AppDatabase.ledgersTable} l ON e.ledger_id = l.id "
        "WHERE l.user_id = ? AND e.type = '$_entryTypeExpense' AND e.category IS NOT NULL AND e.category != '' "
        "GROUP BY e.category ORDER BY total DESC",
        [userId],
      );
      return {for (final r in result) r['category'] as String: (r['total'] as num).toDouble()};
    } catch (e, st) {
      LoggerService.instance.error('getExpensesByCategory failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du calcul des catégories", stackTrace: st);
    }
  }

  Future<List<Entry>> getRecentEntriesByUser(int userId, {int limit = 10}) async {
    try {
      final db = await DBHelper.database;
      final result = await db.rawQuery('''
        SELECT e.* FROM ${AppDatabase.entriesTable} e
        INNER JOIN ${AppDatabase.ledgersTable} l ON e.ledger_id = l.id
        WHERE l.user_id = ?
        ORDER BY e.date DESC, e.id DESC
        LIMIT ?
      ''', [userId, limit]);
      return result.map((e) => Entry.fromMap(e)).toList();
    } catch (e, st) {
      LoggerService.instance.error('getRecentEntriesByUser failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du chargement des dernières écritures", stackTrace: st);
    }
  }

  Future<List<Entry>> searchEntries(int ledgerId,
      {String? query, String? type, String? dateFrom, String? dateTo}) async {
    try {
      final db = await DBHelper.database;
      final conditions = <String>['ledger_id = ?'];
      final args = <dynamic>[ledgerId];

      if (query != null && query.isNotEmpty) {
        conditions.add('description LIKE ?');
        args.add('%$query%');
      }
      if (type != null && type != 'all') {
        conditions.add('type = ?');
        args.add(type);
      }
      if (dateFrom != null && dateFrom.isNotEmpty) {
        conditions.add('date >= ?');
        args.add(dateFrom);
      }
      if (dateTo != null && dateTo.isNotEmpty) {
        conditions.add('date <= ?');
        args.add(dateTo);
      }

      final result = await db.query(
        AppDatabase.entriesTable,
        where: conditions.join(' AND '),
        whereArgs: args,
        orderBy: 'date DESC',
      );
      return result.map((e) => Entry.fromMap(e)).toList();
    } catch (e, st) {
      LoggerService.instance.error('searchEntries failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de la recherche d'écritures", stackTrace: st);
    }
  }

  Future<List<Entry>> getRecurringEntries(int userId) async {
    try {
      final db = await DBHelper.database;
      final result = await db.rawQuery(
        'SELECT e.* FROM ${AppDatabase.entriesTable} e '
        'INNER JOIN ${AppDatabase.ledgersTable} l ON e.ledger_id = l.id '
        'WHERE e.is_recurring = 1 AND l.user_id = ? '
        'ORDER BY e.date DESC',
        [userId],
      );
      return result.map((e) => Entry.fromMap(e)).toList();
    } catch (e, st) {
      LoggerService.instance.error('getRecurringEntries failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du chargement des écritures récurrentes", stackTrace: st);
    }
  }

  Future<int> updateEntry(Entry entry) async {
    try {
      final db = await DBHelper.database;
      final map = entry.toMap();
      map.remove('id');
      return await db.update(
        AppDatabase.entriesTable,
        map,
        where: 'id = ?',
        whereArgs: [entry.id],
      );
    } catch (e, st) {
      LoggerService.instance.error('updateEntry failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de la modification de l'écriture", stackTrace: st);
    }
  }

  Future<int> deleteEntry(int id) async {
    try {
      final db = await DBHelper.database;
      return await db.delete(
        AppDatabase.entriesTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e, st) {
      LoggerService.instance.error('deleteEntry failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de la suppression de l'écriture", stackTrace: st);
    }
  }
}
