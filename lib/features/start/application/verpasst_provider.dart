import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgaben_provider.dart';
import '../../../core/aufgaben/verpasst.dart';
import '../../../core/aufgaben/verschiebungen_provider.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/einstellungen/einstellungen_provider.dart';
import '../../../core/erledigungen/erledigungen_provider.dart';

/// Verpasste Aufgaben; null, solange die Aufgaben nicht geladen sind.
final verpassteProvider = Provider.autoDispose<List<Verpasst>?>((ref) {
  final aufgaben = ref.watch(aufgabenProvider).value;
  if (aufgaben == null) return null;
  return verpasstFuer(
    aufgaben,
    ref.watch(uhrProvider)(),
    verschiebungen: ref.watch(verschiebungenProvider).value ?? const [],
    erledigungen: ref.watch(erledigungenProvider).value ?? const [],
    // Ladend oder Fehler zählt als aus, die Liste wartet nie darauf.
    alleWichtig:
        ref.watch(einstellungenProvider).value?.verpassteWichtig ?? false,
  );
});
