import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/features/nutzer/domain/member.dart';

void main() {
  Member member(String name, {String? icon}) =>
      Member(userId: 'u', name: name, farbe: 'ffc342', icon: icon);

  test('zeichen ist das Icon, wenn eines gesetzt ist', () {
    expect(member('alex', icon: '🐱').zeichen, '🐱');
  });

  test('zeichen ist ohne Icon der Anfangsbuchstabe groß', () {
    expect(member('alex').zeichen, 'A');
  });

  test('zeichen ist bei leerem Namen ein Fragezeichen', () {
    expect(member('').zeichen, '?');
  });
}
