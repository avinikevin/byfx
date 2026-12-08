import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../config.dart';
import '../services/api.dart';
import 'form_dialog.dart';
import '../widgets/loading_dots.dart';

/// Discussion instantanée d'un département, réservée à ses membres.
class ChatView extends StatefulWidget {
  final int departementId;
  final bool estMembre;

  const ChatView({super.key, required this.departementId, required this.estMembre});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final List<Map<String, dynamic>> _messages = [];
  final _saisie = TextEditingController();
  final _defilement = ScrollController();
  WebSocketChannel? _canal;
  StreamSubscription<dynamic>? _abonnement;
  bool _chargement = true;
  bool _pret = false;
  bool _ecriture = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    if (widget.estMembre) {
      _demarrer();
    } else {
      _chargement = false;
    }
  }

  @override
  void dispose() {
    _abonnement?.cancel();
    _canal?.sink.close();
    _saisie.dispose();
    _defilement.dispose();
    super.dispose();
  }

  Future<void> _demarrer() async {
    try {
      final conversations = await Api.instance.list('/api/chat/conversations/');
      int? conversationId;
      for (final c in conversations) {
        if (c['departement_id'] == widget.departementId) {
          conversationId = c['id'] as int;
          break;
        }
      }
      if (conversationId == null) throw ApiException('Discussion introuvable.');

      final historique = await Api.instance
          .get('/api/chat/conversations/$conversationId/messages/') as List<dynamic>;
      final token = await Api.instance.accessToken();

      _canal = WebSocketChannel.connect(Uri.parse('$wsBase/ws/chat/$conversationId/'));
      // Le jeton part dans le premier message, jamais dans l'URL.
      _canal!.sink.add(jsonEncode({'type': 'auth', 'token': token}));
      _abonnement = _canal!.stream.listen(
        _surReception,
        onError: (_) => _echec('Connexion perdue.'),
        onDone: () => _echec('Discussion fermée.'),
      );

      if (!mounted) return;
      setState(() {
        _messages.addAll(historique.cast<Map<String, dynamic>>());
        _chargement = false;
      });
      _defilerEnBas();
    } catch (e) {
      _echec(e is ApiException ? e.message : 'Discussion indisponible.');
    }
  }

  void _surReception(dynamic brut) {
    final data = jsonDecode(brut as String) as Map<String, dynamic>;
    if (!mounted) return;
    switch (data['type']) {
      case 'ready':
        setState(() {
          _pret = true;
          _ecriture = data['ecriture'] == true;
        });
        break;
      case 'message':
        setState(() => _messages.add(data['message'] as Map<String, dynamic>));
        _defilerEnBas();
        break;
      case 'error':
        afficherMessage(context, data['detail'].toString());
        break;
    }
  }

  void _echec(String message) {
    if (!mounted) return;
    setState(() {
      _erreur = message;
      _chargement = false;
      _pret = false;
    });
  }

  void _envoyer() {
    final texte = _saisie.text.trim();
    if (texte.isEmpty || _canal == null) return;
    _canal!.sink.add(jsonEncode({'type': 'message', 'contenu': texte}));
    _saisie.clear();
  }

  void _defilerEnBas() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_defilement.hasClients) {
        _defilement.jumpTo(_defilement.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.estMembre) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('La discussion est réservée aux membres du département.',
              textAlign: TextAlign.center),
        ),
      );
    }
    if (_chargement) return const Center(child: LoadingDots());
    if (_erreur != null) return Center(child: Text(_erreur!));

    return Column(
      children: [
        if (!_pret)
          const LinearProgressIndicator(),
        Expanded(
          child: ListView.builder(
            controller: _defilement,
            padding: const EdgeInsets.all(12),
            itemCount: _messages.length,
            itemBuilder: (context, i) {
              final m = _messages[i];
              return Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m['auteur'].toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text(m['contenu'].toString()),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: _ecriture
                ? Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _saisie,
                        maxLength: 2000,
                        decoration: const InputDecoration(
                            hintText: 'Écrire un message', counterText: ''),
                        onSubmitted: (_) => _envoyer(),
                      ),
                    ),
                    IconButton(icon: const Icon(Icons.send), onPressed: _envoyer),
                  ])
                : const Text('Lecture seule', textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }
}
