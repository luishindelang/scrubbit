import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/aufgaben_repository.dart';
import '../../../core/household/household_providers.dart';

/// Frühere Aufgaben zum getippten Namen; unter zwei Zeichen leer.
final vorlagenProvider = FutureProvider.autoDispose
    .family<List<Aufgabe>, String>((ref, suche) async {
      final householdId = ref.watch(currentHouseholdProvider).value?.id;
      if (suche.trim().length < 2 || householdId == null) return const [];
      return ref.watch(aufgabenRepositoryProvider).vorlagen(householdId, suche);
    });
