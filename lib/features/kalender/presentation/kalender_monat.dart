import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/kalender_tage.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/theme/theme.dart';
import '../application/kalender_provider.dart';
import 'kalender_pille.dart';

const _maxPillen = 3;
const _maxPunkte = 4;
const _auswahlRand = 2.5;
const _treffer = 1.0;
const _grau = 0.5;
// 4 Punkte à 6 mit Lücke 2 (V2HandyKalender) passen in eine Handy-Zelle in eine Reihe.
const _punkt = 6.0;

String _schluessel(DateTime tag) => DateFormat('yyyy-MM-dd').format(tag);

/// Monatsraster Montag bis Sonntag; Tablet mit Pillen, Handy mit Farbpunkten.
class KalenderMonat extends ConsumerWidget {
  const KalenderMonat({super.key, required this.handy});

  final bool handy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final z = ref.watch(kalenderProvider);
    final tage = ref.watch(kalenderTageProvider);
    final members = ref.watch(membersProvider).value ?? const <Member>[];
    final heute = DateUtils.dateOnly(ref.watch(uhrProvider)());
    final locale = Localizations.localeOf(context).toString();
    final erster = DateUtils.addDaysToDate(z.monat, 1 - z.monat.weekday);
    final wochen =
        (DateUtils.getDaysInMonth(z.monat.year, z.monat.month) +
            z.monat.weekday -
            1 +
            6) ~/
        7;

    final gefiltert = ref.watch(kalenderAufgabeProvider) != null;

    Widget zelle(DateTime tag) {
      final eintraege = tage[tag] ?? const <TagesEintrag>[];
      final zelle = _Tag(
        key: ValueKey('tag-${_schluessel(tag)}'),
        tag: tag,
        imMonat: tag.month == z.monat.month,
        heute: tag == heute,
        vergangen: tag.isBefore(heute),
        gewaehlt: tag == z.tag,
        handy: handy,
        eintraege: eintraege,
        members: members,
        treffer: gefiltert && eintraege.isNotEmpty,
        onTap: () => ref.read(kalenderProvider.notifier).tagWaehlen(tag),
      );
      return gefiltert && eintraege.isEmpty
          ? Opacity(
              key: ValueKey('tag-grau-${_schluessel(tag)}'),
              opacity: _grau,
              child: zelle,
            )
          : zelle;
    }

    Widget woche(int w) => Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(child: zelle(DateUtils.addDaysToDate(erster, w * 7 + i))),
      ],
    );

    final kopf = Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Center(
              child: Text(
                // 7.7.2025 ist ein Montag.
                DateFormat.E(locale).format(DateTime(2025, 7, 7 + i)),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );

    return Column(
      children: [
        kopf,
        if (handy)
          for (var w = 0; w < wochen; w++)
            SizedBox(height: AppSpacing.xxl + AppSpacing.xl, child: woche(w))
        else
          Expanded(
            child: Column(
              children: [
                for (var w = 0; w < wochen; w++) Expanded(child: woche(w)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    super.key,
    required this.tag,
    required this.imMonat,
    required this.heute,
    required this.vergangen,
    required this.gewaehlt,
    required this.handy,
    required this.eintraege,
    required this.members,
    required this.treffer,
    required this.onTap,
  });

  final DateTime tag;
  final bool imMonat;
  final bool heute;
  final bool vergangen;
  final bool gewaehlt;
  final bool handy;
  final List<TagesEintrag> eintraege;
  final List<Member> members;

  /// Bei Aufgabenfilter: der Tag hat ein Vorkommen.
  final bool treffer;
  final VoidCallback onTap;

  Color? _nutzerFarbe(Aufgabe a, Color Function(Member) farbe) {
    if (a.nutzer.isEmpty) return null;
    final m = members.where((m) => m.userId == a.nutzer.first).firstOrNull;
    return m == null ? null : farbe(m);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Color punktFarbe(TagesEintrag e) => e.aufgabe.wichtig
        ? scheme.tertiaryContainer
        : _nutzerFarbe(
                e.aufgabe,
                (m) => parseHexColor(m.farbe) ?? scheme.primary,
              ) ??
              scheme.outlineVariant;
    final zahl = SizedBox.square(
      dimension: AppSpacing.xl,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: heute ? scheme.secondaryContainer : null,
          border: heute ? Border.all(color: scheme.secondary) : null,
        ),
        child: Center(
          child: Text(
            '${tag.day}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: heute
                  ? scheme.onSecondaryContainer
                  : vergangen || !imMonat
                  ? scheme.onSurfaceVariant
                  : null,
            ),
          ),
        ),
      ),
    );

    return Card(
      color: scheme.surfaceContainerLowest,
      margin: const EdgeInsets.all(AppSpacing.xs / 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          handy ? AppRadius.xs : AppRadius.sm,
        ),
        side: gewaehlt
            ? BorderSide(color: scheme.primary, width: _auswahlRand)
            : treffer
            ? BorderSide(color: scheme.primary, width: _treffer)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          // Zu viele Pillen werden abgeschnitten statt zu überlaufen.
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: handy
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                if (handy)
                  zahl
                else
                  Align(alignment: Alignment.centerLeft, child: zahl),
                if (handy)
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.xs / 2,
                    runSpacing: AppSpacing.xs / 2,
                    children: [
                      for (final (i, e) in eintraege.take(_maxPunkte).indexed)
                        DecoratedBox(
                          key: ValueKey(
                            'punkt-${e.aufgabe.id ?? i}-${_schluessel(tag)}',
                          ),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: e.erledigt ? null : punktFarbe(e),
                            border: e.erledigt
                                ? Border.all(color: punktFarbe(e))
                                : null,
                          ),
                          child: const SizedBox.square(dimension: _punkt),
                        ),
                    ],
                  )
                else ...[
                  for (final (i, e) in eintraege.take(_maxPillen).indexed)
                    KalenderPille(
                      key: ValueKey(
                        'pille-${e.aufgabe.id ?? i}-${_schluessel(tag)}',
                      ),
                      eintrag: e,
                      farbe: e.aufgabe.nutzer.length == 1
                          ? _nutzerFarbe(
                              e.aufgabe,
                              (m) => parseHexColor(m.farbe) ?? scheme.primary,
                            )
                          : null,
                    ),
                  if (eintraege.length > _maxPillen)
                    Text(
                      context.l10n.kalenderWeitere(
                        eintraege.length - _maxPillen,
                      ),
                      style: theme.textTheme.labelSmall,
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
