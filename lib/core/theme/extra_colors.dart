import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';

/// Farben des Design-Systems, für die `ColorScheme` keine Rolle hat
/// (`extra-*`-Tokens, Name ohne `extra-`).
class ExtraColors extends ThemeExtension<ExtraColors> {
  const ExtraColors(this.colors);

  // Platzhalter des Templates; ein `ThemeSpec` ergänzt oder ersetzt sie mit
  // `lightExtras`/`darkExtras`.
  static const light = ExtraColors({
    'success': Color(0xFF1B873F),
    'onSuccess': Color(0xFFFFFFFF),
    'warning': Color(0xFF9A6700),
    'onWarning': Color(0xFFFFFFFF),
  });
  static const dark = ExtraColors({
    'success': Color(0xFF7DD99A),
    'onSuccess': Color(0xFF00391A),
    'warning': Color(0xFFF5C26B),
    'onWarning': Color(0xFF422C00),
  });

  final Map<String, Color> colors;

  // Wirft statt null zu liefern: Ein Tippfehler im Namen fällt so im Test
  // auf und nicht erst als falsche Farbe.
  Color operator [](String name) =>
      colors[name] ??
      (throw ArgumentError.value(
        name,
        'name',
        'Keine Extra-Farbe; vorhanden: ${colors.keys.join(', ')}',
      ));

  ExtraColors merge(Map<String, Color> other) =>
      other.isEmpty ? this : ExtraColors({...colors, ...other});

  @override
  ExtraColors copyWith({Map<String, Color>? colors}) =>
      ExtraColors(colors ?? this.colors);

  // Farben, die nur eine Seite kennt, springen zur Hälfte um, weil es
  // nichts zu mischen gibt.
  @override
  ExtraColors lerp(covariant ThemeExtension<ExtraColors>? other, double t) {
    if (other is! ExtraColors) return this;
    final near = t < 0.5 ? colors : other.colors;
    final mixed = <String, Color>{};
    for (final name in {...colors.keys, ...other.colors.keys}) {
      final (from, to) = (colors[name], other.colors[name]);
      final color = from != null && to != null
          ? Color.lerp(from, to, t)
          : near[name];
      if (color != null) mixed[name] = color;
    }
    return ExtraColors(mixed);
  }

  @override
  bool operator ==(Object other) =>
      other is ExtraColors && mapEquals(other.colors, colors);

  @override
  int get hashCode => Object.hashAllUnordered(
    colors.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}

extension ExtraColorsContext on BuildContext {
  ExtraColors get extraColors => Theme.of(this).extension<ExtraColors>()!;
}
