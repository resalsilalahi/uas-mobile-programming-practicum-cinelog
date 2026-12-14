import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../core/api_exception.dart';
import '../core/env.dart';
import '../models/genre.dart';
import '../models/movie.dart';

class TmdbService {
  Map<String, String> get _headers => {
    'Authorization': 'Bearer ${Env.tmdbToken}',
    'accept': 'application/json',
  };

  Future<Map<String, dynamic>> _get(String path,
      [Map<String, String>? query]) async {
    final uri = Uri.parse('${ApiConfig.tmdbBaseUrl}$path').replace(
      queryParameters: {'language': ApiConfig.language, ...?query},
    );

    try {
      final res =
      await http.get(uri, headers: _headers).timeout(ApiConfig.timeout);
      if (res.statusCode != 200) {
        throw ApiException.fromStatus(res.statusCode);
      }
      return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw ApiException('Koneksi terlalu lama. Coba lagi.');
    } on http.ClientException {
      throw ApiException('Tidak ada koneksi internet.');
    } on FormatException {
      throw ApiException('Format data dari server tidak valid.');
    }
  }

  List<Movie> _parseMovies(Map<String, dynamic> json) =>
      (json['results'] as List)
          .map((e) => Movie.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<List<Movie>> getPopular({int page = 1}) async =>
      _parseMovies(await _get('/movie/popular', {'page': '$page'}));

  Future<List<Movie>> getTrending({int page = 1}) async =>
      _parseMovies(await _get('/trending/movie/week', {'page': '$page'}));

  Future<List<Movie>> getRecommendations(int movieId, {int page = 1}) async =>
      _parseMovies(
          await _get('/movie/$movieId/recommendations', {'page': '$page'}));

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async =>
      _parseMovies(await _get('/search/movie', {
        'query': query,
        'page': '$page',
        'include_adult': 'false',
      }));

  Future<Movie> getMovieDetail(int id) async {
    final movie = Movie.fromJson(await _get('/movie/$id'));
    if (movie.overview.trim().isNotEmpty) return movie;

    // Sinopsis Indonesia kosong: coba ambil versi Inggris sebagai cadangan.
    try {
      final en =
      Movie.fromJson(await _get('/movie/$id', {'language': 'en-US'}));
      if (en.overview.trim().isNotEmpty) {
        return movie.withOverview(en.overview);
      }
    } catch (_) {}
    return movie;
  }

  Future<List<Genre>> getGenres() async {
    final json = await _get('/genre/movie/list');
    return (json['genres'] as List)
        .map((e) => Genre.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Movie>> discoverByGenre(int genreId, {int page = 1}) async =>
      _parseMovies(await _get('/discover/movie', {
        'with_genres': '$genreId',
        'page': '$page',
        'sort_by': 'popularity.desc',
      }));
}