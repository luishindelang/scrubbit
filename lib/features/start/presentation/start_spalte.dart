import 'package:flutter/material.dart';

import '../../../core/aufgaben/termin.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/theme/theme.dart';
import '../domain/start_spalten.dart';
import 'start_karte.dart';

/// Eine scrollbare Liste anstehender Aufgaben; am Tablet mit Titel und Zähler.
class StartSpalte extends StatelessWidget {
  const StartSpalte({
    super.key,
    required this.spalte,
    required this.eintraege,
    required this.members,
    required this.handy,
    required this.onRefresh,
  });

  final Spalte spalte;
  final List<StartEintrag> eintraege;
  final List<Member> members;
  final bool handy;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final farben = Theme.of(context).colorScheme;
    final titel = switch (spalte) {
      Spalte.heute => l10n.startHeute,
      Spalte.woche => l10n.startWoche,
      Spalte.monat => l10n.startMonat,
    };
    // Oben 20: das Tag-Fähnchen ragt 13 über die Karte. Unten 110: Platz für den FAB.
    const rand = EdgeInsets.fromLTRB(AppSpacing.lg, 20, AppSpacing.lg, 110);
    const immer = AlwaysScrollableScrollPhysics();

    final liste = RefreshIndicator(
      onRefresh: onRefresh,
      child: eintraege.isEmpty
          ? ListView(
              physics: immer,
              padding: rand,
              children: [Center(child: Text(l10n.startLeer))],
            )
          : ListView.separated(
              physics: immer,
              padding: rand,
              itemCount: eintraege.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
              itemBuilder: (_, i) => StartKarte(
                eintrag: eintraege[i],
                members: members,
                handy: handy,
              ),
            ),
    );
    if (handy) return liste;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              Text(titel, style: Theme.of(context).textTheme.headlineSmall),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: farben.primaryContainer,
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    '${eintraege.length}',
                    style: TextStyle(color: farben.onPrimaryContainer),
                  ),
                ),
              ),
              if (spalte == Spalte.heute) ...[
                const Spacer(),
                Image.asset(
                  'assets/logos/frosch-kopf.png',
                  height: 48,
                  excludeFromSemantics: true,
                ),
              ],
            ],
          ),
        ),
        Expanded(child: liste),
      ],
    );
  }
}
