import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/kategorien/kategorie.dart';

void main() {
  test('fromJson übernimmt id, name und emoji', () {
    final k = Kategorie.fromJson({'id': 'k1', 'name': 'Bad', 'emoji': '🛁'});

    expect((k.id, k.name, k.emoji), ('k1', 'Bad', '🛁'));
  });
}
