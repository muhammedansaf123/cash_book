// lib/helpers/db_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Future<Database> database() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'transactions.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE transactions('
          'id TEXT PRIMARY KEY, '
          'type TEXT, ' // 'income' or 'expense'
          'category TEXT, '
          'amount REAL, '
          'date TEXT, ' // ISO string
          'payment_method TEXT' // 'cash' or 'online'
          ')',
        );
      },
      version: 1,
    );
  }

  static Future<void> insert(Map<String, dynamic> data) async {
    final db = await DBHelper.database();
    db.insert(
      'transactions',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getAll() async {
    final db = await DBHelper.database();
    return db.query('transactions');
  }

  static Future<List<Map<String, dynamic>>> getByMonth(
    int year,
    int month,
  ) async {
    final db = await DBHelper.database();
    final startDate = DateTime(year, month, 1).toIso8601String();
    final endDate = DateTime(year, month + 1, 0).toIso8601String();
    return db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate, endDate],
    );
  }

  static Future<void> update(Map<String, dynamic> data) async {
    final db = await DBHelper.database();
    await db.update(
      'transactions',
      data,
      where: 'id = ?',
      whereArgs: [data['id']],
    );
  }

  static Future<void> delete(String id) async {
    final db = await DBHelper.database();
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}
