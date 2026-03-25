import 'package:equatable/equatable.dart';

class MonthlyReportModel extends Equatable {
  final String mois;
  final num totalCA;
  final num totalVentes;
  final List<dynamic> moyensPaiement;
  final List<dynamic> topMedicaments;

  const MonthlyReportModel({
    required this.mois,
    required this.totalCA,
    required this.totalVentes,
    this.moyensPaiement = const [],
    this.topMedicaments = const [],
  });

  factory MonthlyReportModel.fromJson(Map<String, dynamic> json) {
    // Backend returns { year, month, totalCA, totalVentes, topProducts, salesByDay }
    final month = json['month'] ?? json['mois'];
    final year = json['year'];
    final moisStr = (year != null && month != null)
        ? '$month/$year'
        : (month?.toString() ?? '');
    return MonthlyReportModel(
      mois: moisStr,
      totalCA: json['totalCA'] as num? ?? 0,
      totalVentes: json['totalVentes'] as num? ?? 0,
      moyensPaiement: json['moyensPaiement'] as List? ?? [],
      // Backend uses 'topProducts', not 'topMedicaments'
      topMedicaments: (json['topProducts'] ?? json['topMedicaments']) as List? ?? [],
    );
  }

  @override
  List<Object?> get props => [mois, totalCA, totalVentes, moyensPaiement, topMedicaments];
}

class StockReportModel extends Equatable {
  final String date;
  final int totalMedicaments;
  final int medicamentsEnRupture;
  final int lotsExpires;
  final num valeurStock;

  const StockReportModel({
    required this.date,
    required this.totalMedicaments,
    required this.medicamentsEnRupture,
    required this.lotsExpires,
    required this.valeurStock,
  });

  factory StockReportModel.fromJson(Map<String, dynamic> json) {
    // Backend returns { medicines: [{nom,disponible,expire,stockBas,...}], expiringIn30Days: [...] }
    final medicines = json['medicines'] as List? ?? [];
    final expiringIn30Days = json['expiringIn30Days'] as List? ?? [];

    final totalMeds = medicines.length;
    final enRupture = medicines.where((m) => (m['disponible'] as num? ?? 0) == 0).length;
    final lotsExpires = expiringIn30Days.length;
    // valeurStock not directly available in this endpoint — use disponible * 0 as placeholder
    final valeur = medicines.fold<num>(0, (sum, m) {
      final dispo = m['disponible'] as num? ?? 0;
      final prix = m['prixVente'] as num? ?? 0;
      return sum + (dispo * prix);
    });

    return StockReportModel(
      date: json['date']?.toString() ?? DateTime.now().toIso8601String().split('T')[0],
      totalMedicaments: totalMeds,
      medicamentsEnRupture: enRupture,
      lotsExpires: lotsExpires,
      valeurStock: valeur,
    );
  }

  @override
  List<Object?> get props => [date, totalMedicaments, medicamentsEnRupture, lotsExpires, valeurStock];
}
