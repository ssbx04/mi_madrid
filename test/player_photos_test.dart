import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mi_madrid/data/player_photos.dart';

/// Les captures ne rendent pas les images d'asset : sans ce test, un chemin
/// erroné dans la table passerait inaperçu jusqu'à l'appareil.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('chaque photo déclarée existe dans le bundle', () async {
    for (final path in PlayerPhotos.available) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(0), reason: path);
    }
  });

  test('le tirage est déterministe et couvre la liste', () {
    expect(PlayerPhotos.available, hasLength(26));
    expect(PlayerPhotos.pick(6), PlayerPhotos.pick(6));
    final drawn = {for (var i = 0; i < 26; i++) PlayerPhotos.pick(i)};
    expect(drawn.length, 26);
  });
}
