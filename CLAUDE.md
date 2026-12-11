# CLAUDE.md

## Was das hier ist

ScrubbIt: Haushalts-App für Familie und WG auf gemeinsamem Tablet plus Handy. Aufgaben planen, abhaken, Punkte sammeln, gegen Gutscheine einlösen. Ein Board je Haushalt (Portal-Tabelle `households`), Nutzer sind die Mitglieder. Abgeleitet von `flutter-template` (Remote `template`).
Plattformen: Android, iOS, Web, Windows (braucht Visual Studio Build Tools mit C++-Desktop, siehe `flutter doctor`). Toolchain: Flutter 3.44 (stable), Dart 3.12, Lints via `flutter_lints`.
Stack: `go_router` (Navigation), `flutter_riverpod` 3 ohne Codegen (State), `shared_preferences` (Key-Value-Speicher), `supabase_flutter` (Backend: Auth, DB, Storage), `url_launcher` (Portal im In-App-Browser), `flutter_localizations` + `intl` mit `gen-l10n` (Sprachen: de, en).
Backend ist eine selbst gehostete Supabase-Instanz (Docker). Dieses Repo enthält nur den Client.

## Diese App

- Paketname: `scrubbit` · Bundle-ID: `de.mlhomeit.scrubbit` · Anzeigename: ScrubbIt · DB-Schema: `scrubbit`
- Theme: `scrubbitDesign` in `lib/core/theme/scrubbit_design.dart` (Werte 1:1 aus dem DS), `AppSpacing`/`AppRadius` aus `spacing-*`/`radius-*`
- Backend-URL lokal: `http://localhost:8000` (Android-Emulator: `http://10.0.2.2:8000`)

## Design

- Canvas „ScrubbIt“: https://claude.ai/artifact/UzPGFqBVoTR5kusvD3DG1m
- App-DS „ScrubbIt-DS“: https://claude.ai/artifact/9SbwPp4pVvmXR4665gxrQs

Der Canvas ist die Wahrheit fürs Aussehen und die Screens; das DS übersetzt in Theme und Bausteine (README „Komponenten → Code“). Vor jedem Screen beide lesen. Abläufe und Regeln: „project/v2/SPEZIFIKATION.md“ im Canvas. Welche Boards eine Route umsetzt, steht in `lib/app/router/routes.dart`.

## PlanIt-Brett

- „PlanIt · ScrubbIt“: https://claude.ai/artifact/6Tg1BZbDufUZPibYgHYZCn

Wahrheit für Abläufe und Datenmodell, nicht fürs Aussehen.

## Arbeitsweise

Skills unter `.claude/skills/` sind die Rezepte. Claude wählt sie selbst, wenn die Aufgabe passt; `/name` ist die Abkürzung für den Nutzer. Skills und Agents werden beim Sitzungsstart geladen. Fehlt ein Agent-Typ (z. B. nach Änderung an `.claude/`): `general-purpose`-Agent starten und ihm die Agent-Datei als erste Anweisung geben.

| Aufgabe | Skill |
|---|---|
| Neue Funktion der App | `new-feature` (Plan → Tests → Code → Review) |
| Bug oder kleine Korrektur | `fix-bug` (roter Test → Fix → Review) |
| Nur eine neue Seite | `new-screen` |
| Sichtbarer Text | `add-text` |
| Daten aus Supabase | `supabase-repository` |
| Vor Commit / vor "fertig" | `check`, dann `review` |
| Direkt nach "Use this template" | `rename-app` |
| Anleitungen veraltet oder zu lang | `docs-audit` |

Tests kommen vor dem Code. Bei Features und Bugs schreibt Agent `test-writer` die Tests aus dem Plan, dann baut Agent `implementer`, bis `flutter test` grün ist. Solange gebaut wird, liegt `.claude/.tests-locked` und ein Hook blockiert jeden Schreibzugriff auf `test/`. Ein Test wird nie angepasst, damit Code grün wird; ist er falsch, wird das gemeldet und der Nutzer entscheidet.

Jede Code-Änderung endet mit `check` (format, analyze, test, docs_check) und `review` (Agent `flutter-reviewer` prüft Regeln, Kommentare, Anleitungen). Dann bleibt sie uncommittet liegen: Der Nutzer sieht den Diff im Editor und startet die App selbst. Committet wird erst, wenn er es sagt. Hooks (`.claude/settings.json`): nach jedem Speichern wird formatiert und l10n generiert; vor jedem `git commit` läuft `tool/docs_check.dart` und blockiert bei Verstoß.

**Issues.** Alle Arbeit steht als Issue auf GitHub, Etappen als Milestones (`gh issue list --milestone …`). Claude pflegt sie ohne Rückfrage: Neuer Wunsch, Bug oder offener Punkt (auch aus Review oder Bericht eines Agents) wird sofort ein Issue mit Milestone und Label `enhancement` oder `bug`. Gearbeitet wird nur an einem Issue: Branch `feat/<nr>-<kurz>` bzw. `fix/<nr>-<kurz>`, Häkchen im Issue abhaken, Abweichungen vom Plan als Kommentar, PR mit `Closes #<nr>` im selben Milestone. Was nicht gebaut wird, schließt Claude mit Begründung.

