import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/movie_db.dart';
import 'package:southsea_cinema/models/order_record.dart';
import 'package:southsea_cinema/views/orders_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUp(() async {
    await MovieDatabase.instance.close();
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

  testWidgets('OrdersScreen lists saved orders newest-first', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      await MovieDatabase.instance.insertOrder(
        const OrderRecord(
          orderNumber: 1,
          summary: '1 x Jurasic World',
          total: 4.50,
          date: '01/01/2026 10:00',
        ),
      );
      await MovieDatabase.instance.insertOrder(
        const OrderRecord(
          orderNumber: 2,
          summary: '2 x Jurassic park',
          total: 15.00,
          date: '02/01/2026 11:00',
        ),
      );
    });
    await tester.pumpWidget(const MaterialApp(home: OrdersScreen()));
    await tester.pumpAndSettle();
    await tester.pump();

    expect(find.text('Order #2'), findsOneWidget);
    expect(find.text('Order #1'), findsOneWidget);
    expect(find.text('2 x Jurassic park'), findsOneWidget);
    final double newestY = tester.getTopLeft(find.text('Order #2')).dy;
    final double oldestY = tester.getTopLeft(find.text('Order #1')).dy;
    expect(newestY, lessThan(oldestY));
  });
  testWidgets('OrdersScreen shows an empty state when there are no orders', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(const MaterialApp(home: OrdersScreen()));
      await tester.pumpAndSettle();
    });
    await tester.pump();

    expect(find.text('No orders yet'), findsOneWidget);
  });
}
