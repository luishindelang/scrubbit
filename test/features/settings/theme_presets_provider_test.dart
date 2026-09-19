import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/storage/preferences_provider.dart';
import 'package:flutter_template/core/theme/theme.dart';
import 'package:flutter_template/features/settings/application/theme_presets_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test_app.dart';

void main() {
  ProviderContainer buildContainer(SharedPreferencesWithCache prefs) {
    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('ohne gespeicherte Daten nur Standard und Standard aktiv', () async {
    final prefs = await buildTestPrefs();
    final container = buildContainer(prefs);

    final state = container.read(themePresetsProvider);

    expect(state.presets.length, 1);
    expect(state.presets.first.isDefault, isTrue);
    expect(state.active.isDefault, isTrue);
  });

  test('add fügt Preset hinzu und macht es aktiv', () async {
    final prefs = await buildTestPrefs();
    final container = buildContainer(prefs);
    const spec = ThemeSpec(seed: Color(0xFF1976D2));

    await container.read(themePresetsProvider.notifier).add('Ozean', spec);

    final state = container.read(themePresetsProvider);
    expect(state.presets.length, 2);
    expect(state.active.name, 'Ozean');
    expect(state.active.seed, spec.seed);
  });

  test('select wechselt aktives Preset und bleibt nach Neustart', () async {
    final prefs = await buildTestPrefs();
    final container = buildContainer(prefs);
    final notifier = container.read(themePresetsProvider.notifier);

    final a = await notifier.add('A', const ThemeSpec(seed: Color(0xFFAA0000)));
    await notifier.add('B', const ThemeSpec(seed: Color(0xFF00AA00)));
    await notifier.select(a.id);

    final container2 = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container2.dispose);
    final state2 = container2.read(themePresetsProvider);

    expect(state2.active.id, a.id);
    expect(state2.presets.length, 3);
  });

  test('update ändert Name und Farbe', () async {
    final prefs = await buildTestPrefs();
    final container = buildContainer(prefs);
    final notifier = container.read(themePresetsProvider.notifier);
    final added = await notifier.add(
      'Ozean',
      const ThemeSpec(seed: Color(0xFF1976D2)),
    );

    await notifier.update(
      added.copyWith(
        name: 'Wald',
        spec: const ThemeSpec(seed: Color(0xFF2E7D32)),
      ),
    );

    final updated = container
        .read(themePresetsProvider)
        .presets
        .firstWhere((p) => p.id == added.id);
    expect(updated.name, 'Wald');
    expect(updated.seed, const Color(0xFF2E7D32));
  });

  test('remove entfernt Preset, aktives fällt auf Standard zurück', () async {
    final prefs = await buildTestPrefs();
    final container = buildContainer(prefs);
    final notifier = container.read(themePresetsProvider.notifier);
    final added = await notifier.add(
      'Ozean',
      const ThemeSpec(seed: Color(0xFF1976D2)),
    );

    await notifier.remove(added.id);

    final state = container.read(themePresetsProvider);
    expect(state.presets.length, 1);
    expect(state.active.isDefault, isTrue);
  });

  test('Standard kann nicht geändert oder gelöscht werden', () async {
    final prefs = await buildTestPrefs();
    final container = buildContainer(prefs);
    final notifier = container.read(themePresetsProvider.notifier);
    final before = container.read(themePresetsProvider);
    final standard = before.presets.first;

    await notifier.update(standard.copyWith(name: 'Geändert'));
    await notifier.remove(standard.id);

    final after = container.read(themePresetsProvider);
    expect(after.presets.length, 1);
    expect(after.presets.first.name, standard.name);
  });

  test('leerer Name wird nicht angelegt', () async {
    final prefs = await buildTestPrefs();
    final container = buildContainer(prefs);
    final notifier = container.read(themePresetsProvider.notifier);

    await notifier.add('   ', const ThemeSpec(seed: Color(0xFF1976D2)));

    expect(container.read(themePresetsProvider).presets.length, 1);
  });

  test('add speichert den kompletten Spec', () async {
    final prefs = await buildTestPrefs();
    final container = buildContainer(prefs);
    const spec = ThemeSpec(
      seed: Color(0xFF1976D2),
      accent: Color(0xFFD32F2F),
      radius: ThemeRadius.large,
    );

    final added = await container
        .read(themePresetsProvider.notifier)
        .add('Ozean', spec);

    final container2 = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container2.dispose);
    final state2 = container2.read(themePresetsProvider);
    final restored = state2.presets.firstWhere((p) => p.id == added.id);

    expect(restored.spec, spec);
  });

  test('update ändert den Spec', () async {
    final prefs = await buildTestPrefs();
    final container = buildContainer(prefs);
    final notifier = container.read(themePresetsProvider.notifier);
    final added = await notifier.add(
      'Ozean',
      const ThemeSpec(seed: Color(0xFF1976D2)),
    );

    await notifier.update(
      added.copyWith(
        spec: const ThemeSpec(
          seed: Color(0xFF1976D2),
          radius: ThemeRadius.square,
        ),
      ),
    );

    final updated = container
        .read(themePresetsProvider)
        .presets
        .firstWhere((p) => p.id == added.id);
    expect(updated.spec.radius, ThemeRadius.square);
  });
}
