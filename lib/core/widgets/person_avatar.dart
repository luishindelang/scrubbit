import 'package:flutter/material.dart';

import '../nutzer/member.dart';
import '../theme/theme.dart';

/// Runder Personen-Kreis in der Nutzerfarbe mit Icon oder Anfangsbuchstabe.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.member, this.radius});

  final Member member;

  /// Null: Größe der Umgebung (z. B. Chip).
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final farbe =
        parseHexColor(member.farbe) ?? Theme.of(context).colorScheme.primary;
    return CircleAvatar(
      radius: radius,
      backgroundColor: farbe,
      foregroundColor: onDataColor(farbe),
      // Der Chip gibt weniger Platz als der Kreis will, darum mitskalieren.
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: FittedBox(child: Text(member.zeichen)),
      ),
    );
  }
}
