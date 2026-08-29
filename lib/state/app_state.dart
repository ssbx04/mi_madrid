import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/real_madrid_api.dart';
import '../models/competition.dart';
import '../models/match.dart';
import '../models/player.dart';
import '../util/clock.dart';

/// État central de l'app : calendrier du Real, effectif et classements.
class AppState extends ChangeNotifier {
  AppState({RealMadridApi? api}) : _api = api ?? RealMadridApi();

  final RealMadridApi _api;

  List<Match> _matches = [];
  List<Player> _squad = [];
  final Map<String, Standing> _standings = {};

  bool _loadingMatches = true;
  bool _loadingSquad = true;
  bool _failed = false;
  Timer? _ticker;

  // ── Getters ──
  bool get loading => _loadingMatches;
  bool get loadingSquad => _loadingSquad;
  bool get failed => _failed;
  List<Match> get matches => List.unmodifiable(_matches);
  List<Player> get squad => List.unmodifiable(_squad);

  /// Compétitions pour lesquelles au moins un match est connu.
  List<Competition> get activeCompetitions {
    final codes = _matches.map((m) => m.competitionCode).toSet();
    return [
      for (final c in Competition.all)
        if (codes.contains(c.code)) c,
    ];
  }

  Standing? standingFor(String competitionCode) => _standings[competitionCode];

  /// Le match en cours, s'il y en a un.
  Match? get liveMatch {
    for (final m in _matches) {
      if (m.isLive) return m;
    }
    return null;
  }

  /// Prochain match à venir (le plus proche dans le temps).
  Match? get nextMatch {
    final now = Clock.now();
    for (final m in _matches) {
      if (!m.isFinished && m.kickoff.isAfter(now)) return m;
    }
    return null;
  }

  /// Dernier match joué.
  Match? get lastMatch {
    for (final m in _matches.reversed) {
      if (m.isFinished) return m;
    }
    return null;
  }

  /// Les cinq derniers résultats, du plus ancien au plus récent.
  List<Match> get recentForm {
    final played = _matches.where((m) => m.isFinished).toList();
    return played.length <= 5 ? played : played.sublist(played.length - 5);
  }

  /// Matchs filtrés par compétition (`null` = toutes).
  List<Match> matchesIn(String? competitionCode) => competitionCode == null
      ? matches
      : _matches.where((m) => m.competitionCode == competitionCode).toList();

  /// Joueur de l'effectif par identifiant ESPN, `null` si l'effectif n'est
  /// pas encore chargé — mieux vaut ne rien afficher qu'un nom inventé.
  Player? playerById(int athleteId) {
    for (final p in _squad) {
      if (p.id == athleteId) return p;
    }
    return null;
  }

  Match? matchById(int id) {
    for (final m in _matches) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// Ligne du Real dans un classement donné.
  StandingRow? madridRowIn(String competitionCode) {
    final rows = _standings[competitionCode]?.rows;
    if (rows == null) return null;
    for (final r in rows) {
      if (r.isRealMadrid) return r;
    }
    return null;
  }

  // ── Cycle de vie ──

  Future<void> init() async {
    await Future.wait([_loadMatches(), _loadSquad()]);
    unawaited(_loadStandings());
    _startLiveTicker();
  }

  Future<void> refresh() async {
    await _loadMatches();
    await _loadStandings();
  }

  Future<void> _loadMatches() async {
    _loadingMatches = true;
    notifyListeners();
    try {
      final fresh = await _api.loadSeasonMatches();
      // Le calendrier ne porte pas le détail : on préserve celui déjà chargé.
      _matches = [
        for (final m in fresh)
          if (matchById(m.id) case final old? when old.hasDetail && !m.hasDetail)
            m.copyWith(
              events: old.events,
              homeStats: old.homeStats,
              awayStats: old.awayStats,
              homeLineup: old.homeLineup,
              awayLineup: old.awayLineup,
            )
          else
            m,
      ];
      _failed = _matches.isEmpty;
    } catch (e) {
      debugPrint('[AppState] calendrier indisponible : $e');
      _failed = _matches.isEmpty;
    }
    _loadingMatches = false;
    notifyListeners();
  }

  Future<void> _loadSquad() async {
    _loadingSquad = true;
    notifyListeners();
    try {
      _squad = await _api.loadSquad();
    } catch (e) {
      debugPrint('[AppState] effectif indisponible : $e');
    }
    _loadingSquad = false;
    notifyListeners();
  }

  Future<void> _loadStandings() async {
    for (final c in Competition.all.where((c) => c.hasStandings)) {
      final s = await _api.loadStanding(c);
      if (s != null) _standings[c.code] = s;
    }
    notifyListeners();
  }

  /// Charge le détail d'un match (compos, stats, faits de jeu) à la demande.
  Future<void> ensureDetail(int matchId) async {
    final match = matchById(matchId);
    if (match == null || match.hasDetail) return;

    final detail = await _api.loadMatchDetail(match);
    if (detail == null) return;

    final index = _matches.indexWhere((m) => m.id == matchId);
    if (index < 0) return;
    _matches[index] = match.copyWith(
      events: detail.events,
      homeStats: detail.homeStats,
      awayStats: detail.awayStats,
      homeLineup: detail.homeLineup,
      awayLineup: detail.awayLineup,
    );
    notifyListeners();
  }

  /// Rafraîchit le calendrier tant qu'un match est en cours.
  void _startLiveTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 45), (_) {
      if (liveMatch != null) _loadMatches();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _api.close();
    super.dispose();
  }
}
