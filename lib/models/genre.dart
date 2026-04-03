class Genre {
  final int? id;
  final String name;

  Genre({
    this.id,
    required this.name,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };

  factory Genre.fromJson(Map<String, dynamic> json) => Genre(
    id: json['id'] as int?,
    name: json['name'] as String,
  );

  Genre copyWith({
    int? id,
    String? name,
  }) => Genre(
    id: id ?? this.id,
    name: name ?? this.name,
  );
}
