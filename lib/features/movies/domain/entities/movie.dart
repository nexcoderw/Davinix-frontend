class Genre {
  const Genre({required this.id, required this.name, required this.slug});
  final String id;
  final String name;
  final String slug;

  factory Genre.fromJson(Map<String, dynamic> json) => Genre(
    id: json['id'] as String,
    name: json['name'] as String,
    slug: json['slug'] as String,
  );
}

class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.contentType,
    required this.sourceType,
    required this.ageRating,
    required this.genres,
    this.posterUrl,
    this.backdropUrl,
    this.releaseDate,
    this.durationSeconds,
    this.creatorName,
    this.creatorProfileId,
    this.isFeatured = false,
    this.isInteractive = false,
    this.isPlayable = false,
    this.accessType = 'free',
  });

  final String id;
  final String title;
  final String synopsis;
  final String contentType;
  final String sourceType;
  final String ageRating;
  final List<Genre> genres;
  final String? posterUrl;
  final String? backdropUrl;
  final String? releaseDate;
  final int? durationSeconds;
  final String? creatorName;
  final String? creatorProfileId;
  final bool isFeatured;
  final bool isInteractive;
  final bool isPlayable;
  final String accessType;

  String get metadata {
    final year = releaseDate?.split('-').first;
    final minutes = durationSeconds == null
        ? null
        : '${durationSeconds! ~/ 60}m';
    return [year, ageRating, minutes].whereType<String>().join(' • ');
  }

  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
    id: json['id'] as String,
    title: json['title'] as String,
    synopsis: json['synopsis'] as String? ?? '',
    contentType: json['content_type'] as String? ?? 'movie',
    sourceType: json['source_type'] as String? ?? 'creator',
    ageRating: json['age_rating'] as String? ?? '',
    genres: (json['genres'] as List<dynamic>? ?? const [])
        .map((item) => Genre.fromJson(item as Map<String, dynamic>))
        .toList(),
    posterUrl: _optionalString(json['poster_url']),
    backdropUrl: _optionalString(json['backdrop_url']),
    releaseDate: _optionalString(json['release_date']),
    durationSeconds: json['duration_seconds'] as int?,
    creatorName: _optionalString(json['creator_name']),
    creatorProfileId: _optionalString(json['creator_profile_id']),
    isFeatured: json['is_featured'] as bool? ?? false,
    isInteractive: json['is_interactive'] as bool? ?? false,
    isPlayable: json['is_playable'] as bool? ?? false,
    accessType: json['access_type'] as String? ?? 'free',
  );
}

String? _optionalString(Object? value) {
  final text = value as String?;
  return text == null || text.isEmpty ? null : text;
}

class PlaybackSource {
  const PlaybackSource({required this.url, required this.headers});
  final Uri url;
  final Map<String, String> headers;
}

class Season {
  const Season({required this.id, required this.number, required this.title});
  final String id;
  final int number;
  final String title;

  factory Season.fromJson(Map<String, dynamic> json) => Season(
    id: json['id'] as String,
    number: json['number'] as int,
    title: json['title'] as String,
  );
}

class Episode {
  const Episode({
    required this.id,
    required this.number,
    required this.title,
    required this.description,
    required this.durationSeconds,
    this.thumbnailUrl,
  });
  final String id;
  final int number;
  final String title;
  final String description;
  final int durationSeconds;
  final String? thumbnailUrl;

  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
    id: json['id'] as String,
    number: json['number'] as int,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    durationSeconds: json['duration_seconds'] as int,
    thumbnailUrl: _optionalString(json['thumbnail_url']),
  );
}

class WatchProgress {
  const WatchProgress({
    required this.id,
    required this.positionSeconds,
    required this.durationSeconds,
    required this.lastWatchedAt,
    this.movie,
    this.episode,
  });
  final String id;
  final int positionSeconds;
  final int durationSeconds;
  final DateTime lastWatchedAt;
  final Movie? movie;
  final Episode? episode;

  double get fraction =>
      durationSeconds == 0 ? 0 : positionSeconds / durationSeconds;

  factory WatchProgress.fromJson(Map<String, dynamic> json) => WatchProgress(
    id: json['id'] as String,
    positionSeconds: json['position_seconds'] as int,
    durationSeconds: json['duration_seconds'] as int,
    lastWatchedAt: DateTime.parse(json['last_watched_at'] as String),
    movie: json['movie_detail'] == null
        ? null
        : Movie.fromJson(json['movie_detail'] as Map<String, dynamic>),
    episode: json['episode_detail'] == null
        ? null
        : Episode.fromJson(json['episode_detail'] as Map<String, dynamic>),
  );
}
