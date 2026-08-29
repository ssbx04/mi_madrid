import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mi_madrid/data/real_madrid_api.dart';
import 'package:mi_madrid/models/competition.dart';
import 'package:mi_madrid/models/match.dart';
import 'package:mi_madrid/models/player.dart';
import 'package:mi_madrid/models/team.dart';
import 'package:mi_madrid/screens/home_screen.dart';
import 'package:mi_madrid/state/app_state.dart';
import 'package:mi_madrid/theme/app_theme.dart';
import 'package:mi_madrid/util/clock.dart';
import 'package:provider/provider.dart';

const _madrid = Team(
  id: Team.realMadridId,
  name: 'Real Madrid',
  shortName: 'Real Madrid',
  code: 'RMA',
);

Team _t(int id, String name, String code) =>
    Team(id: id, name: name, shortName: name, code: code);

/// API de substitution : mêmes formes de données, aucune requête réseau.
class _FakeApi extends RealMadridApi {
  @override
  Future<List<Match>> loadSeasonMatches({int? season}) async {
    final now = DateTime(2026, 8, 28, 12);
    return [
      _played(1, _t(89, 'Villarreal', 'VIL'), now.subtract(const Duration(days: 18)), 4, 1, 'esp.1'),
      _played(2, _t(93, 'Séville FC', 'SEV'), now.subtract(const Duration(days: 12)), 1, 1, 'esp.1'),
      _played(3, _t(85, 'Celta Vigo', 'CEL'), now.subtract(const Duration(days: 8)), 0, 2, 'esp.1'),
      _played(4, _t(97, 'Athletic Bilbao', 'ATH'), now.subtract(const Duration(days: 5)), 3, 0, 'esp.1'),
      _played(5, _t(3842, 'Real Sociedad', 'RSO'), now.subtract(const Duration(days: 2)), 2, 0, 'esp.1'),
      _next(6, _madrid, _t(1000, 'Málaga', 'MAL'), now.add(const Duration(days: 2, hours: 5)), 'esp.1'),
      _next(7, _t(359, 'Arsenal', 'ARS'), _madrid, now.add(const Duration(days: 6)), 'uefa.champions'),
      _next(8, _madrid, _t(1068, 'Atlético Madrid', 'ATM'), now.add(const Duration(days: 9)), 'esp.1'),
      _next(9, _t(83, 'FC Barcelone', 'BAR'), _madrid, now.add(const Duration(days: 16)), 'esp.1'),
      _next(10, _madrid, _t(96, 'Getafe', 'GET'), now.add(const Duration(days: 21)), 'esp.copa_del_rey'),
    ];
  }

  static Match _next(int id, Team home, Team away, DateTime when, String comp) =>
      Match(
        id: id,
        home: home,
        away: away,
        kickoff: when,
        status: MatchStatus.scheduled,
        competitionCode: comp,
        venue: 'Santiago Bernabéu · Madrid',
      );

  static Match _played(int id, Team opp, DateTime when, int mine, int theirs,
      String comp) {
    final home = id.isEven;
    return Match(
      id: id,
      home: home ? _madrid : opp,
      away: home ? opp : _madrid,
      kickoff: when,
      status: MatchStatus.finished,
      competitionCode: comp,
      homeScore: home ? mine : theirs,
      awayScore: home ? theirs : mine,
    );
  }

  @override
  Future<List<Player>> loadSquad() async => const [
        // Le tirage sur le match 6 tombe sur cet identifiant.
        Player(id: 228402, name: 'Éder Militão', position: 'D', jersey: 3),
      ];

  @override
  Future<Standing?> loadStanding(Competition competition) async {
    if (competition.code != 'esp.1') return null;
    return Standing(
      competitionCode: 'esp.1',
      name: 'LaLiga',
      rows: [
        const StandingRow(
          team: _madrid,
          played: 5, win: 3, draw: 1, loss: 1,
          goalsFor: 10, goalsAgainst: 4, diff: 6, points: 10, rank: 2,
        ),
      ],
    );
  }
}

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    loader.addFont(
      File(path).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr', null);
    // `flutter test` ne charge PAS les polices déclarées dans pubspec.yaml :
    // sans ce chargement manuel, chaque glyphe est dessiné en rectangle plein.
    // Corollaire : cette capture ne prouve rien sur la déclaration pubspec —
    // seul le contenu de l'APK (FontManifest.json) en fait foi.
    await _loadFont('Sora', [
      'assets/fonts/Sora-Bold.ttf',
      'assets/fonts/Sora-ExtraBold.ttf',
    ]);
  });

  testWidgets('rendu de l\'accueil', (tester) async {
    // Sans horloge figée, le compte à rebours change à chaque exécution
    // et la capture ne peut plus servir de garde-fou.
    Clock.freeze(DateTime(2026, 8, 28, 12));
    addTearDown(() => Clock.freeze(null));

    tester.view.physicalSize = const Size(1170, 2100);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final state = AppState(api: _FakeApi());
    await state.init();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const Scaffold(body: SafeArea(child: HomeScreen())),
        ),
      ),
    );
    // On fige l'image une fois la secousse de démarrage retombée, sinon la
    // capture ne montre que du texte déformé.
    // On laisse l'apparition coordonnée et la secousse se terminer.
    // La grille d'attente des images doit d'abord se lever.
    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 400));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home.png'),
    );

    // Libère le minuteur de rafraîchissement live : `.value` ne dispose pas
    // l'état pour nous.
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
}
