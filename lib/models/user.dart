class User {
  final int? id;
  final String name;
  final String email;
  final String password;
  final int role;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  bool get isAdmin => role == 0;
  bool get isRegularUser => role == 1;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'password': password,
    'role': role,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int?,
    name: json['name'] as String,
    email: json['email'] as String,
    password: json['password'] as String,
    role: json['role'] as int,
  );

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? password,
    int? role,
  }) => User(
    id: id ?? this.id,
    name: name ?? this.name,
    email: email ?? this.email,
    password: password ?? this.password,
    role: role ?? this.role,
  );
}
