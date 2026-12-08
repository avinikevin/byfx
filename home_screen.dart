import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../i18n/textes.dart';
import '../services/api.dart';
import '../widgets/loading_dots.dart';
import 'admin_screen.dart';
import 'department_screen.dart';
import 'parametres_screen.dart';
import 'password_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with LangueSensible<HomeScreen> {
  late Future<_Accueil> _chargement = _charger();

  Future<_Accueil> _charger() async {
    final moi = await Api.instance.me();
    final departements = await Api.instance.list('/api/departements/');
    return _Accueil(moi, departements);
  }

  void _recharger() => setState(() => _chargement = _charger());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BYFX'),
        actions: [
          FutureBuilder<_Accueil>(
            future: _chargement,
            builder: (context, snap) {
              final url = snap.data?.moi['photo_profil_url'] as String?;
              return IconButton(
                tooltip: Textes.t('parametres'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const ParametresScreen())),
                icon: CircleAvatar(
                  radius: 16,
                  backgroundImage: url == null ? null : NetworkImage(url),
                  child: url == null ? const Icon(Icons.settings, size: 18) : null,
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<_Accueil>(
        future: _chargement,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: LoadingDots());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(snapshot.error.toString(), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: _recharger, child: Text(Textes.t('reessayer'))),
                ]),
              ),
            );
          }
          final accueil = snapshot.data!;
          final moi = accueil.moi;
          final roles = {
            for (final m in (moi['memberships'] as List)) m['departement_id']: m['role'] as String
          };
          return RefreshIndicator(
            onRefresh: () async => _recharger(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (moi['doit_changer_mdp'] == true)
                  Card(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: ListTile(
                      leading: const Icon(Icons.lock_reset),
                      title: Text(Textes.t('mdpProvisoire')),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const PasswordScreen())),
                    ),
                  ),
                if (moi['role'] == 'SUPERADMIN')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FilledButton.icon(
                      icon: const Icon(Icons.admin_panel_settings),
                      label: Text(Textes.t('espaceSuper')),
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AdminScreen())),
                    ),
                  ),
                Text(Textes.t('departements'), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    for (final d in accueil.departements)
                      _CarteDepartement(
                        departement: d as Map<String, dynamic>,
                        role: roles[d['id']],
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => DepartmentScreen(
                            departementId: d['id'] as int,
                            nom: d['nom'] as String,
                            role: roles[d['id']],
                          ),
                        )),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Accueil {
  final Map<String, dynamic> moi;
  final List<dynamic> departements;
  _Accueil(this.moi, this.departements);
}

class _CarteDepartement extends StatelessWidget {
  final Map<String, dynamic> departement;
  final String? role;
  final VoidCallback onTap;

  const _CarteDepartement({required this.departement, required this.role, required this.onTap});

  String get _libelleRole {
    if (role == 'DIRECTEUR') return Textes.t('vousEtesDirecteur');
    if (role == 'VICE') return Textes.t('viceDirecteur');
    return Textes.t('coequipier');
  }

  @override
  Widget build(BuildContext context) {
    final icone = departement['icone_url'] as String?;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 56,
                child: icone == null
                    ? const Icon(Icons.business, size: 48)
                    : Image.network(icone, height: 56,
                        errorBuilder: (_, __, ___) => const Icon(Icons.business, size: 48)),
              ),
              const SizedBox(height: 8),
              Text(departement['nom'] as String, textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              if (role != null)
                Text(_libelleRole, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
