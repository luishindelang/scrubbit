import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/nutzer/member.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/features/gutscheine/presentation/gutschein_einloesen_ansicht.dart';
import 'package:scrubbit/l10n/generated/app_localizations.dart';

void main() {
  const luis = Member(userId: 'u1', name: 'Luis', farbe: 'aa8b71', icon: '🦊');

  Future<void> baue(
    WidgetTester tester, {
    int guthaben = 36,
    int preis = 15,
    bool laeuft = false,
    VoidCallback? onEinloesen,
    VoidCallback? onAbbrechen,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('de'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: GutscheinEinloesenAnsicht(
          titel: 'Kaffee to go',
          emoji: '☕',
          farbe: const Color(0xFFF6E0C9),
          preis: preis,
          person: luis,
          guthaben: guthaben,
          laeuft: laeuft,
          onEinloesen: onEinloesen ?? () {},
          onAbbrechen: onAbbrechen ?? () {},
        ),
      ),
    ),
  );

  FilledButton einloesenKnopf(WidgetTester tester) => tester.widget(
    find.ancestor(
      of: find.text('Einlösen'),
      matching: find.bySubtype<FilledButton>(),
    ),
  );

  testWidgets('zeigt Titel, Emoji, Preis und Person', (tester) async {
    await baue(tester);
    expect(find.text('Gutschein einlösen?'), findsOneWidget);
    expect(find.text('Kaffee to go'), findsOneWidget);
    expect(find.text('☕'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('Luis'), findsOneWidget);
  });

  testWidgets('zeigt Guthaben vorher und nachher', (tester) async {
    await baue(tester);
    expect(find.text('36'), findsOneWidget);
    expect(find.text('21'), findsOneWidget);
  });

  testWidgets('Einlösen ruft onEinloesen', (tester) async {
    var n = 0;
    await baue(tester, onEinloesen: () => n++);
    await tester.tap(find.text('Einlösen'));
    expect(n, 1);
  });

  testWidgets('Abbrechen ruft onAbbrechen, nicht onEinloesen', (tester) async {
    var abbrechen = 0, einloesen = 0;
    await baue(
      tester,
      onAbbrechen: () => abbrechen++,
      onEinloesen: () => einloesen++,
    );
    await tester.tap(find.text('Abbrechen'));
    expect((abbrechen, einloesen), (1, 0));
  });

  testWidgets('Einlösen gesperrt bei zu wenig Guthaben', (tester) async {
    var n = 0;
    await baue(tester, guthaben: 10, onEinloesen: () => n++);
    expect(einloesenKnopf(tester).onPressed, isNull);
    await tester.tap(find.text('Einlösen'), warnIfMissed: false);
    expect(n, 0);
  });

  testWidgets('Einlösen erlaubt bei genau passendem Guthaben', (tester) async {
    await baue(tester, guthaben: 15);
    expect(einloesenKnopf(tester).onPressed, isNotNull);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('Einlösen gesperrt während es läuft', (tester) async {
    await baue(tester, laeuft: true);
    expect(einloesenKnopf(tester).onPressed, isNull);
  });
}
