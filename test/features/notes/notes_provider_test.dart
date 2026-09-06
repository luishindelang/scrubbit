import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_template/core/storage/preferences_provider.dart';
import 'package:flutter_template/features/notes/application/notes_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_app.dart';

void main() {
  test('startet ohne Notizen', () async {
    final prefs = await buildTestPrefs();
    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    expect(container.read(notesProvider), isEmpty);
  });

  test('add legt Notiz an und speichert sie', () async {
    final prefs = await buildTestPrefs();
    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    await container
        .read(notesProvider.notifier)
        .add(title: 'Einkaufen', body: 'Milch, Brot');

    final notes = container.read(notesProvider);
    expect(notes, hasLength(1));
    expect(notes.first.title, 'Einkaufen');
    expect(notes.first.body, 'Milch, Brot');

    final secondContainer = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(secondContainer.dispose);

    final reloaded = secondContainer.read(notesProvider);
    expect(reloaded, hasLength(1));
    expect(reloaded.first.title, 'Einkaufen');
  });

  test('neueste Notiz steht vorn', () async {
    final prefs = await buildTestPrefs();
    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(notesProvider.notifier);
    await notifier.add(title: 'Erste', body: 'zuerst angelegt');
    await notifier.add(title: 'Zweite', body: 'danach angelegt');

    final notes = container.read(notesProvider);
    expect(notes[0].title, 'Zweite');
  });

  test('remove löscht Notiz und speichert', () async {
    final prefs = await buildTestPrefs();
    final container = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(notesProvider.notifier);
    await notifier.add(title: 'Einkaufen', body: 'Milch, Brot');
    final id = container.read(notesProvider).first.id;

    await notifier.remove(id);

    expect(container.read(notesProvider), isEmpty);

    final secondContainer = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(secondContainer.dispose);

    expect(secondContainer.read(notesProvider), isEmpty);
  });
}
