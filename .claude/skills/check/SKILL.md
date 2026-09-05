---
name: check
description: Führt die drei CI-Prüfungen lokal aus (format, analyze, test) und behebt Fehler. Nutzen vor jedem Commit und immer, bevor eine Code-Änderung als fertig gemeldet wird.
---

# CI-Check lokal

Genau die Befehle aus `.github/workflows/ci.yml`, in dieser Reihenfolge:

```bash
flutter gen-l10n
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
dart run tool/docs_check.dart
```

## Regeln

- Bricht `docs_check` ab: Anleitungs-Datei ist zu lang oder nennt einen Pfad, den es nicht gibt. Zeilen löschen oder ersetzen. Bei mehr als drei Funden Skill `docs-audit`.
- Bricht `dart format` ab: `dart format .` ausführen, dann weiter.
- Bricht `analyze` ab: jeden Fund beheben, auch Infos. Keine `// ignore:` ohne einen Warum-Kommentar daneben.
- Bricht ein Test ab: Ursache fixen. Test nur ändern, wenn das Verhalten absichtlich anders ist. Tests nie löschen oder mit `skip` stummschalten.
- Alle drei müssen grün sein. Erst dann ist die Aufgabe fertig. Rote Ergebnisse dem Nutzer mit Ausgabe melden, nicht verschweigen.
