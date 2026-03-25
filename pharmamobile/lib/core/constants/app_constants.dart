class AppConstants {
  // M6: Use --dart-define=API_BASE_URL=https://... to override per environment
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://backend-pharma-7g0f.onrender.com/api',
  );
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userRoleKey = 'user_role';
  static const String userIdKey = 'user_id';

  // Roles
  static const String roleAdmin = 'admin';
  static const String rolePharmacien = 'pharmacien';
  static const String roleCaissier = 'caissier';

  // Payment methods
  static const List<Map<String, String>> paymentModes = [
    {'value': 'especes', 'label': 'Espèces'},
    {'value': 'mobile_money', 'label': 'Mobile Money'},
    {'value': 'carte', 'label': 'Carte bancaire'},
  ];

  // Dosage forms
  // Must match backend Medicine.forme enum exactly
  static const List<String> medicineFormes = [
    'comprimé',
    'gélule',
    'sirop',
    'injectable',
    'pommade',
    'suppositoire',
    'sachet',
    'gouttes',
    'autre',
  ];
}
