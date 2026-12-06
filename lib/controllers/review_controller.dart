import 'package:get/get.dart';

import '../core/ui_helpers.dart';
import '../models/review.dart';
import '../services/review_service.dart';

enum ReviewSort { newest, rating }

class ReviewController extends GetxController {
  final ReviewService _service = ReviewService();

  final reviews = <Review>[].obs;
  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = ''.obs;
  final sortMode = ReviewSort.newest.obs;

  @override
  void onInit() {
    super.onInit();
    fetchReviews();
  }

  /// Daftar yang sudah diurutkan, dipakai oleh halaman Diary.
  List<Review> get sortedReviews {
    final list = reviews.toList();
    if (sortMode.value == ReviewSort.rating) {
      list.sort((a, b) {
        final c = b.rating.compareTo(a.rating);
        return c != 0 ? c : b.watchedDate.compareTo(a.watchedDate);
      });
    } else {
      list.sort((a, b) => b.watchedDate.compareTo(a.watchedDate));
    }
    return list;
  }

  void setSort(ReviewSort mode) => sortMode.value = mode;

  /// Review milik film tertentu dari data yang sudah dimuat (null = belum ada).
  Review? reviewOfMovie(int movieId) =>
      reviews.where((r) => r.movieId == movieId).firstOrNull;

  // READ
  Future<void> fetchReviews() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      reviews.assignAll(await _service.getReviews());
    } catch (e) {
      final msg = errorTextOf(e);
      errorMessage.value = msg;
      // Jika data lama masih ada (misalnya saat pull-to-refresh), beri tahu lewat snackbar.
      if (reviews.isNotEmpty) showAppSnackbar('Gagal memuat', msg, isError: true);
    } finally {
      isLoading.value = false;
    }
  }

  // CREATE
  Future<bool> addReview(Review review) => _save(() async {
    final created = await _service.createReview(review);
    reviews.insert(0, created);
  }, 'Review berhasil disimpan');

  // UPDATE
  Future<bool> updateReview(Review review) => _save(() async {
    final updated = await _service.updateReview(review);
    final i = reviews.indexWhere((r) => r.id == updated.id);
    if (i >= 0) {
      reviews[i] = updated;
    } else {
      reviews.insert(0, updated);
    }
  }, 'Review berhasil diperbarui');

  // DELETE
  Future<bool> deleteReview(String id) => _save(() async {
    await _service.deleteReview(id);
    reviews.removeWhere((r) => r.id == id);
  }, 'Review dihapus');

  /// Data lokal hanya diubah setelah server berhasil (sesuai laporan 2.8).
  Future<bool> _save(Future<void> Function() action, String successMsg) async {
    if (isSaving.value) return false;
    isSaving.value = true;
    try {
      await action();
      showAppSnackbar('Berhasil', successMsg);
      return true;
    } catch (e) {
      showAppSnackbar('Gagal', errorTextOf(e), isError: true);
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}