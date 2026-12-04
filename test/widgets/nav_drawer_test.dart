import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

void main() {
  testWidgets('NavDrawer displays destinations and navigates to them', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/',
        routes: <String, WidgetBuilder>{
          '/': (BuildContext context) => Scaffold(
                appBar: AppBar(),
                drawer: const NavDrawer(),
                body: const Text('Home destination'),
              ),
          '/basket': (BuildContext context) =>
              const Scaffold(body: Text('Basket destination')),
          '/settings': (BuildContext context) =>
              const Scaffold(body: Text('Settings destination')),
        },
      ),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text(appTitle), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My basket'), findsOneWidget);
    expect(find.text('My Settings'), findsOneWidget);

    await tester.tap(find.text('My basket'));
    await tester.pumpAndSettle();
    expect(find.text('Basket destination'), findsOneWidget);

    Navigator.of(tester.element(find.text('Basket destination'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings destination'), findsOneWidget);
  });

  testWidgets('NavDrawer close button closes the drawer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(),
          drawer: const NavDrawer(),
          body: const Text('Home destination'),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Home destination'), findsOneWidget);
    expect(find.text('My basket'), findsNothing);
  });

  testWidgets('DrawerTile without a route only closes the drawer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(),
          drawer: const Drawer(
            child: DrawerTile(title: 'Close drawer'),
          ),
          body: const Text('Home destination'),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close drawer'));
    await tester.pumpAndSettle();

    expect(find.text('Home destination'), findsOneWidget);
    expect(find.text('Close drawer'), findsNothing);
  });
}
