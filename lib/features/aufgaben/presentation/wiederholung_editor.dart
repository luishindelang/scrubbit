import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/scrubbit_kalender.dart';
import '../../../core/widgets/segment_schalter.dart';
import '../domain/wiederholung.dart';

/// Rhythmus, Tage und „ab dem Abhaken“.
class WiederholungEditor extends ConsumerStatefulWidget {
  const WiederholungEditor({
    super.key,
    required this.wert,
    required this.onGeaendert,
  });

  final Wiederholung wert;
  final ValueChanged<Wiederholung> onGeaendert;

  @override
  ConsumerState<WiederholungEditor> createState() => _WiederholungEditorState();
}

class _WiederholungEditorState extends ConsumerState<WiederholungEditor> {
  late final _anzahl = TextEditingController(text: '${widget.wert.anzahl}');

  @override
  void dispose() {
    _anzahl.dispose();
    super.dispose();
  }

  void _setzeAnzahl(int anzahl) {
    _anzahl.text = '$anzahl';
    widget.onGeaendert(widget.wert.copyWith(anzahl: anzahl));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final wert = widget.wert;
    final aendere = widget.onGeaendert;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.wiederholungAlle),
            IconButton.filledTonal(
              tooltip: l10n.wiederholungWeniger,
              icon: const Icon(Icons.remove_rounded),
              onPressed: wert.anzahl > 1
                  ? () => _setzeAnzahl(wert.anzahl - 1)
                  : null,
            ),
            SizedBox(
              width: 72,
              child: TextField(
                key: const ValueKey('rhythmus-anzahl'),
                controller: _anzahl,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                onChanged: (text) =>
                    aendere(wert.copyWith(anzahl: int.tryParse(text) ?? 0)),
              ),
            ),
            IconButton.filledTonal(
              tooltip: l10n.wiederholungMehr,
              icon: const Icon(Icons.add_rounded),
              onPressed: () => _setzeAnzahl(wert.anzahl + 1),
            ),
            SegmentSchalter<RhythmusEinheit>(
              optionen: {
                RhythmusEinheit.tage: l10n.wiederholungTage,
                RhythmusEinheit.wochen: l10n.wiederholungWochen,
                RhythmusEinheit.monate: l10n.wiederholungMonate,
                RhythmusEinheit.jahre: l10n.wiederholungJahre,
              },
              gewaehlt: wert.einheit,
              onGewaehlt: (e) => aendere(wert.copyWith(einheit: e)),
            ),
          ],
        ),
        if (wert.einheit == RhythmusEinheit.wochen) ...[
          SwitchListTile(
            title: Text(l10n.wiederholungAnWochentagen),
            value: wert.anWochentagen,
            onChanged: (an) => aendere(wert.copyWith(anWochentagen: an)),
          ),
          if (wert.anWochentagen) ...[
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                // 2024 beginnt mit einem Montag.
                for (var tag = 1; tag <= 7; tag++)
                  FilterChip(
                    label: Text(
                      DateFormat('ccc', locale).format(DateTime(2024, 1, tag)),
                    ),
                    selected: wert.wochentage.contains(tag),
                    onSelected: (an) => aendere(
                      wert.copyWith(
                        wochentage: an
                            ? {...wert.wochentage, tag}
                            : ({...wert.wochentage}..remove(tag)),
                      ),
                    ),
                  ),
              ],
            ),
            if (wert.wochentage.length > 1)
              SegmentSchalter<Verknuepfung>(
                optionen: {
                  Verknuepfung.und: l10n.kalenderUnd,
                  Verknuepfung.oder: l10n.kalenderOder,
                },
                gewaehlt: wert.wochenVerknuepfung,
                onGewaehlt: (v) =>
                    aendere(wert.copyWith(wochenVerknuepfung: v)),
              ),
          ],
        ],
        if (wert.einheit == RhythmusEinheit.monate ||
            wert.einheit == RhythmusEinheit.jahre)
          ScrubbitKalender(
            heute: ref.read(uhrProvider)(),
            zeitspanne: false,
            auswahl: wert.kalender,
            onGeaendert: (neu) => aendere(wert.copyWith(kalender: neu)),
          ),
        SwitchListTile(
          title: Text(l10n.wiederholungAbAbhaken),
          subtitle: Text(
            wert.abAbhaken
                ? l10n.wiederholungAbAbhakenAn
                : l10n.wiederholungAbAbhakenAus,
          ),
          value: wert.abAbhaken,
          onChanged: (an) => aendere(wert.copyWith(abAbhaken: an)),
        ),
      ],
    );
  }
}

