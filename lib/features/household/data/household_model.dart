/// Ein Haushalt aus der Portal-Tabelle `households`.
class Household {
  const Household({required this.id, required this.name});

  factory Household.fromJson(Map<String, dynamic> json) =>
      Household(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;
}
