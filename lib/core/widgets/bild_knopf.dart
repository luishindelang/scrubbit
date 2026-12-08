import 'package:flutter/material.dart';

/// Knopf aus einem Bild; ohne `onTap` zeigt er `bildAus`.
class BildKnopf extends StatelessWidget {
  const BildKnopf({
    super.key,
    required this.bild,
    required this.bildAus,
    required this.label,
    required this.onTap,
    this.groesse = 48,
  });

  final String bild;
  final String bildAus;
  final String label;
  final VoidCallback? onTap;
  final double groesse;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Image.asset(
          onTap == null ? bildAus : bild,
          width: groesse,
          height: groesse,
        ),
      ),
    ),
  );
}
