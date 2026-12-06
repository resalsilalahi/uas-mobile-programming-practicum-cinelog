class ApiConfig {
  static const tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const _posterBase = 'https://image.tmdb.org/t/p/w500';
  static const _backdropBase = 'https://image.tmdb.org/t/p/w780';
  static const language = 'id-ID';
  static const timeout = Duration(seconds: 15);

  static String? posterUrl(String? path) =>
      (path == null || path.isEmpty) ? null : '$_posterBase$path';

  static String? backdropUrl(String? path) =>
      (path == null || path.isEmpty) ? null : '$_backdropBase$path';
}