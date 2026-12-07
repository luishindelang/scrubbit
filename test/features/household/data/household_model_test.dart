import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/features/household/data/household_model.dart';

void main() {
  test('fromJson liest id und name', () {
    final household = Household.fromJson({'id': 'a', 'name': 'WG'});

    expect((household.id, household.name), ('a', 'WG'));
  });
}
