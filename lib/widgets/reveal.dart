import 'package:flutter/material.dart';

/// Apparition d'un élément : fondu + glissement, piloté par une **timeline
/// partagée** plutôt que par un minuteur propre à chaque widget — c'est ce qui
/// rend l'enchaînement coordonné plutôt que désordonné.
class Reveal extends StatelessWidget {
  const Reveal({
    super.key,
    required this.animation,
    required this.child,
    this.order = 0,
    this.total = 6,
    this.offset = const Offset(0, 26),
  });

  /// Timeline commune, de 0 à 1.
  final Animation<double> animation;

  /// Rang de l'élément dans l'enchaînement.
  final int order;

  /// Nombre d'éléments de l'enchaînement, qui fixe le pas entre deux entrées.
  final int total;

  /// Déplacement de départ, en pixels.
  final Offset offset;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Les fenêtres se chevauchent : chaque élément démarre avant que le
    // précédent ait fini, sinon l'ensemble paraît haché.
    final step = 1 / (total + 2);
    final start = (order * step).clamp(0.0, 1.0);
    final end = (start + step * 3).clamp(0.0, 1.0);

    final curved = CurvedAnimation(
      parent: animation,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: curved,
      builder: (context, child) => Opacity(
        opacity: curved.value,
        child: Transform.translate(
          offset: Offset(
            offset.dx * (1 - curved.value),
            offset.dy * (1 - curved.value),
          ),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
