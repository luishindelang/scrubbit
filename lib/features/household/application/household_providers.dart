import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network.dart';
import '../../../core/storage/preferences_provider.dart';
import '../../auth/application/auth_provider.dart';
import '../data/household_model.dart';
import '../data/household_repository.dart';

// autoDispose: Beim Abmelden (Redirect auf Login) fällt die Liste weg, der
// nächste Nutzer sieht sie nicht. Kein Retry, die UI hat „Neu laden“.
final householdsProvider = FutureProvider.autoDispose<List<Household>>((ref) {
  if (ref.watch(hasSupabaseProvider)) {
    // Nur die id, damit ein Token-Refresh nicht neu lädt.
    ref.watch(currentUserProvider.select((user) => user?.id));
  }
  return ref.watch(householdRepositoryProvider).list();
}, retry: (_, _) => null);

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
  final list = households.value;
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
