import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String nom;
  final String email;
  final String role;
  final bool actif;
  final String? lastLogin;

  const UserModel({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    required this.actif,
    this.lastLogin,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      nom: json['nom']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      actif: json['actif'] as bool? ?? true,
      lastLogin: json['lastLogin']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'email': email,
        'role': role,
        'actif': actif,
      };

  UserModel copyWith({
    String? id,
    String? nom,
    String? email,
    String? role,
    bool? actif,
    String? lastLogin,
  }) {
    return UserModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      role: role ?? this.role,
      actif: actif ?? this.actif,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  @override
  List<Object?> get props => [id, nom, email, role, actif, lastLogin];
}
