import 'dart:ui';

import '../../../core/theme/theme_spec.dart';

/// Ein vom Nutzer wählbares Design: Name plus Design-Beschreibung.
class ThemePreset {
  const ThemePreset({required this.id, required this.name, required this.spec});

  // Vor `spec` wurde nur `seed` gespeichert; diese Form bleibt lesbar, damit
  // bereits angelegte Designs nicht verloren gehen.
  factory ThemePreset.fromJson(Map<String, Object?> json) {
    final spec = json['spec'];
    return ThemePreset(
      id: json['id'] as String,
      name: json['name'] as String,
      spec: spec is Map<String, Object?>
          ? ThemeSpec.fromJson(spec)
          : ThemeSpec(seed: Color(json['seed'] as int)),
    );
  }

  static const defaultId = 'default';

  final String id;
  final String name;
  final ThemeSpec spec;

  Color get seed => spec.seed;

  bool get isDefault => id == defaultId;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'spec': spec.toJson(),
  };

  ThemePreset copyWith({String? name, ThemeSpec? spec}) =>
      ThemePreset(id: id, name: name ?? this.name, spec: spec ?? this.spec);
}
