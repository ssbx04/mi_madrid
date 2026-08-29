import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

/// Thème global — grammaire typographique de la maquette : titres géants en
/// condensée lourde, chiffres techniques tabulaires, corps neutre.
///
/// Les deux polices d'identité sont **embarquées** (`assets/fonts`) et non
/// téléchargées : l'app doit s'afficher correctement dès le premier
/// lancement, y compris hors ligne.
class AppTheme {
  AppTheme._();

  static const String _display = 'Sora';
  static const String _numeric = 'Sora';

  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        surface: AppColors.background,
        primary: AppColors.rose,
        secondary: AppColors.green,
        error: AppColors.live,
        onPrimary: AppColors.textPrimary,
      ),
      // Police par défaut de toute l'app : sans elle, le moindre `Text` sans
      // style explicite retombe silencieusement sur Roboto, ce qui casse une
      // identité entièrement portée par la typographie.
      textTheme: base.textTheme.apply(
        fontFamily: _numeric,
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: display(20),
      ),
      cardColor: AppColors.surface,
      dividerColor: AppColors.stroke,
      splashColor: AppColors.rose.withValues(alpha: 0.10),
      highlightColor: Colors.transparent,
    );
  }

  /// Typo d'affichage : condensée très grasse, serrée, en capitales.
  static TextStyle display(double size, {Color? color, double? height}) =>
      TextStyle(
        fontFamily: _display,
        fontWeight: FontWeight.w800,
        fontSize: size,
        color: color ?? AppColors.textPrimary,
        letterSpacing: -0.2,
        height: height ?? 0.92,
      );

  /// Chiffres d'horloge et de score : face technique, chasse fixe pour que
  /// les compteurs ne tressautent pas en changeant de valeur.
  static TextStyle numeric(double size, {Color? color}) => TextStyle(
        fontFamily: _numeric,
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
        letterSpacing: -0.5,
        height: 1.0,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Petite étiquette en capitales espacées.
  static TextStyle get label => labelOn(AppColors.textSecondary);

  /// Les petits libellés reprennent la face technique, comme dans la
  /// référence où « PAST GAMES » ou « MON TUE WED » ne sont pas en neutre.
  static TextStyle labelOn(Color color) => TextStyle(
        fontFamily: _numeric,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        color: color,
      );

  /// Score d'un match, en chiffres techniques.
  static TextStyle get score => numeric(34);

  /// Texte d'interface courant. Les graisses s'arrêtent à 700 : au-delà,
  /// Flutter grasseye synthétiquement faute de fichier correspondant.
  static TextStyle body(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = 0,
  }) =>
      TextStyle(
        fontFamily: _numeric,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle get sectionTitle =>
      body(13, weight: FontWeight.w700, letterSpacing: 0.5);

  static TextStyle get code =>
      body(13, weight: FontWeight.w700, letterSpacing: 1.0);
}
