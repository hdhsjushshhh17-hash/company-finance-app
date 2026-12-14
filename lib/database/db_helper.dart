import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import '../models/employee.dart';
import '../models/transaction.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'company_finance.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE employees(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            role TEXT,
            base_salary REAL,
            bonus REAL,
            deduction REAL,
            is_paid INTEGER DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT,
            category TEXT,
            description TEXT,
            amount REAL,
            date TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertEmployee(Employee emp) async {
    final database = await db;
    return await database.insert('employees', emp.toMap());
  }

  Future<List<Employee>> getEmployees() async {
    final database = await db;
    final maps = await database.query('employees');
    return maps.map((e) => Employee.fromMap(e)).toList();
  }

  Future<int> updateEmployee(Employee emp) async {
    final database = await db;
    return await database.update(
      'employees',
      emp.toMap(),
      where: 'id = ?',
      whereArgs: [emp.id],
    );
  }

  Future<int> deleteEmployee(int id) async {
    final database = await db;
    return await database.delete('employees', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> togglePaid(int id, bool isPaid) async {
    final database = await db;
    return await database.update(
      'employees',
      {'is_paid': isPaid ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertTransaction(Transaction tx) async {
    final database = await db;
    return await database.insert('transactions', tx.toMap());
  }

  Future<List<Transaction>> getTransactions({int? month, int? year}) async {
    final database = await db;
    if (month != null && year != null) {
      final maps = await database.query(
        'transactions',
        where: "strftime('%m', date) = ? AND strftime('%Y', date) = ?",
        whereArgs: [month.toString().padLeft(2, '0'), year.toString()],
        orderBy: 'date DESC',
      );
      return maps.map((e) => Transaction.fromMap(e)).toList();
    }
    final maps = await database.query(
      'transactions',
      orderBy: 'date DESC',
    );
    return maps.map((e) => Transaction.fromMap(e)).toList();
  }

  Future<double> getTotalIncome({int? month, int? year}) async {
    final database = await db;
    String where = "type = ?";
    List<dynamic> args = ['income'];
    if (month != null && year != null) {
      where += " AND strftime('%m', date) = ? AND strftime('%Y', date) = ?";
      args.addAll([month.toString().padLeft(2, '0'), year.toString()]);
    }
    final result = await database.rawQuery(
      'SELECT SUM(amount) as total FROM transactions WHERE $where',
      args,
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getTotalExpense({int? month, int? year}) async {
    final database = await db;
    String where = "type = ?";
    List<dynamic> args = ['expense'];
    if (month != null && year != null) {
      where += " AND strftime('%m', date) = ? AND strftime('%Y', date) = ?";
      args.addAll([month.toString().padLeft(2, '0'), year.toString()]);
    }
    final result = await database.rawQuery(
      'SELECT SUM(amount) as total FROM transactions WHERE $where',
      args,
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getTotalSalaries() async {
    final database = await db;
    final result = await database.rawQuery(
      'SELECT SUM(base_salary + bonus - deduction) as total FROM employees',
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<int> deleteTransaction(int id) async {
    final database = await db;
    return await database.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}