
import 'dart:io';


import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;
  static bool _windowsDatabaseInitialized = false;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    if (Platform.isWindows && !_windowsDatabaseInitialized) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _windowsDatabaseInitialized = true;
    }

    _database = await _initDB('prison_finance.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            prisonerId TEXT NOT NULL,
            transactionType TEXT NOT NULL,
            amount REAL NOT NULL,
            reference TEXT,
            createdAt TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE prisoners (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            prisonerId TEXT NOT NULL UNIQUE,
            fullName TEXT NOT NULL,
            gender TEXT,
            cellNumber TEXT,
            nextOfKin TEXT,
            contactInformation TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertTransaction(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('transactions', data);
  }

  Future<List<Map<String, dynamic>>> getTransactions() async {
    final db = await database;
    return await db.query('transactions', orderBy: 'id DESC');
  }

  Future<int> insertPrisoner(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('prisoners', data);
  }

  Future<List<Map<String, dynamic>>> getPrisoners() async {
    final db = await database;
    return await db.query('prisoners', orderBy: 'id DESC');
  }

  Future<double> getPrisonerBalance(String prisonerId) async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT
        SUM(
          CASE
            WHEN transactionType = 'Deposit' THEN amount
            WHEN transactionType = 'Withdrawal' THEN -amount
            ELSE 0
          END
        ) AS balance
      FROM transactions
      WHERE prisonerId = ?
    ''', [prisonerId]);

    return (result.first['balance'] as num?)?.toDouble() ?? 0.0;
  }
}
