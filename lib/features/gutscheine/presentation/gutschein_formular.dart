import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';

import '../../../core/gutscheine/gutschein.dart';
import '../../../core/gutscheine/gutscheine_provider.dart';
import '../../../core/modus/modus_provider.dart';
import '../../../core/network/network.dart';
import '../../../core/widgets/app_flaeche.dart';
import 'gutschein_formular_karte.dart';

/// Gutschein anlegen ([gutschein] null) oder bearbeiten und löschen; im
/// Kinder-Modus öffnet sich nichts.
Future<void> showGutscheinFormular(
  BuildContext context, {
  Gutschein? gutschein,
}) {
  if (ProviderScope.containerOf(context).read(modusProvider) == Modus.kind) {
    return Future.value();
  }
  return zeigeFlaeche<void>(context, _GutscheinFormular(gutschein));
}

class _GutscheinFormular extends ConsumerStatefulWidget {
  const _GutscheinFormular(this.gutschein);

  final Gutschein? gutschein;

  @override
  ConsumerState<_GutscheinFormular> createState() => _GutscheinFormularState();
}

class _GutscheinFormularState extends ConsumerState<_GutscheinFormular> {
  bool _laeuft = false;

  Future<void> _schreibe(
    Future<void> Function(GutscheineNotifier notifier) aktion,
  ) async {
    if (_laeuft) return;
    _laeuft = true;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    try {
      await aktion(ref.read(gutscheineProvider.notifier));
      navigator.pop();
    } on AppException catch (e) {
      _laeuft = false;
      messenger.showSnackBar(SnackBar(content: Text(e.text(l10n))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final alt = widget.gutschein;
    return GutscheinFormularKarte(
      gutschein: alt,
      onSpeichern: (emoji, titel, kosten, farbe) => _schreibe(
        (n) => alt == null
            ? n.anlegen(
                emoji: emoji,
                titel: titel,
                kosten: kosten,
                farbe: farbe,
              )
            : n.aendern(
                alt.copyWith(
                  emoji: emoji,
                  titel: titel,
                  kosten: kosten,
                  farbe: farbe,
                ),
              ),
      ),
      onLoeschen: alt == null
          ? null
          : () => _schreibe((n) => n.loeschen(alt.id)),
    );
  }
}
