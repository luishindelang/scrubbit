---
name: new-feature
description: Ablauf für jede neue Funktion der App, von der Idee bis zum grünen Test. Plan mit Test-Tabelle, dann Tests durch test-writer, dann Code durch implementer bis alles grün ist, dann Review. Nutzen, sobald der Nutzer ein Feature, eine Erweiterung oder mehr als eine Seite will.
---

# Neues Feature: Plan → Tests → Code → Review

Kein Schritt wird übersprungen. Der Nutzer will sich auf das Ergebnis verlassen können, ohne alles selbst zu prüfen.

## 1. Plan (Plan-Modus)

Issue des Features lesen (`gh issue view <nr>`); gibt es keins, anlegen (siehe `CLAUDE.md` „Issues“). Branch `feat/<nr>-<kurz>` von `main`. In den Plan-Modus wechseln. Zuerst lesen, was `CLAUDE.md` unter „Design“ und „PlanIt-Brett“ verlinkt (fehlt ein Abschnitt, das im Plan sagen):
- Canvas per `Artifact read` (Datei canvas.json): die Boards, die das Feature betrifft, samt Notizen.
- DS per `Artifact read` (tokens.json, README „Komponenten → Code“, die Komponenten-READMEs dazu): welches Material-Widget je Teil.
- Brett per Skill `planit-lesen`: Ablauf und Datenmodell des Features.

Der Plan enthält genau diese Abschnitte:

- **Ziel** in zwei Sätzen. Was kann der Nutzer danach, was er vorher nicht konnte.
- **Design**: welche Canvas-Boards welche Screens werden, welches Material-Widget je DS-Komponente. Umsetzung laut DS; nichts nachbauen, was das Theme kann (fehlt etwas, Theme in `lib/core/theme/` ändern). Abweichungen vom Canvas oder Brett nennen und begründen.
- **Struktur**: Feature-Ordner `lib/features/<name>/` mit den Schichten, die gebraucht werden (`presentation`, `application`, `data`, `domain`). Route in `AppRoute`. Neue l10n-Keys. Braucht es eine Tabelle: Vertrag nach Brett (Tabelle, Spalten, RPCs) als Auftrag an `../supabase`, hier dann Skill `supabase-repository`.
- **Öffentliche Namen**: jede Klasse, jeder Provider, jede Methode, die entsteht. Die Tests werden gegen diese Namen geschrieben.
- **Test-Tabelle** (Pflicht). Pro Zeile: Testname | Art | was bewiesen wird.
  - `unit`: reine Dart-Logik (domain, Mapping, Validierung, Redirects).
  - `provider`: Notifier/Provider mit `ProviderContainer` und gefaktem Repository.
  - `widget`: Screen über `buildTestApp`, Verhalten bei Eingabe und Klick.
  - `integration` (nur bei Bedarf): echter Ablauf über mehrere Screens unter `integration_test/`, läuft nicht in CI.
  Jede harte Funktionalität hat mindestens einen `unit`- oder `provider`-Test. UI-Tests nur für Verhalten, nicht für Aussehen.
- **Nicht im Scope**: was bewusst weggelassen wird.

Plan dem Nutzer vorlegen. Erst nach Freigabe weiter.

## 2. Tests zuerst

Agent `test-writer` starten. Ihm Test-Tabelle und öffentliche Namen geben. Ergebnis prüfen: Jede Zeile der Tabelle hat einen Test. Fehlt einer, nachfordern.

## 3. Bauen bis grün

```bash
touch .claude/.tests-locked
```

Agent `implementer` starten mit Plan und Testliste. Er baut, bis `flutter test` grün ist, und darf Tests nicht ändern (Hook blockiert).

Meldet er einen Test als falsch: selbst prüfen. Ist der Test wirklich falsch, Sperre lösen, Test korrigieren, dem Nutzer sagen warum, Sperre wieder setzen, `implementer` erneut. Ist der Test richtig, `implementer` mit Erklärung erneut starten.

```bash
rm .claude/.tests-locked
```

Sperre immer lösen, auch bei Abbruch.

## 4. Review und Abschluss

Skill `check`, dann Skill `review`. Im Issue erledigte Häkchen setzen, Abweichungen vom Plan als Kommentar; offene Punkte aus Bericht und Review werden neue Issues. Nicht committen. Dem Nutzer melden: Ziel erreicht ja/nein, Tests grün ja/nein, was aus dem Plan abweicht, und den `flutter run`-Befehl für seine Plattform. Er prüft Diff und App. Commit erst auf sein Wort.
