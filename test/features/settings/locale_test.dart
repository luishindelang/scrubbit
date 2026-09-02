import 'package:flutter_template/app/router/routes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_app.dart';

void main() {
  testWidgets('Standard ist Deutsch, English schaltet um', (tester) async {
    await tester.pumpWidget(
      await buildTestApp(initialLocation: AppRoute.settings.path),
    );
    await tester.pumpAndSettle();

    expect(find.text('Einstellungen'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Einstellungen'), findsNothing);
  });
}
