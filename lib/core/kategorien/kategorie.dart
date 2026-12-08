/// Eine Aufgaben-Kategorie des Haushalts.
class Kategorie {
  const Kategorie({required this.id, required this.name, required this.emoji});

  factory Kategorie.fromJson(Map<String, dynamic> json) => Kategorie(
    id: json['id'] as String,
    name: json['name'] as String,
    emoji: json['emoji'] as String,
  );

  final String id;
  final String name;
  final String emoji;
}
