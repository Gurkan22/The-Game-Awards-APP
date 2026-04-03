class Category {
  final int? id;
  final int userId;
  final String title;
  final String? description;
  final String date;

  Category({
    this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.date,
  });

  bool get isActive {
    try {
      final categoryDate = DateTime.parse(date);
      final now = DateTime.now();
      return categoryDate.isAfter(now) || 
             categoryDate.year == now.year && 
             categoryDate.month == now.month && 
             categoryDate.day == now.day;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'title': title,
    'description': description,
    'date': date,
  };

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as int?,
    userId: json['user_id'] as int,
    title: json['title'] as String,
    description: json['description'] as String?,
    date: json['date'] as String,
  );

  Category copyWith({
    int? id,
    int? userId,
    String? title,
    String? description,
    String? date,
  }) => Category(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    description: description ?? this.description,
    date: date ?? this.date,
  );
}
