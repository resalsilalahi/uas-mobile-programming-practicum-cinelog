import 'package:intl/intl.dart';
import '../core/api_config.dart';

class Review {
  final String? id;
  final int movieId;
  final String title;
  final String? posterPath;
  final double rating;
  final String review;
  final DateTime watchedDate;

  const Review({
    this.id,
    required this.movieId,
    required this.title,
    this.posterPath,
    required this.rating,
    required this.review,
    required this.watchedDate,
  });

  String? get posterUrl => ApiConfig.posterUrl(posterPath);

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: json['id']?.toString(),
    movieId: (json['movieId'] as num?)?.toInt() ?? 0,
    title: json['title']?.toString() ?? '',
    posterPath: json['posterPath']?.toString(),
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    review: json['review']?.toString() ?? '',
    watchedDate:
    DateTime.tryParse(json['watchedDate']?.toString() ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );

  Map<String, dynamic> toJson() => {
    'movieId': movieId,
    'title': title,
    'posterPath': posterPath,
    'rating': rating,
    'review': review,
    'watchedDate': DateFormat('yyyy-MM-dd').format(watchedDate),
  };
}