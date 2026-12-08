import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('alle Schrift- und Bild-Assets sind ladbar', () async {
    const assets = [
      'fonts/Fredoka.ttf',
      'fonts/NunitoSans.ttf',
      'logos/scrubbit-logo.png',
      'logos/frosch-kopf.png',
      'logos/yay.png',
      'knoepfe/geschafft.png',
      'knoepfe/geschafft-inaktiv.png',
      'knoepfe/wichtig.png',
      'knoepfe/wichtig-inaktiv.png',
      'knoepfe/done-haken.png',
      'knoepfe/done-haken-inaktiv.png',
      'knoepfe/x.png',
      'knoepfe/frosch-yay.gif',
    ];
    for (final asset in assets) {
      final data = await rootBundle.load('assets/$asset');
      expect(data.lengthInBytes, greaterThan(0), reason: asset);
    }
  });
}
