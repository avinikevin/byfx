import 'package:flutter/material.dart';

import '../services/api.dart';

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key});

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  final _ancien = TextEditingController();
  final _nouveau = TextEditingController();
  bool _occupe = false;

  @override
  void dispose() {
    _ancien.dispose();
    _nouveau.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    setState(() => _occupe = true);
    try {
      await Api.instance.changePassword(_ancien.text, _nouveau.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mot de passe modifié.')));
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mot de passe')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          TextField(
            controller: _ancien,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Mot de passe actuel'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nouveau,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Nouveau mot de passe (10 caractères min.)'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _occupe ? null : _enregistrer,
            child: const Text('Enregistrer'),
          ),
        ]),
      ),
    );
  }
}
