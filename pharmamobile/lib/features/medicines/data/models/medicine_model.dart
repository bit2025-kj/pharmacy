import 'package:equatable/equatable.dart';

class MedicineModel extends Equatable {
  final String id;
  final String nom;
  final String? dci;
  final String forme;
  final String? dosage;
  final String? categorie;
  final double prixVente;
  final double prixAchat;
  final int seuilAlerte;
  final int stockTotal;
  final bool? actif;

  const MedicineModel({
    required this.id,
    required this.nom,
    this.dci,
    required this.forme,
    this.dosage,
    this.categorie,
    required this.prixVente,
    required this.prixAchat,
    required this.seuilAlerte,
    required this.stockTotal,
    this.actif,
  });

  bool get isLowStock => stockTotal <= seuilAlerte;
  bool get isOutOfStock => stockTotal == 0;

  factory MedicineModel.fromJson(Map<String, dynamic> json) {
    // Backend sends `quantiteTotale` when withStock=true (medicine list)
    // and `quantiteTotale` on single medicine detail. Fallback to `stockTotal`.
    final stockQty = (json['quantiteTotale'] ?? json['stockTotal'] ?? 0) as num;
    return MedicineModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      nom: json['nom']?.toString() ?? '',
      dci: json['dci']?.toString(),
      forme: json['forme']?.toString() ?? '',
      dosage: json['dosage']?.toString(),
      categorie: json['categorie']?.toString(),
      prixVente: (json['prixVente'] != null) ? (json['prixVente'] as num).toDouble() : 0.0,
      prixAchat: (json['prixAchat'] != null) ? (json['prixAchat'] as num).toDouble() : 0.0,
      seuilAlerte: (json['seuilAlerte'] != null) ? (json['seuilAlerte'] as num).toInt() : 0,
      stockTotal: stockQty.toInt(),
      actif: json['actif'] as bool?,
    );
  }

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'dci': dci,
        'forme': forme,
        'dosage': dosage,
        'categorie': categorie,
        'prixVente': prixVente,
        'prixAchat': prixAchat,
        'seuilAlerte': seuilAlerte,
      };

  MedicineModel copyWith({
    String? id,
    String? nom,
    String? dci,
    String? forme,
    String? dosage,
    String? categorie,
    double? prixVente,
    double? prixAchat,
    int? seuilAlerte,
    int? stockTotal,
    bool? actif,
  }) {
    return MedicineModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      dci: dci ?? this.dci,
      forme: forme ?? this.forme,
      dosage: dosage ?? this.dosage,
      categorie: categorie ?? this.categorie,
      prixVente: prixVente ?? this.prixVente,
      prixAchat: prixAchat ?? this.prixAchat,
      seuilAlerte: seuilAlerte ?? this.seuilAlerte,
      stockTotal: stockTotal ?? this.stockTotal,
      actif: actif ?? this.actif,
    );
  }

  @override
  List<Object?> get props =>
      [id, nom, dci, forme, dosage, categorie, prixVente, prixAchat, seuilAlerte, stockTotal, actif];
}