**Issue-Status** regelt GitHub, keine `status:`-Labels: `gh api graphql -f query='mutation($i:ID!,$s:ID!){setIssueStatus(input:{issueId:$i,statusId:$s}){clientMutationId}}' -F i=<issue-node-id> -F s=<id>`. IDs: Backlog `IS_kgAC` · Todo `IS_kgAD` · In progress `IS_kgAE` · In review `IS_kgAI` · Done `IS_kgAF` · Not planned `IS_kgAG` · Duplicate `IS_kgAH`. Start → In progress, PR offen → In review, gemergt → Done, liegt → Backlog, verworfen → Not planned.

Ordner mit eigenen Regeln haben eine eigene `CLAUDE.md`: `lib/app`, `lib/core`, `lib/features`, `test`. Dort steht, was hinein gehört und wann man es anfasst.

**Andere Projekte.** Es gilt „Ein Chat = ein Projekt“ aus der globalen `CLAUDE.md` des Nutzers: Ein Chat ändert nur diese App, alles andere wird ein Auftrag an das Ziel-Repo. Typisch:

- DB (Tabelle, Policy, RPC, Bucket, Schema der App) → `../supabase`. Die App baut gegen den Vertrag und merged erst nach der Migration.
- Was alle Flutter-Apps brauchen → `../flutter-template`, danach je App ein Auftrag für `git merge template/main`; fehlt der App die gemeinsame Geschichte, zuerst Schritt „Template-Anschluss“ aus `rename-app`.
- Website oder Portal-Seiten zur App → das Web-Repo der App (z. B. `../postit-web`) oder `../auth`.
- Server-Werte (URL, Keys aus Coolify) → `../vserver` weiß, wo sie stehen. Keys nie ins Repo.
- Anmeldung: Anmelden nativ in der App. Haushalt und Konto nur im Portal (`Env.portalUrl`), geöffnet im In-App-Browser. Theme und Sprache bleiben lokal. Falle: Der Browser hat die App-Sitzung nicht; beim ersten Öffnen meldet man sich im Portal an.

## Anleitungen pflegen

Gilt für alle `CLAUDE.md`, `SKILL.md` und Agent-Dateien. Jede Zeile kostet in jeder Sitzung Tokens.

- **Nur was der Code nicht sagt.** Wo, wann, warum, welche Falle. Keine Dateilisten, kein "was tut Funktion X".
- **Löschen ist billig, anhängen ist teuer.** Veraltetes wird ersetzt, nie daneben ergänzt. Vor jeder neuen Zeile fragen: Welche alte wird dadurch überflüssig?
- **Anleitung ist Teil der Änderung.** Wer Code ändert, prüft die MD, die den Ort beschreibt, im selben Schritt.
- **Limits** (`tool/docs_check.dart`): Wurzel 120 Zeilen, Ziel 50–100. Ordner-MD 30. Skill 60. Agent 80. Ist ein Limit erreicht, wird gekürzt, nicht erhöht. Jeder Pfad in Backticks muss existieren.

## Befehle

```bash
flutter pub get                 # Abhängigkeiten holen
flutter run                     # App starten, ohne Backend
flutter run --dart-define=SUPABASE_URL=http://10.0.2.2:8000 --dart-define=SUPABASE_KEY=<key>   # mit Backend
flutter analyze --fatal-infos   # Lint + statische Analyse, wie in CI
flutter test                    # alle Tests
flutter test test/app/router_test.dart --plain-name "startet auf Home"   # eine Datei, optional ein Test
flutter build apk|ios|web|windows   # Release-Build
```

CI (`.github/workflows/ci.yml`) läuft bei Push auf `main` und bei PRs: `dart format --set-exit-if-changed`, `flutter analyze --fatal-infos`, `flutter test`. Vor dem Push müssen alle drei lokal grün sein.

## Struktur

Feature-first. `lib/features/<name>/{presentation,application,data,domain}/`, nur anlegen, was gebraucht wird.

