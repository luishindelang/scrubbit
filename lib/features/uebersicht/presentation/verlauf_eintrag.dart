import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/erledigungen/erledigungen_provider.dart';
import '../../../core/erledigungen/erledigungen_repository.dart';
import '../../../core/erledigungen/verlauf.dart';
import '../../../core/erledigungen/verlauf_provider.dart';
import '../../../core/kategorien/kategorien_provider.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/network/network.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/nutzer/members_provider.dart';
import '../../../core/punkte/punkte_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/bild_knopf.dart';
import '../../../core/widgets/person_avatar.dart';
import '../../../core/widgets/wichtig_zeichen.dart';

/// Einzelheiten eines Verlauf-Eintrags; Eltern können Erledigungen korrigieren oder löschen.
Future<void> showVerlaufEintrag(BuildContext context, VerlaufEintrag eintrag) =>
    showAppSheet<void>(context, builder: (_) => _Eintrag(eintrag));

class _Eintrag extends ConsumerStatefulWidget {
  const _Eintrag(this.e);

  final VerlaufEintrag e;

  @override
  ConsumerState<_Eintrag> createState() => _EintragState();
}

class _EintragState extends ConsumerState<_Eintrag> {
  late final _wer = {...widget.e.personen};
  late final _notiz = TextEditingController(text: widget.e.notiz);
  late DateTime _zeit = widget.e.zeit.toLocal();
  late int _punkte = widget.e.punkte;
  var _bearbeiten = false;
  var _laeuft = false;

  VerlaufEintrag get e => widget.e;

  @override
  void dispose() {
    _notiz.dispose();
    super.dispose();
  }

  String _tag(DateTime d) {
    final locale = Localizations.localeOf(context).toString();
    // Die Kurzform des Wochentags endet im Deutschen auf einen Punkt.
    final wochentag = DateFormat.E(locale).format(d).replaceAll('.', '');
    return '$wochentag, ${DateFormat('dd.MM.').format(d)}';
  }

  String _uhr(DateTime d) => DateFormat.Hm().format(d);

  // Beide als UTC-Tage, damit die Sommerzeit nicht in die Differenz läuft.
  int _tageSpaeter() {
    final ende = e.geplant!.end;
    return DateTime.utc(
      _zeit.year,
      _zeit.month,
      _zeit.day,
    ).difference(DateTime.utc(ende.year, ende.month, ende.day)).inDays;
  }

