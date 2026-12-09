/// Eine Aufgabe, deren Termin von [von] auf [auf] verschoben ist (`scrubbit.postponements`).
class Verschiebung {
  const Verschiebung({
    required this.householdId,
    required this.aufgabeId,
    required this.von,
    required this.auf,
  });

  factory Verschiebung.fromJson(Map<String, dynamic> json) => Verschiebung(
    householdId: json['household_id'] as String,
    aufgabeId: json['aufgabe_id'] as String,
    von: DateTime.parse(json['von'] as String),
    auf: DateTime.parse(json['auf'] as String),
  );

  final String householdId;
  final String aufgabeId;
  final DateTime von;
  final DateTime auf;

  Map<String, dynamic> toJson() => {
    'household_id': householdId,
    'aufgabe_id': aufgabeId,
    'von': _text(von),
    'auf': _text(auf),
  };
}

String _text(DateTime d) => d.toIso8601String().substring(0, 10);
