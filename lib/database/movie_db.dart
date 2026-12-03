import 'package:path/path.dart';
import 'package:southsea_cinema/models/order_record.dart';
import 'package:sqflite/sqflite.dart';

class SandwichDatabase {
  SandwichDatabase._internal();

  static final SandwichDatabase instance = SandwichDatabase._internal();

  static Database? _database;

  void setDatabase(Database? db) {
    _database = db;
  }

  Future<Database> get database async {
    final Database? cachedDatabase = _database;
    if (cachedDatabase != null) {
      return cachedDatabase;
    }
    final Database db = await _initDB('sandwich_data.db');
    _database = db;
    return db;
  }

  Future<Database> _initDB(String fileName) async {
    final String folder = await getDatabasesPath();
    final String filePath = join(folder, fileName);
    final Database db = await openDatabase(
      filePath,
      version: 1,
      onCreate: _createDB,
    );
    return db;
  }

  Future<void> createTables(Database db, int version) async {    await db.execute('''
      CREATE TABLE IF NOT EXISTS orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_number INTEGER NOT NULL,
        summary TEXT NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');}
  Future<void> _createDB(Database db, int version) async {
    await createTables(db, version);
    await db.insert('orders', <String, Object?>{
      'order_number': 1,
      'summary': '2 x Jurassic park',
      'total': 19.00,
      'date': '14/09/2026 18:00',
    });
    await db.insert('orders', <String, Object?>{
      'order_number': 2,
      'summary': '1 x Jurassic world',
      'total': 11.50,
      'date': '14/10/2026 14:00',
    });
    await db.insert('orders', <String, Object?>{
      'order_number': 1001,
      'summary': '3 x The land before time',
      'total': 23.50,
      'date': '12/11/2026 14:00',
    });
  }
  Future<int> insertOrder(OrderRecord order) async {
    final Database db = await database;
    final int id = await db.insert('orders', order.toMap());
    return id;
  }
  Future<List<OrderRecord>> getAllOrders() async {
    final Database db = await database;
    final List<Map<String, Object?>> records = await db.query(
      'orders',
      orderBy: 'order_number DESC',
    );

    final List<OrderRecord> orders = [];
    for (final Map<String, Object?> row in records) {
      orders.add(OrderRecord.fromMap(row));
    }
    return orders;
  }
    Future<int> getNextOrderNumber() async {
    final Database db = await database;
    final List<Map<String, Object?>> records = await db.rawQuery(
      'SELECT MAX(order_number) as max_num FROM orders',
    );

    if (records.isEmpty) {
      return 1;
    }
    final Object? maxValue = records[0]['max_num'];
    if (maxValue == null) {
      return 1;
    }

    final int currentMax = maxValue as int;
    return currentMax + 1;
  }
  Future<void> close() async {
    final Database? cachedDatabase = _database;
    if (cachedDatabase != null) {
      await cachedDatabase.close();
      _database = null;
    }
  }
}
