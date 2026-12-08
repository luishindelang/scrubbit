import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';

/// Gutscheine als Tickets mit Einlöse-Verlauf. Noch leer (Grundgerüst).
class GutscheineScreen extends StatelessWidget {
  const GutscheineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.gutscheineTitle)),
      body: const SizedBox.shrink(),
    );
  }
}
