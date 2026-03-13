class User {
  final String id;
  final String nom;
  final String email;
  final String role;
  final bool actif;
  final DateTime? lastLogin;

  User({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    required this.actif,
    this.lastLogin,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'] ?? '',
      nom: json['nom'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      actif: json['actif'] ?? true,
      lastLogin: json['lastLogin'] != null ? DateTime.parse(json['lastLogin']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'nom': nom,
      'email': email,
      'role': role,
      'actif': actif,
      'lastLogin': lastLogin?.toIso8601String(),
    };
  }
}
