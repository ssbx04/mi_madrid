import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/competition.dart';
import '../models/match.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'club_crest.dart';
import 'competition_chip.dart';
import 'live_badge.dart';

/// Carte d'un match, présentée du point de vue du Real Madrid :
/// « Domicile » ou « Extérieur », adversaire mis en avant, issue colorée.
class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.match, this.onTap});

  final Match match;
  final VoidCallback? onTap;

  Color get _resultColor => switch (match.result) {
        MadridResult.win => AppColors.win,
        MadridResult.draw => AppColors.draw,
        MadridResult.loss => AppColors.loss,
        MadridResult.none => AppColors.stroke,
      };

  @override
  Widget build(BuildContext context) {
    final competition = Competition.byCode(match.competitionCode) ??
        Competition.unknown(match.competitionCode);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.stroke),
              // Filet de couleur à gauche = issue du match.
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                stops: const [0, 0.012, 0.012],
                colors: [_resultColor, _resultColor, AppColors.surface],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CompetitionChip(competition: competition),
                    const SizedBox(width: 8),
                    Text(
                      match.madridAtHome ? 'Domicile' : 'Extérieur',
                      style: AppTheme.label,
                    ),
                    const Spacer(),
                    if (match.isLive)
                      LiveBadge(minute: match.minute)
                    else
                      Text(_dateLabel(), style: AppTheme.label),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ClubCrest(team: match.opponent, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            match.opponent.name,
                            style: AppTheme.display(17),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (match.venue.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              match.venue,
                              style: AppTheme.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _trailing(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _trailing() {
    if (match.isUpcoming) {
      return Text(
        DateFormat.Hm('fr').format(match.kickoff),
        style: AppTheme.display(20, color: AppColors.textSecondary),
      );
    }
    final mine = match.madridScore;
    final theirs = match.opponentScore;
    if (mine == null || theirs == null) {
      return Text('—', style: AppTheme.display(20));
    }
    return Text(
      '$mine – $theirs',
      style: AppTheme.display(22, color: _resultColor),
    );
  }

  String _dateLabel() {
    final now = DateTime.now();
    final sameYear = match.kickoff.year == now.year;
    final pattern = sameYear ? 'E d MMM' : 'd MMM y';
    return DateFormat(pattern, 'fr').format(match.kickoff).toUpperCase();
  }
}
