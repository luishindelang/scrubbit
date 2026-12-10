import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/aufgaben_repository.dart';
import '../../../core/aufgaben/rhythmus_text.dart';
import '../../../core/aufgaben/tage.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/household/household_providers.dart';
import '../../../core/kategorien/kategorien_dialog.dart';
import '../../../core/kategorien/kategorien_provider.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/neuigkeiten/neuigkeiten_provider.dart';
import '../../../core/neuigkeiten/neuigkeiten_regeln.dart';
import '../../../core/network/network.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_flaeche.dart';
import '../../../core/widgets/bild_knopf.dart';
import '../../../core/widgets/scrubbit_kalender.dart';
import '../../../core/widgets/segment_schalter.dart';
import '../../../core/widgets/person_avatar.dart';
import '../../../core/widgets/wichtig_zeichen.dart';
import '../application/aufgabe_speichern_controller.dart';
import '../application/kategorien_sortierung.dart';
import '../domain/wiederholung.dart';
import 'aufgabe_zusammenfassung.dart';
import 'vorlagen_liste.dart';
import 'wiederholung_editor.dart';

/// Am Handy als Sheet, sonst als Leiste rechts.
Future<void> showAufgabeFormular(
  BuildContext context, {
  bool wiederholt = false,
  DateTime? datum,
}) => zeigeFlaeche(
  context,
  AufgabeFormular(wiederholt: wiederholt, datum: datum),
);

/// Wie [showAufgabeFormular], vorbelegt; im Kinder-Modus öffnet sich nichts.
Future<void> showAufgabeBearbeiten(BuildContext context, Aufgabe aufgabe) {
  if (ProviderScope.containerOf(context).read(modusProvider) == Modus.kind) {
    return Future.value();
  }
  return zeigeFlaeche(context, AufgabeFormular(aufgabe: aufgabe));
}

/// Holt eine (gelöschte) Aufgabe als neue zurück; die alte bleibt gelöscht.
Future<void> showAufgabeZurueckholen(
  BuildContext context,
  String aufgabeId,
) async {
  final container = ProviderScope.containerOf(context);
  if (container.read(modusProvider) == Modus.kind) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final Aufgabe? a;
  try {
    a = await container.read(aufgabenRepositoryProvider).nachId(aufgabeId);
  } on AppException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.text(l10n))));
    return;
  }
  if (a == null || !context.mounted) return;
  await zeigeFlaeche(context, AufgabeFormular(vorlage: a));
}

enum _Editor { wann, uhrzeit, wiederholen, kategorie, notiz }

/// Formular für eine neue Aufgabe, einmalig oder wiederkehrend; mit
/// [aufgabe] zum Bearbeiten und Löschen.
class AufgabeFormular extends ConsumerStatefulWidget {
  const AufgabeFormular({
    super.key,
    this.aufgabe,
    this.vorlage,
    this.wiederholt = false,
    this.datum,
  });

  final Aufgabe? aufgabe;

  /// Neue Aufgabe startet mit Wann = Datum an diesem Tag (Kalender).
  final DateTime? datum;

  /// Zurückholen: Felder vorbelegt, aber eine neue Aufgabe (ohne Wann).
  final Aufgabe? vorlage;

  /// Neue Aufgabe startet mit „Wiederholen“ (Übersicht, Plus bei Wiederkehrend).
  final bool wiederholt;

  @override
  ConsumerState<AufgabeFormular> createState() => _AufgabeFormularState();
}

class _AufgabeFormularState extends ConsumerState<AufgabeFormular> {
  final _emoji = TextEditingController();
  final _name = TextEditingController();
  final _notiz = TextEditingController();
  _Editor? _offen;
  bool _vorschau = false;
  bool _wichtig = false;
  Wann? _wann;
  bool _wiederholt = false;
  Wiederholung _wiederholung = const Wiederholung();
  final _wochentage = <int>{};
  Verknuepfung? _wochenVerknuepfung;
  DatumsAuswahl _monat = const DatumsAuswahl();
  DatumsAuswahl _datum = const DatumsAuswahl();
  TimeOfDay? _von;
  TimeOfDay? _bis;
  String? _kategorieId;
  int _punkte = 1;
  final _nutzer = <String>{};
  bool _alleMuessen = false;
  bool _vorlageGewaehlt = false;

