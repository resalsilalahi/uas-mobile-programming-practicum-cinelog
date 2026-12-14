import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/movie_controller.dart';
import '../core/app_theme.dart';
import '../models/movie.dart';
import 'movie_detail_page.dart';
import 'widgets/movie_poster.dart';
import 'widgets/state_views.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final MovieController c = Get.find<MovieController>();
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Infinite scroll: muat halaman berikutnya saat mendekati dasar daftar.
  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 400) {
      c.fetchMovies(loadMore: true);
    }
  }

  void _showAbout() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Tentang CineLog'),
        content: const Text(
          'CineLog adalah katalog film dan jurnal tontonan pribadi.\n\n'
              'This product uses the TMDB API but is not endorsed or certified by TMDB.',
          style: TextStyle(color: AppColors.textMuted, height: 1.5),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jelajah'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: AppColors.textMuted),
            tooltip: 'Tentang aplikasi',
            onPressed: _showAbout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              onChanged: c.searchMovies,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Cari judul film',
                contentPadding:
                EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: Obx(() {
              final selected = c.selectedGenre.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _GenreChip(
                    label: 'Semua',
                    selected: selected == 0,
                    onTap: () => c.filterByGenre(0),
                  ),
                  _GenreChip(
                    label: 'Trending',
                    selected: selected == MovieController.trendingId,
                    onTap: () => c.filterByGenre(MovieController.trendingId),
                  ),
                  ...c.genres.map((g) => _GenreChip(
                    label: g.displayName,
                    selected: selected == g.id,
                    onTap: () => c.filterByGenre(g.id),
                  )),
                ],
              );
            }),
          ),
          const SizedBox(height: 12),
          Expanded(child: Obx(() => _buildBody())),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (c.isLoading.value && c.movies.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (c.errorMessage.value.isNotEmpty && c.movies.isEmpty) {
      return MessageView(
        icon: Icons.wifi_off_rounded,
        message: c.errorMessage.value,
        actionLabel: 'Coba Lagi',
        onAction: c.retry,
      );
    }
    if (c.movies.isEmpty) {
      return const MessageView(
        icon: Icons.search_off_rounded,
        message: 'Film tidak ditemukan',
      );
    }

    return CustomScrollView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: 0.52,
            ),
            itemCount: c.movies.length,
            itemBuilder: (context, i) {
              final movie = c.movies[i];
              return _MovieCard(
                movie: movie,
                onTap: () => Get.to(() => MovieDetailPage(movie: movie)),
              );
            },
          ),
        ),
        if (c.isLoadingMore.value)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}

class _GenreChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _GenreChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: selected ? AppColors.accent : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: selected ? Colors.black : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback onTap;

  const _MovieCard({required this.movie, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                PosterImage(url: movie.posterUrl, radius: 16),
                if (movie.voteAverage > 0)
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
                            movie.voteAverage.toStringAsFixed(1),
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
            movie.title,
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
    );
  }
}