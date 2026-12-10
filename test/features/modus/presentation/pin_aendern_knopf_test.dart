import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/app/router/routes.dart';
import 'package:scrubbit/core/household/household_model.dart';
import 'package:scrubbit/core/household/household_providers.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/features/modus/data/pin_aendern_repository.dart';
import 'package:scrubbit/features/modus/data/pin_repository.dart';
import 'package:scrubbit/core/nutzer/members_repository.dart';
import 'package:scrubbit/core/nutzer/member.dart';

import '../../../core/household/fake_household_repository.dart';
import '../../../test_app.dart';
import '../../../core/nutzer/fake_members_repository.dart';
import 'schloss_knopf_test.dart' show FakePinRepository;

class FakePinAendernRepository implements PinAendernRepository {
  AppException? sendeFehler;
  AppException? aendernFehler;
  int gesendet = 0;
  bool owner = true;
  final zurueckgesetzt = <(String, String)>[];
  final codes = <String>[];
  final geaendert = <(String, String, String)>[];

  @override
  String get email => 'frank@beispiel.de';

  @override
  Future<void> sendeCode() async {
    if (sendeFehler case final e?) throw e;
    gesendet++;
  }

  @override
  Future<bool> pruefeCode(String code) async {
    codes.add(code);
    return code == '123456';
  }

  @override
  Future<bool> istOwner(String householdId) async => owner;

  @override
  Future<void> zuruecksetzen(String householdId, String neuePin) async {
    if (aendernFehler case final e?) throw e;
    zurueckgesetzt.add((householdId, neuePin));
  }

  @override
  Future<void> aendern(
    String householdId,
    String altePin,
    String neuePin,
  ) async {
    if (aendernFehler case final e?) throw e;
    geaendert.add((householdId, altePin, neuePin));
  }
}

class _LangsameMitglieder extends FakeMembersRepository {
  @override
  Future<List<Member>> list(String householdId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return super.list(householdId);
  }
}

final _haushalt = NotifierProvider<_Haushalt, Household>(_Haushalt.new);

class _Haushalt extends Notifier<Household> {
  @override
  Household build() => anna;

  /// Wie nach dem Neuladen beim Zurückkommen: gleiche Daten, neues Objekt.
  void neuLaden() => state = Household(id: anna.id, name: anna.name);
}

class _KindModus extends ModusNotifier {
  @override
  Modus build() => Modus.kind;
}

