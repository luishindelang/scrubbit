import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/features/start/application/start_filter_provider.dart';

void main() {
  ProviderContainer build() {
    final c = ProviderContainer.test();
    c.listen(startFilterProvider, (_, _) {});
    return c;
  }

  test('startFilterProvider steht anfangs auf Alle (null)', () {
    expect(build().read(startFilterProvider), isNull);
  });

  test('waehlen setzt die Person', () {
    final c = build();

    c.read(startFilterProvider.notifier).waehlen('u1');

    expect(c.read(startFilterProvider), 'u1');
  });

  test('waehlen(null) zeigt wieder Alle', () {
    final c = build();
    c.read(startFilterProvider.notifier).waehlen('u1');

    c.read(startFilterProvider.notifier).waehlen(null);

    expect(c.read(startFilterProvider), isNull);
  });

  test('zuruecksetzen setzt auf Alle', () {
    final c = build();
    c.read(startFilterProvider.notifier).waehlen('u2');

    c.read(startFilterProvider.notifier).zuruecksetzen();

    expect(c.read(startFilterProvider), isNull);
  });
}
