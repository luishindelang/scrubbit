import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/current_user_provider.dart';
import '../household/household_providers.dart';
import '../network/network.dart';
import '../nutzer/members_provider.dart';
import 'neuigkeit.dart';
import 'neuigkeiten_repository.dart';

final neuigkeitenProvider =
    AsyncNotifierProvider.autoDispose<NeuigkeitenNotifier, List<Neuigkeit>>(
      NeuigkeitenNotifier.new,
      retry: (_, _) => null,
    );

class NeuigkeitenNotifier extends AsyncNotifier<List<Neuigkeit>> {
  @override
  Future<List<Neuigkeit>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<List<Neuigkeit>>().future;
    final id = household.value?.id;
    if (id == null) return const [];
    return ref.watch(neuigkeitenRepositoryProvider).alle(id);
  }

  Future<void> anlegen({
    required NeuigkeitArt art,
    String? aufgabeId,
    required String text,
    List<String>? empfaenger,
  }) => _write(
    (repo, householdId) => repo.anlegen(
      householdId,
      art: art,
      aufgabeId: aufgabeId,
      text: text,
      empfaenger: empfaenger,
    ),
  );

  Future<void> gelesen(String id) => _write((repo, _) => repo.gelesen(id));

  Future<void> alleGelesen() =>
      _write((repo, householdId) => repo.alleGelesen(householdId));

  /// Legt die Entwürfe zu einer Aufgabe an; ein Fehler kippt nie die Aktion davor.
  Future<void> melden(
    String aufgabeId,
    List<NeuigkeitEntwurf> entwuerfe,
  ) async {
    for (final e in entwuerfe) {
      try {
        await anlegen(
          art: e.art,
          aufgabeId: aufgabeId,
          text: e.text,
          empfaenger: e.empfaenger,
        );
      } on Object {
        // Die Glocke ist nachrangig; die Aufgabe ist schon gespeichert.
      }
    }
  }

  Future<void> _write(
    Future<void> Function(NeuigkeitenRepository, String) action,
  ) async {
    final householdId = ref.read(currentHouseholdProvider).requireValue!.id;
    await action(ref.read(neuigkeitenRepositoryProvider), householdId);
    // Das Fenster kann schon zu sein, bevor der Server geantwortet hat.
    if (ref.mounted) ref.invalidateSelf();
  }
}

/// Anzahl ungelesener Neuigkeiten für die Glocke.
final ungeleseneProvider = Provider.autoDispose<int>((ref) {
  final liste = ref.watch(neuigkeitenProvider).value ?? const [];
  return liste.where((n) => !n.gelesen).length;
});

/// Name des angemeldeten Mitglieds; null ohne Backend oder solange die Liste lädt.
final ichNameProvider = Provider.autoDispose<String?>((ref) {
  if (!ref.watch(hasSupabaseProvider)) return null;
  final id = ref.watch(currentUserProvider.select((u) => u?.id));
  final members = ref.watch(membersProvider).value ?? const [];
  return members.where((m) => m.userId == id).firstOrNull?.name;
});
