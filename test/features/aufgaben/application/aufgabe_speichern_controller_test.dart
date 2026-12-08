import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/aufgabe.dart';
import 'package:scrubbit/core/aufgaben/aufgaben_repository.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/features/aufgaben/application/aufgabe_speichern_controller.dart';

import '../../../core/aufgaben/fake_aufgaben_repository.dart';

void main() {
  const aufgabe = Aufgabe(
    householdId: 'a',
    emoji: '🧹',
    titel: 'Fegen',
    art: Art.einmalig,
  );

  ProviderContainer container(FakeAufgabenRepository repository) {
    final c = ProviderContainer(
      overrides: [aufgabenRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(c.dispose);
    c.listen(aufgabeSpeichernProvider, (_, _) {});
    return c;
  }

  test('speichern gibt die Aufgabe ans Repository und liefert true', () async {
    final repository = FakeAufgabenRepository();
    final c = container(repository);

    final ok = await c
        .read(aufgabeSpeichernProvider.notifier)
        .speichern(aufgabe);

    expect(ok, isTrue);
    expect(repository.angelegt, [aufgabe]);
    expect(c.read(aufgabeSpeichernProvider).hasError, isFalse);
  });

  test('speichern mit Fehler setzt AsyncError und liefert false', () async {
    const fehler = NetworkException('Kaputt');
    final c = container(FakeAufgabenRepository(error: fehler));

    final ok = await c
        .read(aufgabeSpeichernProvider.notifier)
        .speichern(aufgabe);

    expect(ok, isFalse);
    expect(c.read(aufgabeSpeichernProvider).error, fehler);
  });
}
