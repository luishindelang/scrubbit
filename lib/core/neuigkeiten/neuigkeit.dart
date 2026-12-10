enum NeuigkeitArt {
  jetztWichtig('jetzt_wichtig'),
  geaendert('geaendert'),
  neueNotiz('neue_notiz'),
  nichtMitgemacht('nicht_mitgemacht');

  const NeuigkeitArt(this.db);

  /// Wert der Spalte `art`.
  final String db;

  static NeuigkeitArt ausDb(String wert) =>
      values.firstWhere((a) => a.db == wert);
}

/// Text und Art einer Neuigkeit, die noch nicht gespeichert ist.
/// [empfaenger]: user_ids, null = ganzer Haushalt (Spalte `news.empfaenger`).
typedef NeuigkeitEntwurf = ({
  NeuigkeitArt art,
  String text,
  List<String>? empfaenger,
});

/// Eine Zeile aus `scrubbit.news`; `gelesen` gilt für den ganzen Haushalt.
class Neuigkeit {
  const Neuigkeit({
    required this.id,
    required this.art,
    required this.text,
    required this.am,
    required this.gelesen,
    this.aufgabeId,
    this.titel,
    this.emoji,
  });

  /// [json] ist eine Zeile aus `news` mit eingebettetem `tasks(titel, emoji)`.
  factory Neuigkeit.fromJson(Map<String, dynamic> json) {
    final aufgabe = json['tasks'] as Map<String, dynamic>?;
    return Neuigkeit(
      id: json['id'] as String,
      art: NeuigkeitArt.ausDb(json['art'] as String),
      text: json['text'] as String,
      am: DateTime.parse(json['am'] as String).toLocal(),
      gelesen: json['gelesen'] as bool,
      aufgabeId: json['aufgabe_id'] as String?,
      titel: aufgabe?['titel'] as String?,
      emoji: aufgabe?['emoji'] as String?,
    );
  }

  final String id;
  final NeuigkeitArt art;
  final String text;
  final DateTime am;
  final bool gelesen;
  final String? aufgabeId;

  /// Null, wenn die Aufgabe gelöscht wurde oder es keine gibt.
  final String? titel;
  final String? emoji;
}

/// Zeilen aus `news` ohne die Push-only-Arten (`verpasst`, `steht_an`) und alles Unbekannte.
List<Neuigkeit> neuigkeitenAusJson(List<Map<String, dynamic>> rows) {
  final arten = NeuigkeitArt.values.map((a) => a.db).toSet();
  return [
    for (final row in rows)
      if (arten.contains(row['art'])) Neuigkeit.fromJson(row),
  ];
}
