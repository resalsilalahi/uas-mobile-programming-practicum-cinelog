import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../core/api_exception.dart';
import '../core/env.dart';
import '../models/review.dart';

class ReviewService {
  String get _base => Env.mockApiBaseUrl.replaceAll(RegExp(r'/+$'), '');

  Map<String, String> get _jsonHeaders => {'Content-Type': 'application/json'};

  Future<http.Response> _run(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(ApiConfig.timeout);
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet.');
    } on TimeoutException {
      throw ApiException('Koneksi terlalu lama. Coba lagi.');
    } on http.ClientException {
      throw ApiException('Tidak ada koneksi internet.');
    }
  }

  List<Review> _parseList(http.Response res) {
    try {
      return (jsonDecode(utf8.decode(res.bodyBytes)) as List)
          .map((e) => Review.fromJson(e as Map<String, dynamic>))
          .toList();
    } on FormatException {
      throw ApiException('Format data dari server tidak valid.');
    }
  }

  // READ: semua review
  Future<List<Review>> getReviews() async {
    final res = await _run(() => http.get(Uri.parse('$_base/reviews')));
    if (res.statusCode == 404) return []; // MockAPI: data kosong = 404
    if (res.statusCode != 200) throw ApiException.fromStatus(res.statusCode);
    return _parseList(res);
  }

  // READ: review milik satu film (null jika belum pernah direview)
  Future<Review?> getReviewByMovieId(int movieId) async {
    final uri = Uri.parse('$_base/reviews')
        .replace(queryParameters: {'movieId': '$movieId'});
    final res = await _run(() => http.get(uri));
    if (res.statusCode == 404) return null;
    if (res.statusCode != 200) throw ApiException.fromStatus(res.statusCode);
    return _parseList(res).where((r) => r.movieId == movieId).firstOrNull;
  }

  // CREATE
  Future<Review> createReview(Review review) async {
    final res = await _run(() => http.post(
      Uri.parse('$_base/reviews'),
      headers: _jsonHeaders,
      body: jsonEncode(review.toJson()),
    ));
    if (res.statusCode != 200 && res.statusCode != 201) {
      throw ApiException.fromStatus(res.statusCode);
    }
    return Review.fromJson(
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
  }

  // UPDATE
  Future<Review> updateReview(Review review) async {
    if (review.id == null) {
      throw ApiException('ID review tidak ditemukan.');
    }
    final res = await _run(() => http.put(
      Uri.parse('$_base/reviews/${review.id}'),
      headers: _jsonHeaders,
      body: jsonEncode(review.toJson()),
    ));
    if (res.statusCode != 200) throw ApiException.fromStatus(res.statusCode);
    return Review.fromJson(
        jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
  }

  // DELETE
  Future<void> deleteReview(String id) async {
    final res =
    await _run(() => http.delete(Uri.parse('$_base/reviews/$id')));
    if (res.statusCode != 200) throw ApiException.fromStatus(res.statusCode);
  }
}