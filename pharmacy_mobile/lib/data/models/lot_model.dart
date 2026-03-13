class Lot {
  final String id;
  final String medicineId;
  final String? nomMedicament;
  final String numeroLot;
  final num quantite;
  final DateTime dateExpiration;
  final DateTime? dateEntree;
  final String? fournisseur;
  final bool actif;

  Lot({
    required this.id,
    required this.medicineId,
    this.nomMedicament,
    required this.numeroLot,
    required this.quantite,
    required this.dateExpiration,
    this.dateEntree,
    this.fournisseur,
    required this.actif,
  });

  factory Lot.fromJson(Map<String, dynamic> json) {
    String medId = '';
    String? medName;
    
    if (json['medicineId'] is Map) {
      medId = json['medicineId']['_id'] ?? '';
      medName = json['medicineId']['nom'];
    } else {
      medId = json['medicineId']?.toString() ?? '';
    }

    return Lot(
      id: json['_id'] ?? '',
      medicineId: medId,
      nomMedicament: medName,
      numeroLot: json['numeroLot'] ?? '',
      quantite: json['quantite'] ?? 0,
      dateExpiration: DateTime.parse(json['dateExpiration']),
      dateEntree: json['dateEntree'] != null ? DateTime.parse(json['dateEntree']) : null,
      fournisseur: json['fournisseur'],
      actif: json['actif'] ?? true,
    );
  }
}
