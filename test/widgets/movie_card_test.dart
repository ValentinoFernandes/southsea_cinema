import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';

const Movie testMovie = Movie(
  id: 'test',
  name: 'Test Movie',
  description: 'Test description',
  ageCat: 'PG',
  imagePath: 'assets/images/jurassic-park.jpg',
  price: 7.0,
  showingDate: 'Test date',
);

void main() {
  testWidgets('MovieCard shows a fallback when its image cannot load', (
    WidgetTester tester,
  ) async {
    const Movie movieWithoutImage = Movie(
      id: 'missing-image',
      name: 'Movie without image',
      description: 'Test description',
      ageCat: 'PG',
      imagePath: 'assets/images/missing-image.jpg',
      price: 7.0,
      showingDate: 'Test date',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: MovieCard(movie: movieWithoutImage)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Image unavailable'), findsOneWidget);
  });

  testWidgets('MovieCard opens the movie listing when Order is tapped', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: MovieCard(movie: testMovie)),
      ),
    );

    await tester.tap(find.text('Order'));
    await tester.pumpAndSettle();

    expect(find.byType(MovieListing), findsOneWidget);
    expect(find.text('Order Test Movie'), findsOneWidget);
  });
}
