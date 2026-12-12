import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/media_item.dart';
import '../models/media_list_state.dart';
import '../models/media_page.dart';
import 'app_providers.dart';

final AsyncNotifierProvider<MediaListNotifier, MediaListState>
    mediaListProvider =
    AsyncNotifierProvider<MediaListNotifier, MediaListState>(
  MediaListNotifier.new,
);

// Holds the home screen list: tab, search text, pages and load more.
class MediaListNotifier extends AsyncNotifier<MediaListState> {
  MediaTab _tab = MediaTab.trending;
  String _query = '';
  bool _loadingMore = false;

  @override
  Future<MediaListState> build() {
    return _loadPage(1);
  }

  Future<void> changeTab(MediaTab tab) async {
    if (_tab == tab) return;
    _tab = tab;
    state = const AsyncLoading<MediaListState>();
    state = await AsyncValue.guard(() => _loadPage(1));
  }

  Future<void> search(String query) async {
    final String text = query.trim();
    if (text == _query) return;
    _query = text;
    state = const AsyncLoading<MediaListState>();
    state = await AsyncValue.guard(() => _loadPage(1));
  }

  Future<void> retry() async {
    state = const AsyncLoading<MediaListState>();
    state = await AsyncValue.guard(() => _loadPage(1));
  }

  Future<void> loadMore() async {
    final MediaListState? current = state.value;
    if (current == null || !current.hasMore || _loadingMore) return;

    _loadingMore = true;
    try {
      final MediaPage next = await _requestPage(current.page + 1);
      state = AsyncData<MediaListState>(
        MediaListState(
          items: <MediaItem>[...current.items, ...next.items],
          page: next.page,
          hasMore: next.hasMore,
          tab: _tab,
          query: _query,
        ),
      );
    } finally {
      _loadingMore = false;
    }
  }

  Future<MediaListState> _loadPage(int page) async {
    final MediaPage result = await _requestPage(page);
    return MediaListState(
      items: result.items,
      page: result.page,
      hasMore: result.hasMore,
      tab: _tab,
      query: _query,
    );
  }

  Future<MediaPage> _requestPage(int page) {
    final service = ref.read(tmdbServiceProvider);
    if (_query.isNotEmpty) return service.search(_query, page);
    switch (_tab) {
      case MediaTab.trending:
        return service.fetchTrending(page);
      case MediaTab.movies:
        return service.fetchMovies(page);
      case MediaTab.series:
        return service.fetchSeries(page);
    }
  }
}
