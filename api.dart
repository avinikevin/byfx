import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Client HTTP unique. Les jetons sont stockés chiffrés sur l'appareil
/// (Keystore Android / Keychain iOS). Les photos sont envoyées en octets,
/// ce qui fonctionne sur Android comme sur le web (PWA).
class Api {
  Api._();
  static final Api instance = Api._();

  static const _storage = FlutterSecureStorage();
  static const _kAccess = 'access';
  static const _kRefresh = 'refresh';
  static const _kOnboarding = 'onboarding_vu';

  Future<bool> get isLoggedIn async => (await _storage.read(key: _kAccess)) != null;

  Future<bool> onboardingVu() async => (await _storage.read(key: _kOnboarding)) == '1';

  Future<void> marquerOnboardingVu() => _storage.write(key: _kOnboarding, value: '1');

  Future<String?> accessToken() => _storage.read(key: _kAccess);

  Future<void> login(String username, String password) async {
    final data = await _send('POST', '/api/auth/connexion/',
        body: {'username': username, 'password': password}, auth: false) as Map<String, dynamic>;
    await _storage.write(key: _kAccess, value: data['access'] as String);
    await _storage.write(key: _kRefresh, value: data['refresh'] as String);
  }

  /// Création de compte avec photo de profil (multipart).
  Future<void> inscrire(Map<String, String> champs, List<int> photo, String nomPhoto) =>
      _multipart('POST', '/api/auth/inscription/',
          champs: champs, octets: photo, nomFichier: nomPhoto, auth: false);

  /// Remplace la photo de profil de l'utilisateur connecté. Retourne l'URL de la nouvelle photo.
  Future<String?> changerPhoto(List<int> photo, String nomPhoto) async {
    final data = await _multipart('PATCH', '/api/auth/profil/photo/',
        champs: const {}, octets: photo, nomFichier: nomPhoto) as Map<String, dynamic>;
    return data['photo_profil_url'] as String?;
  }

  Future<void> logout() async {
    final refresh = await _storage.read(key: _kRefresh);
    if (refresh != null) {
      try {
        await _send('POST', '/api/auth/deconnexion/', body: {'refresh': refresh}, auth: false);
      } catch (_) {
        // Même si le serveur est injoignable, la session locale est effacée.
      }
    }
    await _effacerJetons();
  }

  Future<void> changePassword(String ancien, String nouveau) =>
      _send('POST', '/api/auth/mot-de-passe/', body: {'ancien': ancien, 'nouveau': nouveau});

  Future<Map<String, dynamic>> me() async =>
      await _send('GET', '/api/auth/moi/') as Map<String, dynamic>;

  /// Retourne la liste, qu'elle soit paginée (clé "results") ou non.
  Future<List<dynamic>> list(String path) async {
    final data = await _send('GET', path);
    if (data is Map && data['results'] is List) return data['results'] as List<dynamic>;
    return data as List<dynamic>;
  }

  Future<dynamic> get(String path) => _send('GET', path);

  Future<dynamic> post(String path, Object body) => _send('POST', path, body: body);

  Future<dynamic> _send(String method, String path,
      {Object? body, bool auth = true, bool peutRafraichir = true}) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (auth) {
      final token = await _storage.read(key: _kAccess);
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }

    final requete = http.Request(method, Uri.parse('$apiBase$path'))..headers.addAll(headers);
    if (body != null) requete.body = jsonEncode(body);

    final reponse = await http.Response.fromStream(
        await requete.send().timeout(const Duration(seconds: 20)));

    if (reponse.statusCode == 401 && auth && peutRafraichir && await _rafraichir()) {
      return _send(method, path, body: body, auth: auth, peutRafraichir: false);
    }
    if (reponse.statusCode == 204) return null;
    return _lire(reponse);
  }

  Future<dynamic> _multipart(String method, String path, {
    required Map<String, String> champs,
    required List<int> octets,
    required String nomFichier,
    bool auth = true,
    bool peutRafraichir = true,
  }) async {
    final requete = http.MultipartRequest(method, Uri.parse('$apiBase$path'))
      ..headers['Accept'] = 'application/json'
      ..fields.addAll(champs)
      ..files.add(http.MultipartFile.fromBytes('photo_profil', octets, filename: nomFichier));
    if (auth) {
      final token = await _storage.read(key: _kAccess);
      if (token != null) requete.headers['Authorization'] = 'Bearer $token';
    }
    final reponse = await http.Response.fromStream(
        await requete.send().timeout(const Duration(seconds: 60)));

    if (reponse.statusCode == 401 && auth && peutRafraichir && await _rafraichir()) {
      return _multipart(method, path, champs: champs, octets: octets,
          nomFichier: nomFichier, auth: auth, peutRafraichir: false);
    }
    return _lire(reponse);
  }

  dynamic _lire(http.Response reponse) {
    final data = reponse.bodyBytes.isEmpty ? null : jsonDecode(utf8.decode(reponse.bodyBytes));
    if (reponse.statusCode >= 400) {
      throw ApiException(_messageErreur(data, reponse.statusCode));
    }
    return data;
  }

  Future<bool> _rafraichir() async {
    final refresh = await _storage.read(key: _kRefresh);
    if (refresh == null) return false;
    final reponse = await http.post(
      Uri.parse('$apiBase/api/auth/rafraichir/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refresh': refresh}),
    );
    if (reponse.statusCode != 200) {
      await _effacerJetons();
      return false;
    }
    final data = jsonDecode(reponse.body) as Map<String, dynamic>;
    await _storage.write(key: _kAccess, value: data['access'] as String);
    if (data['refresh'] != null) {
      await _storage.write(key: _kRefresh, value: data['refresh'] as String);
    }
    return true;
  }

  Future<void> _effacerJetons() async {
    await _storage.delete(key: _kAccess);
    await _storage.delete(key: _kRefresh);
  }

  String _messageErreur(dynamic data, int code) {
    if (data is Map && data['detail'] != null) return data['detail'].toString();
    if (data is Map && data.isNotEmpty) {
      final valeur = data.values.first;
      if (valeur is List && valeur.isNotEmpty) return valeur.first.toString();
      return valeur.toString();
    }
    if (code == 403) return 'Action non autorisée.';
    if (code == 429) return 'Trop de tentatives, patientez un moment.';
    return 'Erreur serveur ($code).';
  }
}
