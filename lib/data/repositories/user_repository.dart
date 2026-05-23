import '../database/db_helper.dart';
import '../models/user.dart';

class UserRepository {

  /// ➕ CREATE USER
  Future<int> insertUser(User user) async {
    final db = await DBHelper.database;
    return await db.insert('users', user.toMap());
  }

  /// 🔍 LOGIN (email + password)
  Future<User?> login(String email, String password) async {
    final db = await DBHelper.database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  /// 📋 GET ALL USERS
  Future<List<User>> getUsers() async {
    final db = await DBHelper.database;

    final result = await db.query('users');

    return result.map((e) => User.fromMap(e)).toList();
  }
}

