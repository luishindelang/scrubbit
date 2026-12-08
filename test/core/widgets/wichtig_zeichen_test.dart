import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/core/widgets/wichtig_zeichen.dart';
import 'package:scrubbit/l10n/generated/app_localizations.dart';

void main() {
  Widget app({bool ohneAnimation = false}) => MaterialApp(
    theme: AppTheme.fromSpec(scrubbitDesign, Brightness.light),
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: ohneAnimation),
      child: child!,
    ),
    home: const Scaffold(body: Center(child: WichtigZeichen())),
  );

  double groesse(WidgetTester tester) => tester
      .widget<ScaleTransition>(
        find.descendant(
          of: find.byType(WichtigZeichen),
          matching: find.byType(ScaleTransition),
        ),
      )
      .scale
      .value;

  testWidgets('Zeichen heißt für Screenreader wichtig', (tester) async {
    final semantik = tester.ensureSemantics();
    await tester.pumpWidget(app(ohneAnimation: true));
    await tester.pumpAndSettle();

    expect(find.semantics.byLabel('wichtig'), findsOne);
    semantik.dispose();
  });

  testWidgets('Zeichen pulsiert zwischen 1 und 1,07', (tester) async {
    await tester.pumpWidget(app());

    final werte = <double>[];
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 130));
      werte.add(groesse(tester));
    }

    expect(werte.toSet().length, greaterThan(1));
    expect(werte, everyElement(inInclusiveRange(1.0, 1.07)));
  });

  testWidgets('ohne Animationen steht das Zeichen still', (tester) async {
    await tester.pumpWidget(app(ohneAnimation: true));

    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);
  });
}
