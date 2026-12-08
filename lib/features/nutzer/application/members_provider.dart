import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/household/household_providers.dart';
import '../../../core/network/network.dart';
import '../data/members_repository.dart';
import '../domain/member.dart';

final membersProvider =
    AsyncNotifierProvider.autoDispose<MembersNotifier, List<Member>>(
      MembersNotifier.new,
      retry: (_, _) => null,
    );

class MembersNotifier extends AsyncNotifier<List<Member>> {
  @override
  Future<List<Member>> build() async {
    final household = ref.watch(currentHouseholdProvider);
    if (household.hasError) {
      Error.throwWithStackTrace(household.error!, household.stackTrace!);
    }
    // Bleibt im Ladezustand, bis der Haushalt feststeht (dann neuer build).
    if (household.isLoading) return Completer<List<Member>>().future;
    final id = household.value?.id;
    if (id == null) return const [];
    return ref.watch(membersRepositoryProvider).list(id);
  }

  Future<void> setColor(String userId, String farbe) =>
      _update(userId, (member) => member.withFarbe(farbe));

  Future<void> setIcon(String userId, String? icon) =>
      _update(userId, (member) => member.withIcon(icon));

  /// [newIndex] ist der Zielindex nach dem Entfernen.
  Future<void> reorder(int oldIndex, int newIndex) {
    final members = [...state.requireValue];
    members.insert(newIndex, members.removeAt(oldIndex));
    return _save(members);
  }

  Future<void> _update(String userId, Member Function(Member) change) => _save([
    for (final member in state.requireValue)
      member.userId == userId ? change(member) : member,
  ]);

  // shortcut: bei zwei schnellen Änderungen kann der Rücksprung die zweite
  // verdecken, serialisieren, falls das in der Praxis auffällt.
  Future<void> _save(List<Member> members) async {
    final previous = state;
    final householdId = ref.read(currentHouseholdProvider).requireValue!.id;
    state = AsyncData(members);
    try {
      await ref.read(membersRepositoryProvider).save(householdId, members);
    } on AppException {
      if (ref.mounted) state = previous;
      rethrow;
    }
  }
}
