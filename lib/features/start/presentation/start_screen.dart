import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/l10n/l10n.dart';

/// Startseite mit den anstehenden Aufgaben. Noch leer (Grundgerüst).
class StartScreen extends StatelessWidget {
  const StartScreen({super.key, this.schloss, this.neueAufgabe});

  /// Von der App hereingereicht, weil Features sich nicht importieren.
  final Widget? schloss;
  final Widget? neueAufgabe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            tooltip: l10n.kalenderTitle,
            onPressed: () => context.goNamed(AppRoute.kalender.name),
          ),
          IconButton(
            icon: const Icon(Icons.stars_rounded),
            tooltip: l10n.uebersichtTitle,
            onPressed: () => context.goNamed(AppRoute.uebersicht.name),
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: l10n.settingsTooltip,
            onPressed: () => context.goNamed(AppRoute.settings.name),
          ),
          ?schloss,
        ],
      ),
      floatingActionButton: neueAufgabe,
      body: const SizedBox.shrink(),
    );
  }
}
