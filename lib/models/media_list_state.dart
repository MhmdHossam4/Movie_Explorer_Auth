import 'media_item.dart';

enum MediaTab {
  trending('الأكثر شهرة'),
  movies('أفلام'),
  series('مسلسلات');

  const MediaTab(this.label);

  final String label;
}

// Everything the home screen needs to draw the list.
class MediaListState {
  const MediaListState({
    this.items = const <MediaItem>[],
    this.page = 1,
    this.hasMore = false,
    this.tab = MediaTab.trending,
    this.query = '',
  });

  final List<MediaItem> items;
  final int page;
  final bool hasMore;
  final MediaTab tab;
  final String query;
}
