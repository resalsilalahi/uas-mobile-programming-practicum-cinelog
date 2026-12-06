import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/review_controller.dart';
import '../core/app_theme.dart';
import '../core/format.dart';
import '../models/review.dart';
import 'review_form_page.dart';
import 'widgets/movie_poster.dart';
import 'widgets/state_views.dart';

class DiaryPage extends StatelessWidget {
  const DiaryPage({super.key});

  void _edit(Review r) => Get.to(() => ReviewFormPage(
    movieId: r.movieId,
    title: r.title,
    posterPath: r.posterPath,
    existing: r,
  ));

  Future<void> _confirmDelete(ReviewController c, Review r) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus review?'),
        content: Text(
          'Review untuk "${r.title}" akan dihapus permanen.',
          style: const TextStyle(color: AppColors.textMuted, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus',
                style: TextStyle(
                    color: AppColors.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (ok == true && r.id != null) {
      await c.deleteReview(r.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ReviewController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diary Saya'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: _SortPill(c: c)),
          ),
        ],
      ),
      body: Obx(() {
        if (c.isLoading.value && c.reviews.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (c.errorMessage.value.isNotEmpty && c.reviews.isEmpty) {
          return MessageView(
            icon: Icons.wifi_off_rounded,
            message: c.errorMessage.value,
            actionLabel: 'Coba Lagi',
            onAction: c.fetchReviews,
          );
        }

        final list = c.sortedReviews;
        return RefreshIndicator(
          onRefresh: c.fetchReviews,
          child: list.isEmpty
              ? ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(
                height: 420,
                child: MessageView(
                  icon: Icons.menu_book_outlined,
                  message:
                  'Belum ada review.\nJelajahi film dan tulis review pertamamu!',
                ),
              ),
            ],
          )
              : ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: list.length,
            separatorBuilder: (context, i) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final r = list[i];
              return _ReviewCard(
                review: r,
                onEdit: () => _edit(r),
                onDelete: () => _confirmDelete(c, r),
              );
            },
          ),
        );
      }),
    );
  }
}

class _SortPill extends StatelessWidget {
  final ReviewController c;

  const _SortPill({required this.c});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final newest = c.sortMode.value == ReviewSort.newest;
      return PopupMenuButton<ReviewSort>(
        color: AppColors.surface,
        onSelected: c.setSort,
        itemBuilder: (context) => const [
          PopupMenuItem(value: ReviewSort.newest, child: Text('Terbaru')),
          PopupMenuItem(
              value: ReviewSort.rating, child: Text('Rating tertinggi')),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(newest ? 'Terbaru' : 'Rating',
                  style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 4),
              const Icon(Icons.expand_more,
                  size: 18, color: AppColors.textMuted),
            ],
          ),
        ),
      );
    });
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ReviewCard({
    required this.review,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 72,
                height: 104,
                child: PosterImage(url: review.posterUrl, radius: 10),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 18, color: AppColors.accent),
                        const SizedBox(width: 4),
                        Text(formatRating(review.rating),
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(width: 12),
                        Text(formatDateShort(review.watchedDate),
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      review.review,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.textMuted, height: 1.4),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _TextAction('Edit', AppColors.accent, onEdit),
                        const SizedBox(width: 20),
                        _TextAction('Hapus', AppColors.error, onDelete),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextAction extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _TextAction(this.label, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }
}