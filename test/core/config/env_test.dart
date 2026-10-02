import 'package:flutter_template/core/config/env.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ohne dart-define ist Supabase aus', () {
    expect(Env.supabaseUrl, isEmpty);
    expect(Env.hasSupabase, isFalse);
  });

  test('Env.portalUrl ohne dart-define ist https://auth.mlhomeit.de', () {
    expect(Env.portalUrl, 'https://auth.mlhomeit.de');
  });
}
