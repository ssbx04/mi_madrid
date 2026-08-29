/// Type d'événement d'un match.
enum MatchEventType { goal, ownGoal, penalty, yellowCard, redCard, substitution }

/// Fait de jeu (but, carton, changement) situé dans le temps.
class MatchEvent {
  final MatchEventType type;
  final int minute;
  final String playerName;
  final String? assistName;
  final int teamId; // équipe concernée (id ESPN)

  const MatchEvent({
    required this.type,
    required this.minute,
    required this.playerName,
    required this.teamId,
    this.assistName,
  });

  bool get isGoal =>
      type == MatchEventType.goal ||
      type == MatchEventType.ownGoal ||
      type == MatchEventType.penalty;

  /// Traduit un libellé de type ESPN en type interne.
  static MatchEventType? typeFromEspn(String raw) {
    final t = raw.toLowerCase();
    if (t.contains('own')) return MatchEventType.ownGoal;
    if (t.contains('penalty') && t.contains('goal')) {
      return MatchEventType.penalty;
    }
    if (t.contains('goal')) return MatchEventType.goal;
    if (t.contains('yellow')) return MatchEventType.yellowCard;
    if (t.contains('red')) return MatchEventType.redCard;
    if (t.contains('substitution')) return MatchEventType.substitution;
    return null;
  }
}
