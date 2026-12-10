import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/features/start/domain/neuigkeiten_gruppen.dart';

import '../../../core/neuigkeiten/fake_neuigkeiten_repository.dart';

void main() {
  test('neueste zuerst, je Tag eine Gruppe', () {
    final gruppen = neuigkeitenNachTag([
      neuigkeit('alt', am: DateTime(2025, 7, 22, 18, 20)),
      neuigkeit('frueh', am: DateTime(2025, 7, 23, 9, 40)),
      neuigkeit('spaet', am: DateTime(2025, 7, 23, 11, 5)),
    ]);
    expect(
      [for (final g in gruppen) g.tag],
      [DateTime(2025, 7, 23), DateTime(2025, 7, 22)],
    );
    expect([for (final n in gruppen.first.eintraege) n.id], ['spaet', 'frueh']);
  });

  test('leere Liste gibt keine Gruppen', () {
    expect(neuigkeitenNachTag([]), isEmpty);
  });
}
