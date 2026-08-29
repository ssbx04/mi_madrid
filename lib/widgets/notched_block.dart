import 'package:flutter/material.dart';

/// Découpe le coin supérieur droit en biseau — le motif de carte de la
/// maquette. Le biseau se voit parce que le bloc est un aplat de couleur
/// posé sur un fond clair.
class _NotchClipper extends CustomClipper<Path> {
  const _NotchClipper(this.notch);

  final double notch;

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width - notch, 0)
    ..lineTo(size.width, notch)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(covariant _NotchClipper old) => old.notch != notch;
}

/// Aplat de couleur pleine largeur au coin biseauté, brique de base des
/// listes de matchs.
class NotchedBlock extends StatelessWidget {
  const NotchedBlock({
    super.key,
    required this.color,
    required this.child,
    this.notch = 26,
    this.onTap,
    this.padding = const EdgeInsets.fromLTRB(18, 14, 18, 16),
  });

  final Color color;
  final Widget child;
  final double notch;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _NotchClipper(notch),
      child: Material(
        color: color,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
