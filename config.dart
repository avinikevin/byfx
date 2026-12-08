/// Adresse de l'API, fournie au moment de la compilation :
///   flutter run --dart-define=API_BASE=http://10.0.2.2:8000
/// En production, utiliser une adresse HTTPS.
const String apiBase = String.fromEnvironment('API_BASE', defaultValue: 'http://10.0.2.2:8000');

String get wsBase => apiBase.replaceFirst('http', 'ws');
