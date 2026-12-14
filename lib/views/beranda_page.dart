import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/beranda_controller.dart';
import '../controllers/movie_controller.dart';
import '../controllers/nav_controller.dart';
import '../controllers/review_controller.dart';
import '../core/app_theme.dart';
import '../core/format.dart';
import '../core/ui_helpers.dart';
import '../models/movie.dart';
import '../models/review.dart';
import 'movie_detail_page.dart';
import 'widgets/movie_poster.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  void _openMovie(Movie m) => Get.to(() => MovieDetailPage(movie: m));

  // Review hanya menyimpan data ringkas; halaman Detail melengkapi sisanya.
  void _openReview(Review r) => _openMovie(Movie(
    id: r.movieId,
    title: r.title,
    overview: '',
    posterPath: r.posterPath,
    voteAverage: 0,
  ));

  void _seeAllTrending() {
    Get.find<MovieController>().filterByGenre(MovieController.trendingId);
    Get.find<NavController>().goTo(1);
  }

  @override
  Widget build(BuildContext context) {
    final bc = Get.find<BerandaController>();
    final rc = Get.find<ReviewController>();
    final nav = Get.find<NavController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CineLog'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: AppColors.textMuted),
            tooltip: 'Tentang aplikasi',
            onPressed: showAboutCineLog,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: bc.refreshAll,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _greeting(),
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Catat dan temukan film favoritmu.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 15),
                  ),
                ],
              ),
            ),
            Obx(() => _buildSummary(rc, bc, nav)),
            Obx(() => _buildRecent(bc, nav)),
            Obx(() => _buildTrending(bc)),
            Obx(() => _buildRecommendations(bc)),
          ],
        ),
      ),
    );
  }

  // ---------- Ringkasan ----------

  Widget _buildSummary(
      ReviewController rc, BerandaController bc, NavController nav) {
    final loading = rc.isLoading.value;
    final error = rc.errorMessage.value;

    if (rc.reviews.isEmpty) {
      if (loading) {
        return const SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (error.isNotEmpty) {
        return _InlineError(message: error, onRetry: rc.fetchReviews);
      }
      return _EmptyDiaryCard(onExplore: () => nav.goTo(1));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
                child: _StatTile(
                    value: '${bc.totalWatched}', label: 'film ditonton')),
            const SizedBox(width: 12),
            Expanded(
                child: _StatTile(
                    value: formatAverage(bc.averageRating),
                    label: 'rata-rata rating')),
            const SizedBox(width: 12),
            Expanded(
                child: _StatTile(
                    value: '${bc.watchedThisMonth}', label: 'bulan ini')),
          ],
        ),
      ),
    );
  }

  // ---------- Terakhir ditonton ----------

  Widget _buildRecent(BerandaController bc, NavController nav) {
    final list = bc.recentReviews;
    if (list.isEmpty) return const SizedBox.shrink();

    return _Section(
      title: 'Terakhir kamu tonton',
      onSeeAll: () => nav.goTo(2),
      child: _PosterRow(
        items: list
            .map((r) => _PosterItem(
          posterUrl: r.posterUrl,
          title: r.title,
          badge: formatRating(r.rating),
          onTap: () => _openReview(r),
        ))
            .toList(),
      ),
    );
  }

  // ---------- Trending ----------

  Widget _buildTrending(BerandaController bc) {
    final loading = bc.isTrendingLoading.value;
    final error = bc.trendingError.value;
    final list = bc.trending.toList();

    final Widget body;
    if (list.isNotEmpty) {
      body = _PosterRow(
        items: list
            .map((m) => _PosterItem(
          posterUrl: m.posterUrl,
          title: m.title,
          badge: m.voteAverage > 0
              ? m.voteAverage.toStringAsFixed(1)
              : null,
          onTap: () => _openMovie(m),
        ))
            .toList(),
      );
    } else if (loading) {
      body = const _SectionLoading();
    } else if (error.isNotEmpty) {
      body = _InlineError(message: error, onRetry: bc.fetchTrending);
    } else {
      body = const SizedBox.shrink();
    }

    return _Section(
      title: 'Trending minggu ini',
      onSeeAll: _seeAllTrending,
      child: body,
    );
  }

  // ---------- Rekomendasi personal ----------

  Widget _buildRecommendations(BerandaController bc) {
    final s = bc.seed.value;
    if (s == null) return const SizedBox.shrink();

    final loading = bc.isRecsLoading.value;
    final error = bc.recsError.value;
    final list = bc.visibleRecs;

    if (list.isEmpty && !loading && error.isEmpty) {
      return const SizedBox.shrink();
    }

    final Widget body;
    if (list.isNotEmpty) {
      body = _PosterRow(
        items: list
            .map((m) => _PosterItem(
          posterUrl: m.posterUrl,
          title: m.title,
          badge: m.voteAverage > 0
              ? m.voteAverage.toStringAsFixed(1)
              : null,
          onTap: () => _openMovie(m),
        ))
            .toList(),
      );
    } else if (loading) {
      body = const _SectionLoading();
    } else {
      body = _InlineError(message: error, onRetry: bc.retryRecommendations);
    }

    return _Section(title: 'Karena kamu suka ${s.title}', child: body);
  }
}

// =====================================================================
// Widget pendukung
// =====================================================================

class _Section extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  final Widget child;

  const _Section({required this.title, this.onSeeAll, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              if (onSeeAll != null)
                TextButton(onPressed: onSeeAll, child: const Text('Semua')),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;

  const _StatTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _EmptyDiaryCard extends StatelessWidget {
  final VoidCallback onExplore;

  const _EmptyDiaryCard({required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Icon(Icons.menu_book_outlined,
                size: 40, color: AppColors.textMuted),
            const SizedBox(height: 12),
            const Text(
              'Belum ada review.\nTulis review pertamamu dan ringkasannya akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onExplore,
              child: const Text('Jelajahi film'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InlineError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Coba Lagi')),
        ],
      ),
    );
  }
}

class _SectionLoading extends StatelessWidget {
  const _SectionLoading();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 120,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _PosterItem {
  final String? posterUrl;
  final String title;
  final String? badge;
  final VoidCallback onTap;

  const _PosterItem({
    required this.posterUrl,
    required this.title,
    this.badge,
    required this.onTap,
  });
}

class _PosterRow extends StatelessWidget {
  final List<_PosterItem> items;

  const _PosterRow({required this.items});

  @override
  Widget build(BuildContext context) {
    // Tinggi mengikuti ukuran font sistem agar tidak overflow.
    final height = 178 + MediaQuery.textScalerOf(context).scale(13) * 3.2 + 4;
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (context, i) => const SizedBox(width: 12),
        itemBuilder: (context, i) => _PosterTile(item: items[i]),
      ),
    );
  }
}

class _PosterTile extends StatelessWidget {
  final _PosterItem item;

  const _PosterTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: item.onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 170,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PosterImage(url: item.posterUrl, radius: 16),
                  if (item.badge != null)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded,
                                size: 12, color: AppColors.accent),
                            const SizedBox(width: 2),
                            Text(
                              item.badge!,
                              style: const TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}