class Genre {
  final int id;
  final String name;

  const Genre({required this.id, required this.name});


  String get displayName {
    switch (id) {
      case 53:
        return 'Thriller'; // TMDB id-ID: "Cerita Seru"
      case 27:
        return 'Horor'; // TMDB id-ID: "Kengerian"
      default:
        return name;
    }
  }

  factory Genre.fromJson(Map<String, dynamic> json) => Genre(
    id: (json['id'] as num).toInt(),
    name: json['name']?.toString() ?? '',
  );
}