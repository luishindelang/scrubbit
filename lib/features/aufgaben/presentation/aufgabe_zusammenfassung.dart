import 'package:flutter/material.dart';

import '../../../core/aufgaben/aufgabe.dart';
import '../../../core/aufgaben/rhythmus_text.dart';
import '../../../core/aufgaben/wann_satz.dart';
import '../../../core/kategorien/kategorie.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/nutzer/member.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/aufgaben_karte.dart';
import '../../../core/widgets/bild_knopf.dart';

/// Vorschau der Aufgabe vor dem Speichern.
class AufgabeZusammenfassung extends StatelessWidget {
  const AufgabeZusammenfassung({
    super.key,
    required this.aufgabe,
    required this.kategorie,
    required this.mitglieder,
    required this.fehler,
    required this.onZurueck,
    required this.onSpeichern,
  });

  final Aufgabe aufgabe;
  final Kategorie? kategorie;

  /// Die gewählten Personen; leer heißt Alle.
  final List<Member> mitglieder;
  final String? fehler;
  final VoidCallback onZurueck;
  final VoidCallback? onSpeichern;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final notiz = aufgabe.notiz;
    final beide = mitglieder.isEmpty || mitglieder.length >= 2;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        // Nach dem Speichern schließt pop die Seite; dann nicht zurück.
        if (!didPop) onZurueck();
      },
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            // Ohne Puls des Wichtig-Zeichens, wie im Formular.
            TickerMode(
              enabled: false,
              child: AufgabenKarte(
                titel: aufgabe.titel,
                emoji: aufgabe.emoji,
                wichtig: aufgabe.wichtig,
                notiz: notiz != null,
                nutzer: [
                  for (final m in mitglieder)
                    (
                      name: m.name,
                      farbe:
                          parseHexColor(m.farbe) ?? theme.colorScheme.primary,
                    ),
                ],
              ),
            ),
            Text(
              wannSatz(l10n, aufgabe, locale),
              style: theme.textTheme.titleLarge,
            ),
            Wrap(
              spacing: AppSpacing.md,
              children: [
                Text(rhythmusText(l10n, aufgabe, locale)),
                if (kategorie case final k?) Text('${k.emoji} ${k.name}'),
              ],
            ),
            if (notiz != null) Text(notiz),
            Row(
              spacing: AppSpacing.md,
              children: [
                Text(l10n.aufgabePunkte(aufgabe.punkte)),
                Expanded(
                  child: Text(
                    mitglieder.isEmpty
                        ? l10n.aufgabeAlle
                        : mitglieder.map((m) => m.name).join(', '),
                  ),
                ),
              ],
            ),
            if (beide)
              Text(
                aufgabe.werModus == WerModus.alle
                    ? l10n.aufgabeUndAlle
                    : l10n.aufgabeOderEiner,
              ),
            if (fehler != null)
              Text(fehler!, style: TextStyle(color: theme.colorScheme.error)),
            Row(
              children: [
                SizedBox(
                  width: 140,
                  child: TextButton(
                    onPressed: onZurueck,
                    child: Text(l10n.aufgabeZurueck),
                  ),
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
        ),
      ),
    );
  }
}
