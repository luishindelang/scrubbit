---
name: new-feature
description: Legt ein neues Feature komplett an (Ordner, Route, Screen, Provider, optional Repository, Tests, Texte). Nutzen, wenn eine neue Funktion der App gebaut werden soll, die mehr als eine einzelne Seite ist.
---

# Neues Feature anlegen

Argument: Feature-Name in snake_case, z. B. `todos`. Fehlt er, aus der Aufgabe ableiten.

## Schritte

1. **Ordner** unter `lib/features/<name>/`:
   - `presentation/` – Screens und Widgets nur für dieses Feature.
   - `application/` – Riverpod-Provider und Notifier.
   - `data/` – nur wenn das Feature ans Backend geht: Repository + Modell.
   - `domain/` – nur wenn es eigene Fachlogik ohne Flutter gibt.
   Leere Ordner nicht anlegen.

2. **Route**: Wert in `AppRoute` (`lib/app/router/routes.dart`) ergänzen, dann `GoRoute` in `lib/app/router/app_router.dart`. Screen aus `presentation/` einhängen. Pfad und Name nur dort, nie im Screen.

3. **Screen**: `ConsumerWidget`, Texte über `context.l10n`, Abstände über `AppSpacing`, keine Farben, kein Styling. Navigation mit `context.goNamed(AppRoute.x.name)`.

4. **State**: `NotifierProvider` mit `Notifier<T>` in `application/`. Für Laden/Speichern aus der UI: `AsyncValue<T>` als State, Aktionen über `AsyncValue.guard` wie in `lib/features/auth/application/login_controller.dart`.

5. **Backend** (nur wenn nötig): Skill `supabase-repository` anwenden.

6. **Texte**: Skill `add-text` für jeden sichtbaren String. Beide ARB-Dateien.

7. **Tests** unter `test/features/<name>/`, gespiegelt zu `lib/`. Widget-Test über `buildTestApp(initialLocation: AppRoute.x.path)` aus `test/test_app.dart`. Mindestens: Screen rendert, Kern-Aktion tut, was sie soll. Provider, die `supabaseProvider` lesen, im Test nicht auslösen.

8. **Abschluss**: Skill `check`, dann Skill `review`. Erst danach "fertig" melden.

## Nicht tun

- Keine neuen Dependencies ohne Rückfrage.
- Keine Verzeichnisse außerhalb von `lib/features/<name>/` anlegen, außer Router und ARB.
- Keine Demo-Inhalte aus `home_screen.dart` kopieren.
