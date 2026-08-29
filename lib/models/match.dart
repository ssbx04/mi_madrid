import 'match_event.dart';
import 'player.dart';
import 'team.dart';

enum MatchStatus { scheduled, live, halfTime, finished, postponed }

/// Issue d'un match du point de vue du Real Madrid.
enum MadridResult { win, draw, loss, none }

/// Statistiques d'équipe d'un match.
class TeamMatchStats {
  final int possession; // %
  final int shots;
  final int shotsOnTarget;
  final int corners;
  final int fouls;
  final double expectedGoals;
  final int passAccuracy; // %

  const TeamMatchStats({
    this.possession = 0,
    this.shots = 0,
    this.shotsOnTarget = 0,
    this.corners = 0,
    this.fouls = 0,
    this.expectedGoals = 0,
    this.passAccuracy = 0,
  });
}

class Match {
  final int id;
  final Team home;
  final Team away;
  final DateTime kickoff; // heure locale de l'appareil
  final MatchStatus status;
  final int? homeScore;
  final int? awayScore;
  final int? minute;
  final String competitionCode; // slug ESPN (ex. esp.1)
  final String stage; // ex. "Journée 3", "8es de finale"
  final String venue;
  final List<MatchEvent> events;
  final TeamMatchStats? homeStats;
  final TeamMatchStats? awayStats;
  final List<Player> homeLineup;
  final List<Player> awayLineup;

  const Match({
    required this.id,
    required this.home,
    required this.away,
    required this.kickoff,
    required this.status,
    required this.competitionCode,
    this.homeScore,
    this.awayScore,
    this.minute,
    this.stage = '',
    this.venue = '',
    this.events = const [],
    this.homeStats,
    this.awayStats,
    this.homeLineup = const [],
    this.awayLineup = const [],
  });

  bool get isLive =>
      status == MatchStatus.live || status == MatchStatus.halfTime;
  bool get isFinished => status == MatchStatus.finished;
  bool get isUpcoming => status == MatchStatus.scheduled;

  bool get isToday {
    final now = DateTime.now();
    return kickoff.year == now.year &&
        kickoff.month == now.month &&
        kickoff.day == now.day;
  }

  // ── Point de vue Real Madrid ──

  bool get madridAtHome => home.isRealMadrid;

  /// L'adversaire du Real. Retombe sur `away` si le match ne concerne pas
  /// le club (ne devrait pas arriver, mais évite un crash).
  Team get opponent => madridAtHome ? away : home;

  int? get madridScore => madridAtHome ? homeScore : awayScore;
  int? get opponentScore => madridAtHome ? awayScore : homeScore;

  MadridResult get result {
    if (!isFinished || homeScore == null || awayScore == null) {
      return MadridResult.none;
    }
    final mine = madridScore!;
    final theirs = opponentScore!;
    if (mine > theirs) return MadridResult.win;
    if (mine < theirs) return MadridResult.loss;
    return MadridResult.draw;
  }

  Match copyWith({
    MatchStatus? status,
    int? homeScore,
    int? awayScore,
    int? minute,
    List<MatchEvent>? events,
    TeamMatchStats? homeStats,
    TeamMatchStats? awayStats,
    List<Player>? homeLineup,
    List<Player>? awayLineup,
  }) {
    return Match(
      id: id,
      home: home,
      away: away,
      kickoff: kickoff,
      status: status ?? this.status,
      competitionCode: competitionCode,
      homeScore: homeScore ?? this.homeScore,
      awayScore: awayScore ?? this.awayScore,
      minute: minute ?? this.minute,
      stage: stage,
      venue: venue,
      events: events ?? this.events,
      homeStats: homeStats ?? this.homeStats,
      awayStats: awayStats ?? this.awayStats,
      homeLineup: homeLineup ?? this.homeLineup,
      awayLineup: awayLineup ?? this.awayLineup,
    );
  }

  /// Indique si le détail (compos/stats/faits) a déjà été chargé.
  bool get hasDetail =>
      homeLineup.isNotEmpty || homeStats != null || events.isNotEmpty;
}
