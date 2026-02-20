import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/price_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('price.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE prices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        price REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  Future<void> insertPrice(PriceModel price) async {
    final db = await instance.database;
    await db.insert('prices', price.toMap());
  }

  Future<List<PriceModel>> getAllPrices() async {
    final db = await instance.database;
    final result = await db.query(
      'prices',
      orderBy: 'date ASC',
    );

    return result.map((e) => PriceModel.fromMap(e)).toList();
  }

  Future<List<PriceModel>> getLastPrices(int limit) async {
    final db = await instance.database;
    final result = await db.query(
      'prices',
      orderBy: 'date DESC',
      limit: limit,
    );

    return result.map((e) => PriceModel.fromMap(e)).toList().reversed.toList();
  }
}