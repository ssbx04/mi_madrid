import 'package:flutter/foundation.dart';

import '../models/competition.dart';
import '../models/match.dart';
import '../models/match_event.dart';
import '../models/player.dart';
import '../models/team.dart';
import 'espn_client.dart';

/// Ligne de classement (championnat ou phase de ligue).
class StandingRow {
  final Team team;
  final int played, win, draw, loss, goalsFor, goalsAgainst, diff, points, rank;
  const StandingRow({
    required this.team,
    required this.played,
    required this.win,
    required this.draw,
    required this.loss,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.diff,
    required this.points,
    required this.rank,
  });

  bool get isRealMadrid => team.isRealMadrid;
}

/// Classement d'une compétition.
class Standing {
  final String competitionCode;
  final String name;
  final List<StandingRow> rows;
  const Standing({
    required this.competitionCode,
    required this.name,
    required this.rows,
  });
}

/// Détail enrichi d'un match (chargé à la demande via le `summary` ESPN).
class MatchDetail {
  final List<MatchEvent> events;
  final TeamMatchStats? homeStats;
  final TeamMatchStats? awayStats;
  final List<Player> homeLineup;
  final List<Player> awayLineup;

  const MatchDetail({
    this.events = const [],
    this.homeStats,
    this.awayStats,
    this.homeLineup = const [],
    this.awayLineup = const [],
  });
}

/// Accès aux données du Real Madrid sur l'API publique ESPN.
///
/// Le calendrier complet s'obtient en deux appels par compétition : le
/// `schedule` par défaut renvoie les matchs **joués**, et `?fixture=true` les
/// matchs **à venir**. Les compétitions dont la saison n'est pas encore
/// publiée renvoient simplement une liste vide.
class RealMadridApi {
  RealMadridApi({EspnClient? client}) : _client = client ?? EspnClient();

  final EspnClient _client;

  static const int teamId = Team.realMadridId;

  /// Année de la saison ESPN (convention : année de début, 2026 = 2026-27).
  static int currentSeason([DateTime? now]) {
    final d = now ?? DateTime.now();
    // Une saison européenne commence en juillet.
    return d.month >= 7 ? d.year : d.year - 1;
  }

  // ── Calendrier ──

  /// Tous les matchs de la saison, toutes compétitions confondues.
  Future<List<Match>> loadSeasonMatches({int? season}) async {
    final year = season ?? currentSeason();
    final results = await Future.wait([
      for (final c in Competition.all) _loadCompetition(c, year),
    ]);

    final byId = <int, Match>{};
    for (final list in results) {
      for (final m in list) {
        byId[m.id] = m; // dédoublonne si une compétition réapparaît
      }
    }

    final matches = byId.values.toList()
      ..sort((a, b) => a.kickoff.compareTo(b.kickoff));
    return matches;
  }

  /// Matchs joués + à venir d'une compétition.
  Future<List<Match>> _loadCompetition(Competition c, int year) async {
    final base = '${EspnClient.site}/${c.code}/teams/$teamId/schedule';
    final responses = await Future.wait([
      _client.getJson('$base?season=$year'),
      _client.getJson('$base?fixture=true&season=$year'),
    ]);

    final out = <Match>[];
    for (final json in responses) {
      if (json == null) continue;
      // Une compétition dont la saison demandée n'existe pas encore renvoie
      // les données d'une saison précédente : on les écarte.
      final returned = (json['season'] as Map<String, dynamic>?)?['year'];
      if (returned != null && int.tryParse('$returned') != year) continue;

      final events = json['events'] as List<dynamic>? ?? const [];
      for (final e in events) {
        final m = _matchFromEvent(e as Map<String, dynamic>, c.code);
        if (m != null) out.add(m);
      }
    }
    return out;
  }

