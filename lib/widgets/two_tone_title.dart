import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Titre géant sur deux lignes, la seconde dans un ton atténué.
/// C'est la signature typographique de l'app : « REAL » plein, « MADRID »
/// en second ton.
class TwoToneTitle extends StatelessWidget {
  const TwoToneTitle({
    super.key,
    required this.first,
    required this.second,
    this.size = 46,
    this.firstColor,
    this.secondColor,
  });

  final String first;
  final String second;
  final double size;
  final Color? firstColor;
  final Color? secondColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          first.toUpperCase(),
          style: AppTheme.display(size, color: firstColor),
          maxLines: 1,
        ),
        Text(
          second.toUpperCase(),
          style: AppTheme.display(
            size,
            color: secondColor ?? AppColors.ghost,
          ),
          maxLines: 1,
        ),
      ],
    );
  }
}
