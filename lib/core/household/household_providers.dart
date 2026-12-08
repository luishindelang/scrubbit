import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/network.dart';
import '../storage/preferences_provider.dart';
import '../auth/current_user_provider.dart';
import 'household_model.dart';
import 'household_repository.dart';

// autoDispose: Beim Abmelden (Redirect auf Login) fällt die Liste weg, der
// nächste Nutzer sieht sie nicht. Kein Retry, die UI hat „Neu laden“.
final householdsProvider = FutureProvider.autoDispose<List<Household>>((ref) {
  if (ref.watch(hasSupabaseProvider)) {
    // Nur die id, damit ein Token-Refresh nicht neu lädt.
    ref.watch(currentUserProvider.select((user) => user?.id));
  }
  return ref.watch(householdRepositoryProvider).list();
}, retry: (_, _) => null);

extension FreshHouseholds on AsyncValue<List<Household>> {
  /// Liste ohne die des vorigen Nutzers; bei `isReloading` hielte `value` sie fest.
  List<Household>? get fresh => isReloading ? null : value;
}

final selectedHouseholdIdProvider =
    NotifierProvider<SelectedHouseholdIdNotifier, String?>(
      SelectedHouseholdIdNotifier.new,
    );

class SelectedHouseholdIdNotifier extends Notifier<String?> {
  static const _key = 'household';

  @override
  String? build() => ref.watch(preferencesProvider).getString(_key);

  Future<void> select(String id) async {
    state = id;
    await ref.read(preferencesProvider).setString(_key, id);
  }
}

/// Der Haushalt, dessen Board gezeigt wird; `null`, solange keiner feststeht.
final currentHouseholdProvider = Provider.autoDispose<AsyncValue<Household?>>((
  ref,
) {
  final households = ref.watch(householdsProvider);
  final selected = ref.watch(selectedHouseholdIdProvider);
  // Nicht `whenData`: Das verliert beim Neuladen den bisherigen Wert.
  final list = households.fresh;
  if (list != null) {
    return AsyncData(
      list.where((h) => h.id == selected).firstOrNull ??
          (list.length == 1 ? list.single : null),
    );
  }
  final error = households.error;
  return error == null
      ? const AsyncLoading()
      : AsyncError(error, households.stackTrace!);
});
