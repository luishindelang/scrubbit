import 'dart:ui';

/// Ein vom Nutzer wählbares Design: Name plus Seed-Farbe.
class ThemePreset {
  const ThemePreset({required this.id, required this.name, required this.seed});

  factory ThemePreset.fromJson(Map<String, Object?> json) => ThemePreset(
    id: json['id'] as String,
    name: json['name'] as String,
    seed: Color(json['seed'] as int),
  );

  static const defaultId = 'default';

  final String id;
  final String name;
  final Color seed;

  bool get isDefault => id == defaultId;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'seed': seed.toARGB32(),
  };

  ThemePreset copyWith({String? name, Color? seed}) =>
      ThemePreset(id: id, name: name ?? this.name, seed: seed ?? this.seed);
}
