import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/movie_controller.dart';
import '../controllers/review_controller.dart';
import '../core/app_theme.dart';
import '../models/movie.dart';
import 'widgets/movie_poster.dart';
import 'review_form_page.dart';

class MovieDetailPage extends StatefulWidget {
  final Movie movie;

  const MovieDetailPage({super.key, required this.movie});

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  final MovieController mc = Get.find<MovieController>();
  final ReviewController rc = Get.find<ReviewController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mc.fetchDetail(widget.movie.id);
      if (rc.errorMessage.value.isNotEmpty) rc.fetchReviews();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(child: Obx(() => _buildContent())),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Obx(() {
                final hasReview = rc.reviewOfMovie(widget.movie.id) != null;
                return ElevatedButton(
                  onPressed: () {
                    final d = mc.detail.value;
                    final m = (d != null && d.id == widget.movie.id) ? d : widget.movie;
                    Get.to(() => ReviewFormPage(
                      movieId: m.id,
                      title: m.title,
                      posterPath: m.posterPath,
                      year: m.year,
                      existing: rc.reviewOfMovie(m.id),
                    ));
                  },
                  child: Text(hasReview ? 'Edit Review' : 'Tulis Review'),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    // Data dari daftar tampil langsung; data detail (durasi, genre) menyusul.
    final detail = mc.detail.value?.id == widget.movie.id ? mc.detail.value : null;
    final m = detail ?? widget.movie;
    final loading = mc.isDetailLoading.value;
    final error = mc.detailError.value;

    final List<String> genreNames = (detail != null && detail.genres.isNotEmpty)
        ? detail.genres.map((g) => g.displayName).toList()
        : widget.movie.genreIds
        .map((id) => mc.genres.firstWhereOrNull((g) => g.id == id)?.displayName)
        .whereType<String>()
        .toList();

    final meta = <String>[
      m.year,
      if (m.runtime != null && m.runtime! > 0) '${m.runtime} menit',
      if (m.voteAverage > 0) '★ ${m.voteAverage.toStringAsFixed(1)}',
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header: backdrop, tombol kembali, poster yang menjorok ke bawah.
        Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              height: 220,
              width: double.infinity,
              child: PosterImage(url: m.backdropUrl, radius: 0),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 4,
              left: 8,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black45,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  onPressed: () => Get.back(),
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: -72,
              child: SizedBox(
                width: 110,
                height: 165,
                child: PosterImage(url: m.posterUrl, radius: 14),
              ),
            ),
          ],
        ),
        // Judul di sebelah kanan poster.
        Container(
          constraints: const BoxConstraints(minHeight: 80),
          padding: const EdgeInsets.fromLTRB(142, 12, 16, 0),
          alignment: Alignment.topLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                meta,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (loading && detail == null)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              if (error.isNotEmpty && detail == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          error,
                          style: const TextStyle(
                              color: AppColors.error, fontSize: 13),
                        ),
                      ),
                      TextButton(
                        onPressed: () => mc.fetchDetail(widget.movie.id),
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              if (genreNames.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: genreNames
                      .map((name) => Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(name,
                        style: const TextStyle(
                            color: AppColors.textPrimary, fontSize: 14)),
                  ))
                      .toList(),
                ),
              const SizedBox(height: 20),
              const Text(
                'Sinopsis',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                m.overview.isEmpty
                    ? (loading ? '' : 'Sinopsis belum tersedia.')
                    : m.overview,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}