import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_madrid/models/player.dart';
import 'package:mi_madrid/theme/app_theme.dart';
import 'package:mi_madrid/widgets/player_card.dart';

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
    await _loadFont('Sora', [
      'assets/fonts/Sora-Bold.ttf',
      'assets/fonts/Sora-ExtraBold.ttf',
    ]);
  });

  testWidgets('rendu de la carte joueur', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 0.72,
                    child: PlayerCard(
                      player: Player(
                        id: 231388,
                        name: 'Kylian Mbappé',
                        position: 'F',
                        jersey: 10,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 0.72,
                    child: PlayerCard(
                      player: Player(
                        id: 291281,
                        name: 'Jude Bellingham',
                        position: 'M',
                        jersey: 5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(Row),
      matchesGoldenFile('goldens/player_card.png'),
    );
  });
}
