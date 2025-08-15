import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    _database ??= await _initDB('breeding.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // Breeding
    await db.execute('''
      CREATE TABLE schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        animal1 TEXT,
        animal2 TEXT,
        breedingDate TEXT,
        expectedBirth TEXT
      )
    ''');
    // Health
    await db.execute('''
    CREATE TABLE health_records (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      animal_id TEXT,
      record_type TEXT,
      description TEXT,
      date TEXT
    )
  ''');
    // Inventory
    await db.execute('''
    CREATE TABLE inventory (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      category TEXT,
      item TEXT,
      quantity TEXT,
      date_added TEXT
    )
  ''');
    // Transactions
    await db.execute('''
    CREATE TABLE transactions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      image TEXT NOT NULL,
      product TEXT NOT NULL,
      price TEXT NOT NULL,
      date TEXT NOT NULL,
      owner TEXT NOT NULL
    )
  ''');
  }

  // Breeding 
  Future<int> insertSchedule(Map<String, String> schedule) async {
    final db = await instance.database;
    return await db.insert('schedules', {
      'animal1': schedule['animal1']!,
      'animal2': schedule['animal2']!,
      'breedingDate': schedule['breedingDate']!,
      'expectedBirth': schedule['expectedBirth']!,
    });
  }
  Future<List<Map<String, dynamic>>> getAllSchedules() async {
    final db = await instance.database;
    return await db.query('schedules');
  }
  Future<int> deleteSchedule(int id) async {
    final db = await instance.database;
    return await db.delete('schedules', where: 'id = ?', whereArgs: [id]);
  }

  // Health
  Future<int> insertHealthRecord(Map<String, String> record) async {
    final db = await instance.database;
    return await db.insert('health_records', record);
  }
  Future<List<Map<String, dynamic>>> getAllHealthRecords() async {
    final db = await instance.database;
    return await db.query('health_records');
  }
  Future<int> deleteHealthRecord(int id) async {
    final db = await instance.database;
    return await db.delete('health_records', where: 'id = ?', whereArgs: [id]);
  }

  // Inventory
  Future<int> insertInventoryItem(Map<String, String> item) async {
    final db = await instance.database;
    return await db.insert('inventory', item);
  }
  Future<List<Map<String, dynamic>>> getAllInventoryItems() async {
    final db = await instance.database;
    return await db.query('inventory');
  }
  Future<int> deleteInventoryItem(int id) async {
    final db = await instance.database;
    return await db.delete('inventory', where: 'id = ?', whereArgs: [id]);
  }

  // Transaction
  Future<int> insertTransaction(Map<String, String> transaction) async {
    final db = await instance.database;
    return await db.insert('transactions', transaction);
  }
  Future<List<Map<String, dynamic>>> getAllTransactions() async {
    final db = await instance.database;
    return await db.query('transactions', orderBy: 'id DESC');
  }
  Future<int> deleteTransaction(int id) async {
    final db = await instance.database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }
}
