import 'package:flutter/material.dart';

import '../i18n/textes.dart';
import '../services/api.dart';
import 'login_screen.dart';

/// Pages de présentation affichées avant la connexion (une seule fois).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with LangueSensible<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;

  static const _images = [
    'assets/images/onboarding_bienvenue.png',
    'assets/images/onboarding_1.png',
    'assets/images/onboarding_2.png',
    'assets/images/onboarding_3.png',
    'assets/images/onboarding_4.png',
  ];

  static const _cles = [
    ['bienvenueTitre', 'bienvenueTexte'],
    ['deptTitre', 'deptTexte'],
    ['equipeTitre', 'equipeTexte'],
    ['boutiqueTitre', 'boutiqueTexte'],
    ['discussionTitre', 'discussionTexte'],
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _terminer() async {
    await Api.instance.marquerOnboardingVu();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void _suivant() {
    if (_index == _images.length - 1) {
      _terminer();
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dernier = _index == _images.length - 1;
    final couleur = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(onPressed: _terminer, child: Text(Textes.t('passer'))),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _images.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.asset(_images[i], height: 300, width: 300, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 120)),
                      ),
                      const SizedBox(height: 32),
                      Text(Textes.t(_cles[i][0]), textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(Textes.t(_cles[i][1]), textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _images.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? couleur : couleur.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _suivant,
                  child: Text(dernier ? Textes.t('commencer') : Textes.t('suivant')),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
