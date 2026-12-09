import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/core/widgets/geschafft_overlay.dart';

void main() {
  const luis = GeschafftPerson(
    name: 'Luis',
    farbe: Color(0xFFAA8B71),
    icon: '🦊',
    punkte: 3,
  );
  const maria = GeschafftPerson(
    name: 'Maria',
    farbe: Color(0xFFFFC342),
    punkte: 3,
  );

  Future<void> oeffne(
    WidgetTester tester,
    List<GeschafftPerson> personen, {
    bool ohneAnimation = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: ohneAnimation),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => zeigeGeschafft(context, personen),
              child: const Text('öffnen'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('öffnen'));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('zeigt Name und +N je Person', (tester) async {
    await oeffne(tester, [luis, maria]);

    expect(find.text('Luis'), findsOneWidget);
    expect(find.text('Maria'), findsOneWidget);
    expect(find.text('+3'), findsNWidgets(2));
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Avatar: Icon wenn gesetzt, sonst Anfangsbuchstabe', (
    tester,
  ) async {
    await oeffne(tester, [luis, maria]);

    expect(find.text('🦊'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(find.text('L'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Tippen schließt das Overlay', (tester) async {
    await oeffne(tester, [luis]);

    await tester.tap(find.text('Luis'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Luis'), findsNothing);
  });

  testWidgets('schließt nach 2,5 s von selbst, vorher nicht', (tester) async {
    await oeffne(tester, [luis]);

    await tester.pump(const Duration(milliseconds: 2000));
    expect(find.text('Luis'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Luis'), findsNothing);
  });

  testWidgets('ohne Animationen nur Pillen, keine Animationsebene', (
    tester,
  ) async {
    await oeffne(tester, [luis], ohneAnimation: true);

    expect(find.text('Luis'), findsOneWidget);
    expect(find.byKey(const Key('geschafft-animation')), findsNothing);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('mit Animationen gibt es die Animationsebene', (tester) async {
    await oeffne(tester, [luis]);

    expect(find.byKey(const Key('geschafft-animation')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Tippen, dann Timer-Ablauf wirft nicht (kein Doppel-pop)', (
    tester,
  ) async {
    await oeffne(tester, [luis]);

    await tester.tap(find.text('Luis'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 3));

    expect(tester.takeException(), isNull);
    expect(find.text('öffnen'), findsOneWidget);
  });

  testWidgets('leere Liste öffnet nichts', (tester) async {
    await oeffne(tester, const []);

    expect(find.byKey(const Key('geschafft-animation')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
