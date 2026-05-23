import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';

class LocalDataSource {

  Future<Database> get database async {
    return await DBHelper.database;
  }
}