import 'package:flutter_template/features/settings/application/portal_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('portalUri Haushalt mit Standard-Basis zeigt auf /household', () {
    expect(
      portalUri(PortalPage.household),
      Uri.parse('https://auth.mlhomeit.de/household'),
    );
  });

  test('portalUri Konto zeigt auf /settings', () {
    expect(
      portalUri(PortalPage.account, baseUrl: 'https://portal.test'),
      Uri.parse('https://portal.test/settings'),
    );
  });

  test('portalUri mit Slash am Ende der Basis hat keinen doppelten Slash', () {
    expect(
      portalUri(PortalPage.account, baseUrl: 'https://portal.test/'),
      Uri.parse('https://portal.test/settings'),
    );
  });
}
