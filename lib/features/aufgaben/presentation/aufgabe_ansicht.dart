import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/routes.dart';
import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/termin.dart';
import '../../../core/aufgaben/ueberfaellig.dart';
import '../../../core/aufgaben/wann_satz.dart';
import '../../../core/datum/datums_auswahl.dart';
import '../../../core/einstellungen/einstellungen_provider.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/network/network.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/punkte/halbe_punkte.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/bild_knopf.dart';
import '../../../core/widgets/wichtig_zeichen.dart';
import '../../../core/neuigkeiten/neuigkeiten_regeln.dart';
import '../application/aufgabe_abhaken_controller.dart';
import '../domain/erledigt_zeit.dart';
import '../../../core/widgets/geschafft_overlay.dart';
import '../../../core/widgets/app_flaeche.dart';
import 'aufgabe_formular.dart';
import 'aufgabe_verschieben.dart';

/// Wer es erledigt hat und wie viele Punkte es gab.
typedef AbhakErgebnis = ({List<Member> wer, int punkte});

/// Öffnet die Aufgabe zum Abhaken; liefert das Ergebnis, wenn abgehakt wurde.
// [pinAbfrage] kommt von außen, weil Features sich nicht importieren.
Future<AbhakErgebnis?> showAufgabe(
  BuildContext context,
  Aufgabe aufgabe,
  Termin termin, {
  required Future<bool> Function(BuildContext) pinAbfrage,
}) async {
  // Der Navigator überlebt das Neuladen der Liste, der Karten-Context nicht.
  final navigator = Navigator.of(context, rootNavigator: true);
  final ergebnis = await zeigeFlaeche<AbhakErgebnis>(
    context,
    AufgabeAnsicht(aufgabe: aufgabe, termin: termin, pinAbfrage: pinAbfrage),
  );
  if (ergebnis != null && navigator.mounted) {
    final farben = Theme.of(navigator.context).colorScheme;
    unawaited(
      zeigeGeschafft(navigator.context, [
        for (final m in ergebnis.wer)
          GeschafftPerson(
            name: m.name,
            farbe: parseHexColor(m.farbe) ?? farben.primary,
            icon: m.icon,
            punkte: ergebnis.punkte,
          ),
      ]),
    );
  }
  return ergebnis;
}

class AufgabeAnsicht extends ConsumerStatefulWidget {
  const AufgabeAnsicht({
    super.key,
    required this.aufgabe,
    required this.termin,
    required this.pinAbfrage,
  });

  final Aufgabe aufgabe;
  final Termin termin;
  final Future<bool> Function(BuildContext) pinAbfrage;

  @override
  ConsumerState<AufgabeAnsicht> createState() => _AufgabeAnsichtState();
}

class _AufgabeAnsichtState extends ConsumerState<AufgabeAnsicht> {
  final _gewaehlt = <String>{};
  late final _notizFeld = TextEditingController();
  late String _notiz = widget.aufgabe.notiz ?? '';
  int? _manuell;
  bool _notizOffen = false;
  bool _pinOk = false;
  bool _zeitOffen = false;
  ErledigtWahl _wahl = ErledigtWahl.jetzt;
  TimeOfDay? _genau;

  Aufgabe get _aufgabe => widget.aufgabe;

  // Bei UND zählt nur der angezeigte Tag, sonst die ganze Spanne.
  DateTimeRange? get _geplant {
    final tage = widget.termin.tage;
    return tage.isEmpty
        ? null
        : widget.termin.verknuepfung == Verknuepfung.und
        ? _undTag(tage.first)
        : DateTimeRange(start: tage.first.start, end: tage.last.end);
  }

  // Ladend oder Fehler: Standardwerte der Einstellungen.
  int get _basis {
    final e = ref.read(einstellungenProvider).value;
    return punkteFuer(
      punkte: _aufgabe.punkte,
      wichtig: _aufgabe.wichtig,
      geplant: _geplant,
      erledigtAm: _zeit,
      strafpunkte: e?.strafpunkte ?? true,
      verpasstWichtig: e?.verpassteWichtig ?? false,
    );
  }

  int get _punkte => _manuell ?? _basis;

  @override
  void dispose() {
    _notizFeld.dispose();
    super.dispose();
  }

  DateTime get _zeit =>
      erledigtZeit(_wahl, jetzt: ref.read(uhrProvider)(), genau: _genau);

  Future<void> _punkteSchloss() async {
    if (await widget.pinAbfrage(context) && mounted) {
      setState(() => _pinOk = true);
    }
  }

