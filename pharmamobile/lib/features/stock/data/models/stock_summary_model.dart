import 'package:equatable/equatable.dart';
import 'lot_model.dart';

class StockSummaryModel extends Equatable {
  final String medicineId;
  final String nom;
  final String forme;
  final String? dosage;
  final String? categorie;
  final int stockTotal;
  final double prixVente;
  final int seuilAlerte;
  final List<LotModel> lots;

  const StockSummaryModel({
    required this.medicineId,
    required this.nom,
    required this.forme,
    this.dosage,
    this.categorie,
    required this.stockTotal,
    required this.prixVente,
    required this.seuilAlerte,
    required this.lots,
  });

  bool get isLowStock => stockTotal <= seuilAlerte;
  bool get isOutOfStock => stockTotal == 0;

  factory StockSummaryModel.fromJson(Map<String, dynamic> json) {
    // Backend uses `quantiteTotale` in summary, fallback to `stockTotal` for other endpoints
    final stockQty = (json['quantiteTotale'] ?? json['stockTotal'] ?? 0) as num;
    return StockSummaryModel(
      medicineId: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      nom: json['nom']?.toString() ?? '',
      forme: json['forme']?.toString() ?? '',
      dosage: json['dosage']?.toString(),
      categorie: json['categorie']?.toString(),
      stockTotal: stockQty.toInt(),
      prixVente: (json['prixVente'] != null) ? (json['prixVente'] as num).toDouble() : 0.0,
      seuilAlerte: (json['seuilAlerte'] != null) ? (json['seuilAlerte'] as num).toInt() : 0,
      lots: (json['lots'] as List?)
              ?.map((e) => LotModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [
        medicineId,
        nom,
        stockTotal,
        prixVente,
        seuilAlerte,
        lots,
      ];
}