void main() {
  final knopf = find.text('Eltern-PIN ändern');
  final ersterDialog = find.text('Aktuelle PIN eingeben');
  final codeDialog = find.text('Code aus der Mail');
  final erfolg = find.text('PIN geändert');
  final haken = find.widgetWithIcon(IconButton, Icons.check_rounded);

  late FakePinAendernRepository repository;
  setUp(() => repository = FakePinAendernRepository());

  Future<void> pumpScreen(
    WidgetTester tester, {
    String? pin = '1234',
    bool kind = false,
    MembersRepository? mitglieder,
  }) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      await buildTestApp(
        initialLocation: AppRoute.nutzer.path,
        overrides: [
          currentHouseholdProvider.overrideWith(
            (ref) => AsyncData(ref.watch(_haushalt)),
          ),
          membersRepositoryProvider.overrideWithValue(
            mitglieder ?? FakeMembersRepository(),
          ),
          pinRepositoryProvider.overrideWithValue(FakePinRepository(pin: pin)),
          pinAendernRepositoryProvider.overrideWithValue(repository),
          if (kind) modusProvider.overrideWith(_KindModus.new),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tippe(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> gibPin(WidgetTester tester, String ziffern) async {
    for (final ziffer in ziffern.split('')) {
      await tippe(
        tester,
        find.descendant(of: find.byType(Dialog), matching: find.text(ziffer)),
      );
    }
    await tippe(tester, haken);
  }

  Future<void> gibCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField), code);
    await tester.pumpAndSettle();
  }

  Future<void> bisCodeDialog(WidgetTester tester) async {
    await pumpScreen(tester);
    await tippe(tester, knopf);
    await gibPin(tester, '1234');
  }

  Future<void> bisNeuePin(WidgetTester tester) async {
    await bisCodeDialog(tester);
    await gibCode(tester, '123456');
    await tippe(tester, haken);
  }

  testWidgets('neu geladene Seite bricht den Ablauf nicht ab', (tester) async {
    await pumpScreen(tester, mitglieder: _LangsameMitglieder());
    await tippe(tester, knopf);
    await gibPin(tester, '1234');

    ProviderScope.containerOf(
      tester.element(codeDialog),
    ).read(_haushalt.notifier).neuLaden();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await gibCode(tester, '123456');
    await tippe(tester, haken);

    expect(find.text('Neue PIN'), findsOneWidget);
  });

  testWidgets('ganzer Ablauf ändert die PIN und meldet es', (tester) async {
    await bisCodeDialog(tester);
    expect(repository.gesendet, 1);
    await gibCode(tester, '123456');
    await tippe(tester, haken);
    expect(find.text('Neue PIN'), findsOneWidget);
    expect(find.text('4 Ziffern festlegen'), findsOneWidget);

    await gibPin(tester, '5678');

    expect(repository.codes, ['123456']);
    expect(repository.geaendert, [('a', '1234', '5678')]);
    expect(find.byType(Dialog), findsNothing);
    expect(find.widgetWithText(SnackBar, 'PIN geändert'), findsOneWidget);
  });

  testWidgets('erster Dialog fragt die aktuelle PIN ab', (tester) async {
    await pumpScreen(tester);

    await tippe(tester, knopf);

    expect(find.text('PIN ändern'), findsOneWidget);
    expect(ersterDialog, findsOneWidget);
  });

  testWidgets('Code-Dialog nennt die maskierte Mail', (tester) async {
    await bisCodeDialog(tester);

    expect(find.text('Gesendet an f•••••@beispiel.de'), findsOneWidget);
  });

  testWidgets('falsche alte PIN bleibt im Dialog und sendet keine Mail', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tippe(tester, knopf);

    await gibPin(tester, '9999');

    expect(find.text('Falsche PIN'), findsOneWidget);
    expect(ersterDialog, findsOneWidget);
    expect(repository.gesendet, 0);
  });

  testWidgets('Haushalt ohne PIN zeigt Hinweis und sendet keine Mail', (
    tester,
  ) async {
    await pumpScreen(tester, pin: null);
    await tippe(tester, knopf);

    // Der Hinweis darf schon beim Öffnen oder erst nach der Eingabe kommen.
    final hinweis = find.text(
      'Noch keine PIN. Sie wird beim ersten Sperren festgelegt.',
    );
    if (hinweis.evaluate().isEmpty) await gibPin(tester, '1234');

    expect(hinweis, findsOneWidget);
    expect(codeDialog, findsNothing);
    expect(repository.gesendet, 0);
  });

  testWidgets('Rate-Limit beim ersten Senden zeigt die Meldung', (
    tester,
  ) async {
    repository.sendeFehler = const RateLimitException();

    await bisCodeDialog(tester);

    expect(
      find.text('Bitte warte kurz, bevor du einen neuen Code anforderst.'),
      findsOneWidget,
    );
  });

  testWidgets('Fehler beim Senden bleibt im ersten Dialog', (tester) async {
    repository.sendeFehler = const ServerException('Mail kaputt');

    await bisCodeDialog(tester);

    expect(
      find.text('Der Server hat ein Problem. Bitte später erneut versuchen.'),
      findsOneWidget,
    );
    expect(ersterDialog, findsOneWidget);
    expect(codeDialog, findsNothing);
  });

  testWidgets('Haken im Code-Dialog ist erst bei 6 Ziffern aktiv', (
    tester,
  ) async {
    await bisCodeDialog(tester);

    await gibCode(tester, '12345');
    expect(tester.widget<IconButton>(haken).onPressed, isNull);

    await gibCode(tester, '123456');
    expect(tester.widget<IconButton>(haken).onPressed, isNotNull);
    expect(find.byTooltip('Weiter'), findsOneWidget);
  });

  testWidgets('Neu senden sendet erneut', (tester) async {
    await bisCodeDialog(tester);

    await tippe(tester, find.widgetWithText(TextButton, 'Neu senden'));

    expect(repository.gesendet, 2);
    expect(codeDialog, findsOneWidget);
  });

  testWidgets('Neu senden zu früh zeigt eine deutsche Meldung', (tester) async {
    await bisCodeDialog(tester);
    repository.sendeFehler = const RateLimitException();

    await tippe(tester, find.text('Neu senden'));

    expect(
      find.text('Bitte warte kurz, bevor du einen neuen Code anforderst.'),
      findsOneWidget,
    );
  });

  testWidgets('falscher Code bleibt im Dialog und ändert nichts', (
    tester,
  ) async {
    await bisCodeDialog(tester);

    await gibCode(tester, '000000');
    await tippe(tester, haken);

    expect(find.text('Falscher oder abgelaufener Code'), findsOneWidget);
    expect(codeDialog, findsOneWidget);
    expect(repository.geaendert, isEmpty);
  });

  testWidgets('Fehler beim Ändern zeigt Meldung ohne Erfolg', (tester) async {
    repository.aendernFehler = const ServerException('Server kaputt');
    await bisNeuePin(tester);

    await gibPin(tester, '5678');

    expect(
      find.text('Der Server hat ein Problem. Bitte später erneut versuchen.'),
      findsOneWidget,
    );
    expect(find.text('Neue PIN'), findsOneWidget);
    expect(erfolg, findsNothing);
  });

  testWidgets('Abbrechen im Code-Dialog ändert nichts', (tester) async {
    await bisCodeDialog(tester);
    await gibCode(tester, '123456');

    // Textknopf oder X mit Tooltip, beides ist „Abbrechen“.
    final text = find.text('Abbrechen');
    await tippe(
      tester,
      text.evaluate().isEmpty ? find.byTooltip('Abbrechen') : text,
    );

    expect(find.byType(Dialog), findsNothing);
    expect(repository.codes, isEmpty);
    expect(repository.geaendert, isEmpty);
    expect(erfolg, findsNothing);
  });

  testWidgets('Kinder-Modus zeigt den Knopf nicht', (tester) async {
    await pumpScreen(tester, kind: true);

    expect(knopf, findsNothing);
  });
}
