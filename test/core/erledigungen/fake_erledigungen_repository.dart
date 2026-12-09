import 'package:scrubbit/core/erledigungen/erledigung.dart';
import 'package:scrubbit/core/erledigungen/erledigungen_repository.dart';
import 'package:scrubbit/core/network/network.dart';

class FakeErledigungenRepository implements ErledigungenRepository {
  FakeErledigungenRepository({this.error});

  /// Wird bei `abhaken` geworfen.
  final AppException? error;

  final abgehakt = <Erledigung>[];

  @override
  Future<void> abhaken(Erledigung erledigung) async {
    if (error case final e?) throw e;
    abgehakt.add(erledigung);
  }
}
