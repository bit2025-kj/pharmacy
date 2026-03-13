class Alert {
  final String id;
  final String type;
  final String medicineId;
  final String? nomMedicament;
  final String? dci;
  final num? seuilAlerte;
  final num? quantiteRestante;
  final num? valeur;
  final String? lotId;
  final String? numeroLot;
  final DateTime? dateExpiration;
  final String? message;
  final bool lu;
  final DateTime? createdAt;

  Alert({
    required this.id,
    required this.type,
    required this.medicineId,
    this.nomMedicament,
    this.dci,
    this.seuilAlerte,
    this.quantiteRestante,
    this.valeur,
    this.lotId,
    this.numeroLot,
    this.dateExpiration,
    this.message,
    required this.lu,
    this.createdAt,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    String medId = '';
    String? medName;
    String? dci;
    num? seuil;

    if (json['medicineRef'] is Map) {
      medId = json['medicineRef']['_id'] ?? '';
      medName = json['medicineRef']['nom'];
      dci = json['medicineRef']['dci'];
      seuil = json['medicineRef']['seuilAlerte'];
    } else {
      medId = json['medicineRef']?.toString() ?? '';
    }

    String? lId;
    String? numLot;
    DateTime? expDate;
    
    if (json['lotRef'] is Map) {
      lId = json['lotRef']['_id'];
      numLot = json['lotRef']['numeroLot'];
      expDate = json['lotRef']['dateExpiration'] != null 
          ? DateTime.parse(json['lotRef']['dateExpiration']) 
          : null;
    } else {
      lId = json['lotRef']?.toString();
    }

    return Alert(
      id: json['_id'] ?? '',
      type: json['type'] ?? '',
      medicineId: medId,
      nomMedicament: medName,
      dci: dci,
      seuilAlerte: seuil,
      valeur: json['valeur'],
      quantiteRestante: json['quantiteTotale'], // some queries enrich this
      lotId: lId,
      numeroLot: numLot,
      dateExpiration: expDate,
      message: json['message'],
      lu: json['lu'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }
}
