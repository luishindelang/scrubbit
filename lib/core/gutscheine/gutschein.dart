/// Ein Gutschein des Haushalts; [farbe] ist Hex ohne `#` wie `Member.farbe`.
class Gutschein {
  const Gutschein({
    required this.id,
    required this.emoji,
    required this.titel,
    required this.kosten,
    required this.farbe,
  });

  factory Gutschein.fromJson(Map<String, dynamic> json) => Gutschein(
    id: json['id'] as String,
    emoji: json['emoji'] as String,
    titel: json['titel'] as String,
    kosten: json['kosten'] as int,
    farbe: json['farbe'] as String,
  );

  final String id;
  final String emoji;
  final String titel;
  final int kosten;
  final String farbe;

  Gutschein copyWith({
    String? emoji,
    String? titel,
    int? kosten,
    String? farbe,
  }) => Gutschein(
    id: id,
    emoji: emoji ?? this.emoji,
    titel: titel ?? this.titel,
    kosten: kosten ?? this.kosten,
    farbe: farbe ?? this.farbe,
  );
}

/// Eine eingelöste Punkte-Ausgabe; [kosten] ist der Preis damals.
class Einloesung {
  const Einloesung({
    required this.id,
    required this.userId,
    required this.am,
    required this.kosten,
    this.gutscheinId,
    this.titel,
    this.emoji,
  });

  /// [json] ist eine Zeile aus `redemptions` mit eingebettetem `vouchers(titel, emoji)`.
  factory Einloesung.fromJson(Map<String, dynamic> json) {
    final gutschein = json['vouchers'] as Map<String, dynamic>?;
    return Einloesung(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      am: DateTime.parse(json['am'] as String).toLocal(),
      kosten: json['kosten'] as int,
      gutscheinId: json['gutschein_id'] as String?,
      titel: gutschein?['titel'] as String?,
      emoji: gutschein?['emoji'] as String?,
    );
  }

  final String id;
  final String userId;
  final DateTime am;
  final int kosten;
  final String? gutscheinId;

  /// Null, wenn der Gutschein hart gelöscht wurde.
  final String? titel;
  final String? emoji;
}
