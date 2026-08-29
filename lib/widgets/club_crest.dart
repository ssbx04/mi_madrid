import 'package:flutter/material.dart';

import '../models/team.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Écusson d'un club, avec repli sur ses initiales si le logo ne charge pas.
class ClubCrest extends StatelessWidget {
  const ClubCrest({super.key, required this.team, this.size = 40});

  final Team team;
  final double size;

  /// Repli textuel : abréviation ESPN, sinon les premières lettres du nom.
  String get _initials {
    if (team.code.isNotEmpty) return team.code;
    final n = team.name;
    return (n.length <= 3 ? n : n.substring(0, 3)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        shape: BoxShape.circle,
      ),
      child: Text(
        _initials,
        style: AppTheme.body(
          size * 0.3,
          weight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
    );

    final url = team.crestUrl;
    if (url == null || url.isEmpty) return fallback;

    return SizedBox(
      width: size,
      height: size,
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : fallback,
      ),
    );
  }
}
