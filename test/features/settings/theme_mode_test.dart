import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_template/app/router/app_router.dart';
import 'package:flutter_template/app/router/routes.dart';

import '../../test_app.dart';

void main() {
  setUp(() => appRouter.go(AppRoute.settings.path));

  testWidgets('Dunkel wählen schaltet das Theme um', (tester) async {
    await tester.pumpWidget(await buildTestApp());
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('Dunkel'));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );
  });
}