  // Solange das Wann unberührt ist, bleibt es wie gespeichert; neu berechnet
  // würde „Heute“ einer gestern angelegten Aufgabe auf heute rutschen.
  bool _wannGeaendert = false;
  bool _fehlerZeigen = false;

  @override
  void initState() {
    super.initState();
    _wiederholt = widget.wiederholt;
    final a = widget.aufgabe ?? widget.vorlage;
    if (a == null) {
      if (widget.datum case final datum? when !_wiederholt) {
        _wann = Wann.datum;
        _datum = DatumsAuswahl(
          tage: {DateUtils.dateOnly(datum)},
          verknuepfung: Verknuepfung.oder,
        );
        _wannGeaendert = true;
      }
      return;
    }
    // Eine Vorlage übernimmt direkt: Kategorien und Personen sind hier noch
    // nicht geladen, build() ignoriert Unbekanntes.
    final bearbeiten = widget.aufgabe != null;
    _vorlageGewaehlt = !bearbeiten;
    _emoji.text = a.emoji;
    _name.text = a.titel;
    _notiz.text = a.notiz ?? '';
    _wichtig = a.wichtig;
    _kategorieId = a.kategorieId;
    _punkte = a.punkte;
    _nutzer.addAll(a.nutzer);
    _alleMuessen = a.werModus == WerModus.alle;
    if (!bearbeiten) {
      _wiederholt = a.art == Art.wiederkehrend;
      return;
    }
    _von = a.uhrzeitVon;
    _bis = a.uhrzeitBis;
    if (a.art == Art.wiederkehrend) {
      _wiederholt = true;
      _wiederholung = Wiederholung.vonAufgabe(a);
      return;
    }
    _wann = a.wann;
    final auswahl = DatumsAuswahl(
      tage: {
        for (final t in a.tage)
          if (t.start == t.end) t.start,
      },
      spannen: [
        for (final t in a.tage)
          if (t.start != t.end) t,
      ],
      verknuepfung: a.verknuepfung,
    );
    switch (a.wann) {
      case Wann.woche:
        _wochentage.addAll([for (final t in a.tage) t.start.weekday]);
        _wochenVerknuepfung = a.verknuepfung;
      case Wann.monat:
        _monat = auswahl;
      case Wann.datum:
        _datum = auswahl;
      case _:
    }
  }

  @override
  void dispose() {
    _emoji.dispose();
    _name.dispose();
    _notiz.dispose();
    super.dispose();
  }

  DatumsAuswahl get _auswahl => switch (_wann) {
    Wann.monat => _monat,
    Wann.datum => _datum,
    _ => const DatumsAuswahl(),
  };

  int get _eintraege => _wann == Wann.woche
      ? _wochentage.length
      : _auswahl.tage.length + _auswahl.spannen.length;

  Verknuepfung? get _verknuepfung => _eintraege < 2
      ? null
      : _wann == Wann.woche
      ? _wochenVerknuepfung
      : _auswahl.verknuepfung;

  bool get _wannVollstaendig =>
      _wann != null &&
      (_wann != Wann.datum || _eintraege > 0) &&
      (_eintraege < 2 || _verknuepfung != null);

  List<String> _fehlende(AppLocalizations l10n) => [
    if (_emoji.text.trim().isEmpty) l10n.aufgabeEmoji,
    if (_name.text.trim().isEmpty) l10n.aufgabeName,
    if (!(_wiederholt ? _wiederholung.vollstaendig : _wannVollstaendig))
      l10n.aufgabeWann,
    if (!_zeitGueltig) l10n.aufgabeUhrzeit,
  ];

