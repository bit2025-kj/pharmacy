import 'package:equatable/equatable.dart';

class SaleItem extends Equatable {
  final String medicineId;
  final String? medicineNom;
  final int quantite;
  final double prixUnitaire;
  final double sousTotal;

  const SaleItem({
    required this.medicineId,
    this.medicineNom,
    required this.quantite,
    required this.prixUnitaire,
    required this.sousTotal,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    final medicine = json['medicineId'];
    return SaleItem(
      medicineId: medicine is Map ? (medicine['_id']?.toString() ?? '') : (medicine?.toString() ?? ''),
      medicineNom: medicine is Map
          ? medicine['nom']?.toString()
          : json['nomMedicament']?.toString(),
      quantite: (json['quantite'] != null) ? (json['quantite'] as num).toInt() : 0,
      prixUnitaire: (json['prixUnitaire'] != null) ? (json['prixUnitaire'] as num).toDouble() : 0.0,
      sousTotal: (json['sousTotal'] != null) ? (json['sousTotal'] as num).toDouble() : 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'medicineId': medicineId,
        'quantite': quantite,
      };

  @override
  List<Object?> get props => [medicineId, quantite, prixUnitaire, sousTotal];
}

class SaleModel extends Equatable {
  final String id;
  final String reference;
  final List<SaleItem> items;
  final double total;
  final String modePaiement;
  final double? montantRecu;
  final double? monnaie;
  final String? caissierRef;
  final String statut;
  final String? createdAt;

  const SaleModel({
    required this.id,
    required this.reference,
    required this.items,
    required this.total,
    required this.modePaiement,
    this.montantRecu,
    this.monnaie,
    this.caissierRef,
    required this.statut,
    this.createdAt,
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    return SaleModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      reference: json['reference']?.toString() ?? '',
      items: (json['items'] as List?)
              ?.map((e) => SaleItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      total: (json['total'] != null) ? (json['total'] as num).toDouble() : 0.0,
      modePaiement: json['modePaiement']?.toString() ?? 'especes',
      montantRecu: (json['montantRecu'] != null) ? (json['montantRecu'] as num).toDouble() : null,
      monnaie: (json['monnaie'] != null) ? (json['monnaie'] as num).toDouble() : null,
      caissierRef: json['caissierRef']?.toString(),
      statut: json['statut']?.toString() ?? 'valide',
      createdAt: json['createdAt']?.toString(),
    );
  }

  @override
  List<Object?> get props =>
      [id, reference, items, total, modePaiement, statut, createdAt];
}
