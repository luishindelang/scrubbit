---
name: rename-app
description: Benennt die aus dem Template abgeleitete App um (Paketname, Bundle-ID, Anzeigename, Seed-Farbe). Nutzen direkt nach "Use this template", wenn das Projekt noch flutter_template / com.example heißt.
---

# App umbenennen

Argumente vom Nutzer holen, wenn nicht genannt:
- Dart-Paketname (snake_case), z. B. `meine_app`
- Bundle-ID (reverse domain), z. B. `de.beispiel.meineapp`
- Anzeigename, z. B. `Meine App`
- optional Seed-Farbe als Hex
- optional Links: Canvas „<App>“, Design System „<App>-DS“, PlanIt-Brett „PlanIt · <App>“. Nicht genannt: per `Artifact list` (scope `all`) suchen; fehlt eins, den Abschnitt weglassen und es am Ende melden.

## Schritte

1. **Paketname** `flutter_template` → neu:
   - `pubspec.yaml` (`name:`)
   - alle `package:flutter_template/` Imports in `lib/` und `test/` (`grep -rl "package:flutter_template" lib test`)
   - `web/index.html`, `web/manifest.json` (Titel/Name)

2. **Bundle-ID** `com.example.flutter_template` → neu:
   - `android/app/build.gradle.kts` (`namespace`, `applicationId`)
   - `android/app/src/main/kotlin/<alte/bundle/id>/MainActivity.kt` (im Template com.example.flutter_template): Package-Zeile ändern UND Datei in den neuen Ordnerpfad verschieben (`android/app/src/main/kotlin/<de/beispiel/meineapp>/`), alten Ordner löschen.
   - `ios/Runner.xcodeproj/project.pbxproj` (`PRODUCT_BUNDLE_IDENTIFIER`, alle Vorkommen inkl. RunnerTests)
   - `windows/CMakeLists.txt` (`project(...)`, `BINARY_NAME`), `windows/runner/Runner.rc` (`CompanyName`, `FileDescription`, `InternalName`, `OriginalFilename`, `ProductName`, `LegalCopyright`)

3. **Anzeigename**:
   - `android/app/src/main/AndroidManifest.xml` (`android:label`)
   - `ios/Runner/Info.plist` (`CFBundleDisplayName`, `CFBundleName`)
   - `windows/runner/main.cpp` (`window.Create(L"..."`, Fenstertitel)
   - `lib/l10n/app_de.arb` und `app_en.arb` (`appTitle`)
   - `web/manifest.json` (`name`, `short_name`), `web/index.html` (`<title>`)

4. **Seed-Farbe** (optional): `AppTheme.seedColor` in `lib/core/theme/app_theme.dart`.

5. **Aufräumen**: `README.md` Titel und Badge-URL auf das neue Repo. In `CLAUDE.md` den Block "Diese App" ausfüllen und die Zeile über das Umbenennen entfernen. Darunter zwei Abschnitte, je eine Zeile pro Link:
   - `## Design`: Canvas- und DS-URL. „Der Canvas ist die Wahrheit fürs Aussehen und die Screens; das DS übersetzt in Theme und Bausteine (README „Komponenten → Code“). Vor jedem Screen beide lesen.“
   - `## PlanIt-Brett`: URL. „Wahrheit für Abläufe und Datenmodell, nicht fürs Aussehen.“

6. **Template-Anschluss**: „Use this template“ kopiert nur Dateien, ohne Geschichte; `git merge template/main` bricht dann mit „unrelated histories“ ab. Einmalig, bevor eigene Commits folgen: `git remote add template https://github.com/luishindelang/flutter-template.git`, `git fetch template`, `git merge -s ours --allow-unrelated-histories template/main`. `-s ours` ändert keine Datei, merkt sich nur den Stand; spätere Merges bringen dann genau die neuen Template-Commits.

7. **GitHub vorbereiten**: Labels `blockiert` und `design` anlegen (`gh label create`). Gibt es einen Plan der App (Canvas, PlanIt-Brett, Übergabe-Doc): je Etappe ein Milestone (`gh api repos/{owner}/{repo}/milestones -f title=…`) und die ersten Issues daraus, Label `enhancement`, Aufgaben als Häkchen. Kein Plan: nur die Labels, dem Nutzer melden.

8. `flutter clean && flutter pub get`, dann Skill `check`. Danach `git grep -n "flutter_template\|com.example"` muss leer sein (außer `build/`).
