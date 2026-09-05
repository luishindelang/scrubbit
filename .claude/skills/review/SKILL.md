---
name: review
description: Lässt den Agent flutter-reviewer über die geänderten Dateien laufen und behebt die Funde. Nutzen nach jeder Code-Änderung, bevor die Arbeit als fertig gemeldet wird. Auch für Kommentar-Prüfung.
---

# Review der Änderungen

1. Agent `flutter-reviewer` starten (Agent-Tool, `subagent_type: flutter-reviewer`). Ihm die geänderten Dateien nennen, wenn bekannt. Sonst prüft er `git diff`.
2. Funde durchgehen, von oben nach unten:
   - Regelverstöße (Texte, Theme, State, Backend, Struktur, Tests): beheben.
   - Kommentare: Was-Kommentare löschen, falsche Kommentare korrigieren oder löschen, fehlende Warum-Kommentare nur ergänzen, wenn wirklich etwas nicht offensichtlich ist.
   - Kleinkram: beheben, wenn es weniger als eine Minute kostet.
3. Wenn ein Fund falsch ist: nicht ändern, dem Nutzer in einem Satz sagen, warum.
4. Danach Skill `check`.
5. Dem Nutzer kurz melden: was gefunden, was geändert, was bewusst gelassen.
