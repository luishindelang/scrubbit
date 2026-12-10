import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/gutscheine/gutschein.dart';
import '../../../core/gutscheine/gutscheine_provider.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/network.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/punkte/punkte_provider.dart';
import '../../../core/theme/theme.dart';
import 'gutschein_einloesen_ansicht.dart';

/// Einlöse-Dialog für [person].
Future<void> showGutscheinEinloesen(
  BuildContext context,
  Gutschein gutschein,
  Member person,
) => showDialog<void>(
  context: context,
  builder: (_) => _Einloesen(gutschein: gutschein, person: person),
);

class _Einloesen extends ConsumerStatefulWidget {
  const _Einloesen({required this.gutschein, required this.person});

  final Gutschein gutschein;
  final Member person;

  @override
  ConsumerState<_Einloesen> createState() => _EinloesenState();
}

class _EinloesenState extends ConsumerState<_Einloesen> {
  bool _laeuft = false;

  Future<void> _einloesen() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _laeuft = true);
    try {
      await ref
          .read(einloesungenProvider.notifier)
          .einloesen(widget.gutschein, widget.person);
      navigator.pop();
    } on AppException catch (e) {
      // Sonst zeigte der Dialog den technischen Schlüssel.
      final text = e.message == 'zu_wenig_punkte'
          ? l10n.gutscheinZuWenig
          : e.message;
      messenger.showSnackBar(SnackBar(content: Text(text)));
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.gutschein;
    // Hält den autoDispose-Provider am Leben, bis das Einlösen durch ist.
    ref.watch(einloesungenProvider);
    final guthaben =
        ref.watch(punktestandProvider).value?[widget.person.userId] ?? 0;
    return Dialog(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: GutscheinEinloesenAnsicht(
            titel: g.titel,
            emoji: g.emoji,
            farbe:
                parseHexColor(g.farbe) ??
                Theme.of(context).colorScheme.primaryContainer,
            preis: g.kosten,
            person: widget.person,
            guthaben: guthaben,
            laeuft: _laeuft,
            onEinloesen: _einloesen,
            onAbbrechen: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }
}
