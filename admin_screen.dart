import 'package:flutter/material.dart';

import '../services/api.dart';
import 'form_dialog.dart';
import '../widgets/loading_dots.dart';

/// Espace super administrateur : pilotage, départements, directeurs et suivi des comptes.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Super administration'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Pilotage'),
            Tab(text: 'Départements'),
            Tab(text: 'Utilisateurs'),
          ]),
        ),
        body: const TabBarView(children: [
          _PilotageTab(),
          _DepartementsTab(),
          _UtilisateursTab(),
        ]),
      ),
    );
  }
}

class _PilotageTab extends StatelessWidget {
  const _PilotageTab();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: Future.wait([
        Api.instance.get('/api/superadmin/stats/'),
        Api.instance.get('/api/superadmin/journal/'),
      ]),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: LoadingDots());
        }
        if (snap.hasError) return Center(child: Text(snap.error.toString()));
        final stats = snap.data![0] as Map<String, dynamic>;
        final journal = snap.data![1] as List<dynamic>;
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2.2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                _Indicateur('Utilisateurs', stats['utilisateurs']),
                _Indicateur('Départements', stats['departements']),
                _Indicateur('Coéquipiers', stats['coequipiers']),
                _Indicateur('Commandes', stats['commandes']),
                _Indicateur('Chiffre d\'affaires', '${stats['chiffre_affaires']} FCFA'),
                _Indicateur('Commissions BYFX', '${stats['commissions']} FCFA'),
              ],
            ),
            const SizedBox(height: 16),
            Text('Journal récent', style: Theme.of(context).textTheme.titleMedium),
            for (final j in journal.take(30))
              ListTile(
                dense: true,
                title: Text('${j['action']} ${j['cible']}'),
                subtitle: Text('${j['created_at']} · ${j['ip'] ?? ''}'),
              ),
          ],
        );
      },
    );
  }
}

class _Indicateur extends StatelessWidget {
  final String libelle;
  final Object? valeur;
  const _Indicateur(this.libelle, this.valeur);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('$valeur', style: Theme.of(context).textTheme.titleLarge),
          Text(libelle, style: Theme.of(context).textTheme.bodySmall),
        ]),
      ),
    );
  }
}

class _DepartementsTab extends StatefulWidget {
  const _DepartementsTab();

  @override
  State<_DepartementsTab> createState() => _DepartementsTabState();
}

class _DepartementsTabState extends State<_DepartementsTab> {
  late Future<List<dynamic>> _future = Api.instance.list('/api/departements/');

  void _rafraichir() => setState(() => _future = Api.instance.list('/api/departements/'));

  Future<void> _creerDepartement() async {
    final v = await saisir(context, 'Nouveau département', const [
      Champ('nom', 'Nom'),
      Champ('description', 'Description', obligatoire: false),
    ]);
    if (v == null) return;
    final slug = v['nom']!.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
    try {
      await Api.instance.post('/api/superadmin/departements/', {
        'nom': v['nom'], 'slug': slug, 'description': v['description'],
      });
      _rafraichir();
    } on ApiException catch (e) {
      if (mounted) afficherMessage(context, e.message);
    }
  }

  Future<void> _creerDirecteur(int departementId) async {
    final v = await saisir(context, 'Nouveau directeur', const [
      Champ('username', 'Identifiant'),
      Champ('password', 'Mot de passe provisoire (10 car. min.)', secret: true),
      Champ('first_name', 'Prénom'),
      Champ('last_name', 'Nom'),
      Champ('telephone', 'Téléphone'),
      Champ('specialite', 'Spécialité', obligatoire: false),
      Champ('contact', 'Contact', obligatoire: false),
    ]);
    if (v == null) return;
    try {
      await Api.instance.post('/api/superadmin/departements/$departementId/directeur/', {
        'utilisateur': {
          'username': v['username'], 'password': v['password'],
          'first_name': v['first_name'], 'last_name': v['last_name'], 'telephone': v['telephone'],
        },
        'specialite': v['specialite'],
        'contact': v['contact'],
      });
      if (mounted) afficherMessage(context, 'Directeur créé. Il devra changer son mot de passe.');
    } on ApiException catch (e) {
      if (mounted) afficherMessage(context, e.message);
    }
  }