  Future<void> _aufruf(Future<void> Function(ErledigungenRepository) tu) async {
    setState(() => _laeuft = true);
    try {
      await tu(ref.read(erledigungenRepositoryProvider));
      // refresh statt invalidate: Der autoDispose-Verlauf lädt auch ohne Zuhörer neu.
      unawaited(ref.refresh(verlaufProvider.future));
      ref
        ..invalidate(punktestandProvider)
        ..invalidate(buchungenProvider)
        ..invalidate(erledigungenProvider);
      if (mounted) Navigator.pop(context);
    } on AppException catch (f) {
      if (!mounted) return;
      setState(() => _laeuft = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mapException(f).text(context.l10n))),
      );
    }
  }

  Future<void> _loeschen() async {
    final l10n = context.l10n;
    final ja = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.verlaufEintragLoeschen),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.aufgabeLoeschen),
          ),
        ],
      ),
    );
    if (ja == true && mounted) await _aufruf((r) => r.verlaufLoeschen(e.id!));
  }

  Future<void> _datum() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _zeit,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d != null) {
      setState(
        () =>
            _zeit = DateTime(d.year, d.month, d.day, _zeit.hour, _zeit.minute),
      );
    }
  }

  Future<void> _uhrzeit() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_zeit),
    );
    if (t != null) {
      setState(
        () => _zeit = DateTime(
          _zeit.year,
          _zeit.month,
          _zeit.day,
          t.hour,
          t.minute,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final members = ref.watch(membersProvider).value ?? const <Member>[];
    final eltern = ref.watch(modusProvider) == Modus.eltern;
    final abzug = e.art == VerlaufArt.abzug;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.lg,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: e.wichtig ? theme.colorScheme.tertiaryContainer : null,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Text(e.emoji ?? '', style: theme.textTheme.headlineMedium),
                Expanded(
                  child: Text(
                    e.titel ?? l10n.verlaufGeloeschteAufgabe,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                if (e.wichtig) const WichtigZeichen(),
                if (eltern && !abzug && !_bearbeiten)
                  TextButton.icon(
                    icon: const Icon(Icons.edit_rounded),
                    label: Text(l10n.aufgabeBearbeiten),
                    onPressed: () => setState(() => _bearbeiten = true),
                  ),
                IconButton(
                  tooltip: l10n.commonClose,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          if (_bearbeiten) ..._formular(members) else ..._ansicht(members),
        ],
      ),
    );
  }

  List<Widget> _ansicht(List<Member> members) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final farben = theme.colorScheme;
    final abzug = e.art == VerlaufArt.abzug;
    final g = e.geplant;
    final kategorie = ref
        .watch(kategorienProvider)
        .value
        ?.where((k) => k.id == e.kategorieId)
        .firstOrNull;
    return [
      if (kategorie != null) Text('${kategorie.emoji} ${kategorie.name}'),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            l10n.verlaufErledigtAm(_tag(_zeit), _uhr(_zeit)),
            style: theme.textTheme.titleMedium,
          ),
          if (g != null)
            Text(
              g.start == g.end
                  ? l10n.verlaufGeplantTag(_tag(g.start))
                  : l10n.verlaufGeplantSpanne(_tag(g.start), _tag(g.end)),
              style: theme.textTheme.bodySmall,
            ),
          if (e.zuSpaet)
            Text(
              l10n.verlaufSpaeter(_tageSpaeter()),
              style: theme.textTheme.bodySmall?.copyWith(color: farben.error),
            ),
        ],
      ),
      if (e.notiz != null && e.notiz!.isNotEmpty)
        DecoratedBox(
          decoration: BoxDecoration(
            color: farben.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(e.notiz!),
          ),
        ),
      Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _pille(abzug, '${abzug ? '−' : ''}${l10n.verlaufPunkte(e.punkte)}'),
          if (!abzug && e.regulaer != null && e.regulaer != e.punkte)
            Text(
              l10n.verlaufRegulaer(e.regulaer!),
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
      Text(
        abzug ? l10n.verlaufAbzugWer : l10n.aufgabeAbhakenWer,
        style: theme.textTheme.titleSmall,
      ),
      Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        children: [
          for (final m in members)
            if (e.personen.contains(m.userId))
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.sm,
                children: [
                  PersonAvatar(member: m, radius: AppSpacing.md),
                  Text(m.name),
                ],
              ),
        ],
      ),
    ];
  }

  Widget _pille(bool abzug, String text) {
    final theme = Theme.of(context);
    final farben = theme.colorScheme;
    return DecoratedBox(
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
              text,
              style: theme.textTheme.titleMedium?.copyWith(
                color: abzug ? farben.error : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _formular(List<Member> members) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return [
      Text(l10n.aufgabeAbhakenWer, style: theme.textTheme.titleSmall),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final m in members)
            FilterChip(
              avatar: PersonAvatar(member: m),
              label: Text(m.name),
              selected: _wer.contains(m.userId),
              onSelected: (an) => setState(
                () => an ? _wer.add(m.userId) : _wer.remove(m.userId),
              ),
            ),
        ],
      ),
      Wrap(
        spacing: AppSpacing.sm,
        children: [
          ActionChip(
            avatar: const Icon(Icons.calendar_today_rounded),
            label: Text(_tag(_zeit)),
            onPressed: _datum,
          ),
          ActionChip(
            avatar: const Icon(Icons.schedule_rounded),
            label: Text(_uhr(_zeit)),
            onPressed: _uhrzeit,
          ),
        ],
      ),
      Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          IconButton.filledTonal(
            tooltip: l10n.aufgabeWenigerPunkte,
            icon: const Icon(Icons.remove_rounded),
            onPressed: _punkte > 0 ? () => setState(() => _punkte--) : null,
          ),
          _pille(false, l10n.verlaufPunkte(_punkte)),
          IconButton.filledTonal(
            tooltip: l10n.aufgabeMehrPunkte,
            icon: const Icon(Icons.add_rounded),
            onPressed: () => setState(() => _punkte++),
          ),
          if (e.regulaer != null)
            Text(
              l10n.verlaufRegulaer(e.regulaer!),
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
      TextField(
        controller: _notiz,
        maxLines: null,
        decoration: InputDecoration(labelText: l10n.aufgabeNotizFeld),
      ),
      Row(
        children: [
          TextButton.icon(
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(l10n.verlaufEintragLoeschen),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            onPressed: _laeuft ? null : _loeschen,
          ),
          const Spacer(),
          BildKnopf(
            bild: 'assets/knoepfe/done-haken.png',
            bildAus: 'assets/knoepfe/done-haken-inaktiv.png',
            label: l10n.aufgabeSpeichern,
            groesse: 56,
            onTap: _wer.isEmpty || _laeuft
                ? null
                : () => _aufruf(
                    (r) => r.verlaufAendern(
                      e.id!,
                      wer: _wer.toList(),
                      erledigtAm: _zeit,
                      punkte: _punkte,
                      notiz: _notiz.text.trim().isEmpty
                          ? null
                          : _notiz.text.trim(),
                    ),
                  ),
          ),
        ],
      ),
    ];
  }
}
