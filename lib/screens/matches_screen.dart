import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/competition.dart';
import '../models/match.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/match_card.dart';
import 'match_detail_screen.dart';

/// Calendrier complet de la saison, filtrable par compétition.
class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  String? _filter; // null = toutes compétitions

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final matches = state.matchesIn(_filter);
    final competitions = state.activeCompetitions;

    return Column(
      children: [
        _FilterBar(
          competitions: competitions,
          selected: _filter,
          onSelect: (code) => setState(() => _filter = code),
        ),
        Expanded(
          child: matches.isEmpty
              ? Center(
                  child: Text(
                    'Aucun match dans cette compétition.',
                    style: AppTheme.label,
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.gold,
                  backgroundColor: AppColors.surface,
                  onRefresh: state.refresh,
                  child: _MatchList(matches: matches),
                ),
        ),
      ],
    );
  }
}

/// Liste groupée par mois, positionnée d'emblée sur le prochain match.
class _MatchList extends StatefulWidget {
  const _MatchList({required this.matches});

  final List<Match> matches;

  @override
  State<_MatchList> createState() => _MatchListState();
}

class _MatchListState extends State<_MatchList> {
  @override
  Widget build(BuildContext context) {
    final items = _buildItems(widget.matches);

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 32),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        if (item is String) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(item.toUpperCase(), style: AppTheme.display(16)),
          );
        }
        final m = item as Match;
        return MatchCard(
          match: m,
          onTap: () => MatchDetailScreen.open(context, m),
        );
      },
    );
  }

  /// Intercale des en-têtes de mois entre les matchs.
  static List<Object> _buildItems(List<Match> matches) {
    final items = <Object>[];
    String? currentMonth;
    for (final m in matches) {
      final month = DateFormat('MMMM y', 'fr').format(m.kickoff);
      if (month != currentMonth) {
        items.add(month);
        currentMonth = month;
      }
      items.add(m);
    }
    return items;
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.competitions,
    required this.selected,
    required this.onSelect,
  });

  final List<Competition> competitions;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _chip(label: 'TOUT', accent: AppColors.white, code: null),
          for (final c in competitions)
            _chip(label: c.shortName, accent: c.accent, code: c.code),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required Color accent,
    required String? code,
  }) {
    final active = selected == code;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Material(
        color: active ? accent.withValues(alpha: 0.18) : AppColors.surface,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: () => onSelect(code),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: active ? accent : AppColors.stroke,
              ),
            ),
            child: Text(
              label,
              style: AppTheme.body(
                11,
                color: active ? accent : AppColors.textSecondary,
                weight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
