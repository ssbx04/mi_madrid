
/// Joueur de l'effectif ou d'une composition.
class Player {
  final int id;
  final String name;
  final String position; // abréviation ESPN (G, D, M, F)
  final int? jersey;
  final String? flagUrl; // drapeau du pays (ESPN n'a pas de portraits foot)
  final String? nationality; // déjà traduit en français
  final String? countryCode; // abréviation ESPN (ex. BEL)
  final int? age;
  final bool starter; // titulaire (dans le contexte d'une compo)

  const Player({
    required this.id,
    required this.name,
    required this.position,
    this.jersey,
    this.flagUrl,
    this.nationality,
    this.countryCode,
    this.age,
    this.starter = false,
  });

  /// Libellé français du poste.
  String get positionLabel => switch (position.toUpperCase()) {
        'G' || 'GK' => 'Gardien',
        'D' || 'DF' => 'Défenseur',
        'M' || 'MF' => 'Milieu',
        'F' || 'FW' => 'Attaquant',
        _ => position,
      };

  /// Pluriel du poste — « milieux » et non « milieus ».
  String get positionPlural => switch (position.toUpperCase()) {
        'G' || 'GK' => 'Gardiens',
        'D' || 'DF' => 'Défenseurs',
        'M' || 'MF' => 'Milieux',
        'F' || 'FW' => 'Attaquants',
        _ => position,
      };

  /// Regroupement pour l'écran Effectif.
  int get positionOrder => switch (position.toUpperCase()) {
        'G' || 'GK' => 0,
        'D' || 'DF' => 1,
        'M' || 'MF' => 2,
        'F' || 'FW' => 3,
        _ => 4,
      };

  factory Player.fromEspnAthlete(Map<String, dynamic> json,
      {bool starter = false}) {
    final pos = json['position'];
    return Player(
      id: int.tryParse('${json['id']}') ?? 0,
      name: (json['displayName'] ?? json['fullName'] ?? '?') as String,
      position: pos is Map<String, dynamic>
          ? ((pos['abbreviation'] ?? pos['name'] ?? '') as String)
          : '',
      jersey: int.tryParse('${json['jersey']}'),
      flagUrl: (json['flag'] as Map<String, dynamic>?)?['href'] as String?,
      nationality: _frenchCountry(
        (json['citizenshipCountry'] as Map<String, dynamic>?)?['abbreviation']
            as String?,
        json['citizenship'] as String?,
      ),
      countryCode:
          (json['citizenshipCountry'] as Map<String, dynamic>?)?['abbreviation']
              as String?,
      age: json['age'] as int?,
      starter: starter,
    );
  }

  /// Nom français du pays, avec repli sur le libellé anglais d'ESPN.
  static String? _frenchCountry(String? code, String? english) {
    if (code != null && _countries.containsKey(code)) return _countries[code];
    return english;
  }

  static const Map<String, String> _countries = {
    'ESP': 'Espagne', 'FRA': 'France', 'BRA': 'Brésil', 'ARG': 'Argentine',
    'POR': 'Portugal', 'GER': 'Allemagne', 'NED': 'Pays-Bas', 'BEL': 'Belgique',
    'ENG': 'Angleterre', 'ITA': 'Italie', 'CRO': 'Croatie', 'URU': 'Uruguay',
    'UKR': 'Ukraine', 'TUR': 'Turquie', 'MOR': 'Maroc', 'MAR': 'Maroc',
    'CIV': 'Côte d\'Ivoire', 'SEN': 'Sénégal', 'CMR': 'Cameroun',
    'NGA': 'Nigéria', 'ALG': 'Algérie', 'EGY': 'Égypte', 'GHA': 'Ghana',
    'MLI': 'Mali', 'COD': 'RD Congo', 'AUT': 'Autriche', 'SUI': 'Suisse',
    'DEN': 'Danemark', 'SWE': 'Suède', 'NOR': 'Norvège', 'POL': 'Pologne',
    'SRB': 'Serbie', 'CZE': 'Tchéquie', 'WAL': 'Pays de Galles',
    'SCO': 'Écosse', 'IRL': 'Irlande', 'USA': 'États-Unis', 'MEX': 'Mexique',
    'CAN': 'Canada', 'COL': 'Colombie', 'CHI': 'Chili', 'PAR': 'Paraguay',
    'PER': 'Pérou', 'ECU': 'Équateur', 'JPN': 'Japon', 'KOR': 'Corée du Sud',
    'AUS': 'Australie', 'RSA': 'Afrique du Sud', 'GRE': 'Grèce',
    'HUN': 'Hongrie', 'ROU': 'Roumanie', 'RUS': 'Russie', 'FIN': 'Finlande',
  };
}
