import 'package:flutter/material.dart';

/// Coin supérieur gauche tranché en biseau, les trois autres arrondis.
/// C'est la silhouette commune à l'affiche d'accueil et aux cartes joueur.
class CutCornerClipper extends CustomClipper<Path> {
  const CutCornerClipper({this.cut = 34, this.radius = 22});

  final double cut;
  final double radius;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final r = radius;

    return Path()
      ..moveTo(0, cut)
      ..lineTo(cut, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: Radius.circular(r))
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: Radius.circular(r))
      ..close();
  }

  @override
  bool shouldReclip(covariant CutCornerClipper old) =>
      old.cut != cut || old.radius != radius;
}
