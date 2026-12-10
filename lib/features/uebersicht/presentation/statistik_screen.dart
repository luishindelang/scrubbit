import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router/routes.dart';
import '../../../core/aufgaben/aufgaben_provider.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/network/network.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/punkte/punkte_verlauf.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/person_avatar.dart';
import '../../../core/widgets/segment_schalter.dart';
import '../application/statistik_provider.dart';
import '../domain/statistik.dart';

/// Eltern-Statistik „Zuverlässigkeit“ je Person.
class StatistikScreen extends ConsumerStatefulWidget {
  const StatistikScreen({super.key});

  @override
  ConsumerState<StatistikScreen> createState() => _StatistikScreenState();
}

class _StatistikScreenState extends ConsumerState<StatistikScreen> {
  var _zeitraum = PunkteZeitraum.woche;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (ref.watch(modusProvider) != Modus.eltern) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.goNamed(AppRoute.uebersicht.name);
      });
      return const Scaffold();
    }
    final daten = ref.watch(statistikProvider);
    final members = ref.watch(membersProvider).value ?? const <Member>[];
    final aufgaben = ref.watch(aufgabenProvider).value ?? const [];

    final Widget inhalt;
    if (daten.value case final d?) {
      final stat = statistikBerechnen(
        daten: d,
        aufgaben: aufgaben,
        mitglieder: [for (final m in members) m.userId],
        zeitraum: _zeitraum,
        jetzt: ref.watch(uhrProvider)(),
      );
      final titel = {
        for (final a in aufgaben)
          if (a.id != null) a.id!: a.titel,
      };
      inhalt = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Center(
            child: SegmentSchalter<PunkteZeitraum>(
              klein: true,
              optionen: {
                PunkteZeitraum.woche: l10n.startWocheKurz,
                PunkteZeitraum.monat: l10n.startMonatKurz,
                PunkteZeitraum.gesamt: l10n.punkteGesamt,
              },
              gewaehlt: _zeitraum,
              onGewaehlt: (z) => setState(() => _zeitraum = z),
            ),
          ),
          for (final m in members)
            _PersonKarte(
              member: m,
              statistik: stat[m.userId]!,
              onTap: () => showAppSheet<void>(
                context,
                builder: (_) => _Betroffene(
                  member: m,
                  statistik: stat[m.userId]!,
                  titel: titel,
                ),
              ),
            ),
          for (final t in [
            l10n.statistikBegriffVerpasst,
            l10n.statistikBegriffVerschoben,
            l10n.statistikBegriffWichtig,
            l10n.statistikBegriffZuSpaet,
            l10n.statistikBegriffStrafpunkte,
          ])
            Text(
              t,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      );
    } else if (daten.hasError) {
      inhalt = Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Text(mapException(daten.error!).text(l10n)),
          FilledButton(
            onPressed: () => ref.invalidate(statistikProvider),
            child: Text(l10n.startNeuLaden),
          ),
        ],
      );
    } else {
      inhalt = const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statistikTitle)),
      body: ContentWidth(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: inhalt,
        ),
      ),
    );
  }
}

extension on StatistikArt {
  (IconData, String Function(BuildContext)) get _anzeige => switch (this) {
    StatistikArt.verpasst => (
      Icons.event_busy_rounded,
      (c) => c.l10n.statistikVerpasst,
    ),
    StatistikArt.verschoben => (
      Icons.update_rounded,
      (c) => c.l10n.statistikVerschoben,
    ),
    StatistikArt.wichtigVerpasst => (
      Icons.priority_high_rounded,
      (c) => c.l10n.statistikWichtigVerpasst,
    ),
    StatistikArt.zuSpaet => (
      Icons.schedule_rounded,
      (c) => c.l10n.statistikZuSpaet,
    ),
  };
}

class _PersonKarte extends StatelessWidget {
  const _PersonKarte({
    required this.member,
    required this.statistik,
    required this.onTap,
  });

  final Member member;
  final PersonStatistik statistik;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Row(
                spacing: AppSpacing.md,
                children: [
                  PersonAvatar(member: member, radius: AppSpacing.lg),
                  Expanded(
                    child: Text(
                      member.name,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    context.l10n.statistikStrafpunkte(statistik.strafpunkte),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ),
              LayoutBuilder(
                builder: (context, box) {
                  final spalten = box.maxWidth >= 480 ? 4 : 2;
                  final breite =
                      (box.maxWidth - AppSpacing.sm * (spalten - 1)) / spalten;
                  return Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final a in StatistikArt.values)
                        SizedBox(
                          width: breite,
                          child: _Kachel(art: a, anzahl: statistik.anzahl(a)),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Kachel extends StatelessWidget {
  const _Kachel({required this.art, required this.anzahl});

  final StatistikArt art;
  final int anzahl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, name) = art._anzeige;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            Text(
              name(context),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            Text('$anzahl', style: theme.textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}

class _Betroffene extends StatelessWidget {
  const _Betroffene({
    required this.member,
    required this.statistik,
    required this.titel,
  });

  final Member member;
  final PersonStatistik statistik;
  final Map<String, String> titel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final arten = [
      for (final a in StatistikArt.values)
        if (statistik.anzahl(a) > 0) a,
    ];
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Text(member.name, style: theme.textTheme.titleLarge),
          if (arten.isEmpty) Text(l10n.statistikSheetLeer),
          for (final a in arten) ...[
            Text(a._anzeige.$2(context), style: theme.textTheme.titleMedium),
            for (final e in statistik.ereignisse[a]!)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  titel[e.aufgabeId] ?? l10n.verlaufGeloeschteAufgabe,
                ),
                trailing: Text(DateFormat.yMMMd(locale).format(e.tag)),
              ),
          ],
        ],
      ),
    );
  }
}
