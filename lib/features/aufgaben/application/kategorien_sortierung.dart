import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgaben_repository.dart';
import '../../../core/household/household_providers.dart';
import '../../../core/kategorien/kategorie.dart';

final kategorienAnzahlProvider = FutureProvider.autoDispose<Map<String, int>>((
  ref,
) async {
  final id = ref.watch(currentHouseholdProvider).value?.id;
  if (id == null) return const {};
  return ref.watch(aufgabenRepositoryProvider).kategorienZaehlen(id);
}, retry: (_, _) => null);

/// Häufigste zuerst, bei Gleichstand alphabetisch.
List<Kategorie> nachHaeufigkeit(
  List<Kategorie> kategorien,
  Map<String, int> anzahl,
) => [...kategorien]
  ..sort((a, b) {
    final haeufiger = (anzahl[b.id] ?? 0).compareTo(anzahl[a.id] ?? 0);
    return haeufiger != 0
        ? haeufiger
        : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
