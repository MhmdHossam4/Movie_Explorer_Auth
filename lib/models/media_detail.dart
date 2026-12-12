import '../core/api_config.dart';
import 'media_item.dart';

// The full page of one movie / series (TMDB details endpoint).
class MediaDetail {
  const MediaDetail({
    required this.id,
    required this.type,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.voteAverage,
    required this.voteCount,
    required this.releaseYear,
    required this.runtimeMinutes,
    required this.genres,
    required this.tagline,
  });

  final int id;
  final MediaType type;
  final String title;
  final String overview;
  final String? posterPath;
  final double voteAverage;
  final int voteCount;
  final String releaseYear;
  final int? runtimeMinutes;
  final List<String> genres;
  final String tagline;

  factory MediaDetail.fromJson(Map<String, dynamic> json, MediaType type) {
    final String title = (json['title'] ?? json['name'] ?? '') as String;
    final String date = (json['release_date'] ?? json['first_air_date'] ?? '') as String;
    final List<dynamic>? runtimes = json['episode_run_time'] as List<dynamic>?;
    final int? runtime = (json['runtime'] as int?) ??
        (runtimes != null && runtimes.isNotEmpty ? runtimes.first as int : null);

    return MediaDetail(
      id: json['id'] as int,
      type: type,
      title: title,
      overview: (json['overview'] ?? '') as String,
      posterPath: json['poster_path'] as String?,
      voteAverage: ((json['vote_average'] ?? 0) as num).toDouble(),
      voteCount: (json['vote_count'] ?? 0) as int,
      releaseYear: date.length >= 4 ? date.substring(0, 4) : '—',
      runtimeMinutes: runtime,
      genres: (json['genres'] as List<dynamic>? ?? <dynamic>[])
          .map((dynamic genre) => (genre as Map<String, dynamic>)['name'] as String)
          .toList(),
      tagline: (json['tagline'] ?? '') as String,
    );
  }

  String get posterUrl {
    final String? path = posterPath;
    if (path == null || path.isEmpty) return '';
    return '$tmdbImageBaseUrl$path';
  }

  String get runtimeText {
    final int? minutes = runtimeMinutes;
    if (minutes == null || minutes == 0) return 'المدة غير معروفة';
    return '$minutes دقيقة';
  }

  String get typeLabel => type == MediaType.tv ? 'مسلسل' : 'فيلم';
}
