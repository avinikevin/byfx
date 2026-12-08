import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../i18n/textes.dart';
import '../services/api.dart';
import 'home_screen.dart';
import 'logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with LangueSensible<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _prenom = TextEditingController();
  final _nom = TextEditingController();
  final _telephone = TextEditingController();
  bool _inscription = false;
  bool _occupe = false;
  Uint8List? _photo;
  String _nomPhoto = 'photo.jpg';

  @override
  void dispose() {
    for (final c in [_username, _password, _prenom, _nom, _telephone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _choisirPhoto() async {
    final fichier = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (fichier == null) return;
    final octets = await fichier.readAsBytes();
    setState(() {
      _photo = octets;
      _nomPhoto = fichier.name;
    });
  }

  Future<void> _valider() async {
    if (!_formKey.currentState!.validate()) return;
    if (_inscription && _photo == null) {
      _afficher(Textes.t('photoRequise'));
      return;
    }
    setState(() => _occupe = true);
    try {
      if (_inscription) {
        await Api.instance.inscrire({
          'username': _username.text.trim(),
          'password': _password.text,
          'first_name': _prenom.text.trim(),
          'last_name': _nom.text.trim(),
          'telephone': _telephone.text.trim(),
        }, _photo!, _nomPhoto);
      }
      await Api.instance.login(_username.text.trim(), _password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    } on ApiException catch (e) {
      _afficher(e.message);
    } catch (_) {
      _afficher(Textes.t('reseau'));
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  void _afficher(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String? _requis(String? v) => (v == null || v.trim().isEmpty) ? Textes.t('champObligatoire') : null;

  Widget _selecteurPhoto() {
    return Column(children: [
      GestureDetector(
        onTap: _occupe ? null : _choisirPhoto,
        child: CircleAvatar(
          radius: 48,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          backgroundImage: _photo == null ? null : MemoryImage(_photo!),
          child: _photo == null ? const Icon(Icons.add_a_photo_outlined, size: 32) : null,
        ),
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _occupe ? null : _choisirPhoto,
        child: Text(_photo == null ? Textes.t('ajouterPhoto') : Textes.t('changerPhoto')),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ByfxLogo(),
                    const SizedBox(height: 16),
                    Text(_inscription ? Textes.t('creerCompte') : Textes.t('connexion'),
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 16),
                    if (_inscription) ...[
                      _selecteurPhoto(),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _username,
                      decoration: InputDecoration(labelText: Textes.t('identifiant')),
                      validator: _requis,
                      autofillHints: const [AutofillHints.username],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      decoration: InputDecoration(labelText: Textes.t('motDePasse')),
                      validator: (v) => (v == null || v.length < 10) ? Textes.t('motDePasseCourt') : null,
                    ),
                    if (_inscription) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _prenom,
                        decoration: InputDecoration(labelText: Textes.t('prenom')),
                        validator: _requis,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nom,
                        decoration: InputDecoration(labelText: Textes.t('nom')),
                        validator: _requis,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _telephone,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(labelText: Textes.t('telephone')),
                        validator: _requis,
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _occupe ? null : _valider,
                        child: _occupe
                            ? const SizedBox(
                                height: 20, width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : Text(_inscription ? Textes.t('sInscrire') : Textes.t('seConnecter')),
                      ),
                    ),
                    TextButton(
                      onPressed: _occupe
                          ? null
                          : () => setState(() => _inscription = !_inscription),
                      child: Text(_inscription ? Textes.t('dejaCompte') : Textes.t('pasDeCompte')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
