import 'package:flutter/material.dart';

/// Champ d'un formulaire de saisie.
class Champ {
  final String cle;
  final String libelle;
  final bool obligatoire;
  final bool secret;
  final TextInputType? clavier;

  const Champ(this.cle, this.libelle,
      {this.obligatoire = true, this.secret = false, this.clavier});
}

/// Affiche un formulaire et renvoie les valeurs saisies, ou null si annulé.
Future<Map<String, String>?> saisir(BuildContext context, String titre, List<Champ> champs) {
  return showDialog<Map<String, String>>(
    context: context,
    builder: (_) => _FormulaireDialogue(titre: titre, champs: champs),
  );
}

void afficherMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class _FormulaireDialogue extends StatefulWidget {
  final String titre;
  final List<Champ> champs;
  const _FormulaireDialogue({required this.titre, required this.champs});

  @override
  State<_FormulaireDialogue> createState() => _FormulaireDialogueState();
}

class _FormulaireDialogueState extends State<_FormulaireDialogue> {
  final _cle = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controleurs = {
    for (final c in widget.champs) c.cle: TextEditingController(),
  };

  @override
  void dispose() {
    for (final c in _controleurs.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titre),
      content: SingleChildScrollView(
        child: Form(
          key: _cle,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final c in widget.champs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TextFormField(
                    controller: _controleurs[c.cle],
                    obscureText: c.secret,
                    keyboardType: c.clavier,
                    decoration: InputDecoration(labelText: c.libelle),
                    validator: c.obligatoire
                        ? (v) => (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(
          onPressed: () {
            if (!_cle.currentState!.validate()) return;
            final valeurs = <String, String>{};
            for (final c in widget.champs) {
              final texte = _controleurs[c.cle]!.text;
              valeurs[c.cle] = c.secret ? texte : texte.trim();
            }
            Navigator.pop(context, valeurs);
          },
          child: const Text('Valider'),
        ),
      ],
    );
  }
}
