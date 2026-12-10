import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/network.dart';
import '../../../core/theme/app_spacing.dart';
import '../data/pin_repository.dart';

/// Ziffernblock für die PIN; schließt mit `true`, wenn sie passt bzw. mit
/// [neu] gespeichert ist. [aktion] ersetzt Prüfen bzw. Speichern.
class PinDialog extends ConsumerStatefulWidget {
  const PinDialog({
    super.key,
    required this.householdId,
    required this.neu,
    this.titel,
    this.hinweis,
    this.aktion,
    this.vergessen,
  });

  final String householdId;
  final bool neu;
  final String? titel;
  final String? hinweis;
  final Future<bool> Function(String pin)? aktion;

  /// Zeigt „PIN vergessen?“; klappt es, schließt der Dialog ohne `true`.
  final Future<void> Function()? vergessen;

  @override
  ConsumerState<PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends ConsumerState<PinDialog> {
  static const _laenge = 4;

  String _pin = '';
  String? _fehler;
  bool _laeuft = false;

  Future<void> _absenden() async {
    final falsch = context.l10n.pinFalsch;
    final l10n = context.l10n;
    final zuFrueh = l10n.pinCodeZuFrueh;
    setState(() {
      _laeuft = true;
      _fehler = null;
    });
    var ok = false;
    String? fehler;
    try {
      final repository = ref.read(pinRepositoryProvider);
      if (widget.aktion case final aktion?) {
        ok = await aktion(_pin);
        if (!ok) fehler = falsch;
      } else if (widget.neu) {
        await repository.setzen(widget.householdId, _pin);
        ok = true;
      } else {
        // null (Haushalt ohne PIN) bleibt gesperrt: Sonst entsperrt ein Kind,
        // indem es in den Einstellungen den Haushalt wechselt.
        ok = await repository.pruefen(widget.householdId, _pin) ?? false;
        if (!ok) fehler = falsch;
      }
    } on AppException catch (e) {
      fehler = e is RateLimitException ? zuFrueh : e.text(l10n);
    }
    // Während des Aufrufs abgebrochen: nicht die Seite darunter schließen.
    if (!mounted || !ModalRoute.of(context)!.isCurrent) return;
    if (ok) return Navigator.of(context).pop(true);
    setState(() {
      _laeuft = false;
      _fehler = fehler;
      _pin = '';
    });
  }

  Future<void> _vergessen() async {
    final l10n = context.l10n;
    final zuFrueh = l10n.pinCodeZuFrueh;
    setState(() {
      _laeuft = true;
      _fehler = null;
    });
    String? fehler;
    try {
      await widget.vergessen!();
    } on AppException catch (e) {
      fehler = e is RateLimitException ? zuFrueh : e.text(l10n);
    }
    if (!mounted || !ModalRoute.of(context)!.isCurrent) return;
    if (fehler == null) return Navigator.of(context).pop(false);
    setState(() {
      _laeuft = false;
      _fehler = fehler;
    });
  }

  Widget _ziffer(String ziffer) => FilledButton.tonal(
    onPressed: _laeuft || _pin.length == _laenge
        ? null
        : () => setState(() => _pin += ziffer),
    child: Text(ziffer),
  );

  Widget _reihe(List<Widget> tasten) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: Row(
      spacing: AppSpacing.sm,
      children: [for (final taste in tasten) Expanded(child: taste)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    // Abbrechen während `setzen` hieße: PIN gespeichert, ohne dass man es merkt.
    final speichert = widget.neu && _laeuft;
    return PopScope(
      canPop: !speichert,
      child: Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.formMaxWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded),
                    tooltip: l10n.commonCancel,
                    onPressed: speichert
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                ),
                Icon(
                  widget.neu ? Icons.lock_reset_rounded : Icons.lock_rounded,
                ),
                Text(
                  widget.titel ??
                      (widget.neu ? l10n.pinNeuTitle : l10n.pinTitle),
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  widget.hinweis ??
                      (widget.neu ? l10n.pinNeuHint : l10n.pinHint),
                ),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  container: true,
                  label: l10n.pinZiffern(_pin.length),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.md,
                    children: [
                      for (var i = 0; i < _laenge; i++)
                        Icon(
                          i < _pin.length
                              ? Icons.circle
                              : Icons.circle_outlined,
                          size: AppSpacing.lg,
                          color: theme.colorScheme.primary,
                        ),
                    ],
                  ),
                ),
                if (_fehler case final fehler?)
                  Text(
                    fehler,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                const SizedBox(height: AppSpacing.sm),
                _reihe([_ziffer('1'), _ziffer('2'), _ziffer('3')]),
                _reihe([_ziffer('4'), _ziffer('5'), _ziffer('6')]),
                _reihe([_ziffer('7'), _ziffer('8'), _ziffer('9')]),
                _reihe([
                  IconButton(
                    icon: const Icon(Icons.backspace_rounded),
                    tooltip: l10n.pinLoeschen,
                    onPressed: _laeuft || _pin.isEmpty
                        ? null
                        : () => setState(
                            () => _pin = _pin.substring(0, _pin.length - 1),
                          ),
                  ),
                  _ziffer('0'),
                  IconButton.filled(
                    icon: const Icon(Icons.check_rounded),
                    tooltip: widget.neu
                        ? l10n.pinSpeichern
                        : widget.aktion != null
                        ? l10n.pinWeiter
                        : l10n.pinEntsperren,
                    onPressed: _laeuft || _pin.length < _laenge
                        ? null
                        : _absenden,
                  ),
                ]),
                if (widget.vergessen != null)
                  TextButton(
                    onPressed: _laeuft ? null : _vergessen,
                    child: Text(l10n.pinVergessen),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
