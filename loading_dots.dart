import 'dart:math';

import 'package:flutter/material.dart';

/// Indicateur de chargement en trois points qui rebondissent à tour de rôle
/// (même principe que le chargement de Facebook).
class LoadingDots extends StatefulWidget {
  final Color couleur;
  final double taille;

  const LoadingDots({super.key, this.couleur = const Color(0xFFC9A227), this.taille = 12});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _controleur = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controleur,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            // Chaque point démarre avec un léger décalage.
            final phase = (_controleur.value - i * 0.18) % 1.0;
            final saut = phase < 0.4 ? sin(phase / 0.4 * pi) : 0.0;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Transform.translate(
                offset: Offset(0, -saut * widget.taille * 1.1),
                child: Container(
                  width: widget.taille,
                  height: widget.taille,
                  decoration: BoxDecoration(color: widget.couleur, shape: BoxShape.circle),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
