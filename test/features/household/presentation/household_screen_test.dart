import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_template/app/router/routes.dart';
import 'package:flutter_template/core/network/network.dart';
import 'package:flutter_template/features/household/application/household_provider.dart';
import 'package:flutter_template/features/household/data/household.dart';
import 'package:flutter_template/features/household/data/household_member.dart';
import 'package:flutter_template/features/household/data/join_request.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../test_app.dart';
import '../fake_household_repository.dart';

void main() {
  Future<void> pump(WidgetTester tester, FakeHouseholdRepository fake) async {
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.household.path,
        overrides: [householdRepositoryProvider.overrideWithValue(fake)],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'ohne Haushalt: Formular und Liste mit Beitreten/Anfragen/Angefragt',
    (tester) async {
      final fake = FakeHouseholdRepository(
        households: [
          Household(
            id: 'open-1',
            name: 'WG Offen',
            joinMode: HouseholdJoinMode.open,
            memberCount: 3,
            myStatus: MembershipStatus.none,
          ),
          Household(
            id: 'req-1',
            name: 'WG Anfrage',
            joinMode: HouseholdJoinMode.request,
            memberCount: 2,
            myStatus: MembershipStatus.none,
          ),
          Household(
            id: 'req-2',
            name: 'WG Schon Angefragt',
            joinMode: HouseholdJoinMode.request,
            memberCount: 5,
            myStatus: MembershipStatus.pending,
          ),
        ],
      );
      await pump(tester, fake);

      expect(find.text('Neuen Haushalt anlegen'), findsOneWidget);
      expect(find.text('Andere Haushalte'), findsOneWidget);
      expect(find.text('WG Offen'), findsOneWidget);
      expect(find.text('3 Mitglieder'), findsOneWidget);
      expect(find.text('WG Anfrage'), findsOneWidget);
      expect(find.text('2 Mitglieder'), findsOneWidget);
      expect(find.text('5 Mitglieder'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ListTile),
          matching: find.widgetWithText(FilledButton, 'Beitreten'),
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(OutlinedButton, 'Anfragen'), findsOneWidget);
      expect(find.text('Angefragt'), findsOneWidget);
    },
  );

  testWidgets('Beitreten ruft join und zeigt danach die Haushalt-Karte', (
    tester,
  ) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'open-1',
          name: 'WG Offen',
          joinMode: HouseholdJoinMode.open,
          memberCount: 3,
          myStatus: MembershipStatus.none,
        ),
      ],
    );
    await pump(tester, fake);

    await tester.tap(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.widgetWithText(FilledButton, 'Beitreten'),
      ),
    );
    await tester.pumpAndSettle();

    expect(fake.calls, contains('join:open-1'));
    expect(find.text('WG Offen'), findsOneWidget);
    expect(find.text('Mitglied'), findsOneWidget);
    expect(find.text('Verlassen'), findsOneWidget);
  });

  testWidgets('mit Haushalt: Karte mit Name, Rolle und Verlassen', (
    tester,
  ) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'own-1',
          name: 'Meine WG',
          joinMode: HouseholdJoinMode.open,
          memberCount: 4,
          myStatus: MembershipStatus.owner,
        ),
      ],
    );
    await pump(tester, fake);

    expect(find.text('Meine WG'), findsOneWidget);
    expect(find.text('Besitzer'), findsOneWidget);
    expect(find.text('Verlassen'), findsOneWidget);
    expect(find.text('Neuen Haushalt anlegen'), findsOneWidget);
  });

  testWidgets('Verlassen ruft leave', (tester) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'own-1',
          name: 'Meine WG',
          joinMode: HouseholdJoinMode.open,
          memberCount: 4,
          myStatus: MembershipStatus.owner,
        ),
      ],
    );
    await pump(tester, fake);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Verlassen'));
    await tester.pumpAndSettle();

    expect(fake.calls, contains('leave:own-1'));
  });

  testWidgets('Anlegen mit Name ruft create', (tester) async {
    final fake = FakeHouseholdRepository();
    await pump(tester, fake);

    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Neue WG');
    await tester.tap(find.widgetWithText(FilledButton, 'Anlegen'));
    await tester.pumpAndSettle();

    expect(fake.calls, contains('create:Neue WG'));
  });

  testWidgets('leere Liste zeigt Hinweis', (tester) async {
    final fake = FakeHouseholdRepository(households: []);
    await pump(tester, fake);

    expect(find.text('Noch keine Haushalte.'), findsOneWidget);
  });

  testWidgets('Repository-Fehler zeigt Fehlertext', (tester) async {
    final fake = FakeHouseholdRepository(
      error: const ServerException('kaputt'),
    );
    await pump(tester, fake);

    expect(find.text('kaputt'), findsOneWidget);
  });

  testWidgets(
    'ohne Haushalt: Code-Feld steht oben, Beitreten ruft joinByCode',
    (tester) async {
      final fake = FakeHouseholdRepository(
        households: [],
        codes: {'h9': 'ABCDEF12'},
      );
      await pump(tester, fake);

      final joinByCodeTitle = find.text('Beitreten mit Code');
      final createTitle = find.text('Neuen Haushalt anlegen');
      expect(joinByCodeTitle, findsOneWidget);
      expect(createTitle, findsOneWidget);
      expect(
        tester.getTopLeft(joinByCodeTitle).dy,
        lessThan(tester.getTopLeft(createTitle).dy),
      );

      await tester.enterText(find.byType(TextField).first, 'abcdef12');
      await tester.tap(find.widgetWithText(FilledButton, 'Beitreten'));
      await tester.pumpAndSettle();

      expect(fake.calls, contains('joinByCode:ABCDEF12'));
    },
  );

  testWidgets('falscher Code zeigt "Code ungültig."', (tester) async {
    final fake = FakeHouseholdRepository(households: []);
    await pump(tester, fake);

    await tester.enterText(find.byType(TextField).first, 'ZZZZZZZZ');
    await tester.tap(find.widgetWithText(FilledButton, 'Beitreten'));
    await tester.pumpAndSettle();

    expect(find.text('Code ungültig.'), findsOneWidget);
  });

  testWidgets('Owner sieht Code, Mitglieder und offene Anfragen', (
    tester,
  ) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'h1',
          name: 'Meine WG',
          joinMode: HouseholdJoinMode.open,
          memberCount: 2,
          myStatus: MembershipStatus.owner,
        ),
      ],
      members: {
        'h1': [
          const HouseholdMember(
            userId: 'u1',
            displayName: 'Anna',
            role: MembershipStatus.owner,
          ),
          const HouseholdMember(
            userId: 'u2',
            displayName: 'Bob',
            role: MembershipStatus.member,
          ),
        ],
      },
      requests: {
        'h1': [
          const JoinRequest(
            id: 'r1',
            householdId: 'h1',
            userId: '0123456789abcdef',
          ),
        ],
      },
      codes: {'h1': 'ABCDEF12'},
    );
    await pump(tester, fake);

    expect(find.text('Mitglied hinzufügen'), findsOneWidget);
    expect(find.text('ABCDEF12'), findsOneWidget);
    expect(find.text('Mitglieder'), findsOneWidget);
    expect(find.text('Anna'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Offene Anfragen'), findsOneWidget);
    expect(find.text('01234567'), findsOneWidget);
  });

  testWidgets('Kopieren zeigt "Code kopiert."', (tester) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => null,
        );
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'h1',
          name: 'Meine WG',
          joinMode: HouseholdJoinMode.open,
          memberCount: 1,
          myStatus: MembershipStatus.owner,
        ),
      ],
      codes: {'h1': 'ABCDEF12'},
    );
    await pump(tester, fake);

    await tester.tap(find.byTooltip('Kopieren'));
    await tester.pumpAndSettle();

    expect(find.text('Code kopiert.'), findsOneWidget);
  });

  testWidgets('Neu erzeugen fragt nach und ruft regenerateCode erst nach Ja', (
    tester,
  ) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'h1',
          name: 'Meine WG',
          joinMode: HouseholdJoinMode.open,
          memberCount: 1,
          myStatus: MembershipStatus.owner,
        ),
      ],
      codes: {'h1': 'ABCDEF12'},
    );
    await pump(tester, fake);

    await tester.tap(find.text('Neu erzeugen'));
    await tester.pumpAndSettle();

    expect(
      find.text('Der alte Code wird ungültig. Neuen Code erzeugen?'),
      findsOneWidget,
    );
    expect(fake.calls.any((c) => c.startsWith('regenerateCode:')), isFalse);

    await tester.tap(find.text('Ja'));
    await tester.pumpAndSettle();

    expect(fake.calls, contains('regenerateCode:h1'));
  });

  testWidgets('Bestätigen ruft approve und die Anfrage verschwindet', (
    tester,
  ) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'h1',
          name: 'Meine WG',
          joinMode: HouseholdJoinMode.open,
          memberCount: 1,
          myStatus: MembershipStatus.owner,
        ),
      ],
      requests: {
        'h1': [
          const JoinRequest(
            id: 'r1',
            householdId: 'h1',
            userId: '0123456789abcdef',
          ),
        ],
      },
    );
    await pump(tester, fake);

    expect(find.text('01234567'), findsOneWidget);

    await tester.tap(find.byTooltip('Bestätigen'));
    await tester.pumpAndSettle();

    expect(fake.calls, contains('approve:r1'));
    expect(find.text('01234567'), findsNothing);
  });

  testWidgets(
    'Entfernen ruft removeMember, Owner-Zeile hat keinen Entfernen-Knopf',
    (tester) async {
      final fake = FakeHouseholdRepository(
        households: [
          Household(
            id: 'h1',
            name: 'Meine WG',
            joinMode: HouseholdJoinMode.open,
            memberCount: 2,
            myStatus: MembershipStatus.owner,
          ),
        ],
        members: {
          'h1': [
            const HouseholdMember(
              userId: 'u1',
              displayName: 'Anna',
              role: MembershipStatus.owner,
            ),
            const HouseholdMember(
              userId: 'u2',
              displayName: 'Bob',
              role: MembershipStatus.member,
            ),
          ],
        },
      );
      await pump(tester, fake);

      expect(find.byTooltip('Entfernen'), findsOneWidget);

      await tester.tap(find.byTooltip('Entfernen'));
      await tester.pumpAndSettle();

      expect(fake.calls, contains('removeMember:h1:u2'));
    },
  );

  testWidgets('Mitglied sieht Mitgliederliste ohne Code und kann verlassen', (
    tester,
  ) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'h1',
          name: 'Meine WG',
          joinMode: HouseholdJoinMode.open,
          memberCount: 2,
          myStatus: MembershipStatus.member,
        ),
      ],
      members: {
        'h1': [
          const HouseholdMember(
            userId: 'u1',
            displayName: 'Anna',
            role: MembershipStatus.owner,
          ),
          const HouseholdMember(
            userId: 'u2',
            displayName: 'Bob',
            role: MembershipStatus.member,
          ),
        ],
      },
    );
    await pump(tester, fake);

    expect(find.text('Mitglied hinzufügen'), findsNothing);
    expect(find.text('Anna'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Verlassen'), findsOneWidget);
  });

  testWidgets('Angefragt zeigt Zurückziehen und ruft withdrawRequest', (
    tester,
  ) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'req-1',
          name: 'WG Angefragt',
          joinMode: HouseholdJoinMode.request,
          memberCount: 2,
          myStatus: MembershipStatus.pending,
        ),
      ],
    );
    await pump(tester, fake);

    expect(find.text('Angefragt'), findsOneWidget);

    await tester.tap(find.text('Zurückziehen'));
    await tester.pumpAndSettle();

    expect(fake.calls, contains('withdrawRequest:req-1'));
  });

  testWidgets('zwei eigene Haushalte zeigen zwei Karten', (tester) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'h1',
          name: 'WG Eins',
          joinMode: HouseholdJoinMode.open,
          memberCount: 2,
          myStatus: MembershipStatus.owner,
        ),
        Household(
          id: 'h2',
          name: 'WG Zwei',
          joinMode: HouseholdJoinMode.open,
          memberCount: 3,
          myStatus: MembershipStatus.member,
        ),
      ],
    );
    await pump(tester, fake);

    expect(find.text('WG Eins'), findsOneWidget);
    expect(find.text('WG Zwei'), findsOneWidget);
    expect(find.text('Besitzer'), findsOneWidget);
    expect(find.text('Mitglied'), findsOneWidget);
  });

  testWidgets(
    'mit Haushalt: andere Haushalte stehen darunter, eigener nicht in der Liste',
    (tester) async {
      final fake = FakeHouseholdRepository(
        households: [
          Household(
            id: 'own-1',
            name: 'Meine WG',
            joinMode: HouseholdJoinMode.open,
            memberCount: 2,
            myStatus: MembershipStatus.owner,
          ),
          Household(
            id: 'foreign-1',
            name: 'Fremde WG',
            joinMode: HouseholdJoinMode.request,
            memberCount: 5,
            myStatus: MembershipStatus.none,
          ),
        ],
      );
      await pump(tester, fake);

      expect(find.text('Meine WG'), findsOneWidget);
      expect(find.text('Fremde WG'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Anfragen'), findsOneWidget);
      expect(find.text('Andere Haushalte'), findsOneWidget);
    },
  );

  testWidgets('mit Haushalt: Anfragen aus der Liste ruft request', (
    tester,
  ) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'own-1',
          name: 'Meine WG',
          joinMode: HouseholdJoinMode.open,
          memberCount: 2,
          myStatus: MembershipStatus.owner,
        ),
        Household(
          id: 'foreign-1',
          name: 'Fremde WG',
          joinMode: HouseholdJoinMode.request,
          memberCount: 5,
          myStatus: MembershipStatus.none,
        ),
      ],
    );
    await pump(tester, fake);

    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Anfragen'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Anfragen'));
    await tester.pumpAndSettle();

    expect(fake.calls, contains('request:foreign-1'));
    expect(find.text('Angefragt'), findsOneWidget);
  });

  testWidgets('Fehler beim Laden der Mitglieder zeigt Text in der Karte', (
    tester,
  ) async {
    final fake = FakeHouseholdRepository(
      households: [
        Household(
          id: 'h1',
          name: 'Meine WG',
          joinMode: HouseholdJoinMode.open,
          memberCount: 2,
          myStatus: MembershipStatus.member,
        ),
      ],
      membersError: const ServerException('kaputt'),
    );
    await pump(tester, fake);

    expect(find.text('Meine WG'), findsOneWidget);
    expect(find.text('kaputt'), findsOneWidget);
  });
}
