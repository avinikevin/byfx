import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Préférences de l'utilisateur, chargées au démarrage et mémorisées sur l'appareil.
class Preferences {
  Preferences._();

  static const _storage = FlutterSecureStorage();

  static final ValueNotifier<String> langue = ValueNotifier<String>('fr');
  static final ValueNotifier<ThemeMode> theme = ValueNotifier<ThemeMode>(ThemeMode.system);
  static final ValueNotifier<bool> notifications = ValueNotifier<bool>(true);

  static Future<void> charger() async {
    langue.value = await _storage.read(key: 'pref_langue') ?? 'fr';
    final t = await _storage.read(key: 'pref_theme');
    theme.value = switch (t) {
      'clair' => ThemeMode.light,
      'sombre' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    notifications.value = (await _storage.read(key: 'pref_notifications')) != 'non';
  }

  static Future<void> definirLangue(String code) async {
    langue.value = code;
    await _storage.write(key: 'pref_langue', value: code);
  }

  static Future<void> definirTheme(ThemeMode mode) async {
    theme.value = mode;
    final valeur = switch (mode) {
      ThemeMode.light => 'clair',
      ThemeMode.dark => 'sombre',
      ThemeMode.system => 'systeme',
    };
    await _storage.write(key: 'pref_theme', value: valeur);
  }

  static Future<void> definirNotifications(bool actif) async {
    notifications.value = actif;
    await _storage.write(key: 'pref_notifications', value: actif ? 'oui' : 'non');
  }
}
