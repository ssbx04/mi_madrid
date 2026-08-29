/// Association explicite entre un joueur de l'effectif et sa photo détourée.
///
/// Volontairement **manuelle et par identifiant ESPN** : un appariement
/// automatique par nom se trompe silencieusement (« BRAHIM » correspond aussi
/// à *Ibrahima* Konaté), et une mauvaise photo sur une fiche joueur est le
/// genre d'erreur qu'on ne repère pas en relisant du code. L'identifiant est
/// stable, contrairement au nom qu'ESPN réécrit parfois (« Vinícius Júnior »
/// / « Vinicius Jr »). À reprendre à chaque mercato.
class PlayerPhotos {
  PlayerPhotos._();

  static const String _dir = 'assets/players';

  /// Silhouette générique, affichée quand la photo d'un joueur manque.
  static const String silhouette = '$_dir/SILHOUETTE.png';

  static const Map<int, String> _byAthleteId = {
    // Gardiens
    134283: '$_dir/COURTOIS_POSE_1500X2000.webp', // Thibaut Courtois (1)
    257237: '$_dir/LUNIN_POSE_1500X2000.webp', // Andriy Lunin (13)
    // Défenseurs
    169438: '$_dir/RUDIGER_POSE_1500X2000.webp', // Antonio Rüdiger (22)
    213248: '$_dir/DUMFRIES_POSE_1500X2000.webp', // Denzel Dumfries (24)
    217475: '$_dir/MENDY_POSE_1500X2000.webp', // Ferland Mendy (23)
    223532: '$_dir/TRENT_POSE_1500X2000.webp', // Trent Alexander-Arnold (12)
    228402: '$_dir/MILITAO_POSE_1500X2000.webp', // Éder Militão (3)
    251634: '$_dir/KONATE_POSE_1500X2000.webp', // Ibrahima Konaté (16)
    259910: '$_dir/CUCURELLA_POSE_1500X2000.webp', // Marc Cucurella (17)
    310637: '$_dir/CARRERAS_POSE_1500X2000.webp', // Álvaro Carreras (18)
    356000: '$_dir/HUIJSEN_POSE_1500X2000.webp', // Dean Huijsen (4)
    388338: '$_dir/ASENCIO_POSE_1500X2000.webp', // Raúl Asencio (2)
    // Milieux
    // Le fichier porte une coquille (« BERRNARDO »), conservée telle quelle.
    199833: '$_dir/BERRNARDO-SILVA_POSE_1500X2000.webp', // Bernardo Silva (20)
    235818: '$_dir/VALVERDE_POSE_1500X2000.webp', // Federico Valverde (8)
    246532: '$_dir/BRAHIM_POSE_1500X2000.webp', // Brahim Díaz (21)
    265919: '$_dir/TCHOUAMENI_POSE_1500X2000.webp', // Aurélien Tchouaméni (14)
    285150: '$_dir/CAMAVINGA_POSE_1500X2000.webp', // Eduardo Camavinga (6)
    291281: '$_dir/BELLINGHAM_POSE_1500X2000.webp', // Jude Bellingham (5)
    310452: '$_dir/ARDA_POSE_1500X2000.webp', // Arda Güler (15)
    409019: '$_dir/THIAGO_POSE_1500X2000.webp', // Thiago Pitarch (27)
    // Attaquants
    231388: '$_dir/MBAPPE_POSE_1500X2000.webp', // Kylian Mbappé (10)
    252107: '$_dir/VINI_POSE_1500X2000.webp', // Vinícius Júnior (7)
    267804: '$_dir/RODRYGO_POSE_1500X2000.webp', // Rodrygo (11)
    346612: '$_dir/ENDRICK_POSE_1500X2000.webp', // Endrick (9)
    380286: '$_dir/ESPI_POSE_1500X2000.webp', // Carlos Espí (19)
    402479: '$_dir/YAN-DIOMANDE_POSE_1500X2000.webp', // Yan Diomande (25)

    // Sans photo à ce jour, la silhouette prend le relais :
    // 350351 Sergio Mestre (26), 330352 Mario Rivas (33),
    // 415478 Jorge Cestero (29), 3117407 Alexis Ciria (36).
  };

  /// Chemin de la photo du joueur, ou la silhouette générique à défaut.
  static String forAthlete(int athleteId) =>
      _byAthleteId[athleteId] ?? silhouette;

  /// Toutes les photos disponibles, ordonnées : sert à en tirer une au sort
  /// de façon reproductible (même match, même joueur).
  static List<String> get available =>
      _byAthleteId.values.toList(growable: false);

  /// Joueur tiré de façon déterministe à partir d'une graine (l'id du match) :
  /// il ne change pas à chaque rafraîchissement de l'écran.
  static int? pickAthlete(int seed) {
    final ids = _byAthleteId.keys.toList(growable: false);
    if (ids.isEmpty) return null;
    return ids[seed.abs() % ids.length];
  }

  /// Photo correspondant au tirage.
  static String pick(int seed) {
    final id = pickAthlete(seed);
    return id == null ? silhouette : forAthlete(id);
  }

  /// Vrai si le joueur a une vraie photo — la mise en page peut s'adapter,
  /// une silhouette ne méritant pas le même traitement qu'un portrait.
  static bool has(int athleteId) => _byAthleteId.containsKey(athleteId);
}
