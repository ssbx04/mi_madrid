import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/app_nav_bar.dart';
import 'home_screen.dart';
import 'matches_screen.dart';
import 'squad_screen.dart';
import 'standings_screen.dart';

/// Coque de navigation : quatre onglets, rien de plus.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _items = [
    NavItem(label: 'Accueil', asset: 'assets/icons/home.svg'),
    NavItem(label: 'Matchs', asset: 'assets/icons/fixture.svg'),
    NavItem(label: 'Effectif', asset: 'assets/icons/jersey.svg'),
    NavItem(label: 'Classement', asset: 'assets/icons/ranking.svg'),
  ];

  static const _screens = [
    HomeScreen(),
    MatchesScreen(),
    SquadScreen(),
    StandingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // L'accueil porte son propre bandeau : pas d'AppBar redondante.
      appBar: _index == 0
          ? null
          : AppBar(title: Text(_items[_index].label.toUpperCase())),
      body: SafeArea(
        top: _index != 0,
        bottom: false,
        child: IndexedStack(index: _index, children: _screens),
      ),
      bottomNavigationBar: AppNavBar(
        items: _items,
        index: _index,
        onSelect: (i) => setState(() => _index = i),
      ),
    );
  }
}
