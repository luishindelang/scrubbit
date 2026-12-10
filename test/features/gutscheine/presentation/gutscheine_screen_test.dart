import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/app.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/gutscheine/gutschein.dart';
import 'package:scrubbit/core/gutscheine/gutscheine_repository.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/punkte/punkte_repository.dart';
import 'package:scrubbit/features/gutscheine/presentation/gutschein_ticket.dart';

import '../../../core/gutscheine/fake_gutscheine_repository.dart';
import '../../../core/household/fake_household_repository.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import '../../../core/punkte/fake_punkte_repository.dart';
import '../../../test_app.dart';

void main() {
  const tablet = Size(1440, 960);
  const handy = Size(390, 844);
  const hochkant = Size(800, 1000);

  final einloesungen = [
    Einloesung(
      id: 'e1',
      userId: 'u2',
      am: DateTime(2026, 12, 3),
      kosten: 15,
      gutscheinId: 'g1',
      titel: 'Kaffee',
      emoji: '☕',
    ),
    Einloesung(
      id: 'e2',
      userId: 'u1',
      am: DateTime(2026, 12, 2),
      kosten: 20,
      titel: null,
    ),
  ];

  Future<void> pump(
    WidgetTester tester, {
    Size size = tablet,
    bool kind = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.gutscheine.path,
        overrides: [
          currentHouseholdProvider.overrideWithValue(const AsyncData(anna)),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          punkteRepositoryProvider.overrideWithValue(
            FakePunkteRepository(punkte: {'u1': 20, 'u2': 5}),
          ),
          gutscheineRepositoryProvider.overrideWithValue(
            FakeGutscheineRepository(einloesungen: einloesungen),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    if (kind) {
      ProviderScope.containerOf(
        tester.element(find.byType(App)),
      ).read(modusProvider.notifier).sperren();
      await tester.pumpAndSettle();
    }
  }

  testWidgets('zeigt Titel, Personenwahl, Tickets und Verlauf', (tester) async {
    await pump(tester);
    expect(find.widgetWithText(AppBar, 'Gutscheine'), findsOneWidget);
    expect(find.text('Wer löst ein?'), findsOneWidget);
    expect(find.byType(GutscheinTicket), findsNWidgets(2));
    expect(find.text('Verlauf'), findsOneWidget);
    expect(find.text('Gelöschter Gutschein'), findsOneWidget);
    expect(find.text('Am beliebtesten'), findsOneWidget);
  });

  testWidgets('Personenwechsel ändert, was fehlt', (tester) async {
    await pump(tester);
    // alex hat 20: beide Tickets einlösbar.
    expect(find.text('Einlösen'), findsNWidgets(2));
    await tester.tap(
      find.descendant(of: find.byType(ChoiceChip), matching: find.text('Bea')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fehlen 10'), findsOneWidget);
    expect(find.text('Fehlen 15'), findsOneWidget);
    expect(find.text('Einlösen'), findsNothing);
  });

  testWidgets('Tipp auf ein Ticket öffnet das Einlösen', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Kaffee').first);
    await tester.pumpAndSettle();
    expect(find.text('Gutschein einlösen?'), findsOneWidget);
  });

  testWidgets('Eltern sehen „+“ und Stift, Kinder nicht', (tester) async {
    await pump(tester);
    expect(find.byTooltip('Neuer Gutschein'), findsOneWidget);
    expect(find.byIcon(Icons.edit_outlined), findsNWidgets(2));
    await tester.tap(find.byTooltip('Neuer Gutschein'));
    await tester.pumpAndSettle();
    // Tablet: Leiste rechts wie bei den Aufgaben, kein Sheet.
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('Kinder-Modus blendet „+“ und Stift aus', (tester) async {
    await pump(tester, kind: true);
    expect(find.byTooltip('Neuer Gutschein'), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
  });

  testWidgets('Tablet: 4 Tickets nebeneinander, Verlauf in Spalten', (
    tester,
  ) async {
    await pump(tester);
    final a = tester.getTopLeft(find.byType(GutscheinTicket).first);
    final b = tester.getTopLeft(find.byType(GutscheinTicket).last);
    expect(a.dy, b.dy);
    expect(find.text('Noch nichts eingelöst'), findsOneWidget);
  });

  testWidgets('Handy: Tickets untereinander, Verlauf als Liste', (
    tester,
  ) async {
    await pump(tester, size: handy);
    final a = tester.getTopLeft(find.byType(GutscheinTicket).first);
    final b = tester.getTopLeft(find.byType(GutscheinTicket).last);
    expect(b.dy, greaterThan(a.dy));
    expect(find.text('Bea · 3. Dez.'), findsOneWidget);
  });

  testWidgets(
    'Tablet hochkant (800 px): 2 Tickets nebeneinander, Verlauf in Spalten',
    (tester) async {
      await pump(tester, size: hochkant);
      final a = tester.getTopLeft(find.byType(GutscheinTicket).first);
      final b = tester.getTopLeft(find.byType(GutscheinTicket).last);
      expect(a.dy, b.dy);
      expect(b.dx, greaterThan(a.dx));
      expect(find.text('Noch nichts eingelöst'), findsOneWidget);
      expect(find.text('Bea · 3. Dez.'), findsNothing);
    },
  );

  testWidgets('Person ohne Einlösung zeigt 0 statt −0', (tester) async {
    await pump(tester);
    expect(find.text('−0'), findsNothing);
    expect(find.text('0'), findsWidgets);
  });
}