  Future<void> _waehleZeit(ErledigtWahl wahl) async {
    if (wahl == ErledigtWahl.genau) {
      final t = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(ref.read(uhrProvider)()),
      );
      if (t == null || !mounted) return;
      _genau = t;
    }
    setState(() {
      _wahl = wahl;
      _zeitOffen = false;
    });
  }

  Future<void> _abhaken(List<Member> members) async {
    final wer = [
      for (final m in members)
        if (_gewaehlt.contains(m.userId)) m,
    ];
    final ok = await ref
        .read(aufgabeAbhakenControllerProvider.notifier)
        .abhaken(
          aufgabe: _aufgabe,
          wer: [for (final m in wer) m.userId],
          punkte: _punkte,
          erledigtAm: _zeit,
          notiz: _notiz.isEmpty ? null : _notiz,
          geplant: _geplant,
          neuigkeiten: neuigkeitenNichtMitgemacht(
            aufgabe: _aufgabe,
            wer: wer,
            members: members,
            punkte: _punkte,
            l10n: context.l10n,
          ),
        );
    if (!mounted) return;
    if (ok) {
      Navigator.pop<AbhakErgebnis>(context, (wer: wer, punkte: _punkte));
      return;
    }
    final fehler = ref.read(aufgabeAbhakenControllerProvider).error ?? '';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mapException(fehler).text(context.l10n))),
    );
  }

  // Bei UND zählt nur der angezeigte Tag: der erste offene, mindestens heute (verpasst: sein Tag).
  DateTimeRange _undTag(DateTimeRange erste) {
    final heute = DateUtils.dateOnly(ref.read(uhrProvider)());
    final start = DateUtils.dateOnly(erste.start);
    final tag = start.isBefore(heute) && !widget.termin.verpasst
        ? heute
        : start;
    return DateTimeRange(start: tag, end: tag);
  }

  void _bearbeiten() {
    final navigator = Navigator.of(context)..pop();
    showAufgabeBearbeiten(navigator.context, _aufgabe);
  }

  Future<void> _verschieben() async {
    final navigator = Navigator.of(context);
    if (await showVerschieben(context, _aufgabe, widget.termin) &&
        navigator.mounted) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final eltern = ref.watch(modusProvider) == Modus.eltern;
    ref.watch(einstellungenProvider); // baut neu, wenn _basis sich ändert
    final members = ref.watch(membersProvider).value ?? const <Member>[];
    final laeuft = ref.watch(aufgabeAbhakenControllerProvider).isLoading;
    final locale = Localizations.localeOf(context).toString();

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.lg,
        children: [
          _kopf(context),
          _wann(
            context,
            wannSatz(l10n, _aufgabe, locale, termin: widget.termin),
          ),
          if (_notiz.isNotEmpty || eltern) _notizBox(context, eltern),
          _punkteZeile(context, eltern || _pinOk),
          Text(l10n.aufgabeAbhakenWer, style: theme.textTheme.titleSmall),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [for (final m in members) _person(context, m)],
          ),
          _zeitZeile(context),
          Row(
            children: [
              if (eltern)
                TextButton.icon(
                  icon: const Icon(Icons.edit_rounded),
                  label: Text(l10n.aufgabeBearbeiten),
                  onPressed: _bearbeiten,
                ),
              if (eltern)
                TextButton.icon(
                  icon: const Icon(Icons.double_arrow),
                  label: Text(l10n.aufgabeVerschieben),
                  onPressed: _verschieben,
                ),
              const Spacer(),
              BildKnopf(
                bild: 'assets/knoepfe/geschafft.png',
                bildAus: 'assets/knoepfe/geschafft-inaktiv.png',
                label: l10n.aufgabeGeschafft,
                groesse: 56,
                onTap: _gewaehlt.isEmpty || laeuft
                    ? null
                    : () => _abhaken(members),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _wann(BuildContext context, String satz) {
    final theme = Theme.of(context);
    final hatFenster =
        widget.termin.spalte == Spalte.heute && fensterEnde(_aufgabe) != null;
    final jetzt = hatFenster
        ? ref.watch(jetztProvider).value ?? ref.read(uhrProvider)()
        : null;
    final rot =
        widget.termin.verpasst ||
        (jetzt != null && istUeberfaellig(_aufgabe, widget.termin, jetzt));
    if (!rot) {
      return Text(satz, style: theme.textTheme.titleMedium);
    }
    return DecoratedBox(
      key: widget.termin.verpasst ? const Key('verpasstWann') : null,
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(
          satz,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
      ),
    );
  }

  Widget _kopf(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _aufgabe.wichtig ? theme.colorScheme.tertiaryContainer : null,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Text(_aufgabe.emoji, style: theme.textTheme.headlineMedium),
          Expanded(
            child: Text(_aufgabe.titel, style: theme.textTheme.headlineSmall),
          ),
          if (_aufgabe.wichtig) const WichtigZeichen(),
          IconButton(
            tooltip: context.l10n.aufgabeImKalender,
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () {
              final router = GoRouter.of(context);
              Navigator.pop(context);
              router.goNamed(
                AppRoute.kalender.name,
                queryParameters: {'aufgabe': _aufgabe.id!},
              );
            },
          ),
          IconButton(
            tooltip: context.l10n.commonClose,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _notizBox(BuildContext context, bool eltern) {
    final l10n = context.l10n;
    final farben = Theme.of(context).colorScheme;
    final geaendert = _notiz != (_aufgabe.notiz ?? '');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: farben.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: _notizOffen
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextField(
                    controller: _notizFeld,
                    autofocus: true,
                    maxLines: null,
                    decoration: InputDecoration(
                      labelText: l10n.aufgabeNotizNurDiesesMal,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _notiz = _notizFeld.text.trim();
                      _notizOffen = false;
                    }),
                    child: Text(l10n.commonDone),
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_notiz),
                        if (geaendert)
                          Text(
                            l10n.aufgabeNotizGeaendert,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                  if (eltern)
                    IconButton(
                      tooltip: l10n.aufgabeNotizAendern,
                      icon: const Icon(Icons.edit_rounded),
                      onPressed: () => setState(() {
                        _notizFeld.text = _notiz;
                        _notizOffen = true;
                      }),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _punkteZeile(BuildContext context, bool aendern) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final farben = theme.colorScheme;
    final halbiert = _manuell == null && _basis != _aufgabe.punkte;
    final rot = halbiert ? TextStyle(color: farben.error) : null;
    final pille = DecoratedBox(
      decoration: ShapeDecoration(
        color: farben.tertiaryContainer,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Icon(
              Icons.stars_rounded,
              color: context.extraColors[ExtraName.star],
            ),
            Text(
              '$_punkte',
              style: theme.textTheme.titleMedium?.copyWith(color: rot?.color),
            ),
            Text(l10n.aufgabePunktWort(_punkte), style: rot),
            if (!aendern) const Icon(Icons.lock_rounded, size: 16),
          ],
        ),
      ),
    );
    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (aendern)
          IconButton.filledTonal(
            tooltip: l10n.aufgabeWenigerPunkte,
            icon: const Icon(Icons.remove_rounded),
            onPressed: () => setState(() => _manuell = max(1, _punkte - 1)),
          ),
        if (aendern)
          pille
        else
          Tooltip(
            message: l10n.aufgabePunkteSchloss,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: _punkteSchloss,
              child: pille,
            ),
          ),
        if (aendern)
          IconButton.filledTonal(
            tooltip: l10n.aufgabeMehrPunkte,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => setState(() => _manuell = _punkte + 1),
          ),
        if (halbiert)
          KeyedSubtree(
            key: const Key('punkteStatt'),
            child: Text(
              l10n.aufgabePunkteStatt(_aufgabe.punkte),
              style: theme.textTheme.bodySmall,
            ),
          )
        else if (_manuell != null && _manuell != _aufgabe.punkte)
          Text(
            l10n.aufgabePunkteNurDiesesMal(_aufgabe.punkte),
            style: theme.textTheme.bodySmall,
          ),
      ],
    );
  }

  Widget _person(BuildContext context, Member m) {
    final farben = Theme.of(context).colorScheme;
    final farbe = parseHexColor(m.farbe) ?? farben.primary;
    final gewaehlt = _gewaehlt.contains(m.userId);
    final eingetragen =
        _aufgabe.nutzer.isEmpty || _aufgabe.nutzer.contains(m.userId);
    return Opacity(
      opacity: eingetragen ? 1 : 0.5,
      child: Material(
        color: gewaehlt ? farben.secondaryContainer : farben.surfaceContainer,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => setState(
            () =>
                gewaehlt ? _gewaehlt.remove(m.userId) : _gewaehlt.add(m.userId),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: farbe,
                  foregroundColor: onDataColor(farbe),
                  child: Text(m.zeichen),
                ),
                Text(m.name),
                if (gewaehlt)
                  Image.asset('assets/knoepfe/done-haken.png', width: 24)
                else
                  const SizedBox(width: AppSpacing.xs),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _zeitZeile(BuildContext context) {
    final l10n = context.l10n;
    final labels = {
      ErledigtWahl.jetzt: l10n.aufgabeZeitJetzt,
      ErledigtWahl.vor30: l10n.aufgabeZeitVor30,
      ErledigtWahl.vor60: l10n.aufgabeZeitVor60,
      ErledigtWahl.vor120: l10n.aufgabeZeitVor120,
      ErledigtWahl.gestern: l10n.aufgabeZeitGestern,
      ErledigtWahl.genau: l10n.aufgabeZeitGenau,
    };
    final uhr = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(_zeit),
      alwaysUse24HourFormat: true,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Row(
          spacing: AppSpacing.sm,
          children: [
            Text(l10n.aufgabeErledigt),
            ActionChip(
              label: Text(
                _wahl == ErledigtWahl.genau
                    ? uhr
                    : l10n.aufgabeZeitChip(labels[_wahl]!.toLowerCase(), uhr),
              ),
              onPressed: () => setState(() => _zeitOffen = !_zeitOffen),
            ),
          ],
        ),
        if (_zeitOffen)
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final w in ErledigtWahl.values)
                ActionChip(
                  label: Text(labels[w]!),
                  onPressed: () => _waehleZeit(w),
                ),
            ],
          ),
      ],
    );
  }
}
