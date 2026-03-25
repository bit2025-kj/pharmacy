import 'package:equatable/equatable.dart';

class ActivityUserModel extends Equatable {
  final String id;
  final String nom;
  final String email;
  final String role;

  const ActivityUserModel({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
  });

  factory ActivityUserModel.fromJson(Map<String, dynamic> json) {
    return ActivityUserModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      nom: json['nom']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
    );
  }

  @override
  List<Object?> get props => [id, nom, email, role];
}

class ActivityModel extends Equatable {
  final String id;
  final ActivityUserModel? utilisateur;
  final String action;
  final String? entite;
  final String? entiteId;
  final Map<String, dynamic>? details;
  final String? ip;
  final String? createdAt;

  const ActivityModel({
    required this.id,
    this.utilisateur,
    required this.action,
    this.entite,
    this.entiteId,
    this.details,
    this.ip,
    this.createdAt,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    ActivityUserModel? user;
    if (json['utilisateurRef'] is Map<String, dynamic>) {
      user = ActivityUserModel.fromJson(json['utilisateurRef']);
    } else if (json['utilisateurRef'] is String) {
      // If it's just an ID
      user = ActivityUserModel(
        id: json['utilisateurRef'].toString(),
        nom: 'Utilisateur inconnu',
        email: '',
        role: '',
      );
    }

    return ActivityModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      utilisateur: user,
      action: json['action']?.toString() ?? '',
      entite: json['entite']?.toString(),
      entiteId: json['entiteId']?.toString(),
      details: json['details'] != null && json['details'] is Map 
          ? Map<String, dynamic>.from(json['details']) 
          : null,
      ip: json['ip']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        utilisateur,
        action,
        entite,
        entiteId,
        details,
        ip,
        createdAt,
      ];
}
