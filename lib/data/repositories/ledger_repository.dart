import '../database/db_helper.dart';
import '../database/app_database.dart';
import '../models/ledger.dart';

/// =====================================================
/// 📒 LEDGER REPOSITORY
/// =====================================================
class LedgerRepository {

  /// ➕ Créer un nouveau cahier
  Future<int> insertLedger(Ledger ledger) async {
    final db = await DBHelper.database;
    return await db.insert(AppDatabase.ledgersTable, ledger.toMap());
  }

  /// 📋 Récupérer tous les cahiers d'un utilisateur
  Future<List<Ledger>> getLedgersByUser(int userId) async {
    final db = await DBHelper.database;
    final result = await db.query(
      AppDatabase.ledgersTable,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return result.map((e) => Ledger.fromMap(e)).toList();
  }

  /// 🔍 Récupérer un cahier par ID
  Future<Ledger?> getLedgerById(int id) async {
    final db = await DBHelper.database;
    final result = await db.query(
      AppDatabase.ledgersTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) return Ledger.fromMap(result.first);
    return null;
  }

  /// ✏️ Modifier un cahier
  Future<int> updateLedger(Ledger ledger) async {
    final db = await DBHelper.database;
    return await db.update(
      AppDatabase.ledgersTable,
      ledger.toMap(),
      where: 'id = ?',
      whereArgs: [ledger.id],
    );
  }

  /// 🗑️ Supprimer un cahier
  Future<int> deleteLedger(int id) async {
    final db = await DBHelper.database;
    return await db.delete(
      AppDatabase.ledgersTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
