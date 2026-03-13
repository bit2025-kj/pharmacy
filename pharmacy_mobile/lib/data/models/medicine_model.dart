class Medicine {
  final String id;
  final String nom;
  final String? dci;
  final String forme;
  final String? dosage;
  final String? categorie;
  final num prixVente;
  final num? prixAchat;
  final num seuilAlerte;
  final String? unite;
  final String? codeBarres;
  final int quantiteTotale; // computed field from backend virtual depending on route

  Medicine({
    required this.id,
    required this.nom,
    this.dci,
    required this.forme,
    this.dosage,
    this.categorie,
    required this.prixVente,
    this.prixAchat,
    required this.seuilAlerte,
    this.unite,
    this.codeBarres,
    this.quantiteTotale = 0,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['_id'] ?? '',
      nom: json['nom'] ?? '',
      dci: json['dci'],
      forme: json['forme'] ?? 'autre',
      dosage: json['dosage'],
      categorie: json['categorie'],
      prixVente: json['prixVente'] ?? 0,
      prixAchat: json['prixAchat'],
      seuilAlerte: json['seuilAlerte'] ?? 10,
      unite: json['unite'],
      codeBarres: json['codeBarres'],
      quantiteTotale: json['quantiteTotale'] ?? json['stockTotal'] ?? 0,
    );
  }
}
