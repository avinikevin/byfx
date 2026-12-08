import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../i18n/textes.dart';
import '../services/api.dart';
import '../services/preferences.dart';
import '../widgets/loading_dots.dart';
import 'login_screen.dart';
import 'password_screen.dart';

/// Paramètres : profil, langue, thème, notifications, espace professionnel et compte.
class ParametresScreen extends StatefulWidget {
  const ParametresScreen({super.key});

  @override
  State<ParametresScreen> createState() => _ParametresScreenState();
}

class _ParametresScreenState extends State<ParametresScreen> with LangueSensible<ParametresScreen> {
  late Future<Map<String, dynamic>> _moi = Api.instance.me();

  void _recharger() => setState(() => _moi = Api.instance.me());

  void _erreur(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _changerPhoto() async {
    final fichier = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1024, imageQuality: 85);
    if (fichier == null) return;
    try {
      final Uint8List octets = await fichier.readAsBytes();
      await Api.instance.changerPhoto(octets, fichier.name);
      _recharger();
    } on ApiException catch (e) {
      _erreur(e.message);
    }
  }

  Future<void> _deconnecter() async {
    await Api.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  String _libelleRole(String role) {
    if (role == 'DIRECTEUR') return Textes.t('vousEtesDirecteur');
    if (role == 'VICE') return Textes.t('viceDirecteur');
    return Textes.t('coequipier');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(Textes.t('parametres'))),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _moi,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: LoadingDots());
          }
          if (snap.hasError) {
            return Center(child: Text(Textes.t('chargementErreur')));
          }
          final moi = snap.data!;
          final url = moi['photo_profil_url'] as String?;
          final departements = moi['memberships'] as List;
          return ListView(
            children: [
              ListTile(
                leading: CircleAvatar(
                  radius: 26,
                  backgroundImage: url == null ? null : NetworkImage(url),
                  child: url == null ? const Icon(Icons.person) : null,
                ),
                title: Text('${moi['first_name'] ?? ''} ${moi['last_name'] ?? ''}'.trim().isEmpty
                    ? moi['username'] as String
                    : '${moi['first_name']} ${moi['last_name']}'),
                subtitle: Text('@${moi['username']}'),
              ),
              _Section(Textes.t('sectionProfil')),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(Textes.t('changerPhoto')),
                onTap: _changerPhoto,
              ),
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(Textes.t('changerMdp')),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const PasswordScreen()))
                    .then((_) => _recharger()),
              ),
              _Section(Textes.t('sectionPreferences')),
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(Textes.t('langue')),
                trailing: ValueListenableBuilder<String>(
                  valueListenable: Preferences.langue,
                  builder: (_, code, __) => SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'fr', label: Text('FR')),
                      ButtonSegment(value: 'en', label: Text('EN')),
                    ],
                    selected: {code},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => Preferences.definirLangue(s.first),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode_outlined),
                title: Text(Textes.t('theme')),
                trailing: ValueListenableBuilder<ThemeMode>(
                  valueListenable: Preferences.theme,
                  builder: (_, mode, __) => SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(value: ThemeMode.system, label: Text(Textes.t('themeAuto'))),
                      ButtonSegment(value: ThemeMode.light, label: Text(Textes.t('themeClair'))),
                      ButtonSegment(value: ThemeMode.dark, label: Text(Textes.t('themeSombre'))),
                    ],
                    selected: {mode},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => Preferences.definirTheme(s.first),
                  ),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: Preferences.notifications,
                builder: (_, actif, __) => SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: Text(Textes.t('notifications')),
                  subtitle: Text(Textes.t('notificationsInfo')),
                  value: actif,
                  onChanged: (v) => Preferences.definirNotifications(v),
                ),
              ),
              _Section(Textes.t('sectionProfessionnel')),
              if (departements.isEmpty)
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(Textes.t('aucunDepartement')),
                )
              else
                for (final m in departements)
                  ListTile(
                    leading: const Icon(Icons.apartment_outlined),
                    title: Text(m['departement'] as String),
                    subtitle: Text(_libelleRole(m['role'] as String)),
                  ),
              _Section(Textes.t('sectionAide')),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(Textes.t('aPropos')),
                subtitle: Text(Textes.t('versionTexte')),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'BYFX',
                  applicationVersion: '1.0.0',
                  applicationLegalese: '© BYFX Groupe',
                ),
              ),
              _Section(Textes.t('sectionCompte')),
              ListTile(
                leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
                title: Text(Textes.t('deconnexion'),
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
                onTap: _deconnecter,
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String titre;
  const _Section(this.titre);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(titre,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
    );
  }
}
