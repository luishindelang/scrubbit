import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/gutscheine/gutschein.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/features/gutscheine/domain/gutschein_farben.dart';
import 'package:scrubbit/features/gutscheine/presentation/gutschein_formular_karte.dart';
import 'package:scrubbit/l10n/generated/app_localizations.dart';

void main() {
  ({String emoji, String titel, int kosten, String farbe})? gespeichert;
  var geloescht = 0;

  Future<void> zeige(
    WidgetTester tester, {
    Gutschein? gutschein,
    bool loeschbar = false,
    double breite = 520,
  }) async {
    gespeichert = null;
    geloescht = 0;
    tester.view.physicalSize = Size(breite, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: GutscheinFormularKarte(
              gutschein: gutschein,
              onSpeichern: (emoji, titel, kosten, farbe) => gespeichert = (
                emoji: emoji,
                titel: titel,
                kosten: kosten,
                farbe: farbe,
              ),
              onLoeschen: loeschbar ? () => geloescht++ : null,
            ),
          ),
        ),
      ),
    );
  }

  Finder preis() => find.byKey(const ValueKey('gutschein-preis'));
  String preisText(WidgetTester tester) =>
      tester.widget<TextField>(preis()).controller!.text;
  Future<void> tippeName(WidgetTester tester, String name) async {
    await tester.enterText(find.byKey(const ValueKey('gutschein-name')), name);
    await tester.pump();
  }

  Future<void> haken(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Speichern'));
    await tester.pump();
  }

  testWidgets('ohne Namen speichert der Haken nicht', (tester) async {
    await zeige(tester);
    await haken(tester);
    expect(gespeichert, isNull);
  });

  testWidgets('Name getippt: Speichern liefert Standardwerte', (tester) async {
    await zeige(tester);
    await tippeName(tester, 'Zocken');
    await haken(tester);
    expect(gespeichert?.titel, 'Zocken');
    expect(gespeichert?.kosten, 1);
    expect(gespeichert?.farbe, gutscheinFarben.first);
  });

  testWidgets('Preis: − hält bei 1, + / +5 / +10 rechnen', (tester) async {
    await zeige(tester);
    await tester.tap(find.byTooltip('Weniger'));
    await tester.pump();
    expect(preisText(tester), '1');
    await tester.tap(find.byTooltip('Mehr'));
    await tester.pump();
    expect(preisText(tester), '2');
    await tester.tap(find.text('+5'));
    await tester.pump();
    expect(preisText(tester), '7');
    await tester.tap(find.text('+10'));
    await tester.pump();
    expect(preisText(tester), '17');
    await tester.tap(find.byTooltip('Weniger'));
    await tester.pump();
    expect(preisText(tester), '16');
  });

  testWidgets('Preis tippen: 12 gilt, 0 und leer werden 1', (tester) async {
    await zeige(tester);
    await tippeName(tester, 'A');
    await tester.enterText(preis(), '12');
    await haken(tester);
    expect(gespeichert?.kosten, 12);

    await tester.enterText(preis(), '0');
    await haken(tester);
    expect(gespeichert?.kosten, 1);

    await tester.enterText(preis(), '');
    await haken(tester);
    expect(gespeichert?.kosten, 1);
  });

  testWidgets('Preis steht nur in der Pille der Karte, nicht in der Kachel', (
    tester,
  ) async {
    await zeige(tester);
    expect(find.byType(TextField), findsNWidgets(2)); // Name und Preis
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('gutschein-pille')),
        matching: find.byKey(const ValueKey('gutschein-preis')),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('+10'));
    await tester.pump();
    expect(preisText(tester), '11');
  });

  testWidgets('Name-Platzhalter und Kopfzeile wie im Canvas', (tester) async {
    await zeige(tester);
    expect(find.text('Wofür ist der Gutschein?'), findsOneWidget);
    expect(find.text('Neuer Gutschein'), findsOneWidget);
  });

  testWidgets(
    'Neu startet mit Emoji; Tipp wechselt, nach dem letzten von vorn',
    (tester) async {
      await zeige(tester);
      await tippeName(tester, 'A');
      await haken(tester);
      final erstes = gespeichert!.emoji;
      expect(erstes, isNotEmpty);

      await tester.tap(find.byKey(const ValueKey('gutschein-emoji')));
      await tester.pump();
      await haken(tester);
      expect(gespeichert!.emoji, isNot(erstes));

      for (var i = 0; i < 7; i++) {
        await tester.tap(find.byKey(const ValueKey('gutschein-emoji')));
      }
      await tester.pump();
      await haken(tester);
      expect(gespeichert!.emoji, erstes);
    },
  );

  testWidgets('zwölf Farben, die fünfte wählbar', (tester) async {
    await zeige(tester);
    for (var i = 0; i < 12; i++) {
      expect(find.byKey(ValueKey('farbe-$i')), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('farbe-4')));
    await tester.pump();
    await tippeName(tester, 'A');
    await haken(tester);
    expect(gespeichert?.farbe, gutscheinFarben[4]);
  });

  testWidgets('Bearbeiten füllt vor und zeigt Löschen', (tester) async {
    await zeige(
      tester,
      gutschein: Gutschein(
        id: 'g',
        emoji: '🎮',
        titel: 'Zocken',
        kosten: 5,
        farbe: gutscheinFarben[2],
      ),
      loeschbar: true,
    );
    expect(find.text('🎮'), findsOneWidget);
    expect(find.text('Zocken'), findsOneWidget);
    expect(find.text('Gutschein bearbeiten'), findsOneWidget);
    expect(preisText(tester), '5');
    expect(find.text('Löschen'), findsOneWidget);
    await haken(tester);
    expect(gespeichert?.farbe, gutscheinFarben[2]);
  });

  testWidgets('Neu zeigt kein Löschen', (tester) async {
    await zeige(tester);
    expect(find.text('Löschen'), findsNothing);
  });

  testWidgets('Löschen fragt nach: Abbrechen tut nichts, Löschen löscht', (
    tester,
  ) async {
    await zeige(
      tester,
      gutschein: Gutschein(
        id: 'g',
        emoji: '🎮',
        titel: 'Zocken',
        kosten: 5,
        farbe: gutscheinFarben.first,
      ),
      loeschbar: true,
    );
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    expect(find.text('„Zocken“ löschen?'), findsOneWidget);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(geloescht, 0);

    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Löschen'),
      ),
    );
    await tester.pumpAndSettle();
    expect(geloescht, 1);
  });

  testWidgets('Handy 390: kein Überlauf, alle Preisknöpfe in einer Reihe', (
    tester,
  ) async {
    await zeige(tester, breite: 390);
    expect(tester.takeException(), isNull);
    final minus = tester.getCenter(find.byTooltip('Weniger')).dy;
    expect(tester.getCenter(find.text('+10')).dy, closeTo(minus, 4));
  });
}
