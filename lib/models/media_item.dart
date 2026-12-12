import '../core/api_config.dart';

enum MediaType { movie, tv }

// One movie or one series, as it comes from any TMDB list endpoint.
class MediaItem {
  const MediaItem({
    required this.id,
    required this.type,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.voteAverage,
    required this.releaseYear,
  });

  final int id;
  final MediaType type;
  final String title;
  final String overview;
  final String? posterPath;
  final double voteAverage;
  final String releaseYear;

  factory MediaItem.fromJson(Map<String, dynamic> json) {
    final String typeName = (json['type'] ?? json['media_type'] ?? 'movie') as String;
    final String title = (json['title'] ?? json['name'] ?? '') as String;
    final String date =
        (json['release_date'] ?? json['first_air_date'] ?? json['release_year'] ?? '') as String;

    return MediaItem(
      id: json['id'] as int,
      type: typeName == 'tv' ? MediaType.tv : MediaType.movie,
      title: title,
      overview: (json['overview'] ?? '') as String,
      posterPath: json['poster_path'] as String?,
      voteAverage: ((json['vote_average'] ?? 0) as num).toDouble(),
      releaseYear: date.length >= 4 ? date.substring(0, 4) : '—',
    );
  }

  // Used when we save the favorites in shared_preferences.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.name,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'vote_average': voteAverage,
      'release_year': releaseYear,
    };
  }

  String get posterUrl {
    final String? path = posterPath;
    if (path == null || path.isEmpty) return '';
    return '$tmdbImageBaseUrl$path';
  }

  String get typeLabel => type == MediaType.tv ? 'مسلسل' : 'فيلم';
}
