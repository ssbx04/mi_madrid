import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../data/player_photos.dart';
import '../models/competition.dart';
import '../models/match.dart';
import '../models/player.dart';
import '../models/team.dart';
import '../state/app_state.dart';
import '../util/clock.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/arch_panel.dart';
import '../widgets/glitch_text.dart';
import '../widgets/remote_logo.dart';
import '../widgets/reveal.dart';
import '../widgets/two_tone_title.dart';
import 'match_detail_screen.dart';
import 'loading_screen.dart';

/// Accueil : un seul bloc, l'affiche du prochain match.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (state.failed) return _ErrorView(onRetry: state.refresh);

    final match = state.liveMatch ?? state.nextMatch;
    if (match == null) {
      return state.loading
          ? const LoadingScreen()
          : Center(child: Text('Aucun match à venir.', style: AppTheme.label));
    }

    final athleteId = PlayerPhotos.pickAthlete(match.id);

    return RefreshIndicator(
      color: AppColors.blue,
      backgroundColor: AppColors.background,
      onRefresh: state.refresh,
      // Les écussons arrivent du réseau : sans cette attente, l'affiche
      // s'afficherait avec des trous qui se remplissent un à un.
      child: _ImagesGate(
        match: match,
        placeholder: const LoadingScreen(),
        child: _Poster(
          match: match,
          live: state.liveMatch != null,
          player: athleteId == null ? null : state.playerById(athleteId),
        ),
      ),
    );
  }
}

/// L'affiche : bandeau d'identité, l'affrontement, le compte à rebours, et
/// un joueur tiré au sort pour ce match qui occupe tout le bas.
class _Poster extends StatefulWidget {
  const _Poster({
    required this.match,
    required this.live,
    required this.player,
  });

  final Match match;
  final bool live;

  /// Le joueur mis en avant, `null` tant que l'effectif n'est pas chargé.
  final Player? player;

  @override
  State<_Poster> createState() => _PosterState();
}

