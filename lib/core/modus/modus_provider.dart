import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/preferences_provider.dart';

enum Modus { eltern, kind }

/// Eltern- oder Kinder-Modus dieses Geräts, dauerhaft gespeichert.
final modusProvider = NotifierProvider<ModusNotifier, Modus>(ModusNotifier.new);

class ModusNotifier extends Notifier<Modus> {
  static const _key = 'modus';

  @override
  Modus build() {
    final saved = ref.watch(preferencesProvider).getString(_key);
    return Modus.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => Modus.eltern,
    );
  }

  Future<void> sperren() => _set(Modus.kind);

  Future<void> entsperren() => _set(Modus.eltern);

  Future<void> _set(Modus modus) async {
    state = modus;
    await ref.read(preferencesProvider).setString(_key, modus.name);
  }
}
