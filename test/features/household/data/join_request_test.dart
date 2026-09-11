import 'package:flutter_template/features/household/data/join_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('JoinRequest.shortUserId sind die ersten 8 Zeichen', () {
    const request = JoinRequest(
      id: 'r1',
      householdId: 'h1',
      userId: '0123456789abcdef',
    );

    expect(request.shortUserId, '01234567');
  });
}
