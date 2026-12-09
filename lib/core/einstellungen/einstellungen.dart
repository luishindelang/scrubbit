/// Haushalts-Schalter aus `scrubbit.settings`; ohne Zeile gelten die Standardwerte.
class Einstellungen {
  const Einstellungen({this.strafpunkte = true, this.verpassteWichtig = false});

  factory Einstellungen.fromJson(Map<String, dynamic> json) => Einstellungen(
    strafpunkte: json['strafpunkte'] as bool,
    verpassteWichtig: json['verpasste_wichtig'] as bool,
  );

  final bool strafpunkte;
  final bool verpassteWichtig;

  Einstellungen copyWith({bool? strafpunkte, bool? verpassteWichtig}) =>
      Einstellungen(
        strafpunkte: strafpunkte ?? this.strafpunkte,
        verpassteWichtig: verpassteWichtig ?? this.verpassteWichtig,
      );

  @override
  bool operator ==(Object other) =>
      other is Einstellungen &&
      other.strafpunkte == strafpunkte &&
      other.verpassteWichtig == verpassteWichtig;

  @override
  int get hashCode => Object.hash(strafpunkte, verpassteWichtig);
}
