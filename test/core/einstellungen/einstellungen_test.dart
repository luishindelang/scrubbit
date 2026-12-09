import 'package:flutter_test/flutter_test.dart';
import 'package:scrubbit/core/einstellungen/einstellungen.dart';

void main() {
  test('Standardwerte: Strafpunkte an, Verpasste nicht wichtig', () {
    const e = Einstellungen();

    expect((e.strafpunkte, e.verpassteWichtig), (true, false));
  });

  test('fromJson liest strafpunkte und verpasste_wichtig', () {
    final e = Einstellungen.fromJson(const {
      'strafpunkte': false,
      'verpasste_wichtig': true,
    });

    expect((e.strafpunkte, e.verpassteWichtig), (false, true));
  });

  test('copyWith ändert nur das genannte Feld', () {
    const e = Einstellungen();

    expect(
      e.copyWith(verpassteWichtig: true),
      const Einstellungen(strafpunkte: true, verpassteWichtig: true),
    );
    expect(
      e.copyWith(strafpunkte: false),
      const Einstellungen(strafpunkte: false, verpassteWichtig: false),
    );
  });

  test('gleiche Werte sind gleich und haben denselben hashCode', () {
    const a = Einstellungen(strafpunkte: false, verpassteWichtig: true);
    const b = Einstellungen(strafpunkte: false, verpassteWichtig: true);

    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('unterschiedliche Werte sind ungleich', () {
    expect(
      const Einstellungen(),
      isNot(const Einstellungen(strafpunkte: false)),
    );
  });
}
