import 'package:equatable/equatable.dart';

class LotModel extends Equatable {
  final String id;
  final String medicineId;
  final String numeroLot;
  final int quantite;
  final String? dateExpiration;
  final String? dateEntree;
  final String? fournisseur;
  final bool actif;
  final bool retraitAutomatique;

  const LotModel({
    required this.id,
    required this.medicineId,
    required this.numeroLot,
    required this.quantite,
    this.dateExpiration,
    this.dateEntree,
    this.fournisseur,
    required this.actif,
    required this.retraitAutomatique,
  });

  bool get isExpired {
    if (dateExpiration == null) return false;
    try {
      final expirationDate = DateTime.parse(dateExpiration!);
      return expirationDate.isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  factory LotModel.fromJson(Map<String, dynamic> json) {
    return LotModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      medicineId: json['medicineId']?.toString() ?? '',
      numeroLot: json['numeroLot']?.toString() ?? '',
      quantite: (json['quantite'] != null) ? (json['quantite'] as num).toInt() : 0,
      dateExpiration: json['dateExpiration']?.toString(),
      dateEntree: json['dateEntree']?.toString(),
      fournisseur: json['fournisseur']?.toString(),
      actif: json['actif'] as bool? ?? true,
      retraitAutomatique: json['retraitAutomatique'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'medicineId': medicineId,
        'numeroLot': numeroLot,
        'quantite': quantite,
        'dateExpiration': dateExpiration,
        'fournisseur': fournisseur,
      };

  @override
  List<Object?> get props => [
        id,
        medicineId,
        numeroLot,
        quantite,
        dateExpiration,
        actif,
      ];
}
