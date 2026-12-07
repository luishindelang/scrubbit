---
name: fix-bug
description: Ablauf für Fehler und kleine Korrekturen. Erst ein Test, der den Bug zeigt (rot), dann der Fix bis grün, Tests bleiben unverändert. Nutzen, wenn der Nutzer einen Bug, ein falsches Verhalten oder eine kleine Änderung meldet.
---

# Bug fixen: erst rot, dann grün

Ein Fix ohne Test kommt wieder. Darum immer in dieser Reihenfolge.

## 1. Verstehen

Issue lesen oder als `bug` anlegen (siehe `CLAUDE.md` „Issues“), Branch `fix/<nr>-<kurz>` von `main`. Bug in einem Satz beschreiben: Was passiert, was sollte passieren, wo im Code. Bei Unklarheit dem Nutzer eine Frage stellen, nicht raten. Kein Plan-Modus nötig, außer der Fix berührt mehr als ein Feature.

## 2. Test, der den Bug zeigt

Agent `test-writer` starten mit der Bug-Beschreibung und der betroffenen Datei. Er schreibt genau einen Test (oder wenige), der das erwartete Verhalten prüft. `flutter test` ausführen: Der neue Test muss rot sein. Ist er grün, ist der Bug nicht getroffen. Zurück zu 1.

## 3. Fix bis grün

```bash
touch .claude/.tests-locked
```

Agent `implementer` starten mit Bug-Beschreibung und Testname. Kleinster Fix, der den Test grün macht, ohne andere Tests rot zu machen.

```bash
rm .claude/.tests-locked
```

## 4. Abschluss

Skill `check`, dann Skill `review`. Ursache und Fix als Kommentar ins Issue. Nicht committen. Dem Nutzer melden: Ursache in einem Satz, Fix in einem Satz, Testname. Commit erst auf sein Wort.
