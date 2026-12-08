import 'package:flutter/material.dart';

import '../services/api.dart';
import 'chat_view.dart';
import 'form_dialog.dart';
import '../widgets/loading_dots.dart';

/// Page d'un département : services, équipe, boutique et discussion.
/// Les actions sont proposées selon le rôle ; le serveur vérifie de toute façon.
class DepartmentScreen extends StatelessWidget {
  final int departementId;
  final String nom;
  final String? role;

  const DepartmentScreen({super.key, required this.departementId, required this.nom, this.role});

  bool get _estDirecteur => role == 'DIRECTEUR';
  bool get _peutGerer => role == 'DIRECTEUR' || role == 'VICE';
  bool get _estMembre => role != null;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(nom),
          bottom: const TabBar(isScrollable: true, tabs: [
            Tab(text: 'Services'),
            Tab(text: 'Équipe'),
            Tab(text: 'Boutique'),
            Tab(text: 'Discussion'),
          ]),
        ),
        body: TabBarView(children: [
          _ServicesTab(departementId: departementId, peutGerer: _peutGerer),
          _EquipeTab(departementId: departementId, estDirecteur: _estDirecteur),
          _BoutiqueTab(departementId: departementId, estMembre: _estMembre),
          ChatView(departementId: departementId, estMembre: _estMembre),
        ]),
      ),
    );
  }
}

class _ServicesTab extends StatefulWidget {
  final int departementId;
  final bool peutGerer;
  const _ServicesTab({required this.departementId, required this.peutGerer});

  @override
  State<_ServicesTab> createState() => _ServicesTabState();
}

class _ServicesTabState extends State<_ServicesTab> {
  late Future<List<dynamic>> _future = _charger();

  Future<List<dynamic>> _charger() =>
      Api.instance.list('/api/departements/${widget.departementId}/services/');

  Future<void> _ajouter() async {
    final v = await saisir(context, 'Nouveau service', const [
      Champ('nom', 'Nom du service'),
      Champ('description', 'Description', obligatoire: false),
    ]);
    if (v == null) return;
    try {
      await Api.instance.post('/api/departements/${widget.departementId}/services/', v);
      setState(() => _future = _charger());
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
          final services = snap.data!;
          if (services.isEmpty) return const Center(child: Text('Aucun service pour le moment.'));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: services.length,
            itemBuilder: (_, i) {
              final s = services[i] as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.design_services),
                  title: Text(s['nom'] as String),
                  subtitle: Text((s['description'] ?? '') as String),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: widget.peutGerer
          ? FloatingActionButton(onPressed: _ajouter, child: const Icon(Icons.add))
          : null,
    );
  }
}

class _EquipeTab extends StatefulWidget {
  final int departementId;
  final bool estDirecteur;
  const _EquipeTab({required this.departementId, required this.estDirecteur});

  @override
  State<_EquipeTab> createState() => _EquipeTabState();
}

class _EquipeTabState extends State<_EquipeTab> {
  late Future<List<dynamic>> _future = _charger();

  Future<List<dynamic>> _charger() =>
      Api.instance.list('/api/departements/${widget.departementId}/membres/');

  Future<void> _ajouter() async {
    final v = await saisir(context, 'Ajouter un coéquipier', const [
      Champ('username', 'Identifiant'),
      Champ('password', 'Mot de passe provisoire (10 car. min.)', secret: true),
      Champ('first_name', 'Prénom'),
      Champ('last_name', 'Nom'),
      Champ('telephone', 'Téléphone'),
      Champ('specialite', 'Spécialité'),
      Champ('contact', 'Contact'),
      Champ('role', 'Rôle : MEMBRE ou VICE'),
    ]);
    if (v == null) return;
    final role = v['role']!.toUpperCase();
    if (role != 'MEMBRE' && role != 'VICE') {
      afficherMessage(context, 'Le rôle doit être MEMBRE ou VICE.');
      return;
    }
    try {
      await Api.instance.post('/api/departements/${widget.departementId}/membres/', {
        'utilisateur': {
          'username': v['username'],
          'password': v['password'],
          'first_name': v['first_name'],
          'last_name': v['last_name'],
          'telephone': v['telephone'],
        },
        'role': role,
        'specialite': v['specialite'],
        'contact': v['contact'],
      });
      setState(() => _future = _charger());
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
          final membres = snap.data!;
          if (membres.isEmpty) return const Center(child: Text('Aucun membre.'));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: membres.length,
            itemBuilder: (_, i) {
              final m = membres[i] as Map<String, dynamic>;
              final titre = m['role'] == 'DIRECTEUR'
                  ? 'Directeur'
                  : m['role'] == 'VICE' ? 'Vice-directeur' : 'Coéquipier';
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(m['nom_complet'] as String),
                  subtitle: Text('$titre · ${m['specialite']}\n${m['contact']}'),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: widget.estDirecteur
          ? FloatingActionButton.extended(
              onPressed: _ajouter,
              icon: const Icon(Icons.person_add),
              label: const Text('Coéquipier'),
            )
          : null,
    );
  }
}

class _BoutiqueTab extends StatefulWidget {
  final int departementId;
  final bool estMembre;
  const _BoutiqueTab({required this.departementId, required this.estMembre});

  @override
  State<_BoutiqueTab> createState() => _BoutiqueTabState();
}

class _BoutiqueTabState extends State<_BoutiqueTab> {
  late Future<List<dynamic>> _future = _charger();

  Future<List<dynamic>> _charger() =>
      Api.instance.list('/api/departements/${widget.departementId}/produits/');

  Future<void> _publier() async {
    final v = await saisir(context, 'Publier un article', const [
      Champ('titre', 'Titre'),
      Champ('prix', 'Prix (FCFA)', clavier: TextInputType.number),
      Champ('stock', 'Quantité disponible', clavier: TextInputType.number),
      Champ('description', 'Description', obligatoire: false),
    ]);
    if (v == null) return;
    try {
      await Api.instance.post('/api/departements/${widget.departementId}/produits/', {
        'titre': v['titre'],
        'prix': int.parse(v['prix']!),
        'stock': int.parse(v['stock']!),
        'description': v['description'],
      });
      setState(() => _future = _charger());
    } on FormatException {
      if (mounted) afficherMessage(context, 'Prix et quantité doivent être des nombres entiers.');
    } on ApiException catch (e) {
      if (mounted) afficherMessage(context, e.message);
    }
  }

  Future<void> _acheter(int produitId) async {
    try {
      final commande = await Api.instance.post('/api/commandes/', {'produit_id': produitId, 'quantite': 1})
          as Map<String, dynamic>;
      if (!mounted) return;
      afficherMessage(context, 'Commande ${commande['id']} enregistrée : ${commande['montant_total']} FCFA.');
      setState(() => _future = _charger());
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
          final produits = snap.data!;
          if (produits.isEmpty) return const Center(child: Text('Aucun article disponible.'));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: produits.length,
            itemBuilder: (_, i) {
              final p = produits[i] as Map<String, dynamic>;
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.shopping_bag),
                  title: Text(p['titre'] as String),
                  subtitle: Text('${p['prix']} FCFA · stock : ${p['stock']} · vendeur : ${p['vendeur']}'),
                  trailing: FilledButton(
                    onPressed: (p['stock'] as int) > 0 ? () => _acheter(p['id'] as int) : null,
                    child: const Text('Acheter'),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: widget.estMembre
          ? FloatingActionButton.extended(
              onPressed: _publier,
              icon: const Icon(Icons.add),
              label: const Text('Publier'),
            )
          : null,
    );
  }
}
