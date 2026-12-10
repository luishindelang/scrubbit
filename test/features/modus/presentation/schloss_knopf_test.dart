import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/household/household_model.dart';
import 'package:scrubbit/core/household/household_repository.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/features/modus/data/pin_repository.dart';

import '../../../core/household/fake_household_repository.dart';
import '../../../test_app.dart';

class FakePinRepository implements PinRepository {
  FakePinRepository({this.pin});

  String? pin;
  AppException? error;
  final geprueft = <(String, String)>[];
  final gesetzt = <(String, String)>[];

  @override
  Future<bool?> pruefen(String householdId, String pin) async {
    geprueft.add((householdId, pin));
    if (error case final e?) throw e;
    return this.pin == null ? null : this.pin == pin;
  }

  @override
  Future<void> setzen(String householdId, String neuePin) async {
    if (error case final e?) throw e;
    gesetzt.add((householdId, neuePin));
    pin = neuePin;
  }
}

void main() {
  final offen = find.byTooltip('Kinder-Modus starten');
  final zu = find.byTooltip('Eltern-Modus entsperren');
  final dialog = find.text('PIN eingeben');

  Future<void> pumpStart(
    WidgetTester tester,
    FakePinRepository repository, {
    List<Household> households = const [anna],
  }) async {
    await tester.pumpWidget(
      await buildTestApp(
        overrides: [
          hasSupabaseProvider.overrideWithValue(false),
          householdRepositoryProvider.overrideWithValue(
            FakeHouseholdRepository(households),
          ),
          pinRepositoryProvider.overrideWithValue(repository),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tippe(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> gibEin(WidgetTester tester, String ziffern) async {
    for (final ziffer in ziffern.split('')) {
      await tippe(tester, find.text(ziffer));
    }
  }

  /// Sperrt über das offene Schloss und öffnet den PIN-Dialog.
  Future<void> oeffneEntsperrDialog(
    WidgetTester tester,
    FakePinRepository repository,
  ) async {
    await pumpStart(tester, repository);
    await tippe(tester, offen);
    await tippe(tester, zu);
  }

  IconButton haken(WidgetTester tester) => tester.widget<IconButton>(
    find.widgetWithIcon(IconButton, Icons.check_rounded),
  );

  testWidgets('offenes Schloss sperrt sofort, wenn eine PIN gesetzt ist', (
    tester,
  ) async {
    final repository = FakePinRepository(pin: '1234');
    await pumpStart(tester, repository);

    await tippe(tester, offen);

    expect(zu, findsOneWidget);
    expect(dialog, findsNothing);
    expect(find.text('Neue PIN'), findsNothing);
    expect(repository.geprueft, [('a', '')]);
  });

  // Die AppBar kann die Farbe gefüllter Knöpfe überschreiben.
  testWidgets('geschlossenes Schloss ist auf seiner Fläche lesbar', (
    tester,
  ) async {
    await pumpStart(tester, FakePinRepository(pin: '1234'));
    await tippe(tester, offen);

    final icon = tester.element(find.byIcon(Icons.lock_rounded));

    expect(IconTheme.of(icon).color, Theme.of(icon).colorScheme.onPrimary);
  });

  testWidgets('Haken ist erst ab 4 Ziffern aktiv', (tester) async {
    await oeffneEntsperrDialog(tester, FakePinRepository(pin: '1234'));

    await gibEin(tester, '123');
    expect(haken(tester).onPressed, isNull);

    await gibEin(tester, '4');
    expect(haken(tester).onPressed, isNotNull);
  });

  testWidgets('Löschen entfernt die letzte Ziffer', (tester) async {
    await oeffneEntsperrDialog(tester, FakePinRepository(pin: '1234'));
    await gibEin(tester, '12');

    await tippe(tester, find.byTooltip('Löschen'));

    expect(find.bySemanticsLabel('1 von 4 Ziffern'), findsOneWidget);
  });

  testWidgets('mehr als 4 Ziffern werden nicht angenommen', (tester) async {
    final repository = FakePinRepository(pin: '1234');
    await oeffneEntsperrDialog(tester, repository);

    await gibEin(tester, '12345');
    await tippe(tester, find.byTooltip('Entsperren'));

    expect(repository.geprueft.last, ('a', '1234'));
  });

  testWidgets('richtige PIN entsperrt und schließt den Dialog', (tester) async {
    final repository = FakePinRepository(pin: '4711');
    await oeffneEntsperrDialog(tester, repository);
    expect(find.text('Eltern-Modus'), findsOneWidget);

    await gibEin(tester, '4711');
    await tippe(tester, find.byTooltip('Entsperren'));

    expect(repository.geprueft.last, ('a', '4711'));
    expect(dialog, findsNothing);
    expect(offen, findsOneWidget);
  });

  testWidgets('falsche PIN zeigt Fehler, leert die Eingabe und bleibt Kind', (
    tester,
  ) async {
    await oeffneEntsperrDialog(tester, FakePinRepository(pin: '1234'));

    await gibEin(tester, '9999');
    await tippe(tester, find.byTooltip('Entsperren'));

    expect(find.text('Falsche PIN'), findsOneWidget);
    expect(find.bySemanticsLabel('0 von 4 Ziffern'), findsOneWidget);
    expect(zu, findsOneWidget);
  });

  // Schutz gegen: im Kinder-Modus auf einen Haushalt ohne PIN wechseln.
  testWidgets('Haushalt ohne PIN entsperrt nicht', (tester) async {
    final repository = FakePinRepository(pin: '1234');
    await oeffneEntsperrDialog(tester, repository);
    repository.pin = null;

    await gibEin(tester, '0000');
    await tippe(tester, find.byTooltip('Entsperren'));

    expect(zu, findsOneWidget);
  });

  testWidgets('Abbrechen beim Entsperren bleibt Kind', (tester) async {
    await oeffneEntsperrDialog(tester, FakePinRepository(pin: '1234'));

    await tippe(tester, find.byTooltip('Abbrechen'));

    expect(dialog, findsNothing);
    expect(zu, findsOneWidget);
  });

  testWidgets('ohne PIN wird erst eine festgelegt, dann gesperrt', (
    tester,
  ) async {
    final repository = FakePinRepository();
    await pumpStart(tester, repository);

    await tippe(tester, offen);
    expect(find.text('Neue PIN'), findsOneWidget);
    expect(find.text('4 Ziffern festlegen'), findsOneWidget);
    expect(offen, findsOneWidget);

    await gibEin(tester, '2580');
    await tippe(tester, find.byTooltip('PIN speichern'));

    expect(repository.gesetzt, [('a', '2580')]);
    expect(find.text('Neue PIN'), findsNothing);
    expect(zu, findsOneWidget);
  });

  testWidgets('Abbrechen beim Festlegen bleibt Eltern', (tester) async {
    final repository = FakePinRepository();
    await pumpStart(tester, repository);
    await tippe(tester, offen);

    await tippe(tester, find.byTooltip('Abbrechen'));

    expect(repository.gesetzt, isEmpty);
    expect(offen, findsOneWidget);
  });

  testWidgets('Serverfehler beim Entsperren zeigt Meldung und bleibt Kind', (
    tester,
  ) async {
    final repository = FakePinRepository(pin: '1234');
    await oeffneEntsperrDialog(tester, repository);
    repository.error = const ServerException('Server kaputt');

    await gibEin(tester, '1234');
    await tippe(tester, find.byTooltip('Entsperren'));

    expect(
      find.text('Der Server hat ein Problem. Bitte später erneut versuchen.'),
      findsOneWidget,
    );
    expect(zu, findsOneWidget);
  });

  testWidgets('Serverfehler beim Sperren zeigt Meldung und bleibt Eltern', (
    tester,
  ) async {
    final repository = FakePinRepository(pin: '1234')
      ..error = const ServerException('Server kaputt');
    await pumpStart(tester, repository);

    await tippe(tester, offen);

    expect(
      find.text('Der Server hat ein Problem. Bitte später erneut versuchen.'),
      findsOneWidget,
    );
    expect(offen, findsOneWidget);
  });

  testWidgets('ohne Haushalt ist das Schloss inaktiv', (tester) async {
    await pumpStart(tester, FakePinRepository(), households: const []);

    final schloss = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.lock_open_rounded),
    );

    expect(schloss.onPressed, isNull);
  });
}
