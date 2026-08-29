import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/match.dart';
import '../models/team.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'dashed_crest.dart';
import 'folded_card.dart';

/// Ligne de match reprenant la structure de la référence : les deux écussons
/// et la date en haut, l'heure et les deux noms d'équipe en bas.
class MatchRow extends StatelessWidget {
  const MatchRow({
    super.key,
    required this.match,
    required this.color,
    this.onTap,
  });

  final Match match;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.onBlock(color);
    final faint = ink.withValues(alpha: 0.45);

    return FoldedCard(
      color: color,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              DashedCrest(
                team: match.home,
                size: 46,
                borderColor: ink.withValues(alpha: 0.25),
              ),
              const SizedBox(width: 8),
              DashedCrest(
                team: match.away,
                size: 46,
                borderColor: ink.withValues(alpha: 0.25),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('dd').format(match.kickoff),
                    style: AppTheme.display(19, color: ink),
                  ),
                  Text(
                    DateFormat('MMMM', 'fr').format(match.kickoff).toUpperCase(),
                    style: AppTheme.labelOn(faint),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Clock(match: match, ink: ink, faint: faint),
              const SizedBox(width: 18),
              Expanded(
                child: _TeamName(team: match.home, ink: ink, faint: faint),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TeamName(
                  team: match.away,
                  ink: ink,
                  faint: faint,
                  alignEnd: true,
                  invert: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Heure bicolore : l'heure pleine, les minutes atténuées. Si le match est
/// joué, la même case porte le score.
class _Clock extends StatelessWidget {
  const _Clock({required this.match, required this.ink, required this.faint});

  final Match match;
  final Color ink;
  final Color faint;

  @override
  Widget build(BuildContext context) {
    final (String head, String tail) = match.isUpcoming
        ? (
            DateFormat('HH').format(match.kickoff),
            ':${DateFormat('mm').format(match.kickoff)}',
          )
        : ('${match.homeScore ?? 0}', ':${match.awayScore ?? 0}');

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: head, style: AppTheme.display(30, color: ink)),
          TextSpan(text: tail, style: AppTheme.display(30, color: faint)),
        ],
      ),
    );
  }
}

/// Nom d'équipe sur deux lignes, la seconde atténuée — et l'inverse pour
/// l'équipe de droite, comme dans la référence.
class _TeamName extends StatelessWidget {
  const _TeamName({
    required this.team,
    required this.ink,
    required this.faint,
    this.alignEnd = false,
    this.invert = false,
  });

  final Team team;
  final Color ink;
  final Color faint;
  final bool alignEnd;
  final bool invert;

  @override
  Widget build(BuildContext context) {
    final name = team.shortName.toUpperCase();
    final cut = name.lastIndexOf(' ');
    final (String first, String second) =
        cut > 0 ? (name.substring(0, cut), name.substring(cut + 1)) : (name, '');

    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          first,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: alignEnd ? TextAlign.right : TextAlign.left,
          style: AppTheme.display(15, color: invert ? faint : ink),
        ),
        if (second.isNotEmpty)
          Text(
            second,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: alignEnd ? TextAlign.right : TextAlign.left,
            style: AppTheme.display(15, color: invert ? ink : faint),
          ),
      ],
    );
  }
}
