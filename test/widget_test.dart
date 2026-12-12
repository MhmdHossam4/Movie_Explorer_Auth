import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/models/media_item.dart';
import 'package:movie_explorer/widgets/media_card.dart';
import 'package:movie_explorer/widgets/state_views.dart';

void main() {
  testWidgets('MediaCard shows the title and the rating', (WidgetTester tester) async {
    const MediaItem item = MediaItem(
      id: 1,
      type: MediaType.movie,
      title: 'Inception',
      overview: 'Dreams',
      posterPath: null,
      voteAverage: 8.4,
      releaseYear: '2010',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 160,
            height: 300,
            child: MediaCard(item: item, onTap: () {}),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Inception'), findsOneWidget);
    expect(find.text('8.4'), findsOneWidget);
  });

  testWidgets('ErrorView calls onRetry when the button is tapped',
      (WidgetTester tester) async {
    int taps = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            message: 'مفيش اتصال بالإنترنت',
            onRetry: () => taps++,
          ),
        ),
      ),
    );

    expect(find.text('مفيش اتصال بالإنترنت'), findsOneWidget);
    await tester.tap(find.text('جرب تاني'));
    await tester.pump();

    expect(taps, 1);
  });
}