  bool get _zeitGueltig {
    final von = _von;
    final bis = _bis;
    return von == null || bis == null || bis.isAfter(von);
  }

  bool get _mehrerePersonen => _nutzer.isEmpty || _nutzer.length >= 2;

  /// Wann, Uhrzeit und Wiederholen bleiben, wie sie sind.
  void _uebernehmen(Aufgabe v) {
    final kategorien = ref.read(kategorienProvider).value ?? const [];
    final personen = ref.read(membersProvider).value ?? const <Member>[];
    setState(() {
      _emoji.text = v.emoji;
      _name.text = v.titel;
      _wichtig = v.wichtig;
      _punkte = v.punkte;
      _notiz.text = v.notiz ?? '';
      _alleMuessen = v.werModus == WerModus.alle;
      _kategorieId = kategorien.any((k) => k.id == v.kategorieId)
          ? v.kategorieId
          : null;
      _nutzer
        ..clear()
        ..addAll(v.nutzer.where((u) => personen.any((m) => m.userId == u)));
      _vorlageGewaehlt = true;
    });
  }

  Aufgabe _aufgabe(String householdId, String? kategorieId) {
    final notiz = _notiz.text.trim();
    final alt = widget.aufgabe;
    final wannUnberuehrt = alt != null && !_wannGeaendert;
    final basis = Aufgabe(
      id: alt?.id,
      householdId: householdId,
      emoji: _emoji.text.trim(),
      titel: _name.text.trim(),
      art: Art.einmalig,
      wichtig: _wichtig,
      kategorieId: kategorieId,
      punkte: _punkte,
      nutzer: _nutzer.toList(),
      werModus: _mehrerePersonen && _alleMuessen
          ? WerModus.alle
          : WerModus.einer,
      notiz: notiz.isEmpty ? null : notiz,
      wann: _wiederholt ? null : _wann,
      tage: _wiederholt
          ? const []
          : wannUnberuehrt
          ? alt.tage
          : tageFuer(
              _wann!,
              heute: ref.read(uhrProvider)(),
              wochentage: _wochentage,
              auswahl: _auswahl,
            ),
      verknuepfung: _wiederholt
          ? null
          : wannUnberuehrt
          ? alt.verknuepfung
          : _verknuepfung,
      uhrzeitVon: _von,
      uhrzeitBis: _bis,
    );
    return _wiederholt ? _wiederholung.wendeAn(basis) : basis;
  }

  Future<void> _speichern(Aufgabe aufgabe) async {
    final alt = widget.aufgabe;
    final ok = await ref
        .read(aufgabeSpeichernProvider.notifier)
        .speichern(
          aufgabe,
          neuigkeiten: alt == null
              ? const []
              : neuigkeitenFuerAenderung(
                  alt: alt,
                  neu: aufgabe,
                  l10n: context.l10n,
                  von: ref.read(ichNameProvider),
                ),
        );
    // isCurrent: Wurde inzwischen geschlossen, träfe pop die Seite darunter.
    if (ok && mounted && ModalRoute.of(context)!.isCurrent) {
      Navigator.pop(context);
    }
  }

