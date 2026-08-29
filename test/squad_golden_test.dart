import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_madrid/data/real_madrid_api.dart';
import 'package:mi_madrid/models/competition.dart';
import 'package:mi_madrid/models/match.dart';
import 'package:mi_madrid/models/player.dart';
import 'package:mi_madrid/screens/squad_screen.dart';
import 'package:mi_madrid/state/app_state.dart';
import 'package:mi_madrid/theme/app_theme.dart';
import 'package:provider/provider.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    loader.addFont(
      File(path).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  }
  await loader.load();
}

class _FakeApi extends RealMadridApi {
  @override
  Future<List<Match>> loadSeasonMatches({int? season}) async => const [];

  @override
  Future<Standing?> loadStanding(Competition competition) async => null;

  @override
  Future<List<Player>> loadSquad() async => const [
        Player(id: 134283, name: 'Thibaut Courtois', position: 'G', jersey: 1),
        Player(id: 257237, name: 'Andriy Lunin', position: 'G', jersey: 13),
        Player(id: 169438, name: 'Antonio Rüdiger', position: 'D', jersey: 22),
        Player(id: 217475, name: 'Ferland Mendy', position: 'D', jersey: 23),
        Player(id: 291281, name: 'Jude Bellingham', position: 'M', jersey: 5),
        Player(id: 231388, name: 'Kylian Mbappé', position: 'F', jersey: 10),
      ];
}

void main() {
  setUpAll(() async {
    await _loadFont('Sora', [
      'assets/fonts/Sora-Bold.ttf',
      'assets/fonts/Sora-ExtraBold.ttf',
    ]);
  });

  testWidgets('rendu de l\'effectif', (tester) async {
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
          home: const Scaffold(body: SafeArea(child: SquadScreen())),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/squad.png'),
    );

    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
}
