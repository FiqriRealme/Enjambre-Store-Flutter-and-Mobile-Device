class GameModel {
  final int id;
  final String title;
  final String genre;
  final String image;
  final int price;
  final String description;
  final List<String> gameplayScreenshots;
  final int metacritic;
  final int openCritic;
  final int steamPositive;
  final int steamReviews;
  final String ageRating;
  final String violence;
  final String developer;
  final String publisher;
  final String releaseDate;

  const GameModel({
    required this.id,
    required this.title,
    required this.genre,
    required this.image,
    required this.price,
    required this.description,
    required this.gameplayScreenshots,
    required this.metacritic,
    required this.openCritic,
    required this.steamPositive,
    required this.steamReviews,
    required this.ageRating,
    required this.violence,
    required this.developer,
    required this.publisher,
    required this.releaseDate,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    final screenshotsRaw = json['gameplayScreenshots'];
    final screenshots = screenshotsRaw is List
        ? screenshotsRaw.map((e) => e.toString()).toList()
        : <String>[];

    return GameModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? 'Untitled Game').toString(),
      genre: (json['genre'] ?? 'Unknown').toString(),
      image: (json['image'] ?? '').toString(),
      price: (json['price'] as num?)?.toInt() ?? 0,
      description: (json['description'] ?? '').toString(),
      gameplayScreenshots: screenshots,
      metacritic: (json['metacritic'] as num?)?.toInt() ?? 0,
      openCritic: (json['openCritic'] as num?)?.toInt() ?? 0,
      steamPositive: (json['steamPositive'] as num?)?.toInt() ?? 0,
      steamReviews: (json['steamReviews'] as num?)?.toInt() ?? 0,
      ageRating: (json['ageRating'] ?? '16+').toString(),
      violence: (json['violence'] ?? 'Strong Violence').toString(),
      developer: (json['developer'] ?? 'Unknown').toString(),
      publisher: (json['publisher'] ?? 'Unknown').toString(),
      releaseDate: (json['releaseDate'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'genre': genre,
      'image': image,
      'price': price,
      'description': description,
      'gameplayScreenshots': gameplayScreenshots,
      'metacritic': metacritic,
      'openCritic': openCritic,
      'steamPositive': steamPositive,
      'steamReviews': steamReviews,
      'ageRating': ageRating,
      'violence': violence,
      'developer': developer,
      'publisher': publisher,
      'releaseDate': releaseDate,
    };
  }
}
