import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/datum/datums_auswahl.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/kategorien/kategorien_repository.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/widgets/bild_knopf.dart';
import 'package:scrubbit/features/aufgaben/presentation/aufgabe_formular.dart';

import '../../core/aufgaben/fake_aufgaben_repository.dart';
import '../../core/household/fake_household_repository.dart';
import '../../core/kategorien/fake_kategorien_repository.dart';
import '../../core/nutzer/fake_members_repository.dart';
import '../../test_app.dart';

void main() {
  testWidgets(
    'showAufgabeFormular(datum:) öffnet mit Wann = Datum und dem Tag',
    (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = FakeAufgabenRepository();
      await tester.pumpWidget(
        await buildTestApp(
          overrides: [
            uhrProvider.overrideWithValue(() => DateTime(2026, 12, 7)),
            householdRepositoryProvider.overrideWithValue(
              FakeHouseholdRepository([anna]),
            ),
            membersRepositoryProvider.overrideWithValue(
              FakeMembersRepository(),
            ),
            kategorienRepositoryProvider.overrideWithValue(
              FakeKategorienRepository(),
            ),
            aufgabenRepositoryProvider.overrideWithValue(repository),
          ],
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Scaffold).first);

      final tag = DateTime(2026, 12, 15);
      showAufgabeFormular(context, datum: tag);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('aufgabe-emoji')), '🧹');
      await tester.enterText(
        find.byKey(const ValueKey('aufgabe-name')),
        'Fegen',
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const ValueKey('pille-wann')),
          matching: find.textContaining('15'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Weiter'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate((w) => w is BildKnopf && w.label == 'Speichern'),
      );
      await tester.pumpAndSettle();

      final a = repository.angelegt.single;
      expect(a.wann, Wann.datum);
      expect(a.tage, [DateTimeRange(start: tag, end: tag)]);
    },
  );
}
