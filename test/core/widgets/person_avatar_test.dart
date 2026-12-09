import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/widgets/person_avatar.dart';

import '../nutzer/fake_members_repository.dart';

void main() {
  Future<void> pump(WidgetTester tester, PersonAvatar avatar) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: avatar)),
        ),
      );

  testWidgets('zeigt Anfangsbuchstabe auf der Nutzerfarbe', (tester) async {
    await pump(tester, const PersonAvatar(member: alex));

    expect(find.text('A'), findsOneWidget);
    final kreis = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(kreis.backgroundColor, const Color(0xFFFFC342));
  });

  testWidgets('zeigt das Icon, wenn die Person eins hat', (tester) async {
    await pump(tester, const PersonAvatar(member: bea));

    expect(find.text('🐱'), findsOneWidget);
  });

  testWidgets('radius bestimmt die Größe', (tester) async {
    await pump(tester, const PersonAvatar(member: cem, radius: 17));

    expect(tester.getSize(find.byType(CircleAvatar)), const Size(34, 34));
  });
}