- `lib/app/` – `MaterialApp.router`, Router (`AppRoute`, `routerProvider`, `authRedirect()`).
- `lib/core/` – config (`Env`), l10n (`context.l10n`), network (`supabaseProvider`, `AppException`, `guard()`), storage (`preferencesProvider`), household (`currentHouseholdProvider`), portal, theme (`AppTheme`, `AppSpacing`, `AppRadius`).
- `lib/features/auth/` – Login (nur Anmelden, siehe Backend): `AuthRepository`, `loginControllerProvider`, `LoginScreen`. Vorlage für Formular + Async-Aktion.
- `lib/features/settings/` – Theme-Modus, Sprache und eigene Designs, persistiert; Links ins Portal. Vorlage für Notifier mit Persistenz.
- `lib/features/household/` – `HouseholdGate` vor den Board-Seiten.
- `lib/features/nutzer/` – Nutzer-Seite; Mitglieder-Daten in `lib/core/nutzer/` (Darstellung in `scrubbit.members`); Einladen/Entfernen nur im Portal.
- `lib/features/aufgaben/` – Aufgabe anlegen (`showAufgabeFormular`, `wiederholt: true` startet mit Wiederholen) und bearbeiten/löschen (`showAufgabeBearbeiten`, weich über `geloescht`), zurückholen als neue Aufgabe (`showAufgabeZurueckholen`) und abhaken (`showAufgabe`, schreibt `completions`); der Start-Knopf wird im Router in den `StartScreen` gereicht.
- `lib/features/start/` – Start: Spalten Heute/Woche/Monat (`startSpalten`), Nutzer-Filter, Wischen = neu laden, Tipp auf Karte öffnet `aufgabeOeffnen` (vom Router hereingereicht); Glocke mit Zahl öffnet `showNeuigkeiten`.
- `lib/features/uebersicht/` – Wiederkehrend-Liste (Suche, Kategorie-Filter); `PunkteGrafik`, `VerlaufListe` (Eltern holen Gelöschtes zurück); Eltern-Statistik `StatistikScreen` (rechnet `statistikBerechnen` aus Rohdaten, lädt alles ohne Limit); `aufgabeOeffnen`, `neueWiederkehrend`, `zurueckholen` kommen vom Router.
- `lib/features/kalender/` – Kalender: Monatsraster mit Pillen (Handy: Farbpunkte) und Tagesliste, Filter Person/Tägliche; `?aufgabe=<id>` zeigt nur diese Aufgabe (Erledigtes markiert, Chip hebt auf); Jahresansicht mit Monatskacheln und Punkten. `aufgabeOeffnen`, `neueAufgabeAmTag` kommen vom Router.
- `lib/features/gutscheine/` – Gutscheine: Personenwahl, Tickets (`GutscheinTicket`), Verlauf je Person; `GutscheinFormularKarte` (Karte = Formular), 12 Farben `gutscheinFarben` (Daten, keine Tokens); `showGutscheinFormular` und `showGutscheinEinloesen` öffnen die Fenster, Daten in `lib/core/gutscheine/`.
- `test/` – spiegelt `lib/`. Einstieg `buildTestApp()` aus `test/test_app.dart`.

## Regeln

**Texte.** Kein sichtbarer String hartkodiert. Key in `app_de.arb` UND `app_en.arb`, dann `context.l10n.key`. Widget-Tests laufen mit Sprache `de`.

**Theme.** Das Theme stellt alle gängigen Material-Widgets ein. Screens nutzen normale Flutter-Widgets ohne Styling. Abstände nur `AppSpacing`, Radien nur `AppRadius`, Farben nur `Theme.of(context).colorScheme`. Sieht ein Widget falsch aus, wird das Theme geändert, nicht der Screen. Keine Wrapper wie `AppButton`. Eigene Widgets nur, wenn Material nichts dafür hat.

**Navigation.** Nur `context.goNamed(AppRoute.x.name)`. Pfade stehen ausschließlich in `routes.dart`.

**State.** `NotifierProvider` mit `Notifier<T>`, kein Codegen. Screens mit State sind `ConsumerWidget`: `ref.watch` zum Lesen, `ref.read(x.notifier).methode()` für Aktionen. Persistenz im Notifier über `preferencesProvider`. Async-Aktionen aus der UI: `AsyncValue<T>` + `AsyncValue.guard` wie in `login_controller.dart`; Screen zeigt loading über `ref.watch`, Fehler über `ref.listen` als SnackBar.

**Backend.** Pro Feature ein Repository unter `data/`, Client über `ref.watch(supabaseProvider)`, jeder Aufruf in `guard()`. Screens fangen nur `AppException` und zeigen `e.text(context.l10n)`. Nie `Supabase.instance` in Screens. Eigene `AuthenticationException` heißt so, weil Supabase `AuthException` belegt; bei Kollision `hide AuthException`. Keine Selbst-Registrierung, kein `signUp`: Der Server hat Signup aus (`GOTRUE_DISABLE_SIGNUP=true`), Konten entstehen nur per Einladung durch einen Admin im Auth-Portal https://auth.mlhomeit.de. Apps bieten nur Anmelden.

**Tests.** Jeder Screen und jeder Notifier hat einen Test. Kein Supabase in Tests; Repositories per `overrideWithValue` faken. Tests nie mit `skip` stummschalten oder löschen, um grün zu werden.

**Kommentare.** Code sagt selbst, WAS er tut: gute Namen, kleine Funktionen. Kommentare nur für das WARUM: Entscheidungen, Umwege, Fallen. Pro öffentlicher Klasse höchstens ein `///`-Satz. Kein `TODO` ohne Verweis, kein auskommentierter Code. Wird Code geändert, wird der Kommentar daneben mit geprüft; ein falscher Kommentar ist schlimmer als keiner.