  Match? _matchFromEvent(Map<String, dynamic> event, String competitionCode) {
    try {
      final comps = event['competitions'] as List<dynamic>?;
      if (comps == null || comps.isEmpty) return null;
      final comp = comps.first as Map<String, dynamic>;
      final competitors = comp['competitors'] as List<dynamic>? ?? const [];
      if (competitors.length < 2) return null;

      Map<String, dynamic>? home, away;
      for (final raw in competitors) {
        final c = raw as Map<String, dynamic>;
        if (c['homeAway'] == 'home') {
          home = c;
        } else if (c['homeAway'] == 'away') {
          away = c;
        }
      }
      if (home == null || away == null) return null;

      final status = comp['status'] as Map<String, dynamic>?;
      final type = status?['type'] as Map<String, dynamic>?;

      return Match(
        id: int.tryParse('${event['id']}') ?? 0,
        home: Team.fromEspn(home['team'] as Map<String, dynamic>),
        away: Team.fromEspn(away['team'] as Map<String, dynamic>),
        kickoff: DateTime.parse(event['date'] as String).toLocal(),
        status: _statusFrom(type),
        competitionCode: competitionCode,
        homeScore: _scoreOf(home),
        awayScore: _scoreOf(away),
        minute: (status?['period'] as num?) != null
            ? (status?['clock'] as num?)?.let((c) => (c / 60).round())
            : null,
        stage: _stageOf(comp, event),
        venue: _venueOf(comp),
      );
    } catch (e) {
      debugPrint('[ESPN] événement illisible : $e');
      return null;
    }
  }

  static MatchStatus _statusFrom(Map<String, dynamic>? type) {
    final state = type?['state'] as String?;
    final name = (type?['name'] as String?) ?? '';
    if (name.contains('HALFTIME')) return MatchStatus.halfTime;
    if (name.contains('POSTPONED') || name.contains('CANCELED')) {
      return MatchStatus.postponed;
    }
    return switch (state) {
      'in' => MatchStatus.live,
      'post' => MatchStatus.finished,
      _ => MatchStatus.scheduled,
    };
  }

  /// Le score arrive en objet (`schedule`) ou en chaîne (`scoreboard`).
  static int? _scoreOf(Map<String, dynamic> competitor) {
    final raw = competitor['score'];
    if (raw == null) return null;
    if (raw is Map<String, dynamic>) {
      final v = raw['value'];
      if (v is num) return v.round();
      return int.tryParse('${raw['displayValue']}');
    }
    return int.tryParse('$raw');
  }

  static String _stageOf(Map<String, dynamic> comp, Map<String, dynamic> event) {
    final notes = comp['notes'] as List<dynamic>?;
    if (notes != null && notes.isNotEmpty) {
      final headline = (notes.first as Map<String, dynamic>)['headline'];
      if (headline is String && headline.isNotEmpty) return headline;
    }
    final season = event['season'] as Map<String, dynamic>?;
    return (season?['displayName'] as String?) ?? '';
  }

  static String _venueOf(Map<String, dynamic> comp) {
    final v = comp['venue'] as Map<String, dynamic>?;
    if (v == null) return '';
    final name = (v['fullName'] as String?) ?? '';
    final city = (v['address'] as Map<String, dynamic>?)?['city'] as String?;
    if (city == null || city.isEmpty) return name;
    return name.isEmpty ? city : '$name · $city';
  }

  // ── Effectif ──

  Future<List<Player>> loadSquad() async {
    final json = await _client
        .getJson('${EspnClient.site}/esp.1/teams/$teamId/roster');
    final athletes = json?['athletes'] as List<dynamic>? ?? const [];
    final squad = [
      for (final a in athletes)
        Player.fromEspnAthlete(a as Map<String, dynamic>),
    ];
    squad.sort((a, b) {
      final byPos = a.positionOrder.compareTo(b.positionOrder);
      if (byPos != 0) return byPos;
      return (a.jersey ?? 999).compareTo(b.jersey ?? 999);
    });
    return squad;
  }

  // ── Classements ──

  /// Classement d'une compétition qui en propose un.
  Future<Standing?> loadStanding(Competition competition) async {
    if (!competition.hasStandings) return null;
    final json =
        await _client.getJson('${EspnClient.siteV2}/${competition.code}/standings');
    if (json == null) return null;

    final children = json['children'] as List<dynamic>?;
    final block = (children != null && children.isNotEmpty)
        ? (children.first as Map<String, dynamic>)['standings']
        : json['standings'];
    final entries =
        (block as Map<String, dynamic>?)?['entries'] as List<dynamic>? ??
            const [];

    final rows = <StandingRow>[];
    for (final raw in entries) {
      final e = raw as Map<String, dynamic>;
      final stats = <String, num>{};
      for (final s in (e['stats'] as List<dynamic>? ?? const [])) {
        final m = s as Map<String, dynamic>;
        final name = m['name'] as String?;
        final value = m['value'];
        if (name != null && value is num) stats[name] = value;
      }
      rows.add(StandingRow(
        team: Team.fromEspn(e['team'] as Map<String, dynamic>),
        played: (stats['gamesPlayed'] ?? 0).round(),
        win: (stats['wins'] ?? 0).round(),
        draw: (stats['ties'] ?? 0).round(),
        loss: (stats['losses'] ?? 0).round(),
        goalsFor: (stats['pointsFor'] ?? 0).round(),
        goalsAgainst: (stats['pointsAgainst'] ?? 0).round(),
        diff: (stats['pointDifferential'] ?? 0).round(),
        points: (stats['points'] ?? 0).round(),
        rank: (stats['rank'] ?? 0).round(),
      ));
    }
    rows.sort((a, b) => a.rank.compareTo(b.rank));
    if (rows.isEmpty) return null;

    return Standing(
      competitionCode: competition.code,
      name: (json['name'] as String?) ?? competition.name,
      rows: rows,
    );
  }

