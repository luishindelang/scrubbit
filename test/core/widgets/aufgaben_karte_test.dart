import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/core/widgets/aufgaben_karte.dart';
import 'package:scrubbit/core/widgets/wichtig_zeichen.dart';
import 'package:scrubbit/l10n/generated/app_localizations.dart';

void main() {
  final theme = AppTheme.fromSpec(scrubbitDesign, Brightness.light);
  final farben = theme.colorScheme;

  Widget app(Widget karte, {double breite = 400}) => MaterialApp(
    theme: theme,
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: SizedBox(width: breite, child: karte),
      ),
    ),
  );

  // Das Material der Card trägt die wirksame Farbe und Form, egal ob sie aus
  // dem Widget oder aus dem Theme kommen.
  Material flaeche(WidgetTester tester) => tester.widget<Material>(
    find
        .descendant(of: find.byType(Card), matching: find.byType(Material))
        .first,
  );

  Color? textfarbe(WidgetTester tester, String text) => tester
      .widget<RichText>(
        find.descendant(of: find.text(text), matching: find.byType(RichText)),
      )
      .text
      .style
      ?.color;

  final nutzerpunkte = find.byWidgetPredicate((w) {
    final key = w.key;
    return key is ValueKey<String> && key.value.startsWith('nutzerpunkt-');
  });

  testWidgets('zeigt Emoji, Titel und Zeit', (tester) async {
    await tester.pumpWidget(
      app(const AufgabenKarte(titel: 'Müll', emoji: '🗑', zeit: '18:00')),
    );

    expect(find.text('🗑'), findsOneWidget);
    expect(find.text('Müll'), findsOneWidget);
    expect(find.text('18:00'), findsOneWidget);
  });

  testWidgets('Tippen ruft onTap', (tester) async {
    var getippt = 0;
    await tester.pumpWidget(
      app(AufgabenKarte(titel: 'Müll', emoji: '🗑', onTap: () => getippt++)),
    );

    await tester.tap(find.byType(AufgabenKarte));

    expect(getippt, 1);
  });

  testWidgets('je Nutzer ein Farbpunkt in seiner Farbe', (tester) async {
    await tester.pumpWidget(
      app(
        const AufgabenKarte(
          titel: 'Müll',
          emoji: '🗑',
          nutzer: [
            (name: 'Anna', farbe: Color(0xFF112233)),
            (name: 'Ben', farbe: Color(0xFF445566)),
          ],
        ),
      ),
    );

    Color? farbe(String name) {
      final punkt = tester.widget<Container>(
        find.byKey(ValueKey('nutzerpunkt-$name')),
      );
      return (punkt.decoration! as BoxDecoration).color;
    }

    expect(nutzerpunkte, findsNWidgets(2));
    expect(farbe('Anna'), const Color(0xFF112233));
    expect(farbe('Ben'), const Color(0xFF445566));
  });

  testWidgets('Nutzerpunkte nennen die Namen als Semantik', (tester) async {
    final semantik = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        const AufgabenKarte(
          titel: 'Müll',
          emoji: '🗑',
          nutzer: [
            (name: 'Anna', farbe: Color(0xFF112233)),
            (name: 'Ben', farbe: Color(0xFF445566)),
          ],
        ),
      ),
    );

    expect(find.semantics.byLabel(RegExp('Anna, Ben')), findsOne);
    semantik.dispose();
  });

  testWidgets('gleiche Namen und ein Punkt gehen ohne Fehler', (tester) async {
    final semantik = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        const AufgabenKarte(
          titel: 'Müll',
          emoji: '🗑',
          nutzer: [
            (name: 'Mia', farbe: Colors.red),
            (name: 'Mia', farbe: Colors.blue),
          ],
          pkt: 1,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.semantics.byLabel(RegExp(r'\+1 Punkt(?!e)')), findsOne);
    semantik.dispose();
  });

  testWidgets('ohne Nutzer gibt es keinen Farbpunkt', (tester) async {
    await tester.pumpWidget(
      app(const AufgabenKarte(titel: 'Müll', emoji: '🗑')),
    );

    expect(nutzerpunkte, findsNothing);
  });

  testWidgets('Notiz-Zeichen erscheint bei notiz mit Semantik', (tester) async {
    final semantik = tester.ensureSemantics();
    await tester.pumpWidget(
      app(const AufgabenKarte(titel: 'Müll', emoji: '🗑', notiz: true)),
    );

    expect(find.byIcon(Icons.sticky_note_2_outlined), findsOneWidget);
    expect(find.semantics.byLabel(RegExp('hat eine Notiz')), findsOne);
    semantik.dispose();
  });

  testWidgets('ohne notiz kein Notiz-Zeichen', (tester) async {
    await tester.pumpWidget(
      app(const AufgabenKarte(titel: 'Müll', emoji: '🗑')),
    );

    expect(find.byIcon(Icons.sticky_note_2_outlined), findsNothing);
  });

  testWidgets('wichtig färbt die Karte und zeigt das Zeichen', (tester) async {
    await tester.pumpWidget(
      app(const AufgabenKarte(titel: 'Müll', emoji: '🗑', wichtig: true)),
    );

    expect(flaeche(tester).color, farben.tertiaryContainer);
    expect(find.byType(WichtigZeichen), findsOneWidget);
  });

  testWidgets('normale Karte ist hell und ohne Wichtig-Zeichen', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const AufgabenKarte(titel: 'Müll', emoji: '🗑')),
    );

    expect(flaeche(tester).color, farben.surfaceContainerLowest);
    expect(find.byType(WichtigZeichen), findsNothing);
  });

  testWidgets('überfällig färbt Karte und Zeit als Fehler', (tester) async {
    await tester.pumpWidget(
      app(
        const AufgabenKarte(
          titel: 'Müll',
          emoji: '🗑',
          zeit: '18:00',
          ueberfaellig: true,
        ),
      ),
    );

    expect(flaeche(tester).color, farben.errorContainer);
    expect(textfarbe(tester, '18:00'), farben.error);
  });

  testWidgets('wichtig und überfällig behält die Wichtig-Farbe', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const AufgabenKarte(
          titel: 'Müll',
          emoji: '🗑',
          wichtig: true,
          ueberfaellig: true,
        ),
      ),
    );

    expect(flaeche(tester).color, farben.tertiaryContainer);
  });

  testWidgets('zeigt Tag groß, zu spät und Punkte, wenn gesetzt', (
    tester,
  ) async {
    final semantik = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        const AufgabenKarte(
          titel: 'Müll',
          emoji: '🗑',
          tag: 'Donnerstag',
          zuSpaet: true,
          pkt: 5,
        ),
      ),
    );

    expect(find.text('DONNERSTAG'), findsOneWidget);
    expect(find.text('zu spät'), findsOneWidget);
    expect(find.text('+5'), findsOneWidget);
    expect(find.byIcon(Icons.stars_rounded), findsOneWidget);
    expect(find.semantics.byLabel(RegExp(r'\+5 Punkte')), findsOne);
    semantik.dispose();
  });

  testWidgets('ohne Angaben weder zu spät noch Punkte', (tester) async {
    await tester.pumpWidget(
      app(const AufgabenKarte(titel: 'Müll', emoji: '🗑')),
    );

    expect(find.text('zu spät'), findsNothing);
    expect(find.byIcon(Icons.stars_rounded), findsNothing);
  });

  testWidgets('Pillen ersetzen die Zeit', (tester) async {
    await tester.pumpWidget(
      app(
        const AufgabenKarte(
          titel: 'Müll',
          emoji: '🗑',
          zeit: '18:00',
          pillen: [(icon: Icons.repeat, text: 'wöchentlich')],
        ),
      ),
    );

    expect(find.byIcon(Icons.repeat), findsOneWidget);
    expect(find.text('wöchentlich'), findsOneWidget);
    expect(find.text('18:00'), findsNothing);
  });

  for (final zeiger in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('langer Titel lässt sich mit ${zeiger.name} schieben, ohne '
        'onTap auszulösen', (tester) async {
      var getippt = 0;
      final titel = 'Sehr langer Aufgabentitel ' * 10;
      await tester.pumpWidget(
        app(
          AufgabenKarte(titel: titel, emoji: '🗑', onTap: () => getippt++),
          breite: 220,
        ),
      );
      expect(tester.takeException(), isNull);
      final scrollable = find
          .ancestor(of: find.text(titel), matching: find.byType(Scrollable))
          .first;
      final zustand = tester.state<ScrollableState>(scrollable);
      expect(zustand.position.axis, Axis.horizontal);

      await tester.drag(scrollable, const Offset(-100, 0), kind: zeiger);
      await tester.pump();

      expect(zustand.position.pixels, greaterThan(0));
      expect(getippt, 0);
    });
  }

  for (final (handy, radius) in [(true, AppRadius.sm), (false, AppRadius.md)]) {
    testWidgets('handy $handy hat Eckenradius $radius', (tester) async {
      await tester.pumpWidget(
        app(AufgabenKarte(titel: 'Müll', emoji: '🗑', handy: handy)),
      );

      final form = flaeche(tester).shape! as RoundedRectangleBorder;
      expect(form.borderRadius, BorderRadius.circular(radius));
    });
  }
}
