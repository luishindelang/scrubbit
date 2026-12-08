import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/theme/theme.dart';
import 'package:scrubbit/core/widgets/app_sheet.dart';

void main() {
  const inhalt = Key('inhalt');

  Future<void> oeffne(WidgetTester tester, {double hoehe = 200}) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showAppSheet<void>(
                context,
                builder: (_) =>
                    SizedBox(key: inhalt, height: hoehe, width: 400),
              ),
              child: const Text('öffnen'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('öffnen'));
    await tester.pumpAndSettle();
  }

  testWidgets('Tippen daneben schließt das Sheet', (tester) async {
    await oeffne(tester);

    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    expect(find.byKey(inhalt), findsNothing);
  });

  testWidgets('nach unten wischen schließt das Sheet', (tester) async {
    await oeffne(tester);

    final griff =
        tester.getTopLeft(find.byType(BottomSheet)) + const Offset(200, 10);
    await tester.flingFrom(griff, const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(find.byKey(inhalt), findsNothing);
  });

  testWidgets('die Tastatur hebt den Inhalt an', (tester) async {
    await oeffne(tester);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    expect(
      tester.getBottomLeft(find.byKey(inhalt)).dy,
      lessThanOrEqualTo(800 - 300),
    );
  });

  testWidgets('hoher Inhalt ist höchstens 92 % hoch und scrollbar', (
    tester,
  ) async {
    await oeffne(tester, hoehe: 2000);

    expect(
      tester.getSize(find.byType(BottomSheet)).height,
      lessThanOrEqualTo(0.92 * 800 + 0.01),
    );
    final vorher = tester.getTopLeft(find.byKey(inhalt)).dy;
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byKey(inhalt)).dy, lessThan(vorher));
  });
}
