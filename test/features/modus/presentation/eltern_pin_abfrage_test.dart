import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/features/modus/data/pin_repository.dart';
import 'package:scrubbit/features/modus/presentation/eltern_pin_abfrage.dart';

import '../../../core/household/fake_household_repository.dart';
import '../../../test_app.dart';
import 'schloss_knopf_test.dart' show FakePinRepository;

void main() {
  Future<BuildContext> start(
    WidgetTester tester, {
    required bool mitHaushalt,
    FakePinRepository? pin,
  }) async {
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          currentHouseholdProvider.overrideWithValue(
            AsyncData(mitHaushalt ? anna : null),
          ),
          pinRepositoryProvider.overrideWithValue(
            pin ?? FakePinRepository(pin: '1234'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    return tester.element(find.byType(Scaffold).first);
  }

  Future<void> gibEin(WidgetTester tester, String ziffern) async {
    for (final z in ziffern.split('')) {
      await tester.tap(find.text(z));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip('Entsperren'));
    await tester.pumpAndSettle();
  }

  testWidgets('ohne Haushalt liefert die Abfrage false ohne Dialog', (
    tester,
  ) async {
    final context = await start(tester, mitHaushalt: false);

    final ergebnis = await elternPinAbfragen(context);

    expect(ergebnis, isFalse);
    expect(find.text('PIN eingeben'), findsNothing);
  });

  testWidgets('richtige PIN liefert true und schließt den Dialog', (
    tester,
  ) async {
    final context = await start(tester, mitHaushalt: true);
    final ergebnis = elternPinAbfragen(context);
    await tester.pumpAndSettle();

    await gibEin(tester, '1234');

    expect(await ergebnis, isTrue);
    expect(find.text('PIN eingeben'), findsNothing);
  });

  testWidgets('falsche PIN zeigt Fehler und der Dialog bleibt offen', (
    tester,
  ) async {
    final context = await start(tester, mitHaushalt: true);
    var fertig = false;
    elternPinAbfragen(context).then((_) => fertig = true);
    await tester.pumpAndSettle();

    await gibEin(tester, '9999');

    expect(find.text('Falsche PIN'), findsOneWidget);
    expect(find.text('PIN eingeben'), findsOneWidget);
    expect(fertig, isFalse);
  });
}
