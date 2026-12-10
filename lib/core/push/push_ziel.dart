/// Wohin ein Tipp auf einen Push führt; null = nur die App öffnen.
String? pushZiel(Map<String, dynamic> data) {
  final id = data['aufgabe_id'];
  if (id is! String || id.isEmpty) return null;
  return '/kalender?aufgabe=${Uri.encodeQueryComponent(id)}';
}
