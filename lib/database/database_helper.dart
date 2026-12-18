import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/calculation.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('calculations.db');

    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE calculations (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            mass REAL NOT NULL,
            radius REAL NOT NULL,
            result REAL NOT NULL,
            date TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Запись расчёта
  Future<int> insertCalculation(
      Calculation calculation) async {
    final db = await database;

    return await db.insert(
      'calculations',
      calculation.toMap(),
    );
  }

  // Получение всех расчётов
  Future<List<Calculation>> getCalculations() async {
    final db = await database;

    final result = await db.query(
      'calculations',
      orderBy: 'id DESC',
    );

    return result
        .map((item) => Calculation.fromMap(item))
        .toList();
  }
}