  Future<void> _loeschen(String id, String titel) async {
    final l10n = context.l10n;
    final fehler = Theme.of(context).colorScheme.error;
    final bestaetigt = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.aufgabeLoeschenTitel(titel)),
        content: Text(l10n.aufgabeLoeschenText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: fehler),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.aufgabeLoeschen),
          ),
        ],
      ),
    );
    if (bestaetigt != true || !mounted) return;
    final ok = await ref.read(aufgabeSpeichernProvider.notifier).loeschen(id);
    if (ok && mounted && ModalRoute.of(context)!.isCurrent) {
      Navigator.pop(context);
    }
  }

  Widget _bearbeitenFuss(
    AppLocalizations l10n,
    Aufgabe alt,
    AsyncValue<void> speichern,
    VoidCallback? onSpeichern,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (speichern.error case final AppException fehler)
          Text(
            fehler.text(context.l10n),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        Row(
          children: [
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l10n.aufgabeLoeschen),
              onPressed: speichern.isLoading
                  ? null
                  : () => _loeschen(alt.id!, alt.titel),
            ),
            const Spacer(),
            BildKnopf(
              bild: 'assets/knoepfe/done-haken.png',
              bildAus: 'assets/knoepfe/done-haken-inaktiv.png',
              label: l10n.aufgabeSpeichern,
              groesse: 56,
              onTap: onSpeichern,
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final alt = widget.aufgabe;
    final speichern = ref.watch(aufgabeSpeichernProvider);
    final householdId = ref.watch(currentHouseholdProvider).value?.id;
    // Eine im Dialog gelöschte Kategorie darf nicht mitgespeichert werden.
    final kategorie = ref
        .watch(kategorienProvider)
        .value
        ?.where((k) => k.id == _kategorieId)
        .firstOrNull;
    final vollstaendig =
        !speichern.isLoading &&
        _emoji.text.trim().isNotEmpty &&
        _name.text.trim().isNotEmpty &&
        (_wiederholt ? _wiederholung.vollstaendig : _wannVollstaendig) &&
        _zeitGueltig;

    if (alt == null && _vorschau && householdId != null) {
      final aufgabe = _aufgabe(householdId, kategorie?.id);
      return AufgabeZusammenfassung(
        aufgabe: aufgabe,
        kategorie: kategorie,
        mitglieder: [
          for (final m in ref.watch(membersProvider).value ?? const <Member>[])
            if (_nutzer.contains(m.userId)) m,
        ],
        fehler: speichern.error is AppException
            ? (speichern.error! as AppException).text(l10n)
            : null,
        onZurueck: () => setState(() => _vorschau = false),
        onSpeichern: speichern.isLoading ? null : () => _speichern(aufgabe),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _kopf(l10n),
          if (!_vorlageGewaehlt)
            VorlagenListe(suche: _name.text, onWaehle: _uebernehmen),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              _pille(_Editor.wann, _wannText(l10n), gross: true),
              _pille(_Editor.uhrzeit, _uhrzeitText(l10n), gross: true),
              _pille(_Editor.wiederholen, _wiederholenText(l10n)),
              _pille(
                _Editor.kategorie,
                kategorie == null
                    ? l10n.aufgabeKategorie
                    : '${kategorie.emoji} ${kategorie.name}',
              ),
              _pille(_Editor.notiz, l10n.aufgabeNotizFeld),
            ],
          ),
          ?switch (_offen) {
            _Editor.wann when _wiederholt => BeginnEndeEditor(
              wert: _wiederholung,
              onGeaendert: (neu) => setState(() => _wiederholung = neu),
            ),
            _Editor.wann => _wannEditor(l10n),
            _Editor.wiederholen => _wiederholenEditor(l10n),
            _Editor.uhrzeit => _uhrzeitEditor(l10n),
            _Editor.kategorie => _kategorieEditor(l10n),
            _Editor.notiz => TextField(
              key: const ValueKey('aufgabe-notiz'),
              controller: _notiz,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(labelText: l10n.aufgabeNotizFeld),
            ),
            null => null,
          },
          _punkteZeile(l10n),
          ..._wer(l10n),
          if (alt != null)
            _bearbeitenFuss(
              l10n,
              alt,
              speichern,
              vollstaendig && householdId != null
                  ? () => _speichern(_aufgabe(householdId, kategorie?.id))
                  : null,
            )
          else ...[
            if (_fehlerZeigen && _fehlende(l10n).isNotEmpty)
              Text(
                l10n.aufgabeFehltHinweis(_fehlende(l10n).join(', ')),
                key: const ValueKey('aufgabe-fehlt'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _fehlende(l10n).isNotEmpty
                  ? () => setState(() => _fehlerZeigen = true)
                  : null,
              child: FilledButton(
                onPressed: vollstaendig && householdId != null
                    ? () => setState(() => _vorschau = true)
                    : null,
                child: Text(l10n.aufgabeWeiter),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _kopf(AppLocalizations l10n) => Row(
    spacing: AppSpacing.sm,
    children: [
      SizedBox(
        width: 72,
        child: TextField(
          key: const ValueKey('aufgabe-emoji'),
          controller: _emoji,
          textAlign: TextAlign.center,
          // Nur das zuletzt getippte Zeichen, so ersetzt ein Emoji das alte.
          inputFormatters: [
            TextInputFormatter.withFunction((_, neu) {
              if (neu.text.characters.length <= 1) return neu;
              final letztes = neu.text.characters.last;
              return TextEditingValue(
                text: letztes,
                selection: TextSelection.collapsed(offset: letztes.length),
              );
            }),
          ],
          // Ein Text-Label würde in dem schmalen Feld abgeschnitten.
          decoration: InputDecoration(
            errorText: _fehlerZeigen && _emoji.text.trim().isEmpty ? '' : null,
            hint: Icon(
              Icons.add_reaction_outlined,
              semanticLabel: l10n.aufgabeEmoji,
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
      ),
      Expanded(
        child: TextField(
          key: const ValueKey('aufgabe-name'),
          controller: _name,
          maxLength: 200,
          decoration: InputDecoration(
            labelText: l10n.aufgabeName,
            errorText: _fehlerZeigen && _name.text.trim().isEmpty ? '' : null,
            counterText: '',
          ),
          onChanged: (_) => setState(() => _vorlageGewaehlt = false),
        ),
      ),
      IconButton(
        tooltip: l10n.aufgabeWichtigSchalter,
        isSelected: _wichtig,
        // Ohne Puls: Im Formular zeigt das Zeichen nur den Zustand.
        icon: _wichtig
            ? const TickerMode(
                enabled: false,
                child: WichtigZeichen(klein: true),
              )
            : const Icon(Icons.priority_high_rounded),
        onPressed: () => setState(() => _wichtig = !_wichtig),
      ),
      IconButton(
        tooltip: l10n.commonClose,
        icon: const Icon(Icons.close_rounded),
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );

  Widget _pille(_Editor editor, String label, {bool gross = false}) =>
      ActionChip(
        key: ValueKey('pille-${editor.name}'),

        label: Text(
          label,
          style: gross ? Theme.of(context).textTheme.titleMedium : null,
        ),
        onPressed: () =>
            setState(() => _offen = _offen == editor ? null : editor),
      );

  Map<Wann, String> _wannNamen(AppLocalizations l10n) => {
    Wann.heute: l10n.aufgabeHeute,
    Wann.morgen: l10n.aufgabeMorgen,
    Wann.woche: l10n.aufgabeWoche,
    Wann.monat: l10n.aufgabeMonat,
    Wann.datum: l10n.aufgabeDatum,
  };

  String _wiederholenText(AppLocalizations l10n) {
    if (!_wiederholt) return l10n.rhythmusEinmalig;
    if (_wiederholung.anzahl < 1) return l10n.wiederholungWiederholen;
    const leer = Aufgabe(
      householdId: '',
      emoji: '',
      titel: '',
      art: Art.einmalig,
    );
    return rhythmusText(
      l10n,
      _wiederholung.wendeAn(leer),
      Localizations.localeOf(context).toString(),
    );
  }

  Widget _wiederholenEditor(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.sm,
    children: [
      Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final (wiederholt, label) in [
            (false, l10n.wiederholungEinmalig),
            (true, l10n.wiederholungWiederholen),
          ])
            ChoiceChip(
              label: Text(label),
              selected: _wiederholt == wiederholt,
              onSelected: (_) => setState(() => _wiederholt = wiederholt),
            ),
        ],
      ),
      if (_wiederholt)
        WiederholungEditor(
          wert: _wiederholung,
          onGeaendert: (neu) => setState(() => _wiederholung = neu),
        ),
    ],
  );

  String _beginnEndeText(AppLocalizations l10n) {
    final format = MaterialLocalizations.of(context).formatShortMonthDay;
    final Wiederholung(:beginnt, :endet, :endetAm, :endetAnzahl) =
        _wiederholung;
    final start = beginnt == null
        ? l10n.wiederholungAbSofort
        : l10n.wiederholungAb(format(beginnt));
    final ende = switch (endet) {
      Endet.anzahl => l10n.wiederholungMale(endetAnzahl),
      Endet.datum when endetAm != null => l10n.wiederholungBis(format(endetAm)),
      _ => l10n.wiederholungOhneEnde,
    };
    return '$start · $ende';
  }

  String _wannText(AppLocalizations l10n) {
    if (_wiederholt) return _beginnEndeText(l10n);
    if (_wann == null) return l10n.aufgabeWann;
    if (_wann != Wann.datum || _eintraege == 0) return _wannNamen(l10n)[_wann]!;
    final format = MaterialLocalizations.of(context).formatShortMonthDay;
    return tageFuer(Wann.datum, heute: ref.read(uhrProvider)(), auswahl: _datum)
        .map(
          (t) => t.start == t.end
              ? format(t.start)
              : '${format(t.start)} – ${format(t.end)}',
        )
        .join(', ');
  }

  Future<void> _waehleWann(Wann wann) async {
    setState(() {
      _wann = wann;
      _wannGeaendert = true;
    });
    if (wann != Wann.datum) return;
    final neu = await waehleDatum(
      context,
      start: _datum,
      heute: ref.read(uhrProvider)(),
      ersterTag: ref.read(uhrProvider)(),
    );
    if (neu != null && mounted) {
      setState(() {
        _datum = neu;
        _wannGeaendert = true;
      });
    }
  }

  Widget _wannEditor(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    final heute = ref.read(uhrProvider)();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final MapEntry(key: wann, value: label) in _wannNamen(
              l10n,
            ).entries)
              ChoiceChip(
                label: Text(label),
                selected: _wann == wann,
                onSelected: (_) => _waehleWann(wann),
              ),
          ],
        ),
        if (_wann == Wann.woche) ...[
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              // 2024 beginnt mit einem Montag.
              for (var tag = 1; tag <= 7; tag++)
                FilterChip(
                  label: Text(
                    DateFormat('ccc', locale).format(DateTime(2024, 1, tag)),
                  ),
                  selected: _wochentage.contains(tag),
                  onSelected: tag < heute.weekday
                      ? null
                      : (an) => setState(() {
                          _wannGeaendert = true;
                          an ? _wochentage.add(tag) : _wochentage.remove(tag);
                        }),
                ),
            ],
          ),
          if (_wochentage.length > 1)
            SegmentSchalter<Verknuepfung>(
              optionen: {
                Verknuepfung.und: l10n.kalenderUnd,
                Verknuepfung.oder: l10n.kalenderOder,
              },
              gewaehlt: _wochenVerknuepfung,
              onGewaehlt: (v) => setState(() {
                _wannGeaendert = true;
                _wochenVerknuepfung = v;
              }),
            ),
        ],
        if (_wann == Wann.monat)
          ScrubbitKalender(
            heute: heute,
            ersterTag: heute,
            blaettern: false,
            auswahl: _monat,
            onGeaendert: (neu) => setState(() {
              _wannGeaendert = true;
              _monat = neu;
            }),
          ),
      ],
    );
  }

  String _uhrzeitText(AppLocalizations l10n) {
    final zeiten = [_von, _bis].nonNulls.map((z) => z.format(context));
    return zeiten.isEmpty ? l10n.aufgabeUhrzeit : zeiten.join(' – ');
  }

  Widget _zeitKnopf(
    String key,
    String label,
    TimeOfDay? wert,
    int standardStunde,
    ValueChanged<TimeOfDay> setze,
  ) => Expanded(
    child: OutlinedButton(
      key: ValueKey(key),
      onPressed: () async {
        final zeit = await showTimePicker(
          context: context,
          initialTime: wert ?? TimeOfDay(hour: standardStunde, minute: 0),
        );
        if (zeit != null && mounted) setState(() => setze(zeit));
      },
      child: Text(wert?.format(context) ?? label),
    ),
  );

  Widget _uhrzeitEditor(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.sm,
    children: [
      Row(
        spacing: AppSpacing.sm,
        children: [
          _zeitKnopf('uhrzeit-von', l10n.aufgabeVon, _von, 17, (z) => _von = z),
          _zeitKnopf('uhrzeit-bis', l10n.aufgabeBis, _bis, 18, (z) => _bis = z),
          Expanded(
            child: TextButton(
              onPressed: () => setState(() => _von = _bis = null),
              child: Text(l10n.aufgabeKeineUhrzeit),
            ),
          ),
        ],
      ),
      if (!_zeitGueltig)
        Text(
          l10n.aufgabeUhrzeitFehler,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
    ],
  );

  Widget _kategorieEditor(AppLocalizations l10n) {
    final kategorien = ref.watch(kategorienProvider);
    // Ohne Zählung bleibt es bei alphabetisch.
    final anzahl = ref.watch(kategorienAnzahlProvider).value ?? const {};
    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final k in nachHaeufigkeit(kategorien.value ?? const [], anzahl))
          ChoiceChip(
            label: Text('${k.emoji} ${k.name}'),
            selected: _kategorieId == k.id,
            onSelected: (an) => setState(() => _kategorieId = an ? k.id : null),
          ),
        if (kategorien.hasError) Text(l10n.kategorienLoadError),
        IconButton.filledTonal(
          tooltip: l10n.kategorienTitle,
          icon: const Icon(Icons.add_rounded),
          onPressed: () => showKategorien(context),
        ),
      ],
    );
  }

  Widget _punkteZeile(AppLocalizations l10n) => Row(
    spacing: AppSpacing.sm,
    children: [
      Expanded(child: Text(l10n.aufgabePunkteFeld)),
      if (_punkte > 1)
        IconButton.filledTonal(
          tooltip: l10n.aufgabeWenigerPunkte,
          icon: const Icon(Icons.remove_rounded),
          onPressed: () => setState(() => _punkte--),
        ),
      Text(
        '$_punkte',
        key: const ValueKey('punkte-wert'),
        style: Theme.of(context).textTheme.titleLarge,
      ),
      IconButton.filledTonal(
        tooltip: l10n.aufgabeMehrPunkte,
        icon: const Icon(Icons.add_rounded),
        onPressed: () => setState(() => _punkte++),
      ),
    ],
  );

  List<Widget> _wer(AppLocalizations l10n) {
    final members = ref.watch(membersProvider);
    return [
      Text(l10n.aufgabeWer),
      Wrap(
        spacing: AppSpacing.sm,
        children: [
          FilterChip(
            label: Text(l10n.aufgabeAlle),
            selected: _nutzer.isEmpty,
            onSelected: (_) => setState(_nutzer.clear),
          ),
          for (final m in members.value ?? const <Member>[])
            FilterChip(
              avatar: PersonAvatar(member: m),
              showCheckmark: false,
              label: Text(m.name),
              selected: _nutzer.contains(m.userId),
              onSelected: (an) => setState(
                () => an ? _nutzer.add(m.userId) : _nutzer.remove(m.userId),
              ),
            ),
        ],
      ),
      if (members.hasError) Text(l10n.nutzerLoadError),
      if (_mehrerePersonen)
        SwitchListTile(
          title: Text(l10n.aufgabeAlleMuessen),
          value: _alleMuessen,
          onChanged: (an) => setState(() => _alleMuessen = an),
        ),
    ];
  }
}
