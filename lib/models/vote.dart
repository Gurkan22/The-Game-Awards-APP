class Vote {
  final int? id;
  final int userId;
  final int categoryId;
  final int voteGameId;

  Vote({
    this.id,
    required this.userId,
    required this.categoryId,
    required this.voteGameId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'category_id': categoryId,
    'vote_game_id': voteGameId,
  };

  factory Vote.fromJson(Map<String, dynamic> json) => Vote(
    id: json['id'] as int?,
    userId: json['user_id'] as int,
    categoryId: json['category_id'] as int,
    voteGameId: json['vote_game_id'] as int,
  );

  Vote copyWith({
    int? id,
    int? userId,
    int? categoryId,
    int? voteGameId,
  }) => Vote(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    categoryId: categoryId ?? this.categoryId,
    voteGameId: voteGameId ?? this.voteGameId,
  );
}
