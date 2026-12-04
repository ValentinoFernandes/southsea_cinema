import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/movie_db.dart';
import 'package:southsea_cinema/models/order_record.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    sqfliteFfiInit();
    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: MovieDatabase.instance.createTables,
      ),
    );
    MovieDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await MovieDatabase.instance.close();
  });
  OrderRecord buildRecord(int orderNumber, String summary, double total) {
    return OrderRecord(
      orderNumber: orderNumber,
      summary: summary,
      total: total,
      date: '01/01/2026 10:00',
    );
  }

  test('database initializes once and seeds the default orders', () async {
    final Directory originalDirectory = Directory.current;
    final Directory temporaryDirectory =
        await Directory.systemTemp.createTemp('southsea-cinema-db-');
    await MovieDatabase.instance.close();

    try {
      Directory.current = temporaryDirectory.path;
      databaseFactory = databaseFactoryFfi;

      final Database database = await MovieDatabase.instance.database;
      expect(await MovieDatabase.instance.database, same(database));

      final List<OrderRecord> orders =
          await MovieDatabase.instance.getAllOrders();
      expect(
        orders.map((OrderRecord order) => order.orderNumber),
        <int>[3, 2, 1],
      );
      expect(orders.last.summary, '2 x Jurassic park');
    } finally {
      await MovieDatabase.instance.close();
      Directory.current = originalDirectory.path;
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test('insertOrder stores an order and returns its id', () async {
    final int id = await MovieDatabase.instance.insertOrder(
      buildRecord(1, '1 x Jurassic Park', 7.50),
    );
    expect(id, greaterThan(0));

    final List<OrderRecord> orders =
        await MovieDatabase.instance.getAllOrders();
    expect(orders.length, 1);
    expect(orders[0].id, id);
    expect(orders[0].summary, '1 x Jurassic Park');
    expect(orders[0].total, 7.50);
  });
  test('getNextOrderNumber increments the current maximum', () async {
    expect(await MovieDatabase.instance.getNextOrderNumber(), 1);

    await MovieDatabase.instance.insertOrder(
      buildRecord(4, 'Order', 5.0),
    );
    expect(await MovieDatabase.instance.getNextOrderNumber(), 5);
  });

  test('getAllOrders returns newest order number first', () async {
    await MovieDatabase.instance.insertOrder(
      buildRecord(1, 'First', 5.0),
    );
    await MovieDatabase.instance.insertOrder(
      buildRecord(3, 'Third', 9.0),
    );
    await MovieDatabase.instance.insertOrder(
      buildRecord(2, 'Second', 7.0),
    );

    final List<OrderRecord> orders =
        await MovieDatabase.instance.getAllOrders();
    expect(orders[0].orderNumber, 3);
    expect(orders[1].orderNumber, 2);
    expect(orders[2].orderNumber, 1);
  });
}
