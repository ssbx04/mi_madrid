import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/competition.dart';
import '../models/match.dart';
import '../models/match_event.dart';
import '../models/player.dart';
import '../models/team.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/club_crest.dart';
import '../widgets/competition_chip.dart';
import '../widgets/live_badge.dart';

/// Feuille de match : score, faits de jeu, statistiques et compositions.
class MatchDetailScreen extends StatefulWidget {
  const MatchDetailScreen({super.key, required this.matchId});

  final int matchId;

  static Future<void> open(BuildContext context, Match match) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MatchDetailScreen(matchId: match.id),
      ),
    );
  }

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Le détail n'est chargé qu'à l'ouverture, pour épargner l'API.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().ensureDetail(widget.matchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final match = context.watch<AppState>().matchById(widget.matchId);
    if (match == null) {
      return const Scaffold(body: Center(child: Text('Match introuvable')));
    }

    final competition = Competition.byCode(match.competitionCode) ??
        Competition.unknown(match.competitionCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(competition.name.toUpperCase()),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _Scoreboard(match: match, competition: competition),
          if (match.events.isNotEmpty) ...[
            _title('Faits de jeu'),
            _Timeline(match: match),
          ],
          if (match.homeStats != null && match.awayStats != null) ...[
            _title('Statistiques'),
            _Stats(match: match),
          ],
          if (match.homeLineup.isNotEmpty) ...[
            _title('Compositions'),
            _Lineups(match: match),
          ],
          if (match.isUpcoming)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'Feuille de match disponible au coup d\'envoi.',
                  style: AppTheme.label,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static Widget _title(String label) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 26, 16, 12),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.gold,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text(label.toUpperCase(), style: AppTheme.display(17)),
          ],
        ),
      );
}

class _Scoreboard extends StatelessWidget {
  const _Scoreboard({required this.match, required this.competition});

  final Match match;
  final Competition competition;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 26),
      decoration: const BoxDecoration(gradient: AppColors.hero),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CompetitionChip(competition: competition),
              const SizedBox(width: 8),
              if (match.isLive)
                LiveBadge(minute: match.minute)
              else
                Text(
                  DateFormat('d MMMM y · HH:mm', 'fr').format(match.kickoff),
                  style: AppTheme.label,
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _side(match.home)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  match.isUpcoming
                      ? 'vs'
                      : '${match.homeScore ?? '-'} – ${match.awayScore ?? '-'}',
                  style: AppTheme.display(match.isUpcoming ? 20 : 34),
                ),
              ),
              Expanded(child: _side(match.away)),
            ],
          ),
          if (match.venue.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(match.venue, style: AppTheme.label),
          ],
          if (match.stage.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(match.stage, style: AppTheme.label),
          ],
        ],
      ),
    );
  }

  static Widget _side(Team team) => Column(
        children: [
          ClubCrest(team: team, size: 54),
          const SizedBox(height: 10),
          Text(
            team.shortName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.display(15),
          ),
        ],
      );
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final e in match.events) _row(e),
      ],
    );
  }

  Widget _row(MatchEvent e) {
    final isMadrid = e.teamId == Team.realMadridId;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isMadrid && e.isGoal
              ? AppColors.gold.withValues(alpha: 0.4)
              : AppColors.stroke,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              "${e.minute}'",
              style: AppTheme.display(15, color: AppColors.textSecondary),
            ),
          ),
          Icon(_icon(e.type), size: 17, color: _color(e.type)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.playerName,
                  style: AppTheme.body(
                    13,
                    weight: isMadrid ? FontWeight.w700 : FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (e.assistName != null) ...[
                  const SizedBox(height: 2),
                  Text('passe : ${e.assistName}', style: AppTheme.label),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static IconData _icon(MatchEventType t) => switch (t) {
        MatchEventType.goal || MatchEventType.penalty => Icons.sports_soccer,
        MatchEventType.ownGoal => Icons.sports_soccer_outlined,
        MatchEventType.yellowCard || MatchEventType.redCard => Icons.square,
        MatchEventType.substitution => Icons.swap_horiz,
      };

  static Color _color(MatchEventType t) => switch (t) {
        MatchEventType.goal || MatchEventType.penalty => AppColors.gold,
        MatchEventType.ownGoal => AppColors.loss,
        MatchEventType.yellowCard => const Color(0xFFF5C518),
        MatchEventType.redCard => AppColors.live,
        MatchEventType.substitution => AppColors.textSecondary,
      };
}

class _Stats extends StatelessWidget {
  const _Stats({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final h = match.homeStats!;
    final a = match.awayStats!;
    return Column(
      children: [
        _bar('Possession', h.possession, a.possession, suffix: '%'),
        _bar('Tirs', h.shots, a.shots),
        _bar('Tirs cadrés', h.shotsOnTarget, a.shotsOnTarget),
        _bar('Corners', h.corners, a.corners),
        _bar('Fautes', h.fouls, a.fouls),
        _bar('Passes réussies', h.passAccuracy, a.passAccuracy, suffix: '%'),
      ],
    );
  }

  Widget _bar(String label, int home, int away, {String suffix = ''}) {
    final total = home + away;
    final ratio = total == 0 ? 0.5 : home / total;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$home$suffix', style: AppTheme.code),
              Text(label, style: AppTheme.label),
              Text('$away$suffix', style: AppTheme.code),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Row(
              children: [
                Expanded(
                  flex: (ratio * 1000).round().clamp(1, 999),
                  child: Container(height: 5, color: AppColors.gold),
                ),
                Expanded(
                  flex: ((1 - ratio) * 1000).round().clamp(1, 999),
                  child: Container(height: 5, color: AppColors.surfaceHigh),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Lineups extends StatelessWidget {
  const _Lineups({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _column(match.home, match.homeLineup)),
          const SizedBox(width: 12),
          Expanded(child: _column(match.away, match.awayLineup)),
        ],
      ),
    );
  }

  Widget _column(Team team, List<Player> players) {
    final starters = players.where((p) => p.starter).toList();
    final bench = players.where((p) => !p.starter).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          team.shortName.toUpperCase(),
          style: AppTheme.display(14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        for (final p in starters) _name(p, starter: true),
        if (bench.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text('REMPLAÇANTS', style: AppTheme.label),
          const SizedBox(height: 6),
          for (final p in bench) _name(p, starter: false),
        ],
      ],
    );
  }

  Widget _name(Player p, {required bool starter}) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Text(
          '${p.jersey != null ? '${p.jersey}  ' : ''}${p.name}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.body(
            12,
            color: starter ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      );
}
