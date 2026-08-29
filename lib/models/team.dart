
/// Club de football (adversaire ou Real Madrid lui-même).
class Team {
  final int id;
  final String name;
  final String shortName;
  final String code; // abréviation ESPN (ex. RMA, BAR)
  final String? crestUrl; // écusson ESPN

  const Team({
    required this.id,
    required this.name,
    required this.shortName,
    required this.code,
    this.crestUrl,
  });

  /// Identifiant ESPN du Real Madrid.
  static const int realMadridId = 86;

  bool get isRealMadrid => id == realMadridId;

  /// Depuis un bloc `team` ESPN (scoreboard, standings ou fiche équipe).
  factory Team.fromEspn(Map<String, dynamic> json) {
    final apiName =
        (json['displayName'] ?? json['name'] ?? json['shortDisplayName'] ?? '?')
            as String;
    final short =
        (json['shortDisplayName'] ?? json['name'] ?? apiName) as String;
    final code = ((json['abbreviation'] as String?) ?? '').toUpperCase();

    // Le logo arrive en `logo` (scoreboard) ou en `logos[]` (fiche/standings).
    String? crest = json['logo'] as String?;
    if (crest == null) {
      final logos = json['logos'] as List<dynamic>?;
      if (logos != null && logos.isNotEmpty) {
        crest = (logos.first as Map<String, dynamic>)['href'] as String?;
      }
    }

    final id = int.tryParse('${json['id']}') ?? 0;
    return Team(
      id: id,
      name: _frenchNames[id] ?? apiName,
      shortName: _frenchNames[id] ?? short,
      code: code,
      crestUrl: crest,
    );
  }

  /// Noms français des clubs que l'API renvoie en anglais/espagnol.
  static const Map<int, String> _frenchNames = {
    86: 'Real Madrid',
    83: 'FC Barcelone',
    1068: 'Atlético Madrid',
    93: 'Séville FC',
    97: 'Athletic Bilbao',
    94: 'Real Betis',
    88: 'Valence CF',
    89: 'Villarreal',
    85: 'Celta Vigo',
    3842: 'Real Sociedad',
  };
}
