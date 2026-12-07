import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';

/// Kalender mit Monats- und Jahresansicht. Noch leer (Grundgerüst).
class KalenderScreen extends StatelessWidget {
  const KalenderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.kalenderTitle)),
      body: const SizedBox.shrink(),
    );
  }
}
