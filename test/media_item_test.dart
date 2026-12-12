import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/models/media_item.dart';

void main() {
  test('fromJson reads a movie', () {
    final MediaItem item = MediaItem.fromJson(<String, dynamic>{
      'id': 27205,
      'media_type': 'movie',
      'title': 'Inception',
      'overview': 'A thief who steals secrets.',
      'poster_path': '/poster.jpg',
      'vote_average': 8.4,
      'release_date': '2010-07-15',
    });

    expect(item.id, 27205);
    expect(item.type, MediaType.movie);
    expect(item.title, 'Inception');
    expect(item.releaseYear, '2010');
    expect(item.posterUrl, contains('/poster.jpg'));
  });

  test('fromJson reads a series', () {
    final MediaItem item = MediaItem.fromJson(<String, dynamic>{
      'id': 1399,
      'media_type': 'tv',
      'name': 'Game of Thrones',
      'overview': 'Nine families fight.',
      'poster_path': null,
      'vote_average': 8.4,
      'first_air_date': '2011-04-17',
    });

    expect(item.type, MediaType.tv);
    expect(item.title, 'Game of Thrones');
    expect(item.releaseYear, '2011');
    expect(item.posterUrl, isEmpty);
  });

  test('toJson and fromJson keep the same data (favorites)', () {
    const MediaItem original = MediaItem(
      id: 5,
      type: MediaType.tv,
      title: 'Dark',
      overview: 'Time travel.',
      posterPath: '/dark.jpg',
      voteAverage: 8.4,
      releaseYear: '2017',
    );

    final MediaItem copy = MediaItem.fromJson(original.toJson());

    expect(copy.id, original.id);
    expect(copy.type, original.type);
    expect(copy.title, original.title);
    expect(copy.releaseYear, original.releaseYear);
  });
}
