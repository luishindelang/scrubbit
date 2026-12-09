import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/aufgaben/verschiebungen_repository.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('VerschiebungenRepository.uebersetze', () {
    test('23505 (Termin schon verschoben) wird verständliche Meldung', () {
      final e = VerschiebungenRepository.uebersetze(
        const PostgrestException(message: 'dup', code: '23505'),
      );
      expect(e, isA<ValidationException>());
      expect(e.message, 'Dieser Termin ist schon verschoben.');
    });

    test('23514 (Ziel = Ursprungstag) wird verständliche Meldung', () {
      final e = VerschiebungenRepository.uebersetze(
        const PostgrestException(message: 'check', code: '23514'),
      );
      expect(e, isA<ValidationException>());
      expect(e.message, 'Bitte einen anderen Tag wählen.');
    });

    test('andere Fehler gehen wie sonst durch mapException', () {
      final e = VerschiebungenRepository.uebersetze(
        const PostgrestException(message: 'rls', code: '42501'),
      );
      expect(e, isA<PermissionException>());
    });
  });
}