  Future<void> _voirActivite(int departementId) async {
    try {
      final a = await Api.instance.get('/api/superadmin/departements/$departementId/activite/')
          as Map<String, dynamic>;
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(a['departement'] as String),
          content: SingleChildScrollView(
            child: Text([
              'Chefs : ${(a['chefs'] as List).map((c) => '${c['username']} (${c['role']})').join(', ')}',
              'Coéquipiers : ${a['coequipiers']}',
              'Services : ${a['services']}',
              'Articles : ${a['produits']}',
              'Commandes : ${a['commandes']}',
              'Chiffre d\'affaires : ${a['chiffre_affaires']} FCFA',
              'Commissions : ${a['commissions']} FCFA',
              'Messages : ${a['messages']}',
            ].join('\n')),
          ),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) afficherMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: LoadingDots());
          }
          if (snap.hasError) return Center(child: Text(snap.error.toString()));
          final departements = snap.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: departements.length,
            itemBuilder: (_, i) {
              final d = departements[i] as Map<String, dynamic>;
              final id = d['id'] as int;
              return Card(
                child: ListTile(
                  title: Text(d['nom'] as String),
                  subtitle: const Text('Appuyer pour voir l\'activité'),
                  onTap: () => _voirActivite(id),
                  trailing: IconButton(
                    tooltip: 'Créer un directeur',
                    icon: const Icon(Icons.person_add_alt_1),
                    onPressed: () => _creerDirecteur(id),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nouveau département',
        onPressed: _creerDepartement,
        child: const Icon(Icons.add_business),
      ),
    );
  }
}

class _UtilisateursTab extends StatefulWidget {
  const _UtilisateursTab();

  @override
  State<_UtilisateursTab> createState() => _UtilisateursTabState();
}

class _UtilisateursTabState extends State<_UtilisateursTab> {
  final _recherche = TextEditingController();
  late Future<List<dynamic>> _future = _charger('');

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  Future<List<dynamic>> _charger(String q) =>
      Api.instance.list('/api/superadmin/utilisateurs/?q=${Uri.encodeQueryComponent(q)}');

  Future<void> _voirCompte(int id) async {
    try {
      final a = await Api.instance.get('/api/superadmin/utilisateurs/$id/activite/') as Map<String, dynamic>;
      if (!mounted) return;
      final u = a['utilisateur'] as Map<String, dynamic>;
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(u['username'] as String),
          content: SingleChildScrollView(
            child: Text([
              'Rôle global : ${u['role']}',
              'Téléphone : ${u['telephone']}',
              'Départements : ${(a['departements'] as List).map((d) => '${d['departement']} (${d['role']})').join(', ')}',
              'Achats : ${(a['achats'] as List).length}',
              'Ventes : ${(a['ventes'] as List).length}',
              'Messages récents : ${(a['messages'] as List).length}',
              '',
              'Dernières actions :',
              for (final j in (a['journal'] as List).take(10)) '• ${j['action']} ${j['cible']}',
            ].join('\n')),
          ),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) afficherMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          controller: _recherche,
          decoration: InputDecoration(
            labelText: 'Rechercher un identifiant',
            suffixIcon: IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => setState(() => _future = _charger(_recherche.text.trim())),
            ),
          ),
          onSubmitted: (v) => setState(() => _future = _charger(v.trim())),
        ),
      ),
      Expanded(
        child: FutureBuilder<List<dynamic>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: LoadingDots());
            }
            if (snap.hasError) return Center(child: Text(snap.error.toString()));
            final utilisateurs = snap.data!;
            return ListView.builder(
              itemCount: utilisateurs.length,
              itemBuilder: (_, i) {
                final u = utilisateurs[i] as Map<String, dynamic>;
                return ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(u['username'] as String),
                  subtitle: Text('${u['role']} · inscrit le ${u['date_joined'].toString().substring(0, 10)}'),
                  onTap: () => _voirCompte(u['id'] as int),
                );
              },
            );
          },
        ),
      ),
    ]);
  }
}
