import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network.dart';
import '../data/household.dart';
import '../data/household_member.dart';
import '../data/household_repository.dart';
import '../data/join_request.dart';

final householdRepositoryProvider = Provider<HouseholdRepository>((ref) {
  return HouseholdRepository(ref.watch(supabaseProvider));
});

/// Alle Haushalte inklusive eigenem Status.
final householdsProvider = FutureProvider.autoDispose<List<Household>>((ref) {
  return ref.watch(householdRepositoryProvider).list();
});

/// Alle Haushalte, in denen der Nutzer Mitglied oder Besitzer ist.
final myHouseholdsProvider = Provider.autoDispose<List<Household>>((ref) {
  final households = ref.watch(householdsProvider).value ?? const [];
  return [
    for (final h in households)
      if (h.isMine) h,
  ];
});

final householdMembersProvider = FutureProvider.autoDispose
    .family<List<HouseholdMember>, String>((ref, householdId) {
      return ref.watch(householdRepositoryProvider).members(householdId);
    });

/// Nur für den Owner gefüllt; anderen liefert die DB nichts.
final householdRequestsProvider = FutureProvider.autoDispose
    .family<List<JoinRequest>, String>((ref, householdId) {
      return ref
          .watch(householdRepositoryProvider)
          .pendingRequests(householdId);
    });

/// Einladungs-Code, null wenn der Nutzer nicht Owner ist.
final householdCodeProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, householdId) {
      return ref.watch(householdRepositoryProvider).myCode(householdId);
    });

/// Lade- und Fehlerzustand der Haushalt-Aktionen, wie `loginControllerProvider`.
final householdControllerProvider =
    NotifierProvider.autoDispose<HouseholdController, AsyncValue<void>>(
      HouseholdController.new,
    );

class HouseholdController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> create(String name, HouseholdJoinMode joinMode) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return Future.value();
    return _run(() => _repository.create(trimmed, joinMode));
  }

  Future<void> join(String id) => _run(() => _repository.join(id));

  Future<void> request(String id) => _run(() => _repository.request(id));

  Future<void> leave(String id) => _run(() => _repository.leave(id));

  // Die DB vergleicht exakt; Leerzeichen oder Kleinschreibung beim Abtippen
  // sollen nicht zu "Code ungültig" führen.
  Future<void> joinByCode(String raw) {
    final code = raw.replaceAll(RegExp(r'\s'), '').toUpperCase();
    if (code.isEmpty) return Future.value();
    return _run(() => _repository.joinByCode(code));
  }

  Future<void> regenerateCode(String id) =>
      _run(() => _repository.regenerateCode(id), householdId: id);

  Future<void> removeMember(String id, String userId) =>
      _run(() => _repository.removeMember(id, userId), householdId: id);

  Future<void> approve(String requestId) =>
      _run(() => _repository.approve(requestId));

  Future<void> reject(String requestId) =>
      _run(() => _repository.reject(requestId));

  Future<void> withdrawRequest(String id) =>
      _run(() => _repository.withdrawRequest(id), householdId: id);

  HouseholdRepository get _repository => ref.read(householdRepositoryProvider);

  // [householdId]: welcher Haushalt betroffen ist; ohne Angabe alle eigenen.
  Future<void> _run(
    Future<void> Function() action, {
    String? householdId,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    // Jede Aktion ändert die Liste, den eigenen Status oder Details eines
    // eigenen Haushalts. Nach dem invalidate sofort lesen, sonst lädt
    // Riverpod erst im nächsten Event-Loop-Durchlauf; wer die Aktion
    // awaitet, soll die frischen Daten schon sehen. Ladefehler zeigt der
    // Screen über die jeweiligen Provider.
    final ids = householdId != null
        ? [householdId]
        : [for (final h in ref.read(myHouseholdsProvider)) h.id];
    ref.invalidate(householdsProvider);
    ref.read(householdsProvider);
    ref.invalidate(householdMembersProvider);
    ref.invalidate(householdRequestsProvider);
    ref.invalidate(householdCodeProvider);
    // Nur neu laden, was gerade jemand anzeigt.
    for (final id in ids) {
      for (final provider in [
        householdMembersProvider(id),
        householdRequestsProvider(id),
        householdCodeProvider(id),
      ]) {
        if (ref.exists(provider)) ref.read(provider);
      }
    }
  }
}
