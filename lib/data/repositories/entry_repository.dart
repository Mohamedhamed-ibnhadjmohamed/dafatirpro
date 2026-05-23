import '../database/db_helper.dart';
import '../database/app_database.dart';
import '../models/entry.dart';

/// =====================================================
/// 📝 ENTRY REPOSITORY
/// =====================================================
class EntryRepository {

  /// ➕ Ajouter une écriture
  Future<int> insertEntry(Entry entry) async {
    final db = await DBHelper.database;
    return await db.insert(AppDatabase.entriesTable, entry.toMap());
  }

  /// 📋 Récupérer toutes les écritures d'un cahier
  Future<List<Entry>> getEntriesByLedger(int ledgerId) async {
    final db = await DBHelper.database;
    final result = await db.query(
      AppDatabase.entriesTable,
      where: 'ledger_id = ?',
      whereArgs: [ledgerId],
      orderBy: 'date DESC',
    );
    return result.map((e) => Entry.fromMap(e)).toList();
  }

  /// 💰 Calculer le solde d'un cahier
  Future<double> getBalanceByLedger(int ledgerId) async {
    final entries = await getEntriesByLedger(ledgerId);
    double balance = 0;
    for (final e in entries) {
      if (e.type == 'income') {
        balance += e.amount;
      } else {
        balance -= e.amount;
      }
    }
    return balance;
  }

  /// ✏️ Modifier une écriture
  Future<int> updateEntry(Entry entry) async {
    final db = await DBHelper.database;
    return await db.update(
      AppDatabase.entriesTable,
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  /// 🗑️ Supprimer une écriture
  Future<int> deleteEntry(int id) async {
    final db = await DBHelper.database;
    return await db.delete(
      AppDatabase.entriesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