  // ── Détail d'un match ──

  Future<MatchDetail?> loadMatchDetail(Match match) async {
    final json = await _client.getJson(
        '${EspnClient.site}/${match.competitionCode}/summary?event=${match.id}');
    if (json == null) return null;

    return MatchDetail(
      events: _eventsFrom(json),
      homeStats: _statsFrom(json, 0),
      awayStats: _statsFrom(json, 1),
      homeLineup: _lineupFrom(json, 0),
      awayLineup: _lineupFrom(json, 1),
    );
  }

  List<MatchEvent> _eventsFrom(Map<String, dynamic> json) {
    final out = <MatchEvent>[];
    final keyEvents = json['keyEvents'] as List<dynamic>? ?? const [];
    for (final raw in keyEvents) {
      final e = raw as Map<String, dynamic>;
      final typeText = (e['type'] as Map<String, dynamic>?)?['text'] as String?;
      final type = MatchEvent.typeFromEspn(typeText ?? '');
      if (type == null) continue;

      final athletes = e['athletesInvolved'] as List<dynamic>? ?? const [];
      final name = athletes.isNotEmpty
          ? ((athletes.first as Map<String, dynamic>)['displayName'] as String?)
          : null;

      out.add(MatchEvent(
        type: type,
        minute: int.tryParse(
                '${(e['clock'] as Map<String, dynamic>?)?['displayValue']}'
                    .replaceAll("'", '')) ??
            0,
        playerName: name ?? (e['text'] as String? ?? ''),
        teamId: int.tryParse('${(e['team'] as Map<String, dynamic>?)?['id']}') ??
            0,
        assistName: athletes.length > 1
            ? ((athletes[1] as Map<String, dynamic>)['displayName'] as String?)
            : null,
      ));
    }
    out.sort((a, b) => a.minute.compareTo(b.minute));
    return out;
  }

  TeamMatchStats? _statsFrom(Map<String, dynamic> json, int side) {
    final boxscore = json['boxscore'] as Map<String, dynamic>?;
    final teams = boxscore?['teams'] as List<dynamic>?;
    if (teams == null || teams.length <= side) return null;

    final stats = (teams[side] as Map<String, dynamic>)['statistics']
        as List<dynamic>?;
    if (stats == null) return null;

    num read(String name) {
      for (final raw in stats) {
        final s = raw as Map<String, dynamic>;
        if (s['name'] == name) {
          final v = s['displayValue'] ?? s['value'];
          return num.tryParse('$v'.replaceAll('%', '')) ?? 0;
        }
      }
      return 0;
    }

    return TeamMatchStats(
      possession: read('possessionPct').round(),
      shots: read('totalShots').round(),
      shotsOnTarget: read('shotsOnTarget').round(),
      corners: read('wonCorners').round(),
      fouls: read('foulsCommitted').round(),
      passAccuracy: read('accuratePassPct').round(),
    );
  }

  List<Player> _lineupFrom(Map<String, dynamic> json, int side) {
    final roster = json['rosters'] as List<dynamic>?;
    if (roster == null || roster.length <= side) return const [];
    final entries = (roster[side] as Map<String, dynamic>)['roster']
        as List<dynamic>?;
    if (entries == null) return const [];

    return [
      for (final raw in entries)
        if ((raw as Map<String, dynamic>)['athlete'] != null)
          Player.fromEspnAthlete(
            raw['athlete'] as Map<String, dynamic>,
            starter: raw['starter'] == true,
          ),
    ];
  }

  void close() => _client.close();
}

/// Petit utilitaire pour chaîner une transformation sur une valeur nullable.
extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
