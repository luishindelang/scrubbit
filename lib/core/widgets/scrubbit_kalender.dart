import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../datum/datums_auswahl.dart';
import '../l10n/l10n.dart';
import '../theme/theme.dart';
import 'app_sheet.dart';
import 'bild_knopf.dart';
import 'segment_schalter.dart';

const _kreis = 40.0;

/// Monatskalender für mehrere Tage und Zeitspannen mit UND/ODER.
class ScrubbitKalender extends StatefulWidget {
  const ScrubbitKalender({
    super.key,
    required this.auswahl,
    required this.onGeaendert,
    this.heute,
    this.ersterTag,
    this.blaettern = true,
    this.zeitspanne = true,
    this.einzeltag = false,
    this.zeilenEnde,
  });

  final DatumsAuswahl auswahl;
  final ValueChanged<DatumsAuswahl> onGeaendert;
  final DateTime? heute;

  /// Frühere Tage sind gesperrt; null = alles wählbar.
  final DateTime? ersterTag;
  final bool blaettern;

  final bool zeitspanne;

  /// Genau ein Tag: Antippen ersetzt die Wahl, keine Verknüpfung, keine Spanne.
  final bool einzeltag;
  final Widget? zeilenEnde;

  @override
  State<ScrubbitKalender> createState() => _ScrubbitKalenderState();
}

class _ScrubbitKalenderState extends State<ScrubbitKalender> {
  late final DateTime _heute = DateUtils.dateOnly(
    widget.heute ?? DateTime.now(),
  );
  late DateTime _monat = _startMonat();
  late bool _zeitspanne =
      !widget.einzeltag && widget.auswahl.offenerAnfang != null;

  DateTime _startMonat() {
    final gewaehlt = [
      ?widget.auswahl.offenerAnfang,
      ...widget.auswahl.tage,
      for (final spanne in widget.auswahl.spannen) spanne.start,
    ]..sort();
    return DateUtils.dateOnly(gewaehlt.firstOrNull ?? _heute).copyWith(day: 1);
  }

  void _melde({
    Set<DateTime>? tage,
    List<DateTimeRange>? spannen,
    Verknuepfung? verknuepfung,
    DateTime? anfang,
    bool anfangWeg = false,
  }) => widget.onGeaendert(
    DatumsAuswahl(
      tage: tage ?? widget.auswahl.tage,
      spannen: spannen ?? widget.auswahl.spannen,
      verknuepfung: verknuepfung ?? widget.auswahl.verknuepfung,
      offenerAnfang: anfangWeg ? null : anfang ?? widget.auswahl.offenerAnfang,
    ),
  );

  bool _enthaelt(DateTimeRange s, DateTime tag) =>
      !tag.isBefore(s.start) && !tag.isAfter(s.end);

  void _tippe(DateTime tag) {
    if (widget.einzeltag) {
      widget.onGeaendert(
        DatumsAuswahl(tage: {tag}, verknuepfung: Verknuepfung.oder),
      );
      return;
    }
    final DatumsAuswahl(:tage, :spannen) = widget.auswahl;
    if (!_zeitspanne) {
      _melde(
        tage: tage.contains(tag) ? ({...tage}..remove(tag)) : {...tage, tag},
      );
      return;
    }
    final anfang = widget.auswahl.offenerAnfang;
    if (anfang != null) {
      _melde(
        anfangWeg: true,
        spannen: [
          ...spannen,
          tag.isBefore(anfang)
              ? DateTimeRange(start: tag, end: anfang)
              : DateTimeRange(start: anfang, end: tag),
        ],
      );
    } else if (spannen.where((s) => _enthaelt(s, tag)).firstOrNull
        case final spanne?) {
      _melde(spannen: [...spannen]..remove(spanne));
    } else {
      _melde(anfang: tag);
    }
  }

  String _hinweis(AppLocalizations l10n) {
    final verknuepfung = widget.auswahl.verknuepfung;
    if (verknuepfung == null) {
      return widget.zeitspanne
          ? l10n.kalenderHinweisOhneWahl
          : l10n.kalenderHinweisOhneWahlTage;
    }
    final und = verknuepfung == Verknuepfung.und;
    if (!_zeitspanne) {
      return und ? l10n.kalenderHinweisTageUnd : l10n.kalenderHinweisTageOder;
    }
    final art = und
        ? l10n.kalenderHinweisSpannenUnd
        : l10n.kalenderHinweisSpannenOder;
    final zusatz = widget.auswahl.offenerAnfang == null
        ? l10n.kalenderHinweisAnfangEnde
        : l10n.kalenderHinweisEnde;
    return '$art · $zusatz';
  }

