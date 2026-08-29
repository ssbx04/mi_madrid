import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/real_madrid_api.dart';
import '../models/competition.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/club_crest.dart';

/// Classements des compétitions qui en proposent un, ligne du Real surlignée.
class StandingsScreen extends StatelessWidget {
  const StandingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    final tables = <Widget>[];
    for (final c in Competition.all.where((c) => c.hasStandings)) {
      final standing = state.standingFor(c.code);
      if (standing == null) continue;
      tables.add(_StandingTable(competition: c, standing: standing));
    }

    if (tables.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'Classements pas encore publiés pour cette saison.',
            textAlign: TextAlign.center,
            style: AppTheme.label,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.gold,
      backgroundColor: AppColors.surface,
      onRefresh: state.refresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: tables,
      ),
    );
  }
}

class _StandingTable extends StatelessWidget {
  const _StandingTable({required this.competition, required this.standing});

  final Competition competition;
  final Standing standing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: competition.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(competition.name.toUpperCase(),
                  style: AppTheme.display(17)),
            ],
          ),
        ),
        const _HeaderRow(),
        for (final row in standing.rows) _Row(row: row),
      ],
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
      child: Row(
        children: [
          const SizedBox(width: 26),
          const SizedBox(width: 34),
          Expanded(child: Text('ÉQUIPE', style: AppTheme.label)),
          _cell('J'),
          _cell('DIFF'),
          _cell('PTS'),
        ],
      ),
    );
  }

  static Widget _cell(String label) => SizedBox(
        width: 40,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTheme.label,
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final StandingRow row;

  @override
  Widget build(BuildContext context) {
    final mine = row.isRealMadrid;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
      decoration: BoxDecoration(
        color: mine ? AppColors.gold.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: mine ? AppColors.gold.withValues(alpha: 0.4) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '${row.rank}',
              textAlign: TextAlign.center,
              style: AppTheme.display(
                15,
                color: mine ? AppColors.gold : AppColors.textSecondary,
              ),
            ),
          ),
          SizedBox(width: 34, child: ClubCrest(team: row.team, size: 24)),
          Expanded(
            child: Text(
              row.team.shortName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(
                13,
                weight: mine ? FontWeight.w700 : FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          _cell('${row.played}'),
          _cell(row.diff > 0 ? '+${row.diff}' : '${row.diff}'),
          _cell('${row.points}', bold: true),
        ],
      ),
    );
  }

  static Widget _cell(String value, {bool bold = false}) => SizedBox(
        width: 40,
        child: Text(
          value,
          textAlign: TextAlign.center,
          style: AppTheme.body(
            13,
            weight: bold ? FontWeight.w700 : FontWeight.w500,
            color: bold ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      );
}
