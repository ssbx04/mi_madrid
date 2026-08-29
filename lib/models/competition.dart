import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Une compétition disputée par le Real Madrid, telle qu'ESPN l'expose.
class Competition {
  final String code; // slug ESPN (ex. esp.1)
  final String name; // nom affiché en français
  final String shortName; // étiquette courte pour les pastilles
  final Color accent;
  final bool hasStandings; // classement en poule/championnat disponible

  /// Logo officiel servi par ESPN (`leagues[0].logos[]` du scoreboard).
  /// Les amicaux n'en ont pas.
  final String? logoUrl;

  /// Couleur de texte lisible sur l'aplat de la compétition.
  Color get onAccent => AppColors.onBlock(accent);

  /// Fond de l'affiche du match. Blanc par défaut : le bleu est **réservé**
  /// à la Ligue des champions, pour qu'une soirée de C1 se voie au premier
  /// coup d'œil.
  Color get posterBackground =>
      code == 'uefa.champions' ? AppColors.blue : AppColors.background;

  /// Aplat posé derrière le joueur : sans lui, le maillot blanc du Real
  /// disparaîtrait sur un fond blanc.
  Color get posterBlock =>
      code == 'uefa.champions' ? AppColors.yellow : accent;

  Color get posterInk => AppColors.onBlock(posterBackground);

  const Competition({
    required this.code,
    required this.name,
    required this.shortName,
    required this.accent,
    this.hasStandings = false,
    this.logoUrl,
  });

  /// Les compétitions suivies. L'ordre fixe l'ordre d'affichage des filtres.
  static const List<Competition> all = [
    Competition(
      code: 'esp.1',
      name: 'LaLiga',
      shortName: 'LIGA',
      accent: AppColors.yellow,
      hasStandings: true,
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/15.png',
    ),
    Competition(
      code: 'uefa.champions',
      name: 'Ligue des champions',
      shortName: 'C1',
      accent: AppColors.blue,
      hasStandings: true,
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/2.png',
    ),
    Competition(
      code: 'esp.copa_del_rey',
      name: 'Coupe du Roi',
      shortName: 'COPA',
      accent: AppColors.blueSoft,
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/80.png',
    ),
    Competition(
      code: 'esp.super_cup',
      name: "Supercoupe d'Espagne",
      shortName: 'SUPER',
      accent: AppColors.yellowSoft,
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/431.png',
    ),
    Competition(
      code: 'uefa.super_cup',
      name: 'Supercoupe UEFA',
      shortName: 'SC UEFA',
      accent: AppColors.blueSofter,
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/1272.png',
    ),
    Competition(
      code: 'fifa.cwc',
      name: 'Mondial des clubs',
      shortName: 'MONDIAL',
      accent: AppColors.yellowSofter,
      logoUrl: 'https://a.espncdn.com/i/leaguelogos/soccer/500/1932.png',
    ),
    Competition(
      code: 'club.friendly',
      name: 'Amicaux',
      shortName: 'AMICAL',
      accent: AppColors.greySoft,
    ),
  ];

  static Competition? byCode(String code) {
    for (final c in all) {
      if (c.code == code) return c;
    }
    return null;
  }

  /// Repli pour une compétition inconnue (ESPN peut en ajouter).
  static Competition unknown(String code) => Competition(
        code: code,
        name: code,
        shortName: code.toUpperCase(),
        accent: AppColors.greySoft,
      );
}
