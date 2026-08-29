import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

/// Aperçu des icônes rendues par Flutter : les rasteriseurs en ligne de
/// commande ignorent les `clip-path` et donnent une image trompeuse.
void main() {
  testWidgets('aperçu des icônes', (tester) async {
    tester.view.physicalSize = const Size(1200, 340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ColoredBox(
          color: const Color(0xFFDDDDDD),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final n in ['home', 'fixture', 'jersey', 'ranking'])
                SvgPicture.asset('assets/icons/$n.svg', width: 84, height: 84),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(Row),
      matchesGoldenFile('goldens/icons.png'),
    );
  });
}
