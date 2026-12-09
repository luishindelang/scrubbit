import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/ueberfaellig.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';

void main() {
  // testWidgets statt fakeAsync: gleiche gefälschte Zeit, ohne Zusatzpaket.
  testWidgets('jetztProvider liefert uhr() sofort und nach 1 Minute neu', (
    tester,
  ) async {
    var uhr = DateTime(2025, 7, 23, 13, 59);
    final container = ProviderContainer(
      overrides: [uhrProvider.overrideWithValue(() => uhr)],
    );
    addTearDown(container.dispose);
    final werte = <DateTime>[];
    final sub = container.listen(
      jetztProvider,
      (_, n) => n.whenData(werte.add),
      fireImmediately: true,
    );

    await tester.pump();
    expect(werte, [DateTime(2025, 7, 23, 13, 59)]);

    uhr = DateTime(2025, 7, 23, 14, 0);
    await tester.pump(const Duration(minutes: 1));
    expect(werte.last, DateTime(2025, 7, 23, 14, 0));

    sub.close();
    container.dispose();
  });
}