class _PosterState extends State<_Poster>
    with SingleTickerProviderStateMixin {
  Timer? _tick;

  /// Timeline unique de l'apparition de l'écran.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.match;
    final c = Competition.byCode(m.competitionCode) ??
        Competition.unknown(m.competitionCode);

    final ink = c.posterInk;
    final faint = ink.withValues(alpha: 0.45);

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: GestureDetector(
            onTap: () => MatchDetailScreen.open(context, m),
            child: Container(
              color: c.posterBackground,
              child: Stack(
                children: [
                  // Panneau arrondi : il porte le numéro géant et le nom du
                  // joueur, qui lui déborde par le haut.
                  Positioned(
                    // Décollée des bords : la carte doit se lire comme un
                    // objet posé, pas comme un aplat rogné par l'écran.
                    right: 0,
                    left: constraints.maxWidth * 0.16,
                    bottom: 0,
                    height: constraints.maxHeight * 0.52,
                    child: Reveal(
                      animation: _entrance,
                      order: 4,
                      offset: const Offset(0, 90),
                      child: _Panel(
                        color: c.posterBlock,
                        player: widget.player,
                      ),
                    ),
                  ),
                  // Le joueur déborde du bloc, ancré en bas à droite.
                  Positioned(
                    right: -20,
                    bottom: 0,
                    child: Reveal(
                      animation: _entrance,
                      order: 5,
                      offset: const Offset(70, 0),
                      child: Image.asset(
                        PlayerPhotos.pick(m.id),
                        height: constraints.maxHeight * 0.60,
                        fit: BoxFit.fitHeight,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TopBar(competition: c, ink: ink),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Reveal(
                              animation: _entrance,
                              order: 0,
                              child: _Tag(
                                label: widget.live
                                    ? 'EN DIRECT'
                                    : 'PROCHAIN MATCH',
                                color: widget.live
                                    ? AppColors.live
                                    : AppColors.yellow,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _Fixture(
                              match: m,
                              ink: ink,
                              faint: faint,
                              entrance: _entrance,
                            ),
                            const SizedBox(height: 26),
                            if (widget.live)
                              Text(
                                '${m.homeScore ?? 0} : ${m.awayScore ?? 0}',
                                style: AppTheme.display(54, color: ink),
                              )
                            else
                              Reveal(
                                animation: _entrance,
                                order: 3,
                                child: _Countdown(
                                  kickoff: m.kickoff,
                                  ink: ink,
                                ),
                              ),
                            const SizedBox(height: 20),
                            Reveal(
                              animation: _entrance,
                              order: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.venue.isEmpty
                                        ? 'LIEU À CONFIRMER'
                                        : m.venue.toUpperCase(),
                                    style: AppTheme.labelOn(faint),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormat('EEEE d MMMM · HH:mm', 'fr')
                                        .format(m.kickoff)
                                        .toUpperCase(),
                                    style: AppTheme.labelOn(ink),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bandeau : écusson du club à gauche, logo de la compétition à droite.
/// Le nom « Real Madrid » n'y figure pas — l'app ne parle que de lui.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.competition, required this.ink});

  final Competition competition;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // L'affiche passe sous la barre système : on redescend son contenu.
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.paddingOf(context).top + 16,
        18,
        10,
      ),
      child: Row(
        children: [
          const RemoteLogo(
            url: 'https://a.espncdn.com/i/teamlogos/soccer/500/86.png',
            size: 38,
          ),
          const Spacer(),
          Text(
            competition.name.toUpperCase(),
            style: AppTheme.labelOn(ink.withValues(alpha: 0.6)),
          ),
          const SizedBox(width: 10),
          RemoteLogo(url: competition.logoUrl, size: 34),
        ],
      ),
    );
  }
}

/// L'affrontement : les deux clubs, écusson et nom, séparés par un « VS ».
class _Fixture extends StatelessWidget {
  const _Fixture({
    required this.match,
    required this.ink,
    required this.faint,
    required this.entrance,
  });

  final Match match;
  final Color ink;
  final Color faint;
  final Animation<double> entrance;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Reveal(
          animation: entrance,
          order: 1,
          offset: const Offset(-30, 0),
          child: _Side(
            team: match.home,
            emphasised: match.home.isRealMadrid,
            ink: ink,
            faint: faint,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Container(width: 26, height: 3, color: ink),
              const SizedBox(width: 10),
              Text('VS', style: AppTheme.display(20, color: ink)),
            ],
          ),
        ),
        Reveal(
          animation: entrance,
          order: 2,
          offset: const Offset(-30, 0),
          child: _Side(
            team: match.away,
            emphasised: match.away.isRealMadrid,
            ink: ink,
            faint: faint,
          ),
        ),
      ],
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({
    required this.team,
    required this.emphasised,
    required this.ink,
    required this.faint,
  });

  final Team team;
  final bool emphasised;
  final Color ink;
  final Color faint;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RemoteLogo(url: team.crestUrl, size: 34),
        const SizedBox(width: 12),
        Flexible(
          child: GlitchText(
            text: team.shortName.toUpperCase(),
            maxLines: 1,
            delay: Duration(milliseconds: emphasised ? 260 : 460),
            style: AppTheme.display(34, color: emphasised ? ink : faint),
          ),
        ),
      ],
    );
  }
}

/// Compte à rebours à la seconde.
class _Countdown extends StatelessWidget {
  const _Countdown({required this.kickoff, required this.ink});

  final DateTime kickoff;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final d = kickoff.difference(Clock.now());
    if (d.isNegative) {
      return Text('COUP D\'ENVOI', style: AppTheme.display(34, color: ink));
    }

    String two(int v) => v.toString().padLeft(2, '0');
    final parts = [
      (two(d.inDays), 'JOURS'),
      (two(d.inHours % 24), 'HEURES'),
      (two(d.inMinutes % 60), 'MIN'),
      (two(d.inSeconds % 60), 'SEC'),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                ':',
                style: AppTheme.display(34, color: ink.withValues(alpha: 0.3)),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                parts[i].$1,
                style: AppTheme.display(36, color: ink),
              ),
              const SizedBox(height: 3),
              Text(
                parts[i].$2,
                style: AppTheme.labelOn(ink.withValues(alpha: 0.5)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      color: color,
      child: Text(label, style: AppTheme.labelOn(AppColors.textPrimary)),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TwoToneTitle(first: 'Pas de', second: 'données', size: 40),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: AppColors.white,
                shape: const RoundedRectangleBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 16,
                ),
              ),
              onPressed: onRetry,
              child: Text('RÉESSAYER', style: AppTheme.labelOn(AppColors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Panneau derrière le joueur : son numéro de maillot en géant translucide,
/// son nom en bas. Le joueur en déborde par le haut — c'est ce débordement
/// qui donne le relief, pas la forme elle-même.
class _Panel extends StatelessWidget {
  const _Panel({required this.color, required this.player});

  final Color color;
  final Player? player;

  @override
  Widget build(BuildContext context) {
    final ink = AppColors.onBlock(color);

    return ArchPanel(
      echoColor: color.withValues(alpha: 0.5),
      // Dégradé plutôt qu'aplat : le maillot blanc du joueur garde du
      // contraste en haut, et le panneau gagne en profondeur vers le bas.
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.72), color],
      ),
      child: Stack(
        children: [
          if (player?.jersey != null)
            Positioned(
              left: 20,
              top: ArchPanel.dipLeft - 6,
              child: Text(
                '${player!.jersey}',
                style: AppTheme.display(
                  126,
                  color: ink.withValues(alpha: 0.13),
                ),
              ),
            ),
          if (player != null)
            Positioned(
              left: 22,
              bottom: 22,
              // Bridé en largeur pour ne pas passer sous le joueur, qui est
              // ancré à droite.
              width: MediaQuery.sizeOf(context).width * 0.44,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'À L\'AFFICHE',
                    style: AppTheme.labelOn(ink.withValues(alpha: 0.55)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    player!.name.toUpperCase(),
                    maxLines: 2,
                    style: AppTheme.display(21, color: ink),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Retient l'affichage tant que les images de l'affiche ne sont pas en
/// cache : écussons des deux clubs, logo de la compétition, photo du joueur.
/// Une image qui échoue ne bloque pas — on n'attend jamais indéfiniment.
class _ImagesGate extends StatefulWidget {
  const _ImagesGate({
    required this.match,
    required this.child,
    required this.placeholder,
  });

  final Match match;
  final Widget child;
  final Widget placeholder;

  @override
  State<_ImagesGate> createState() => _ImagesGateState();
}

class _ImagesGateState extends State<_ImagesGate> {
  bool _ready = false;
  int? _preloadedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_preloadedFor != widget.match.id) {
      _preloadedFor = widget.match.id;
      _ready = false;
      _preload();
    }
  }

  Future<void> _preload() async {
    final c = Competition.byCode(widget.match.competitionCode);
    final urls = <String?>[
      widget.match.home.crestUrl,
      widget.match.away.crestUrl,
      c?.logoUrl,
      'https://a.espncdn.com/i/teamlogos/soccer/500/86.png',
    ];

    final futures = <Future<void>>[
      for (final url in urls)
        if (url != null && url.isNotEmpty)
          // `onError` plutôt qu'un `catchError` : sans lui l'échec remonte
          // aussi au gestionnaire global et fait tomber les tests.
          precacheImage(NetworkImage(url), context, onError: (_, _) {}),
      precacheImage(
        AssetImage(PlayerPhotos.pick(widget.match.id)),
        context,
        onError: (_, _) {},
      ),
    ];

    // Plafond : au-delà, mieux vaut une affiche incomplète qu'un écran figé.
    await Future.any([
      Future.wait(futures),
      Future<void>.delayed(const Duration(seconds: 6)),
    ]);

    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) =>
      _ready ? widget.child : widget.placeholder;
}
