import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';

/// Mitglieder des Haushalts mit Farbe, Icon und Eltern-Einstellungen. Noch leer (Grundgerüst).
class NutzerScreen extends StatelessWidget {
  const NutzerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.nutzerTitle)),
      body: const SizedBox.shrink(),
    );
  }
}
