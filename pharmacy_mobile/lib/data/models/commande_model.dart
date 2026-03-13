class CommandeItem {
  final String medicineId;
  final String? nomMedicament;
  final String? forme;
  final num quantite;
  final num prixUnitaire;

  CommandeItem({
    required this.medicineId,
    this.nomMedicament,
    this.forme,
    required this.quantite,
    required this.prixUnitaire,
  });

  factory CommandeItem.fromJson(Map<String, dynamic> json) {
    String medId = '';
    String? medName = json['nomMedicament'];
    
    if (json['medicineId'] is Map) {
      medId = json['medicineId']['_id'] ?? '';
      medName = json['medicineId']['nom'] ?? medName;
    } else {
      medId = json['medicineId']?.toString() ?? '';
    }

    return CommandeItem(
      medicineId: medId,
      nomMedicament: medName,
      forme: json['forme'],
      quantite: json['quantite'] ?? 0,
      prixUnitaire: json['prixUnitaire'] ?? 0,
    );
  }
}

class Commande {
  final String id;
  final String reference;
  final List<CommandeItem> items;
  final num total;
  final String statut;
  final String? patientNom;
  final String? notes;
  final String? pharmacienName;
  final DateTime? createdAt;

  Commande({
    required this.id,
    required this.reference,
    required this.items,
    required this.total,
    required this.statut,
    this.patientNom,
    this.notes,
    this.pharmacienName,
    this.createdAt,
  });

  factory Commande.fromJson(Map<String, dynamic> json) {
    return Commande(
      id: json['_id'] ?? '',
      reference: json['reference'] ?? '',
      total: json['total'] ?? 0,
      statut: json['statut'] ?? 'brouillon',
      patientNom: json['patientNom'],
      notes: json['notes'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      pharmacienName: json['pharmacienRef'] is Map ? json['pharmacienRef']['nom'] : null,
      items: (json['items'] as List?)?.map((i) => CommandeItem.fromJson(i)).toList() ?? [],
    );
  }
}
