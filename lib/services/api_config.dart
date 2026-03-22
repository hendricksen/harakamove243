class ApiConfig {
  // À adapter selon ton environnement (émulateur, téléphone, LAN)
  // Sur émulateur Android : 10.0.2.2 pointe vers la machine hôte
  // Sur téléphone physique : mets l’IP LAN de ton PC
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );
}
