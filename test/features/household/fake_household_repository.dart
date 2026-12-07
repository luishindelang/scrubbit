import 'package:scrubbit/core/network/network.dart';
import 'package:scrubbit/features/household/data/household_model.dart';
import 'package:scrubbit/features/household/data/household_repository.dart';

const anna = Household(id: 'a', name: 'Familie Anna');
const wg = Household(id: 'b', name: 'WG Nord');

class FakeHouseholdRepository implements HouseholdRepository {
  FakeHouseholdRepository(this.households, {this.error});

  final List<Household> households;

  /// Wird genau beim ersten Aufruf geworfen.
  AppException? error;

  @override
  Future<List<Household>> list() async {
    final e = error;
    error = null;
    if (e != null) throw e;
    return households;
  }
}
