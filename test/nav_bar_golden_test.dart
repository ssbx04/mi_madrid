import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_madrid/theme/app_theme.dart';
import 'package:mi_madrid/widgets/app_nav_bar.dart';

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

  testWidgets('rendu de la barre de navigation', (tester) async {
    tester.view.physicalSize = const Size(1170, 260);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: Scaffold(
          body: const SizedBox.shrink(),
          bottomNavigationBar: AppNavBar(
            items: const [
              NavItem(label: 'Accueil', asset: 'assets/icons/home.svg'),
              NavItem(label: 'Matchs', asset: 'assets/icons/fixture.svg'),
              NavItem(label: 'Effectif', asset: 'assets/icons/jersey.svg'),
              NavItem(label: 'Classement', asset: 'assets/icons/ranking.svg'),
            ],
            index: 0,
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(AppNavBar),
      matchesGoldenFile('goldens/nav_bar.png'),
    );
  });
}
