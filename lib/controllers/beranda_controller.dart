import 'package:get/get.dart';

import '../core/ui_helpers.dart';
import '../models/movie.dart';
import '../models/review.dart';
import '../services/tmdb_service.dart';
import 'review_controller.dart';

class BerandaController extends GetxController {
  final TmdbService _service = TmdbService();
  final ReviewController _reviews = Get.find<ReviewController>();

  // Trending (TMDB)
  final trending = <Movie>[].obs;
  final isTrendingLoading = false.obs;
  final trendingError = ''.obs;

  // Rekomendasi personal (TMDB, berdasarkan film favorit di Diary)
  final seed = Rxn<Review>();
  final recs = <Movie>[].obs;
  final isRecsLoading = false.obs;
  final recsError = ''.obs;
  int? _seedMovieId;

  @override
  void onInit() {
    super.onInit();
    // Setiap daftar review berubah, cek apakah film favorit (seed) berganti.
    ever(_reviews.reviews, (_) => _updateRecommendations());
    fetchTrending();
    _updateRecommendations();
  }

  // ---------- Statistik Diary (dihitung lokal, tanpa API) ----------

  int get totalWatched => _reviews.reviews.length;

  double get averageRating {
    final list = _reviews.reviews;
    if (list.isEmpty) return 0;
    return list.fold<double>(0, (sum, r) => sum + r.rating) / list.length;
  }

  int get watchedThisMonth {
    final now = DateTime.now();
    return _reviews.reviews
        .where((r) =>
    r.watchedDate.year == now.year && r.watchedDate.month == now.month)
        .length;
  }

  /// 10 review dengan tanggal tonton terbaru.
  List<Review> get recentReviews {
    final list = _reviews.reviews.toList();
    list.sort((a, b) => b.watchedDate.compareTo(a.watchedDate));
    return list.take(10).toList();
  }

  /// Rekomendasi yang belum pernah Anda review.
  List<Movie> get visibleRecs {
    final seen = _reviews.reviews.map((r) => r.movieId).toSet();
    return recs.where((m) => !seen.contains(m.id)).take(15).toList();
  }

  // ---------- Trending ----------

  Future<void> fetchTrending() async {
    isTrendingLoading.value = true;
    trendingError.value = '';
    try {
      final list = await _service.getTrending();
      trending.assignAll(list.take(15));
    } catch (e) {
      trendingError.value = errorTextOf(e);
    } finally {
      isTrendingLoading.value = false;
    }
  }

  // ---------- Rekomendasi ----------

  /// Film favorit: rating tertinggi (minimal 4), seri ditentukan tanggal terbaru.
  Review? _pickSeed() {
    final liked = _reviews.reviews
        .where((r) => r.rating >= 4 && r.movieId > 0)
        .toList();
    if (liked.isEmpty) return null;
    liked.sort((a, b) {
      final c = b.rating.compareTo(a.rating);
      return c != 0 ? c : b.watchedDate.compareTo(a.watchedDate);
    });
    return liked.first;
  }

  Future<void> _updateRecommendations() async {
    final s = _pickSeed();
    seed.value = s;

    if (s == null) {
      _seedMovieId = null;
      recs.clear();
      recsError.value = '';
      isRecsLoading.value = false;
      return;
    }

    // Film favorit sama dan tidak ada error: tidak perlu memanggil API lagi.
    if (s.movieId == _seedMovieId && recsError.value.isEmpty) return;

    final requested = s.movieId;
    _seedMovieId = requested;
    isRecsLoading.value = true;
    recsError.value = '';

    try {
      final list = await _service.getRecommendations(requested);
      if (_seedMovieId != requested) return; // sudah usang
      recs.assignAll(list);
    } catch (e) {
      if (_seedMovieId != requested) return;
      recs.clear();
      recsError.value = errorTextOf(e);
    } finally {
      if (_seedMovieId == requested) isRecsLoading.value = false;
    }
  }

  Future<void> retryRecommendations() => _updateRecommendations();

  /// Dipakai oleh pull-to-refresh.
  Future<void> refreshAll() async {
    await Future.wait([_reviews.fetchReviews(), fetchTrending()]);
    await _updateRecommendations();
  }
}