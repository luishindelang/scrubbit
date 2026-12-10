import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';

/// Ein Tag mit Aufgaben: Anzahl, wichtig ja/nein, Punktfarben (leer = neutral).
typedef JahresTag = ({int anzahl, bool wichtig, List<Color> farben});

const _maxPunkte = 3;

/// Unter dieser Kachelbreite stehen Name und Anzahl untereinander.
const _schmalBreite = 260.0;
const _tagKreis = 24.0;
const _punkt = 5.0;
const _punktZeile = _punkt + 4;

/// Zwölf Monate eines Jahres ohne eigenen Scroll-Container, das Gerüst scrollt.
class KalenderJahrAnsicht extends StatelessWidget {
  const KalenderJahrAnsicht({
    super.key,
    required this.jahr,
    required this.tage,
    required this.heute,
    this.onMonat,
  });

  final int jahr;

  /// Schlüssel = `DateUtils.dateOnly`.
  final Map<DateTime, JahresTag> tage;
  final DateTime heute;

  /// Bekommt den 1. des angetippten Monats.
  final void Function(DateTime monat)? onMonat;

  @override
  Widget build(BuildContext context) {
    final heuteTag = DateUtils.dateOnly(heute);
    return LayoutBuilder(
      builder: (context, box) => _jahr(heuteTag, box.maxWidth),
    );
  }

  // Spalten nach verfügbarer Breite, damit jede Kachel den Monatsnamen fasst.
  Widget _jahr(DateTime heuteTag, double breite) {
    final spalten = breite < 650 ? 2 : (breite < 950 ? 3 : 4);
    final schmal =
        (breite - (spalten - 1) * AppSpacing.md) / spalten < _schmalBreite;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var zeile = 0; zeile < 12 / spalten; zeile++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var s = 0; s < spalten; s++) ...[
                    if (s > 0) const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _Monat(
                        monat: DateTime(jahr, zeile * spalten + s + 1),
                        tage: tage,
                        heute: heuteTag,
                        onMonat: onMonat,
                        schmal: schmal,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Monat extends StatelessWidget {
  const _Monat({
    required this.monat,
    required this.tage,
    required this.heute,
    required this.onMonat,
    required this.schmal,
  });

  /// Zwei Spalten: Name und Anzahl untereinander, sonst brechen Namen im Wort.
  final bool schmal;
  final DateTime monat;
  final Map<DateTime, JahresTag> tage;
  final DateTime heute;
  final void Function(DateTime monat)? onMonat;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final laenge = DateUtils.getDaysInMonth(monat.year, monat.month);
    final versatz = (monat.weekday - 1) % 7;
    var summe = 0;
    for (var d = 1; d <= laenge; d++) {
      summe += tage[DateTime(monat.year, monat.month, d)]?.anzahl ?? 0;
    }
    Widget zelle(int d) => _Tag(
      tag: DateTime(monat.year, monat.month, d),
      daten: tage[DateTime(monat.year, monat.month, d)],
      istHeute: DateTime(monat.year, monat.month, d) == heute,
    );
    final name = Text(
      DateFormat.MMMM(locale).format(monat),
      style: text.titleMedium,
      maxLines: 1,
      softWrap: false,
    );
    final anzahl = Text(
      context.l10n.kalenderJahrAufgaben(summe),
      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
    );
    final aktuell = monat.year == heute.year && monat.month == heute.month;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: aktuell
            ? BorderSide(color: scheme.primary, width: 2)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onMonat == null ? null : () => onMonat!(monat),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (schmal) ...[
                name,
                anzahl,
              ] else
                Row(
                  children: [
                    Expanded(child: name),
                    anzahl,
                  ],
                ),
              const SizedBox(height: AppSpacing.xs),
              for (var zeile = 0; zeile < (versatz + laenge + 6) ~/ 7; zeile++)
                Row(
                  children: [
                    for (var s = 0; s < 7; s++)
                      Expanded(
                        child:
                            (zeile * 7 + s - versatz + 1) < 1 ||
                                (zeile * 7 + s - versatz + 1) > laenge
                            ? const SizedBox(height: _tagKreis + _punktZeile)
                            : zelle(zeile * 7 + s - versatz + 1),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.tag, required this.daten, required this.istHeute});

  final DateTime tag;
  final JahresTag? daten;
  final bool istHeute;

  @override
  Widget build(BuildContext context) {
    final t = tag;
    final scheme = Theme.of(context).colorScheme;
    final wichtig = daten?.wichtig ?? false;
    final farben = daten == null
        ? const <Color>[]
        : daten!.farben.isEmpty
        ? [scheme.outline]
        : daten!.farben.take(_maxPunkte).toList();
    final key = '${t.year}-${t.month}-${t.day}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          key: ValueKey('tag-$key'),
          width: _tagKreis,
          height: _tagKreis,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: wichtig
                ? scheme.tertiaryContainer
                : istHeute
                ? scheme.secondaryContainer
                : null,
          ),
          child: Text(
            '${t.day}',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
        SizedBox(
          height: _punktZeile,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < farben.length; i++)
                Container(
                  key: ValueKey('punkt-$key-$i'),
                  width: _punkt,
                  height: _punkt,
                  margin: const EdgeInsets.only(top: 2, left: 1, right: 1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: farben[i],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