/// Wann die Wiederholung beginnt und endet.
class BeginnEndeEditor extends ConsumerWidget {
  const BeginnEndeEditor({
    super.key,
    required this.wert,
    required this.onGeaendert,
  });

  final Wiederholung wert;
  final ValueChanged<Wiederholung> onGeaendert;

  Future<void> _waehleTag(
    BuildContext context, {
    required DateTime ab,
    required DateTime? bisher,
    required ValueChanged<DateTime> setze,
  }) async {
    final tag = await showDatePicker(
      context: context,
      initialDate: bisher == null || bisher.isBefore(ab) ? ab : bisher,
      firstDate: ab,
      lastDate: DateTime(ab.year + 20),
    );
    if (tag != null && context.mounted) setze(tag);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = MaterialLocalizations.of(context).formatMediumDate;
    final heute = DateUtils.dateOnly(ref.read(uhrProvider)());
    final beginnt = wert.beginnt;
    final endetAm = wert.endetAm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Text(l10n.wiederholungBeginnt),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              label: Text(l10n.wiederholungSofort),
              selected: beginnt == null,
              onSelected: (_) =>
                  onGeaendert(wert.copyWith(beginnt: () => null)),
            ),
            ChoiceChip(
              label: Text(
                beginnt == null ? l10n.wiederholungBeginntAm : format(beginnt),
              ),
              selected: beginnt != null,
              onSelected: (_) => _waehleTag(
                context,
                ab: heute,
                bisher: beginnt,
                setze: (t) => onGeaendert(wert.copyWith(beginnt: () => t)),
              ),
            ),
          ],
        ),
        Text(l10n.wiederholungEndet),
        Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(
              label: Text(l10n.wiederholungNie),
              selected: wert.endet == Endet.nie,
              onSelected: (_) => onGeaendert(wert.copyWith(endet: Endet.nie)),
            ),
            ChoiceChip(
              label: Text(l10n.wiederholungNachAnzahl),
              selected: wert.endet == Endet.anzahl,
              onSelected: (_) =>
                  onGeaendert(wert.copyWith(endet: Endet.anzahl)),
            ),
            ChoiceChip(
              label: Text(
                wert.endet == Endet.datum && endetAm != null
                    ? format(endetAm)
                    : l10n.wiederholungEndetAm,
              ),
              selected: wert.endet == Endet.datum,
              // Erst mit Datum umschalten, sonst sperrt ein Abbruch das Speichern.
              onSelected: (_) => _waehleTag(
                context,
                ab: beginnt ?? heute,
                bisher: endetAm,
                setze: (t) =>
                    onGeaendert(wert.copyWith(endet: Endet.datum, endetAm: t)),
              ),
            ),
          ],
        ),
        if (wert.endet == Endet.anzahl)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              IconButton.filledTonal(
                tooltip: l10n.wiederholungWenigerMale,
                icon: const Icon(Icons.remove_rounded),
                onPressed: wert.endetAnzahl > 1
                    ? () => onGeaendert(
                        wert.copyWith(endetAnzahl: wert.endetAnzahl - 1),
                      )
                    : null,
              ),
              Text(
                '${wert.endetAnzahl}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton.filledTonal(
                tooltip: l10n.wiederholungMehrMale,
                icon: const Icon(Icons.add_rounded),
                onPressed: () => onGeaendert(
                  wert.copyWith(endetAnzahl: wert.endetAnzahl + 1),
                ),
              ),
            ],
          ),
        if (wert.endeVorBeginn)
          Text(
            l10n.wiederholungEndeFehler,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
