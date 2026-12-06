import '../core/api_config.dart';
import 'genre.dart';

class Movie {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final String? releaseDate;
  final double voteAverage;
  final List<int> genreIds;
  final int? runtime; // hanya ada di endpoint detail
  final List<Genre> genres; // hanya ada di endpoint detail

  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    required this.voteAverage,
    this.genreIds = const [],
    this.runtime,
    this.genres = const [],
  });

  String get year => (releaseDate != null && releaseDate!.length >= 4)
      ? releaseDate!.substring(0, 4)
      : '-';

  String? get posterUrl => ApiConfig.posterUrl(posterPath);
  String? get backdropUrl => ApiConfig.backdropUrl(backdropPath);

  Movie withOverview(String text) => Movie(
    id: id,
    title: title,
    overview: text,
    posterPath: posterPath,
    backdropPath: backdropPath,
    releaseDate: releaseDate,
    voteAverage: voteAverage,
    genreIds: genreIds,
    runtime: runtime,
    genres: genres,
  );

  factory Movie.fromJson(Map<String, dynamic> json) {
    final ids = (json['genre_ids'] as List?)
        ?.map((e) => (e as num).toInt())
        .toList() ??
        <int>[];
    final genres = (json['genres'] as List?)
        ?.map((e) => Genre.fromJson(e as Map<String, dynamic>))
        .toList() ??
        <Genre>[];

    return Movie(
      id: (json['id'] as num).toInt(),
      title: json['title']?.toString() ?? '',
      overview: json['overview']?.toString() ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: json['release_date'] as String?,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      genreIds: ids.isNotEmpty ? ids : genres.map((g) => g.id).toList(),
      runtime: (json['runtime'] as num?)?.toInt(),
      genres: genres,
    );
  }
}