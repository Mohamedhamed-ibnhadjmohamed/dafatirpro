import '../database/db_helper.dart';
import '../database/app_database.dart';
import '../models/user.dart';
import '../../core/password_hasher.dart';
import '../../core/exceptions.dart';
import '../../core/logger_service.dart';

/// Repository de gestion des utilisateurs.
/// Gère l'inscription, la connexion et la mise à jour des mots de passe.
class UserRepository {
  static const _tag = 'UserRepository';

  /// Nom interne du profil utilisé en mode local (sans compte).
  static const localProfileName = '__local_profile__';

  Future<int> insertUser(User user) async {
    try {
      final db = await DBHelper.database;
      final hashedPassword = PasswordHasher.hash(user.password);
      // La colonne `phone` reste NOT NULL sur les bases créées par d'anciennes
      // versions : on génère une valeur interne unique quand l'utilisateur
      // n'en fournit pas, et on évite un échec de contrainte.
      final rawPhone = user.phone?.trim();
      final phone = (rawPhone == null || rawPhone.isEmpty)
          ? 'u${DateTime.now().microsecondsSinceEpoch}'
          : rawPhone;
      final userToInsert = user.copyWith(password: hashedPassword, phone: phone);
      return await db.insert(AppDatabase.usersTable, userToInsert.toMap());
    } catch (e, st) {
      LoggerService.instance.error('insertUser failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de l'inscription", stackTrace: st);
    }
  }

  /// Retourne l'identifiant du profil local, en le créant au besoin.
  /// Ce profil interne permet d'utiliser l'application sans compte tout en
  /// conservant la contrainte de clé étrangère `ledgers.user_id`.
  Future<int> ensureLocalUser() async {
    try {
      final db = await DBHelper.database;
      final existing = await db.query(
        AppDatabase.usersTable,
        columns: ['id'],
        where: 'name = ? AND phone = ?',
        whereArgs: [localProfileName, 'local_profile'],
        limit: 1,
      );
      if (existing.isNotEmpty) return existing.first['id'] as int;

      final user = User(
        name: localProfileName,
        phone: 'local_profile',
        // Mot de passe aléatoire : ce profil n'est pas destiné à la connexion.
        password: PasswordHasher.hash(
          'local-${DateTime.now().microsecondsSinceEpoch}',
        ),
        createdAt: DateTime.now(),
      );
      return await db.insert(AppDatabase.usersTable, user.toMap());
    } catch (e, st) {
      LoggerService.instance.error('ensureLocalUser failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de la création du profil local", stackTrace: st);
    }
  }

  /// Rattache les données du profil local [fromUserId] au compte [toUserId].
  /// Appelé lorsqu'un utilisateur en mode local crée un compte.
  Future<void> transferDataToUser(int fromUserId, int toUserId) async {
    if (fromUserId == toUserId) return;
    try {
      final db = await DBHelper.database;
      await db.transaction((txn) async {
        await txn.update(
          AppDatabase.ledgersTable,
          {'user_id': toUserId},
          where: 'user_id = ?',
          whereArgs: [fromUserId],
        );
        await txn.update(
          AppDatabase.redeemCodesTable,
          {'used_by': toUserId},
          where: 'used_by = ?',
          whereArgs: [fromUserId],
        );
        await txn.update(
          AppDatabase.redeemCodesTable,
          {'created_by': toUserId},
          where: 'created_by = ?',
          whereArgs: [fromUserId],
        );
      });
    } catch (e, st) {
      LoggerService.instance.error('transferDataToUser failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du transfert des données locales", stackTrace: st);
    }
  }

  Future<User?> login(String identifier, String password) async {
    try {
      final db = await DBHelper.database;
      final id = identifier.trim();
      final result = await db.query(
        AppDatabase.usersTable,
        where: 'name = ? OR phone = ? OR email = ?',
        whereArgs: [id, id, id],
      );
      if (result.isEmpty) return null;

      final user = User.fromMap(result.first);
      if (!PasswordHasher.verify(password, user.password)) return null;

      if (!PasswordHasher.isHashed(user.password)) {
        final hashed = PasswordHasher.hash(password);
        await db.update(
          AppDatabase.usersTable,
          {'password': hashed},
          where: 'id = ?',
          whereArgs: [user.id],
        );
      }
      return user;
    } catch (e, st) {
      LoggerService.instance.error('login failed', tag: _tag, error: e, stackTrace: st);
      throw AuthException("Erreur de connexion", stackTrace: st);
    }
  }

  Future<int> updateUserPassword(int userId, String newPassword) async {
    try {
      final db = await DBHelper.database;
      final hash = PasswordHasher.hash(newPassword);
      return await db.update(
        AppDatabase.usersTable,
        {'password': hash},
        where: 'id = ?',
        whereArgs: [userId],
      );
    } catch (e, st) {
      LoggerService.instance.error('updateUserPassword failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du changement de mot de passe", stackTrace: st);
    }
  }

  /// Récupère la liste de tous les utilisateurs.
  Future<List<User>> getUsers() async {
    try {
      final db = await DBHelper.database;
      final result = await db.query(AppDatabase.usersTable);
      return result.map((e) => User.fromMap(e)).toList();
    } catch (e, st) {
      LoggerService.instance.error('getUsers failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors du chargement des utilisateurs", stackTrace: st);
    }
  }

  /// Met à jour le nom et/ou l'email d'un utilisateur.
  Future<void> updateUser(int userId, {String? name, String? phone, String? email}) async {
    try {
      final db = await DBHelper.database;
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (email != null) updates['email'] = email;
      if (updates.isEmpty) return;
      await db.update(
        AppDatabase.usersTable,
        updates,
        where: 'id = ?',
        whereArgs: [userId],
      );
    } catch (e, st) {
      LoggerService.instance.error('updateUser failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de la modification du profil", stackTrace: st);
    }
  }

  /// Supprime un compte utilisateur et toutes ses données associées.
  Future<void> deleteAccount(int userId) async {
    try {
      final db = await DBHelper.database;
      await db.transaction((txn) async {
        final ledgers = await txn.query(
          AppDatabase.ledgersTable,
          columns: ['id'],
          where: 'user_id = ?',
          whereArgs: [userId],
        );
        for (final l in ledgers) {
          final lid = l['id'] as int;
          await txn.delete(AppDatabase.entriesTable, where: 'ledger_id = ?', whereArgs: [lid]);
        }
        await txn.delete(AppDatabase.ledgersTable, where: 'user_id = ?', whereArgs: [userId]);
        await txn.delete(AppDatabase.redeemCodesTable, where: 'used_by = ?', whereArgs: [userId]);
        await txn.delete(AppDatabase.redeemCodesTable, where: 'created_by = ?', whereArgs: [userId]);
        await txn.delete(AppDatabase.usersTable, where: 'id = ?', whereArgs: [userId]);
      });
    } catch (e, st) {
      LoggerService.instance.error('deleteAccount failed', tag: _tag, error: e, stackTrace: st);
      throw DatabaseException("Erreur lors de la suppression du compte", stackTrace: st);
    }
  }
}
