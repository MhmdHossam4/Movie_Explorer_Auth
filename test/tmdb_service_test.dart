import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/core/api_exception.dart';
import 'package:movie_explorer/models/media_item.dart';
import 'package:movie_explorer/models/media_page.dart';
import 'package:movie_explorer/services/tmdb_service.dart';

// A fake HTTP layer so the test never touches the real TMDB.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter({this.body = const <String, dynamic>{}, this.statusCode = 200});

  final Map<String, dynamic> body;
  final int statusCode;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final Map<String, dynamic> json =
        statusCode >= 400 ? <String, dynamic>{'status_message': 'error'} : body;
    return ResponseBody.fromString(
      jsonEncode(json),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }
}

TmdbService _serviceWith(_FakeAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.themoviedb.org/3'));
  dio.httpClientAdapter = adapter;
  return TmdbService(dio);
}

void main() {
  test('fetchMovies reads the results and the pagination', () async {
    final TmdbService service = _serviceWith(
      _FakeAdapter(
        body: <String, dynamic>{
          'page': 1,
          'total_pages': 5,
          'results': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 1,
              'title': 'Scream VI',
              'overview': 'Ghostface is back.',
              'poster_path': '/scream.jpg',
              'vote_average': 7.1,
              'release_date': '2023-03-08',
            },
          ],
        },
      ),
    );

    final MediaPage page = await service.fetchMovies(1);

    expect(page.items, hasLength(1));
    expect(page.items.first.title, 'Scream VI');
    expect(page.items.first.type, MediaType.movie);
    expect(page.page, 1);
    expect(page.hasMore, isTrue);
  });

  test('search skips people results', () async {
    final TmdbService service = _serviceWith(
      _FakeAdapter(
        body: <String, dynamic>{
          'page': 1,
          'total_pages': 1,
          'results': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 2,
              'media_type': 'person',
              'name': 'Tom Hanks',
            },
            <String, dynamic>{
              'id': 3,
              'media_type': 'movie',
              'title': 'Big',
              'release_date': '1988-06-03',
              'vote_average': 7.3,
            },
          ],
        },
      ),
    );

    final MediaPage page = await service.search('big', 1);

    expect(page.items, hasLength(1));
    expect(page.items.first.title, 'Big');
  });

  test('a wrong API key gives a clear Arabic message', () async {
    final TmdbService service = _serviceWith(_FakeAdapter(statusCode: 401));

    expect(
      () => service.fetchTrending(1),
      throwsA(
        isA<ApiException>().having(
          (ApiException error) => error.message,
          'message',
          contains('مفتاح TMDB'),
        ),
      ),
    );
  });

  test('a server error gives its own message', () async {
    final TmdbService service = _serviceWith(_FakeAdapter(statusCode: 500));

    expect(
      () => service.fetchSeries(1),
      throwsA(
        isA<ApiException>().having(
          (ApiException error) => error.message,
          'message',
          contains('سيرفر TMDB'),
        ),
      ),
    );
  });
}
