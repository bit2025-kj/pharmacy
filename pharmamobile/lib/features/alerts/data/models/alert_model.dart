import 'package:equatable/equatable.dart';

class AlertModel extends Equatable {
  final String id;
  final String type;
  final String? message;
  final String medicineId;
  final String? medicineNom;
  final dynamic valeur;
  final bool lu;
  final String? createdAt;

  const AlertModel({
    required this.id,
    required this.type,
    this.message,
    required this.medicineId,
    this.medicineNom,
    this.valeur,
    required this.lu,
    this.createdAt,
  });

  bool get isStockBas => type == 'stock_bas';
  bool get isExpiration => type == 'expiration';

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    final medicine = json['medicineRef'];
    return AlertModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      message: json['message']?.toString(),
      medicineId: medicine is Map ? (medicine['_id']?.toString() ?? '') : (medicine?.toString() ?? ''),
      medicineNom: medicine is Map ? medicine['nom']?.toString() : null,
      valeur: json['valeur'],
      lu: json['lu'] as bool? ?? false,
      createdAt: json['createdAt']?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, type, message, medicineId, valeur, lu, createdAt];
}
