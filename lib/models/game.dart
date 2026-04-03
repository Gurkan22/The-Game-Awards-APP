class Game {
  final int? id;
  final int userId;
  final String name;
  final String description;
  final String releaseDate;
  final String? imageUrl;
  final List<int> genreIds;

  Game({
    this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.releaseDate,
    this.imageUrl,
    this.genreIds = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'name': name,
    'description': description,
    'release_date': releaseDate,
    'image_url': imageUrl,
  };

  factory Game.fromJson(Map<String, dynamic> json) => Game(
    id: json['id'] as int?,
    userId: json['user_id'] as int,
    name: json['name'] as String,
    description: json['description'] as String,
    releaseDate: json['release_date'] as String,
    imageUrl: json['image_url'] as String?,
    genreIds: json['genre_ids'] != null
        ? List<int>.from(json['genre_ids'] as List)
        : [],
  );

  Game copyWith({
    int? id,
    int? userId,
    String? name,
    String? description,
    String? releaseDate,
    String? imageUrl,
    List<int>? genreIds,
  }) => Game(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    description: description ?? this.description,
    releaseDate: releaseDate ?? this.releaseDate,
    imageUrl: imageUrl ?? this.imageUrl,
    genreIds: genreIds ?? this.genreIds,
  );
}
