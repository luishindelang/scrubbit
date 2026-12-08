---
name: add-text
description: Fügt einen neuen UI-Text in beiden Sprachen (de, en) hinzu und generiert die Lokalisierung. Nutzen, sobald irgendwo ein sichtbarer String gebraucht wird (Label, Titel, Fehlermeldung, Button-Text).
---

# Text hinzufügen

Kein sichtbarer String wird hartkodiert. Jeder Text bekommt einen Key.

## Schritte

1. Key wählen: camelCase, Bereich zuerst, dann Bedeutung. Beispiele: `loginTitle`, `emailLabel`, `todoEmptyState`, `saveButton`.
2. Key in `lib/l10n/app_de.arb` (Vorlage) eintragen, in den passenden Block. Deutsch ist die Quelle.
3. Denselben Key in `lib/l10n/app_en.arb` eintragen. Nie nur eine Datei.
4. Platzhalter:
   ```json
   "greeting": "Hallo {name}",
   "@greeting": { "placeholders": { "name": { "type": "String" } } }
   ```
   Für Zahlen `"type": "int"`, Plural über ICU: `"{count, plural, =0{keine} =1{eine} other{{count}}}"`.
5. `flutter gen-l10n` ausführen (der Hook macht das nach dem Speichern auch, aber sicher ist sicher).
6. Im Code: `context.l10n.key` bzw. `context.l10n.greeting('Max')`.

## Prüfen

- `flutter analyze` findet fehlende Keys nicht. Also: beide Dateien nochmal ansehen.
- Widget-Tests laufen mit Sprache `de`. Im Test also den deutschen Text suchen.