  Widget _pfeil(IconData icon, String tooltip, int schritt) => IconButton(
    style: IconButton.styleFrom(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
    ),
    tooltip: tooltip,
    icon: Icon(icon),
    onPressed: () => setState(
      () => _monat = DateUtils.addMonthsToMonthDate(_monat, schritt),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final text = Theme.of(context).textTheme;
    final leise = Theme.of(context).colorScheme.onSurfaceVariant;
    // Montag zuerst: so viele leere Felder stehen vor dem Ersten.
    final versatz = _monat.weekday - DateTime.monday;
    final laenge = DateUtils.getDaysInMonth(_monat.year, _monat.month);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat.yMMMM(locale).format(_monat),
                style: text.titleMedium,
              ),
            ),
            if (widget.blaettern) ...[
              _pfeil(
                Icons.chevron_left_rounded,
                material.previousMonthTooltip,
                -1,
              ),
              const SizedBox(width: AppSpacing.sm),
              _pfeil(Icons.chevron_right_rounded, material.nextMonthTooltip, 1),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            // 2024 beginnt mit einem Montag.
            for (var i = 1; i <= 7; i++)
              Expanded(
                child: Text(
                  DateFormat('ccc', locale).format(DateTime(2024, 1, i)),
                  textAlign: TextAlign.center,
                  style: text.labelSmall?.copyWith(color: leise),
                ),
              ),
          ],
        ),
        for (var woche = 0; woche * 7 < versatz + laenge; woche++)
          Row(
            children: [
              for (var i = woche * 7; i < woche * 7 + 7; i++)
                Expanded(
                  child: i < versatz || i >= versatz + laenge
                      ? const SizedBox()
                      : _tag(
                          DateTime(_monat.year, _monat.month, i - versatz + 1),
                          laenge,
                        ),
                ),
            ],
          ),
        const Divider(),
        Row(
          children: [
            Expanded(
              child: widget.einzeltag
                  ? const SizedBox()
                  : Wrap(
                      spacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SegmentSchalter<Verknuepfung>(
                          klein: true,
                          optionen: {
                            Verknuepfung.und: l10n.kalenderUnd,
                            Verknuepfung.oder: l10n.kalenderOder,
                          },
                          gewaehlt: widget.auswahl.verknuepfung,
                          onGewaehlt: (wert) => _melde(verknuepfung: wert),
                        ),
                        if (widget.zeitspanne)
                          FilterChip(
                            avatar: const Icon(Icons.date_range_rounded),
                            label: Text(l10n.kalenderZeitspanne),
                            selected: _zeitspanne,
                            onSelected: (an) {
                              setState(() => _zeitspanne = an);
                              if (!an) _melde(anfangWeg: true);
                            },
                          ),
                      ],
                    ),
            ),
            ?widget.zeilenEnde,
          ],
        ),
        // Ohne Zeitspannen gibt es erst ab zwei Tagen etwas zu verknüpfen.
        if (!widget.einzeltag &&
            (widget.zeitspanne || widget.auswahl.tage.length > 1)) ...[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(_hinweis(l10n), style: text.bodySmall),
          ),
        ],
      ],
    );
  }

  Widget _tag(DateTime tag, int monatsLaenge) {
    final scheme = Theme.of(context).colorScheme;
    // Alle Treffer, weil sich Spannen überlappen dürfen.
    final spannen = widget.auswahl.spannen.where((s) => _enthaelt(s, tag));
    final gewaehlt =
        widget.auswahl.tage.contains(tag) ||
        tag == widget.auswahl.offenerAnfang ||
        spannen.any((s) => tag == s.start || tag == s.end);
    final heute = tag == _heute;
    const rund = Radius.circular(AppRadius.full);
    final material = MaterialLocalizations.of(context);
    final datum = material.formatFullDate(tag);
    final erster = widget.ersterTag;
    final gesperrt = erster != null && tag.isBefore(DateUtils.dateOnly(erster));
    final antippen = gesperrt ? null : () => _tippe(tag);

    return Semantics(
      key: ValueKey(tag),
      button: true,
      enabled: antippen != null,
      selected: gewaehlt || spannen.isNotEmpty,
      label: heute ? '$datum, ${material.currentDateLabel}' : datum,
      excludeSemantics: true,
      onTap: antippen,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: antippen,
        child: SizedBox(
          height: kMinInteractiveDimension,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (spannen.isNotEmpty)
                Container(
                  height: _kreis,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.horizontal(
                      left:
                          spannen.every((s) => tag == s.start) ||
                              tag.weekday == DateTime.monday ||
                              tag.day == 1
                          ? rund
                          : Radius.zero,
                      right:
                          spannen.every((s) => tag == s.end) ||
                              tag.weekday == DateTime.sunday ||
                              tag.day == monatsLaenge
                          ? rund
                          : Radius.zero,
                    ),
                  ),
                ),
              Container(
                width: _kreis,
                height: _kreis,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: gewaehlt
                      ? scheme.primary
                      : heute
                      ? scheme.secondaryContainer
                      : null,
                  border: heute
                      ? Border.all(color: scheme.secondary, width: 2)
                      : null,
                ),
                child: Text(
                  '${tag.day}',
                  style: TextStyle(
                    color: gewaehlt
                        ? scheme.onPrimary
                        : heute
                        ? scheme.primary
                        : antippen == null
                        ? Theme.of(context).disabledColor
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Großer Kalender als Dialog oder Sheet; null heißt abgebrochen.
Future<DatumsAuswahl?> waehleDatum(
  BuildContext context, {
  DatumsAuswahl start = const DatumsAuswahl(),
  DateTime? heute,
  DateTime? ersterTag,
  bool einzeltag = false,
}) {
  var auswahl = start;
  Widget inhalt(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.md),
    child: StatefulBuilder(
      builder: (context, setState) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.datumWaehlen,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const CloseButton(),
            ],
          ),
          ScrubbitKalender(
            heute: heute,
            ersterTag: ersterTag,
            einzeltag: einzeltag,
            auswahl: auswahl,
            onGeaendert: (neu) => setState(() => auswahl = neu),
            zeilenEnde: BildKnopf(
              bild: 'assets/knoepfe/done-haken.png',
              bildAus: 'assets/knoepfe/done-haken-inaktiv.png',
              label: context.l10n.uebernehmen,
              onTap: auswahl.vollstaendig
                  ? () => Navigator.pop(context, auswahl)
                  : null,
            ),
          ),
        ],
      ),
    ),
  );

  if (MediaQuery.sizeOf(context).width < AppSpacing.contentMaxWidth) {
    return showAppSheet(context, builder: inhalt);
  }
  return showDialog(
    context: context,
    builder: (context) => Dialog(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: 520,
        child: SingleChildScrollView(child: inhalt(context)),
      ),
    ),
  );
}
