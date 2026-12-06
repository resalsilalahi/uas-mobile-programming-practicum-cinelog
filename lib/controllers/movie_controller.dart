import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../core/ui_helpers.dart';
import '../models/genre.dart';
import '../models/movie.dart';
import '../services/tmdb_service.dart';

class MovieController extends GetxController {
  final TmdbService _service = TmdbService();

  // Daftar film (Jelajah)
  final movies = <Movie>[].obs;
  final genres = <Genre>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;
  final errorMessage = ''.obs;
  final selectedGenre = 0.obs; // 0 = Semua
  final searchQuery = ''.obs;
  static const trendingId = -1;

  // Detail film
  final detail = Rxn<Movie>();
  final isDetailLoading = false.obs;
  final detailError = ''.obs;

  int _page = 1;
  int _requestId = 0; // untuk mengabaikan respons yang sudah usang

  @override
  void onInit() {
    super.onInit();
    // Pencarian baru dijalankan 0,5 detik setelah pengguna berhenti mengetik.
    debounce(searchQuery, (_) => fetchMovies(),
        time: const Duration(milliseconds: 500));
    fetchGenres();
    fetchMovies();
  }

  Future<void> fetchGenres() async {
    try {
      genres.assignAll(await _service.getGenres());
    } catch (e) {
      debugPrint('Gagal memuat genre: $e'); // chip "Semua" tetap tersedia
    }
  }

  /// Memuat halaman pertama, atau halaman berikutnya jika [loadMore] true.
  Future<void> fetchMovies({bool loadMore = false}) async {
    if (loadMore) {
      if (isLoading.value || isLoadingMore.value || !hasMore.value) return;
      isLoadingMore.value = true;
    } else {
      isLoading.value = true;
      isLoadingMore.value = false;
      hasMore.value = true;
      errorMessage.value = '';
      movies.clear();
      _page = 1;
    }

    final reqId = ++_requestId;
    final page = loadMore ? _page + 1 : 1;

    try {
      final (items, rawCount) = await _fetchPage(page);
      if (reqId != _requestId) return;
      if (loadMore) {
        movies.addAll(items);
      } else {
        movies.assignAll(items);
      }
      _page = page;
      hasMore.value = rawCount >= 20 && page < 500;
    } catch (e) {
      if (reqId != _requestId) return;
      final msg = errorTextOf(e);
      if (loadMore) {
        showAppSnackbar('Gagal memuat', msg, isError: true);
      } else {
        errorMessage.value = msg;
      }
    } finally {
      if (reqId == _requestId) {
        isLoading.value = false;
        isLoadingMore.value = false;
      }
    }
  }

  Future<(List<Movie>, int)> _fetchPage(int page) async {
    final q = searchQuery.value;
    final genre = selectedGenre.value;

    if (q.isNotEmpty) {
      final raw = await _service.searchMovies(q, page: page);
      // TMDB search tidak punya filter genre, jadi disaring di sini.
      final items = genre > 0
          ? raw.where((m) => m.genreIds.contains(genre)).toList()
          : raw;
      return (items, raw.length);
    }

    final List<Movie> raw;
    if (genre == trendingId) {
      raw = await _service.getTrending(page: page);
    } else if (genre == 0) {
      raw = await _service.getPopular(page: page);
    } else {
      raw = await _service.discoverByGenre(genre, page: page);
    }
    return (raw, raw.length);
  }

  void searchMovies(String query) => searchQuery.value = query.trim();

  void filterByGenre(int genreId) {
    if (selectedGenre.value == genreId) return;
    selectedGenre.value = genreId;
    fetchMovies();
  }

  Future<void> retry() async {
    if (genres.isEmpty) fetchGenres();
    await fetchMovies();
  }

  Future<void> fetchDetail(int id) async {
    isDetailLoading.value = true;
    detailError.value = '';
    detail.value = null;
    try {
      detail.value = await _service.getMovieDetail(id);
    } catch (e) {
      detailError.value = errorTextOf(e);
    } finally {
      isDetailLoading.value = false;
    }
  }
}