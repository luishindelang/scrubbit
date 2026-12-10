import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/features/gutscheine/presentation/gutschein_ticket.dart';
import 'package:scrubbit/l10n/generated/app_localizations.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    int? guthaben,
    VoidCallback? onEinloesen,
    VoidCallback? onBearbeiten,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.fromSpec(scrubbitDesign, Brightness.light),
      locale: const Locale('de'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: GutscheinTicket(
          emoji: '☕',
          titel: 'Kaffee',
          kosten: 15,
          farbe: 'f6e0c9',
          guthaben: guthaben,
          onEinloesen: onEinloesen,
          onBearbeiten: onBearbeiten,
        ),
      ),
    ),
  );

  testWidgets('reicht: Knopf sichtbar, Tipp löst aus', (tester) async {
    var n = 0;
    await pump(tester, guthaben: 20, onEinloesen: () => n++);
    expect(find.text('Einlösen'), findsOneWidget);
    await tester.tap(find.text('Kaffee'));
    expect(n, 1);
  });

  testWidgets('zu teuer: Schloss und „Fehlen 5“, Tipp tut nichts', (
    tester,
  ) async {
    var n = 0;
    await pump(tester, guthaben: 10, onEinloesen: () => n++);
    expect(find.text('Fehlen 5'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    expect(find.text('Einlösen'), findsNothing);
    await tester.tap(find.text('Kaffee'), warnIfMissed: false);
    expect(n, 0);
  });

  testWidgets('Vorschau ohne Guthaben: kein Knopf, kein Schloss', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Einlösen'), findsNothing);
    expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
  });

  testWidgets('Stift nur mit onBearbeiten', (tester) async {
    await pump(tester, guthaben: 20);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    await pump(tester, guthaben: 20, onBearbeiten: () {});
    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
  });
}
