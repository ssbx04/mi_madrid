import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/player.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/player_card.dart';
import '../widgets/reveal.dart';

/// Effectif : les joueurs en cartes, groupés par poste.
class SquadScreen extends StatefulWidget {
  const SquadScreen({super.key});

  @override
  State<SquadScreen> createState() => _SquadScreenState();
}

class _SquadScreenState extends State<SquadScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  /// Les postes se succèdent en alternant la teinte des cartes, pour que les
  /// groupes se distinguent sans avoir à lire les intertitres.
  static const List<Color> _tints = [
    AppColors.yellowSoft,
    AppColors.blueSoft,
    AppColors.yellowSofter,
    AppColors.blueSofter,
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (state.loadingSquad && state.squad.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.blue),
      );
    }
    if (state.squad.isEmpty) {
      return Center(
        child: Text('Effectif indisponible.', style: AppTheme.label),
      );
    }

    // L'effectif arrive déjà trié par poste puis par numéro.
    final groups = <String, List<Player>>{};
    for (final p in state.squad) {
      groups.putIfAbsent(p.positionPlural, () => []).add(p);
    }

    final slivers = <Widget>[];
    var groupIndex = 0;
    var cardIndex = 0;

    for (final entry in groups.entries) {
      final tint = _tints[groupIndex % _tints.length];
      slivers.add(
        SliverToBoxAdapter(
          child: _GroupHeader(
            label: entry.key,
            count: entry.value.length,
            accent: tint,
          ),
        ),
      );
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.72,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final order = cardIndex + i;
                return Reveal(
                  animation: _entrance,
                  order: order.clamp(0, 8),
                  total: 10,
                  child: PlayerCard(player: entry.value[i], accent: tint),
                );
              },
              childCount: entry.value.length,
            ),
          ),
        ),
      );
      cardIndex += entry.value.length;
      groupIndex++;
    }

    return CustomScrollView(
      slivers: [
        ...slivers,
        const SliverToBoxAdapter(child: SizedBox(height: 28)),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.label,
    required this.count,
    required this.accent,
  });

  final String label;
  final int count;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 26, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(width: 14, height: 14, color: accent),
          const SizedBox(width: 10),
          Text(label.toUpperCase(), style: AppTheme.display(22)),
          const SizedBox(width: 10),
          Text('$count', style: AppTheme.labelOn(AppColors.textFaint)),
        ],
      ),
    );
  }
}
