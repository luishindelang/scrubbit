import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/modus/modus_provider.dart';
import 'package:scrubbit/core/storage/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test_app.dart';

void main() {
  ProviderContainer containerMit(SharedPreferencesWithCache prefs) {
    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('startet im Eltern-Modus', () async {
    final container = containerMit(await buildTestPrefs());

    expect(container.read(modusProvider), Modus.eltern);
  });

  test('Kind-Modus bleibt nach Neustart', () async {
    final prefs = await buildTestPrefs();
    await containerMit(prefs).read(modusProvider.notifier).sperren();

    expect(containerMit(prefs).read(modusProvider), Modus.kind);
  });

  test('Entsperren bleibt nach Neustart', () async {
    final prefs = await buildTestPrefs();
    final notifier = containerMit(prefs).read(modusProvider.notifier);
    await notifier.sperren();
    await notifier.entsperren();

    expect(containerMit(prefs).read(modusProvider), Modus.eltern);
  });
}
