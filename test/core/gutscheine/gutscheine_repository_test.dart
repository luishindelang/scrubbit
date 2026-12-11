import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/gutscheine/gutscheine_repository.dart';
import 'package:scrubbit/core/network/network.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('GutscheineRepository.uebersetze (#115)', () {
    for (final (code, meldung) in [
      ('42501', 'kein_mitglied'),
      ('P0001', 'zu_wenig_punkte'),
      ('22023', 'gutschein_geloescht'),
    ]) {
      test('$code mit $meldung wird ValidationException', () {
        final e = GutscheineRepository.uebersetze(
          PostgrestException(message: meldung, code: code),
        );
        expect(e, isA<ValidationException>());
        expect(e.message, meldung);
      });
    }

    test('42501 mit anderer Meldung (RLS) bleibt PermissionException', () {
      final e = GutscheineRepository.uebersetze(
        const PostgrestException(message: 'rls', code: '42501'),
      );
      expect(e, isA<PermissionException>());
    });

    test('bekannte Meldung mit falschem Code zählt nicht', () {
      final e = GutscheineRepository.uebersetze(
        const PostgrestException(message: 'kein_mitglied', code: '22023'),
      );
      expect(e, isNot(isA<ValidationException>()));
    });

    test('anderer Fehler geht durch mapException', () {
      final e = GutscheineRepository.uebersetze(
        const PostgrestException(message: 'x', code: '404'),
      );
      expect(e, isA<NotFoundException>());
    });
  });
}
