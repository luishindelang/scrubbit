import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/network.dart';
import '../../../core/theme/app_spacing.dart';
import '../data/pin_aendern_repository.dart';
import '../domain/mail_maske.dart';

/// Fragt den Code aus der Mail ab; schließt mit `true`, wenn er stimmt.
class PinCodeDialog extends ConsumerStatefulWidget {
  const PinCodeDialog({super.key});

  @override
  ConsumerState<PinCodeDialog> createState() => _PinCodeDialogState();
}

class _PinCodeDialogState extends ConsumerState<PinCodeDialog> {
  static const _laenge = 6;

  String _code = '';
  String? _fehler;
  bool _laeuft = false;

  /// [aktion] liefert die Fehlermeldung oder `null`.
  Future<void> _ausfuehren(Future<String?> Function() aktion) async {
    setState(() {
      _laeuft = true;
      _fehler = null;
    });
    final l10n = context.l10n;
    final zuFrueh = l10n.pinCodeZuFrueh;
    String? fehler;
    try {
      fehler = await aktion();
    } on AppException catch (e) {
      fehler = e is RateLimitException ? zuFrueh : e.text(l10n);
    }
    if (!mounted) return;
    setState(() {
      _laeuft = false;
      _fehler = fehler;
    });
  }

  Future<void> _pruefen() => _ausfuehren(() async {
    final falsch = context.l10n.pinCodeFalsch;
    final ok = await ref.read(pinAendernRepositoryProvider).pruefeCode(_code);
    if (!ok) return falsch;
    // Während des Aufrufs abgebrochen: nicht die Seite darunter schließen.
    if (mounted && ModalRoute.of(context)!.isCurrent) {
      Navigator.of(context).pop(true);
    }
    return null;
  });

  Future<void> _neuSenden() => _ausfuehren(() async {
    await ref.read(pinAendernRepositoryProvider).sendeCode();
    return null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final email = ref.watch(pinAendernRepositoryProvider).email;
    return Dialog(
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
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const Icon(Icons.mail_rounded),
              Text(l10n.pinCodeTitle, style: theme.textTheme.titleLarge),
              Text(l10n.pinCodeHint(maskiereMail(email))),
              const SizedBox(height: AppSpacing.md),
              TextField(
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: _laenge,
                textAlign: TextAlign.center,
                onChanged: (code) => setState(() => _code = code),
                onSubmitted: (_) {
                  if (!_laeuft && _code.length == _laenge) _pruefen();
                },
              ),
              if (_fehler case final fehler?)
                Text(fehler, style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _laeuft ? null : _neuSenden,
                    child: Text(l10n.pinCodeNeuSenden),
                  ),
                  IconButton.filled(
                    icon: const Icon(Icons.check_rounded),
                    tooltip: l10n.pinWeiter,
                    onPressed: _laeuft || _code.length < _laenge
                        ? null
                        : _pruefen,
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
