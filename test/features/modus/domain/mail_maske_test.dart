import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/features/modus/domain/mail_maske.dart';

void main() {
  test('maskiereMail zeigt nur das erste Zeichen und die Domain', () {
    expect(maskiereMail('frank@beispiel.de'), 'f•••••@beispiel.de');
    expect(maskiereMail('a@b.de'), 'a•••••@b.de');
  });

  test('maskiereMail lässt Eingaben ohne @ unverändert', () {
    expect(maskiereMail('frank'), 'frank');
    expect(maskiereMail(''), '');
  });
}
