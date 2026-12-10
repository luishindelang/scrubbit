import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/bild_knopf.dart';
import '../domain/gutschein_farben.dart';
import '../domain/gutschein_werte.dart';

/// Die Gutschein-Karte ist das Formular: Emoji, Name und Preis direkt darin,
/// darunter Kacheln für Preis und Farbe. Ohne [onLoeschen] (neu) kein Löschen.
class GutscheinFormularKarte extends StatefulWidget {
  const GutscheinFormularKarte({
    super.key,
    this.anfang,
    required this.onSpeichern,
    this.onLoeschen,
  });

  final GutscheinWerte? anfang;
  final ValueChanged<GutscheinWerte> onSpeichern;
  final VoidCallback? onLoeschen;

  @override
  State<GutscheinFormularKarte> createState() => _GutscheinFormularKarteState();
}

class _GutscheinFormularKarteState extends State<GutscheinFormularKarte> {
  late final _emoji = TextEditingController(text: widget.anfang?.emoji);
  late final _name = TextEditingController(text: widget.anfang?.name);
  late final _preis = TextEditingController(
    text: '${widget.anfang?.preis ?? 1}',
  );
  late String _farbe = widget.anfang?.farbe ?? gutscheinFarben.first;

  @override
  void dispose() {
    _emoji.dispose();
    _name.dispose();
    _preis.dispose();
    super.dispose();
  }

  // Leer oder 0 zählt als Minimum 1.
  int get _wert => (int.tryParse(_preis.text) ?? 1).clamp(1, 1 << 30);

  void _aendere(int delta) =>
      setState(() => _preis.text = '${(_wert + delta).clamp(1, 1 << 30)}');

  void _speichern() => widget.onSpeichern(
    GutscheinWerte(
      emoji: _emoji.text.trim(),
      name: _name.text.trim(),
      preis: _wert,
      farbe: _farbe,
    ),
  );

  Future<void> _loeschen() async {
    final l10n = context.l10n;
    final fehler = Theme.of(context).colorScheme.error;
    final ja = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.gutscheinFormularLoeschenTitel(_name.text.trim())),
        content: Text(l10n.gutscheinFormularLoeschenText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: fehler),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.gutscheinFormularLoeschen),
          ),
        ],
      ),
    );
    if (ja == true) widget.onLoeschen?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final farbe = parseHexColor(_farbe)!;
    final auf = onDataColor(farbe);
    final kannSpeichern = _name.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: farbe,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              spacing: AppSpacing.md,
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: scheme.surface,
                  child: SizedBox(
                    width: 56,
                    child: TextField(
                      key: const ValueKey('gutschein-emoji'),
                      controller: _emoji,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium,
                      inputFormatters: [_nurLetztesZeichen],
                      decoration: InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hint: Icon(
                          Icons.add_reaction_outlined,
                          semanticLabel: l10n.gutscheinFormularEmoji,
                        ),
                      ),
                    ),
                  ),
                ),
                TextField(
                  key: const ValueKey('gutschein-name'),
                  controller: _name,
                  textAlign: TextAlign.center,
                  maxLength: 60,
                  style: theme.textTheme.titleLarge?.copyWith(color: auf),
                  decoration: InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    counterText: '',
                    hintText: l10n.gutscheinFormularName,
                    hintStyle: theme.textTheme.titleLarge?.copyWith(
                      color: auf.withValues(alpha: 0.5),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                Container(
                  key: const ValueKey('gutschein-pille'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: ShapeDecoration(
                    shape: const StadiumBorder(),
                    color: scheme.surface,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.xs,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: context.extraColors[ExtraName.star],
                      ),
                      Text('$_wert', style: theme.textTheme.titleMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _preisKachel(l10n),
          _farbKachel(l10n),
          Row(
            children: [
              if (widget.onLoeschen != null)
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: scheme.error),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(l10n.gutscheinFormularLoeschen),
                  onPressed: _loeschen,
                ),
              const Spacer(),
              BildKnopf(
                bild: 'assets/knoepfe/done-haken.png',
                bildAus: 'assets/knoepfe/done-haken-inaktiv.png',
                label: l10n.gutscheinFormularSpeichern,
                groesse: 56,
                onTap: kannSpeichern ? _speichern : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _preisKachel(AppLocalizations l10n) {
    final minus = IconButton(
      tooltip: l10n.gutscheinFormularWeniger,
      icon: const Icon(Icons.remove_rounded),
      onPressed: () => _aendere(-1),
    );
    final plus = IconButton(
      tooltip: l10n.gutscheinFormularMehr,
      icon: const Icon(Icons.add_rounded),
      onPressed: () => _aendere(1),
    );
    final feld = SizedBox(
      width: 96,
      child: TextField(
        key: const ValueKey('gutschein-preis'),
        controller: _preis,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (_) => setState(() {}),
      ),
    );
    final fuenf = ActionChip(
      label: const Text('+5'),
      onPressed: () => _aendere(5),
    );
    final zehn = ActionChip(
      label: const Text('+10'),
      onPressed: () => _aendere(10),
    );
    return _Kachel(
      titel: l10n.gutscheinFormularPreisTitel,
      child: LayoutBuilder(
        builder: (context, c) {
          // Am Handy ist neben − / + kein Platz für +5 / +10.
          final schmal = c.maxWidth < 380;
          final zeile = <Widget>[minus, feld, plus];
          final extra = <Widget>[fuenf, zehn];
          return Column(
            spacing: AppSpacing.sm,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.sm,
                children: [...zeile, if (!schmal) ...extra],
              ),
              if (schmal)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.sm,
                  children: extra,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _farbKachel(AppLocalizations l10n) => _Kachel(
    titel: l10n.gutscheinFormularFarbeTitel,
    child: Column(
      children: [
        for (var reihe = 0; reihe < 2; reihe++)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = reihe * 6; i < reihe * 6 + 6; i++) _kreis(i),
            ],
          ),
      ],
    ),
  );

  Widget _kreis(int i) {
    final hex = gutscheinFarben[i];
    final gewaehlt = hex == _farbe;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: gewaehlt,
      child: InkWell(
        key: ValueKey('farbe-$i'),
        customBorder: const CircleBorder(),
        onTap: () => setState(() => _farbe = hex),
        child: SizedBox(
          width: kMinInteractiveDimension,
          height: kMinInteractiveDimension,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: parseHexColor(hex),
                border: gewaehlt
                    ? Border.all(color: scheme.primary, width: 3)
                    : null,
              ),
              child: gewaehlt
                  ? Icon(Icons.check_rounded, size: 18, color: scheme.primary)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

// Nur das zuletzt getippte Zeichen, so ersetzt ein Emoji das alte.
final _nurLetztesZeichen = TextInputFormatter.withFunction((_, neu) {
  if (neu.text.characters.length <= 1) return neu;
  final letztes = neu.text.characters.last;
  return TextEditingValue(
    text: letztes,
    selection: TextSelection.collapsed(offset: letztes.length),
  );
});

class _Kachel extends StatelessWidget {
  const _Kachel({required this.titel, required this.child});

  final String titel;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(titel, style: Theme.of(context).textTheme.titleMedium),
          child,
        ],
      ),
    ),
  );
}
