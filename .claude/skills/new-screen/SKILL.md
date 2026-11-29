---
name: new-screen
description: Legt eine einzelne neue Seite mit Route und Test an. Nutzen, wenn eine neue Page/Screen/Ansicht gebraucht wird, das Feature aber schon existiert oder die Seite allein steht.
---

# Neue Seite anlegen

Argument: Seitenname, z. B. `profile`. Feature-Ordner aus dem Kontext wählen. Gibt es keinen passenden, Skill `new-feature` nehmen.

## Schritte

1. `AppRoute` in `lib/app/router/routes.dart` erweitern: `profile('/profile')`. Unterseiten als verschachtelte `GoRoute` mit relativem Pfad (siehe `settings` unter `home`).
2. `GoRoute` in `lib/app/router/app_router.dart` ergänzen. `name: AppRoute.profile.name`, `path: AppRoute.profile.path`. Hat die App eine NavBar-Shell (`StatefulShellRoute`), braucht jede Unterseite außerhalb der Tabs, auch verschachtelte, `parentNavigatorKey: rootKey`; sonst liegt sie unsichtbar unter der Shell.
3. Screen unter `lib/features/<feature>/presentation/<name>_screen.dart`:
   - `ConsumerWidget`, wenn State gelesen wird, sonst `StatelessWidget`.
   - `Scaffold` mit `AppBar(title: Text(context.l10n.<name>Title))`.
   - Body mit `Padding(EdgeInsets.all(AppSpacing.md))`.
   - Kein Styling, keine losen Zahlen, keine Farben.
4. Texte über Skill `add-text`.
5. Test `test/features/<feature>/<name>_screen_test.dart`: `buildTestApp(initialLocation: AppRoute.<name>.path)`, `pumpAndSettle`, Titel gefunden.
6. Ein Router-Test in `test/app/router_test.dart`, wenn die Seite über einen Button erreichbar ist: Tap, dann Titel gefunden.
7. Skill `check`, dann Skill `review`.
