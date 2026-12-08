import 'package:flutter/material.dart';

import '../services/api.dart';
import '../widgets/loading_dots.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'logo.dart';
import 'onboarding_screen.dart';

/// Premier écran : logo et trois points qui défilent pendant la vérification de la session.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _dureeMinimale = Duration(milliseconds: 1800);

  @override
  void initState() {
    super.initState();
    _orienter();
  }

  Future<void> _orienter() async {
    final debut = DateTime.now();
    final vu = await Api.instance.onboardingVu();
    final connecte = await Api.instance.isLoggedIn;
    final reste = _dureeMinimale - DateTime.now().difference(debut);
    if (reste > Duration.zero) await Future<void>.delayed(reste);
    if (!mounted) return;

    final cible = !vu
        ? const OnboardingScreen()
        : connecte ? const HomeScreen() : const LoginScreen();
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => cible));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ByfxLogo(taille: 160),
            SizedBox(height: 40),
            LoadingDots(taille: 12),
          ],
        ),
      ),
    );
  }
}
