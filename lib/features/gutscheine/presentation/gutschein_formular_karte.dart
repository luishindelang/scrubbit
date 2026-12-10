import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/gutscheine/gutschein.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/bild_knopf.dart';
import '../domain/gutschein_farben.dart';

// Ein Tipp aufs Emoji wechselt zum nächsten; so hat jeder Gutschein eins.
const _emojis = ['🍰', '🎮', '☕', '🎬', '🍦', '🧽', '🍕', '😴'];

/// Die Gutschein-Karte ist das Formular: Emoji, Name und Preis direkt darin,
/// darunter Kacheln für Preis und Farbe. Ohne [onLoeschen] (neu) kein Löschen.
class GutscheinFormularKarte extends StatefulWidget {
  const GutscheinFormularKarte({
    super.key,
    this.gutschein,
    required this.onSpeichern,
    this.onLoeschen,
  });

  final Gutschein? gutschein;
  final void Function(String emoji, String titel, int kosten, String farbe)
  onSpeichern;
  final VoidCallback? onLoeschen;

  @override
  State<GutscheinFormularKarte> createState() => _GutscheinFormularKarteState();
}

class _GutscheinFormularKarteState extends State<GutscheinFormularKarte> {
  late String _emoji = widget.gutschein?.emoji ?? _emojis.first;
  late final _name = TextEditingController(text: widget.gutschein?.titel);
  late final _preis = TextEditingController(
    text: '${widget.gutschein?.kosten ?? 1}',
  );
  late String _farbe = widget.gutschein?.farbe ?? gutscheinFarben.first;

  @override
  void dispose() {
    _name.dispose();
    _preis.dispose();
    super.dispose();
  }

  // Leer oder 0 zählt als Minimum 1.
  int get _wert => (int.tryParse(_preis.text) ?? 1).clamp(1, 1 << 30);

  void _aendere(int delta) =>
      setState(() => _preis.text = '${(_wert + delta).clamp(1, 1 << 30)}');

  void _naechstesEmoji() => setState(
    () => _emoji = _emojis[(_emojis.indexOf(_emoji) + 1) % _emojis.length],
  );

  void _speichern() =>
      widget.onSpeichern(_emoji, _name.text.trim(), _wert, _farbe);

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
    return ColoredBox(
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.gutschein == null
                        ? l10n.gutscheineNeu
                        : l10n.gutscheinFormularBearbeiten,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.commonClose,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: farbe,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Column(
                spacing: AppSpacing.md,
                children: [
                  Semantics(
                    button: true,
                    label: l10n.gutscheinFormularEmoji,
                    child: InkWell(
                      key: const ValueKey('gutschein-emoji'),
                      customBorder: const CircleBorder(),
                      onTap: _naechstesEmoji,
                      child: CircleAvatar(
                        radius: 42,
                        backgroundColor: scheme.surfaceContainerLowest,
                        child: Text(
                          _emoji,
                          style: const TextStyle(fontSize: 44),
                        ),
                      ),
                    ),
                  ),
                  TextField(
                    key: const ValueKey('gutschein-name'),
                    controller: _name,
                    textAlign: TextAlign.center,
                    maxLength: 60,
                    style: theme.textTheme.headlineSmall?.copyWith(color: auf),
                    decoration: InputDecoration(
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      counterText: '',
                      hintText: l10n.gutscheinFormularNameHinweis,
                      hintStyle: theme.textTheme.headlineSmall?.copyWith(
                        color: auf.withValues(alpha: 0.5),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  _preisPille(l10n),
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
                  groesse: 60,
                  onTap: kannSpeichern ? _speichern : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Der einzige Ort, an dem man den Preis tippt; zeigt ihn zugleich live.
  Widget _preisPille(AppLocalizations l10n) => Container(
    key: const ValueKey('gutschein-pille'),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    decoration: ShapeDecoration(
      shape: const StadiumBorder(),
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        Icon(Icons.star_rounded, color: context.extraColors[ExtraName.star]),
        Semantics(
          label: l10n.gutscheinFormularPreisTitel,
          child: SizedBox(
            width: 72,
            child: TextField(
              key: const ValueKey('gutschein-preis'),
              controller: _preis,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: Theme.of(context).textTheme.titleLarge,
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _preisKachel(AppLocalizations l10n) => _Kachel(
    titel: l10n.gutscheinFormularPreisTitel,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        IconButton.filledTonal(
          tooltip: l10n.gutscheinFormularWeniger,
          icon: const Icon(Icons.remove_rounded),
          onPressed: () => _aendere(-1),
        ),
        IconButton.filledTonal(
          tooltip: l10n.gutscheinFormularMehr,
          icon: const Icon(Icons.add_rounded),
          onPressed: () => _aendere(1),
        ),
        ActionChip(label: const Text('+5'), onPressed: () => _aendere(5)),
        ActionChip(label: const Text('+10'), onPressed: () => _aendere(10)),
      ],
    ),
  );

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
