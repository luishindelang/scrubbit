import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/push/push_ziel.dart';

void main() {
  test('aufgabe_id ergibt den Kalender-Link', () {
    expect(pushZiel({'aufgabe_id': 'abc'}), '/kalender?aufgabe=abc');
  });

  test('Sonderzeichen der id werden URL-kodiert', () {
    expect(
      pushZiel({'aufgabe_id': 'a b&c=d'}),
      '/kalender?aufgabe=${Uri.encodeQueryComponent('a b&c=d')}',
    );
  });

  test('leere aufgabe_id ergibt null', () {
    expect(pushZiel({'aufgabe_id': ''}), isNull);
  });

  test('fehlende aufgabe_id ergibt null', () {
    expect(pushZiel({}), isNull);
  });

  test('aufgabe_id null ergibt null', () {
    expect(pushZiel({'aufgabe_id': null}), isNull);
  });
}
