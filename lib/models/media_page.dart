import 'media_item.dart';

// One page of results from TMDB (used for pagination).
class MediaPage {
  const MediaPage({
    required this.items,
    required this.page,
    required this.hasMore,
  });

  final List<MediaItem> items;
  final int page;
  final bool hasMore;
}
