---
name: docs-audit
description: Prüft alle Anleitungs-Dateien (CLAUDE.md in Wurzel und Ordnern, Skills, Agent) gegen den aktuellen Code und kürzt sie. Nutzen, wenn docs_check rot ist, nach größeren Umbauten, oder wenn der Nutzer "Docs aufräumen" sagt.
---

# Anleitungen aufräumen

Ziel: Jede Datei enthält nur, was der Code nicht selbst sagt, und nichts Veraltetes. Löschen ist billig (Git hat alles). Anhängen ist teuer (jede Zeile kostet bei jeder Sitzung Tokens).

## Schritte

1. `dart run tool/docs_check.dart` ausführen. Alle Funde zuerst beheben.
2. Jede Datei einzeln durchgehen: `CLAUDE.md`, `lib/app/CLAUDE.md`, `lib/core/CLAUDE.md`, `lib/features/CLAUDE.md`, `test/CLAUDE.md`, alle `SKILL.md`, `.claude/agents/flutter-reviewer.md`.
3. Pro Zeile eine von vier Entscheidungen:
   - **Stimmt nicht mehr** (Datei, Symbol, Verhalten weg oder anders): korrigieren oder löschen.
   - **Steht schon im Code** (Dateiliste, "was tut Funktion X", Standard-Flutter-Wissen): löschen.
   - **Steht doppelt** (auch in einer anderen MD): an einer Stelle behalten, die passendere. Ordner-MD gewinnt über Wurzel-MD.
   - **Sagt Wo, Wann, Warum oder eine Falle**: bleibt.
4. Beschreibungen der Skills (`description:`) prüfen: Sagt sie klar, WANN der Skill gilt? Sonst schärfen.
5. Nochmal `dart run tool/docs_check.dart`.
6. Dem Nutzer melden: pro Datei Zeilen vorher/nachher, und was gelöscht wurde in je einem Satz. Nichts "zur Sicherheit" behalten.

## Nicht tun

- Keine neuen Abschnitte anlegen. Wenn etwas fehlt, ersetzt es etwas Schwächeres.
- Keine Beispiele verlängern. Ein Beispiel pro Muster reicht.
