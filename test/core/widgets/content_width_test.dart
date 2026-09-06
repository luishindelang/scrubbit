import 'package:flutter/material.dart';
import 'package:flutter_template/core/theme/theme.dart';
import 'package:flutter_template/core/widgets/content_width.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const childKey = Key('child');

  Future<void> pumpAt(WidgetTester tester, double width) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ContentWidth(child: SizedBox.expand(key: childKey)),
        ),
      ),
    );
  }

  testWidgets('breites Fenster begrenzt den Inhalt auf contentMaxWidth', (
    tester,
  ) async {
    await pumpAt(tester, 1400);

    final size = tester.getSize(find.byKey(childKey));
    expect(size.width, AppSpacing.contentMaxWidth);
    expect(tester.getCenter(find.byKey(childKey)).dx, 700);
  });

  testWidgets('schmales Fenster nutzt die volle Breite', (tester) async {
    await pumpAt(tester, 360);

    expect(tester.getSize(find.byKey(childKey)).width, 360);
  });

  testWidgets('maxWidth lässt sich pro Einsatz überschreiben', (tester) async {
    tester.view.physicalSize = const Size(1400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ContentWidth(
            maxWidth: AppSpacing.formMaxWidth,
            child: SizedBox.expand(key: childKey),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(childKey)).width, AppSpacing.formMaxWidth);
  });
}
