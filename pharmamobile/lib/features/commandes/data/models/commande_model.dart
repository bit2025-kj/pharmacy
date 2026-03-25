import 'package:equatable/equatable.dart';

class CommandeItem extends Equatable {
  final String medicineId;
  final String? medicineNom;
  final int quantite;
  final double? prixUnitaire;

  const CommandeItem({
    required this.medicineId,
    this.medicineNom,
    required this.quantite,
    this.prixUnitaire,
  });

  factory CommandeItem.fromJson(Map<String, dynamic> json) {
    final medicine = json['medicineId'];
    return CommandeItem(
      medicineId: medicine is Map ? (medicine['_id']?.toString() ?? '') : (medicine?.toString() ?? ''),
      medicineNom: medicine is Map
          ? medicine['nom']?.toString()
          : json['nomMedicament']?.toString(),
      quantite: (json['quantite'] != null) ? (json['quantite'] as num).toInt() : 0,
      prixUnitaire: json['prixUnitaire'] != null ? (json['prixUnitaire'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'medicineId': medicineId,
        'quantite': quantite,
        if (prixUnitaire != null) 'prixUnitaire': prixUnitaire,
      };

  @override
  List<Object?> get props => [medicineId, quantite, prixUnitaire];
}

class CommandeModel extends Equatable {
  final String id;
  final String reference;
  final String? pharmacienRef;
  final String? patientNom;
  final List<CommandeItem> items;
  final double total;
  final String statut;
  final String? saleRef;
  final String? createdAt;
  final String? updatedAt;

  const CommandeModel({
    required this.id,
    required this.reference,
    this.pharmacienRef,
    this.patientNom,
    required this.items,
    required this.total,
    required this.statut,
    this.saleRef,
    this.createdAt,
    this.updatedAt,
  });

  bool get isDraft => statut == 'brouillon';
  bool get isSent => statut == 'envoye';
  bool get isPaid => statut == 'encaisse';
  bool get isCancelled => statut == 'annule';

  factory CommandeModel.fromJson(Map<String, dynamic> json) {
    return CommandeModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      reference: json['reference']?.toString() ?? '',
      pharmacienRef: json['pharmacienRef']?.toString(),
      patientNom: json['patientNom']?.toString(),
      items: (json['items'] as List?)
              ?.map((e) => CommandeItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      total: (json['total'] != null) ? (json['total'] as num).toDouble() : 0.0,
      statut: json['statut']?.toString() ?? 'brouillon',
      saleRef: json['saleRef']?.toString(),
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }

  @override
  List<Object?> get props =>
      [id, reference, patientNom, items, total, statut, createdAt];
}
