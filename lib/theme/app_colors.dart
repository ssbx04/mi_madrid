import 'package:flutter/material.dart';

/// Palette « Mi Madrid » — prélevée sur le maillot 2026-27 lui-même :
/// blanc, rose des rayures d'épaule, vert profond du col et des manches.
class AppColors {
  AppColors._();

  // ── Toile claire ──
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF4F2EE); // blanc cassé
  static const Color surfaceHigh = Color(0xFFEAE7E1);
  static const Color stroke = Color(0xFFE0DCD5);

  // ── Couleurs du club ──
  static const Color blue = Color(0xFF004996);
  static const Color yellow = Color(0xFFFCBF00);

  /// Teintes claires des couleurs du club : ce sont elles qui portent les
  /// cartes, comme les pastels de la référence.
  static const Color blueSoft = Color(0xFFD8E4F2);
  static const Color blueSofter = Color(0xFFECF2F9);
  static const Color yellowSoft = Color(0xFFFFEFC2);
  static const Color yellowSofter = Color(0xFFFFF8E2);
  static const Color greySoft = Color(0xFFECEAE6);

  // ── Maillot 2026-27 ──
  static const Color rose = Color(0xFFF87888); // rayures d'épaule du maillot
  static const Color roseLight = Color(0xFFFBBFC8);
  static const Color green = Color(0xFF105860); // col et manches
  static const Color greenLight = Color(0xFFC8E6D8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color gold = Color(0xFFFEBE10); // or du blason
  static const Color lavender = Color(0xFFCDBBE8);
  static const Color lime = Color(0xFFD6EDA0);

  // ── Texte ──
  static const Color textPrimary = Color(0xFF0A0A0A);
  static const Color textSecondary = Color(0xFF6E6A63);
  static const Color textFaint = Color(0xFFA8A39B);
  static const Color textOnDark = Color(0xFFFFFFFF);

  /// Second ton des titres bicolores (« REAL » plein / « MADRID » atténué).
  static const Color ghost = Color(0xFFC9C4BC);

  // ── Accents fonctionnels ──
  static const Color accent = yellow;
  static const Color live = Color(0xFFE5202E);
  static const Color win = green;
  static const Color draw = Color(0xFFA8A39B);
  static const Color loss = Color(0xFFE5484D);

  /// Barre d'action basse, reprise de la maquette.
  static const Color action = Color(0xFFF4522D);

  // Conservés pour les écrans pas encore repris par la refonte.
  static const Color madridBlue = green;
  static const Color purple = lavender;

  static const LinearGradient cardGlow = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFF4F2EE)],
  );

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF4F2EE)],
  );

  static const LinearGradient goldStripe = LinearGradient(
    colors: [gold, Color(0xFFFFD97A), gold],
  );

  /// Noir ou blanc selon ce qui se lit le mieux sur un aplat donné.
  static Color onBlock(Color block) =>
      block.computeLuminance() > 0.45 ? textPrimary : textOnDark;
}
