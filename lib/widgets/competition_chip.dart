import 'package:flutter/material.dart';

import '../models/competition.dart';
import '../theme/app_theme.dart';

/// Pastille colorée identifiant la compétition d'un match.
class CompetitionChip extends StatelessWidget {
  const CompetitionChip({super.key, required this.competition});

  final Competition competition;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: competition.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: competition.accent.withValues(alpha: 0.35)),
      ),
      child: Text(
        competition.shortName,
        style: AppTheme.body(
          10,
          color: competition.accent,
          weight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
