import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/features/nutzer/data/members_repository.dart';
import 'package:scrubbit/features/nutzer/domain/member.dart';

void main() {
  Map<String, dynamic> row(String userId, int reihenfolge, {String? icon}) => {
    'user_id': userId,
    'farbe': '97afb9',
    'icon': icon,
    'reihenfolge': reihenfolge,
  };

  test('buildMembers sortiert nach reihenfolge, ohne Zeile hinten', () {
    final members = buildMembers(
      userIds: ['a', 'b', 'c', 'd'],
      names: {},
      styleRows: [row('b', 1), row('d', 0)],
    );

    expect(members.map((m) => m.userId), ['d', 'b', 'a', 'c']);
  });

  test('buildMembers übernimmt Name, Farbe und Icon', () {
    final member = buildMembers(
      userIds: ['a'],
      names: {'a': 'Alex'},
      styleRows: [row('a', 0, icon: '🐱')],
    ).single;

    expect((member.name, member.farbe, member.icon), ('Alex', '97afb9', '🐱'));
  });

  test('ohne Stil-Zeile Standardfarbe nach Position, beginnt nach 10 neu', () {
    final members = buildMembers(
      userIds: [for (var i = 0; i < 11; i++) 'u$i'],
      names: {},
      styleRows: [],
    );

    expect(members.map((m) => m.farbe), [...memberColors, memberColors.first]);
  });

  test('buildMembers setzt bei fehlendem Namen einen leeren Text', () {
    final members = buildMembers(userIds: ['a'], names: {}, styleRows: []);

    expect(members.single.name, '');
  });
}
