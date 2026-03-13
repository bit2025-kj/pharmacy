class SaleItem {
  final String? medicineId;
  final String? nomMedicament;
  final num quantite;
  final num prixUnitaire;
  final num sousTotal;

  SaleItem({
    this.medicineId,
    this.nomMedicament,
    required this.quantite,
    required this.prixUnitaire,
    required this.sousTotal,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    String? medName = json['nomMedicament'];
    if (json['medicineId'] is Map) {
      medName = json['medicineId']['nom'];
    }
    
    return SaleItem(
      medicineId: json['medicineId'] is Map ? json['medicineId']['_id'] : json['medicineId'],
      nomMedicament: medName,
      quantite: json['quantite'] ?? 0,
      prixUnitaire: json['prixUnitaire'] ?? 0,
      sousTotal: json['sousTotal'] ?? 0,
    );
  }
}

class Sale {
  final String id;
  final String reference;
  final List<SaleItem> items;
  final num total;
  final String modePaiement;
  final String statut;
  final DateTime? createdAt;
  final String? caissierName;
  final String? pharmacienName;

  Sale({
    required this.id,
    required this.reference,
    required this.items,
    required this.total,
    required this.modePaiement,
    required this.statut,
    this.createdAt,
    this.caissierName,
    this.pharmacienName,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: json['_id'] ?? '',
      reference: json['reference'] ?? '',
      total: json['total'] ?? 0,
      modePaiement: json['modePaiement'] ?? 'especes',
      statut: json['statut'] ?? 'valide',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      items: (json['items'] as List?)?.map((i) => SaleItem.fromJson(i)).toList() ?? [],
      caissierName: json['caissierRef'] is Map ? json['caissierRef']['nom'] : null,
      pharmacienName: json['pharmacienRef'] is Map ? json['pharmacienRef']['nom'] : null,
    );
  }
}
