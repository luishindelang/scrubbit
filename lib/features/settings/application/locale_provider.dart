import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences_provider.dart';

/// Vom Nutzer gewählte Sprache. `null` heißt: Systemsprache nehmen.
///
/// Lesen:   `ref.watch(localeProvider)`
/// Setzen:  `ref.read(localeProvider.notifier).set(const Locale('en'))`
final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

class LocaleNotifier extends Notifier<Locale?> {
  static const _key = 'locale';

  @override
  Locale? build() {
    final saved = ref.watch(preferencesProvider).getString(_key);
    return saved == null || saved.isEmpty ? null : Locale(saved);
  }

  Future<void> set(Locale? locale) async {
    state = locale;
    final prefs = ref.read(preferencesProvider);
    if (locale == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, locale.languageCode);
    }
  }
}
