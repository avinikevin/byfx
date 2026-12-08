import 'package:flutter/widgets.dart';

import '../services/preferences.dart';

/// Traductions de l'application. Pour ajouter une langue, ajouter une entrée dans chaque clé.
class Textes {
  Textes._();

  static String t(String cle) {
    final langue = Preferences.langue.value;
    return _fr_en[langue]?[cle] ?? _fr_en['fr']![cle] ?? cle;
  }

  static const Map<String, Map<String, String>> _fr_en = {
    'fr': {
      // Général
      'reseau': 'Connexion impossible. Vérifiez votre réseau.',
      'reessayer': 'Réessayer',
      'annuler': 'Annuler',
      'valider': 'Valider',
      'champObligatoire': 'Champ obligatoire',
      // Connexion et inscription
      'connexion': 'Connexion',
      'creerCompte': 'Créer un compte',
      'identifiant': 'Identifiant',
      'motDePasse': 'Mot de passe (10 caractères min.)',
      'motDePasseCourt': 'Au moins 10 caractères',
      'prenom': 'Prénom',
      'nom': 'Nom',
      'telephone': 'Téléphone',
      'sInscrire': "S'inscrire",
      'seConnecter': 'Se connecter',
      'dejaCompte': 'Déjà un compte ? Se connecter',
      'pasDeCompte': "Pas de compte ? S'inscrire",
      'ajouterPhoto': 'Ajouter une photo de profil *',
      'changerPhoto': 'Changer la photo',
      'photoRequise': 'Ajoutez une photo de profil pour créer votre compte.',
      // Accueil
      'departements': 'Nos départements',
      'espaceSuper': 'Espace super administrateur',
      'mdpProvisoire': 'Changez votre mot de passe provisoire',
      'deconnexion': 'Se déconnecter',
      'parametres': 'Paramètres',
      'vousEtesDirecteur': 'Vous êtes directeur',
      'viceDirecteur': 'Vice-directeur',
      'coequipier': 'Coéquipier',
      // Présentation
      'passer': 'Passer',
      'suivant': 'Suivant',
      'commencer': 'Commencer',
      'bienvenueTitre': 'Bienvenue sur BYFX',
      'bienvenueTexte': 'Le groupe BYFX réunit ses départements, ses experts et ses services dans une seule application.',
      'deptTitre': 'Des départements clairs',
      'deptTexte': "Chaque département a son icône, son directeur, son vice-directeur et ses services.",
      'equipeTitre': 'Une équipe identifiée',
      'equipeTexte': "Retrouvez la spécialité et le contact de chaque coéquipier, directement dans l'application.",
      'boutiqueTitre': 'Une boutique intégrée',
      'boutiqueTexte': 'Achetez et vendez les articles des départements. Une commission de 5 % est prélevée sur chaque vente.',
      'discussionTitre': 'Discutez en direct',
      'discussionTexte': "Chaque département dispose d'une discussion instantanée, réservée à ses membres.",
      // Paramètres
      'sectionProfil': 'Profil',
      'changerMdp': 'Changer le mot de passe',
      'sectionPreferences': 'Préférences',
      'langue': 'Langue',
      'theme': 'Thème',
      'themeAuto': 'Auto',
      'themeClair': 'Clair',
      'themeSombre': 'Sombre',
      'notifications': 'Notifications',
      'notificationsInfo': 'Les notifications push arriveront dans une prochaine version.',
      'sectionProfessionnel': 'Espace professionnel',
      'mesDepartements': 'Mes départements',
      'aucunDepartement': "Vous n'êtes membre d'aucun département.",
      'sectionAide': 'Aide',
      'aPropos': 'À propos de BYFX',
      'sectionCompte': 'Compte',
      'versionTexte': 'Version 1.0.0',
      'chargementErreur': 'Impossible de charger les paramètres.',
    },
    'en': {
      'reseau': 'Unable to connect. Check your network.',
      'reessayer': 'Retry',
      'annuler': 'Cancel',
      'valider': 'Confirm',
      'champObligatoire': 'Required field',
      'connexion': 'Sign in',
      'creerCompte': 'Create an account',
      'identifiant': 'Username',
      'motDePasse': 'Password (10 characters min.)',
      'motDePasseCourt': 'At least 10 characters',
      'prenom': 'First name',
      'nom': 'Last name',
      'telephone': 'Phone',
      'sInscrire': 'Sign up',
      'seConnecter': 'Sign in',
      'dejaCompte': 'Already have an account? Sign in',
      'pasDeCompte': "No account? Sign up",
      'ajouterPhoto': 'Add a profile photo *',
      'changerPhoto': 'Change photo',
      'photoRequise': 'Add a profile photo to create your account.',
      'departements': 'Our departments',
      'espaceSuper': 'Super administrator area',
      'mdpProvisoire': 'Change your temporary password',
      'deconnexion': 'Sign out',
      'parametres': 'Settings',
      'vousEtesDirecteur': 'You are the director',
      'viceDirecteur': 'Vice-director',
      'coequipier': 'Team member',
      'passer': 'Skip',
      'suivant': 'Next',
      'commencer': 'Get started',
      'bienvenueTitre': 'Welcome to BYFX',
      'bienvenueTexte': 'The BYFX group brings its departments, experts and services together in one application.',
      'deptTitre': 'Clear departments',
      'deptTexte': 'Each department has its icon, its director, its vice-director and its services.',
      'equipeTitre': 'An identified team',
      'equipeTexte': 'Find the specialty and contact of each team member, right in the app.',
      'boutiqueTitre': 'An integrated shop',
      'boutiqueTexte': 'Buy and sell department items. A 5% commission is charged on each sale.',
      'discussionTitre': 'Chat in real time',
      'discussionTexte': 'Each department has an instant chat, reserved for its members.',
      'sectionProfil': 'Profile',
      'changerMdp': 'Change password',
      'sectionPreferences': 'Preferences',
      'langue': 'Language',
      'theme': 'Theme',
      'themeAuto': 'Auto',
      'themeClair': 'Light',
      'themeSombre': 'Dark',
      'notifications': 'Notifications',
      'notificationsInfo': 'Push notifications will arrive in a future version.',
      'sectionProfessionnel': 'Professional area',
      'mesDepartements': 'My departments',
      'aucunDepartement': 'You are not a member of any department.',
      'sectionAide': 'Help',
      'aPropos': 'About BYFX',
      'sectionCompte': 'Account',
      'versionTexte': 'Version 1.0.0',
      'chargementErreur': 'Unable to load settings.',
    },
  };
}

/// Mixin : reconstruit l'écran à chaque changement de langue.
mixin LangueSensible<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    Preferences.langue.addListener(_surChangementLangue);
  }

  @override
  void dispose() {
    Preferences.langue.removeListener(_surChangementLangue);
    super.dispose();
  }

  void _surChangementLangue() {
    if (mounted) setState(() {});
  }
}
