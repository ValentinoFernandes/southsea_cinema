import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/widgets/orders_button.dart';

class _OrdersRouteObserver extends NavigatorObserver {
  int ordersPushCount = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.settings.name == '/orders') {
      ordersPushCount++;
    }
    super.didPush(route, previousRoute);
  }
}

void main() {
  testWidgets('OrdersButton opens orders once and stays there when tapped', (
    WidgetTester tester,
  ) async {
    final _OrdersRouteObserver observer = _OrdersRouteObserver();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: <NavigatorObserver>[observer],
        home: Scaffold(
          appBar: AppBar(actions: const [OrdersButton()]),
          body: const Text('Home destination'),
        ),
        routes: <String, WidgetBuilder>{
          '/orders': (BuildContext context) => Scaffold(
                appBar: AppBar(actions: const [OrdersButton()]),
                body: const Text('Orders destination'),
              ),
        },
      ),
    );

    await tester.tap(find.byIcon(Icons.receipt_long));
    await tester.pumpAndSettle();
    expect(find.text('Orders destination'), findsOneWidget);
    expect(observer.ordersPushCount, 1);

    await tester.tap(find.byIcon(Icons.receipt_long));
    await tester.pumpAndSettle();
    expect(observer.ordersPushCount, 1);
    expect(find.text('Orders destination'), findsOneWidget);
  });
}
