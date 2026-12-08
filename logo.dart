import 'package:flutter/material.dart';

/// Logo BYFX. Remplacer assets/images/logo.png par le vrai logo.
class ByfxLogo extends StatelessWidget {
  final double taille;
  const ByfxLogo({super.key, this.taille = 96});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: taille,
      errorBuilder: (_, __, ___) => Icon(Icons.apartment, size: taille),
    );
  }
}
