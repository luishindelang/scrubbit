import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/features/modus/data/pin_aendern_repository.dart';
import 'package:scrubbit/features/modus/data/pin_repository.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';

import '../../../core/household/fake_household_repository.dart';
import '../../../test_app.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import 'pin_aendern_knopf_test.dart' show FakePinAendernRepository;
import 'schloss_knopf_test.dart' show FakePinRepository;

void main() {
  final vergessen = find.text('PIN vergessen?');
  final zu = find.byTooltip('Eltern-Modus entsperren');
  final offen = find.byTooltip('Kinder-Modus starten');
  final haken = find.widgetWithIcon(IconButton, Icons.check_rounded);
  final erfolg = find.widgetWithText(SnackBar, 'PIN geändert');

  late FakePinAendernRepository repository;
  setUp(() => repository = FakePinAendernRepository());

  Future<void> tippe(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> pump(WidgetTester tester, {String? location}) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: location,
        overrides: [
          hasSupabaseProvider.overrideWithValue(false),
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository(const [anna]),
          ),
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
          pinRepositoryProvider.overrideWithValue(
            FakePinRepository(pin: '1234'),
          ),
          pinAendernRepositoryProvider.overrideWithValue(repository),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Kinder-Modus an, Entsperr-Dialog offen, „PIN vergessen?“ getippt.
  Future<void> vergissBeimEntsperren(WidgetTester tester) async {
    await pump(tester);
    await tippe(tester, offen);
    await tippe(tester, zu);
    await tippe(tester, vergessen);
  }

  Future<void> gibCode(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    await tippe(tester, haken);
  }

  Future<void> gibNeuePin(WidgetTester tester) async {
    for (final ziffer in '5678'.split('')) {
      await tippe(
        tester,
        find.descendant(of: find.byType(Dialog), matching: find.text(ziffer)),
      );
    }
    await tippe(tester, haken);
  }

  testWidgets('beim Entsperren: Code, neue PIN, Eltern-Modus', (tester) async {
    await vergissBeimEntsperren(tester);
    expect(repository.gesendet, 1);
    await gibCode(tester);
    expect(vergessen, findsNothing);

    await gibNeuePin(tester);

    expect(repository.zurueckgesetzt, [('a', '5678')]);
    expect(offen, findsOneWidget);
    expect(erfolg, findsOneWidget);
  });

  testWidgets('beim PIN ändern: setzt zurück statt zu ändern', (tester) async {
    await pump(tester, location: AppRoute.nutzer.path);
    await tippe(tester, find.text('Eltern-PIN ändern'));
    await tippe(tester, vergessen);
    await gibCode(tester);

    await gibNeuePin(tester);

    expect(repository.zurueckgesetzt, [('a', '5678')]);
    expect(repository.geaendert, isEmpty);
    expect(erfolg, findsOneWidget);
  });

  testWidgets('Code abbrechen speichert nichts und entsperrt nicht', (
    tester,
  ) async {
    await vergissBeimEntsperren(tester);

    await tippe(tester, find.byTooltip('Abbrechen'));

    expect(repository.zurueckgesetzt, isEmpty);
    expect(zu, findsOneWidget);
  });

  testWidgets('kein Owner: Meldung und keine Mail', (tester) async {
    repository.owner = false;

    await vergissBeimEntsperren(tester);

    expect(
      find.text('Nur der Haushalts-Owner kann die PIN zurücksetzen.'),
      findsOneWidget,
    );
    expect(repository.gesendet, 0);
  });

  testWidgets('Rate-Limit zeigt die Meldung im PIN-Dialog', (tester) async {
    repository.sendeFehler = const RateLimitException();

    await vergissBeimEntsperren(tester);

    expect(
      find.text('Bitte warte kurz, bevor du einen neuen Code anforderst.'),
      findsOneWidget,
    );
    expect(find.text('PIN eingeben'), findsOneWidget);
  });

  testWidgets('Fehler beim Zurücksetzen entsperrt nicht', (tester) async {
    repository.aendernFehler = const ServerException('Server kaputt');
    await vergissBeimEntsperren(tester);
    await gibCode(tester);

    await gibNeuePin(tester);

    expect(
      find.text('Der Server hat ein Problem. Bitte später erneut versuchen.'),
      findsOneWidget,
    );
    await tippe(tester, find.byTooltip('Abbrechen'));
    expect(zu, findsOneWidget);
  });
}
