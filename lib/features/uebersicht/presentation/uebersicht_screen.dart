import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';

/// Übersicht mit Wiederkehrend, Punkte-Grafik und Verlauf. Noch leer.
class UebersichtScreen extends StatelessWidget {
  const UebersichtScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.uebersichtTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.confirmation_number_rounded),
            tooltip: l10n.gutscheineTitle,
            onPressed: () => context.goNamed(AppRoute.gutscheine.name),
          ),
          IconButton(
            icon: const Icon(Icons.group_rounded),
            tooltip: l10n.nutzerTitle,
            onPressed: () => context.goNamed(AppRoute.nutzer.name),
          ),
          IconButton(
            icon: const Icon(Icons.insights_rounded),
            tooltip: l10n.statistikTitle,
            onPressed: () => context.goNamed(AppRoute.statistik.name),
          ),
        ],
      ),
      body: const SizedBox.shrink(),
    );
  }
}
