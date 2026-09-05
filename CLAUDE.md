# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Was das hier ist

Ein Flutter-App-Template (GitHub Template Repository). Neue Apps entstehen aus diesem Repo per "Use this template".
Projektname im Code: `flutter_template` (in `pubspec.yaml`, Android/iOS-Bundle-IDs unter `com.example.flutter_template`).
Beim Ableiten einer neuen App müssen Name und Bundle-ID umbenannt werden.

Plattformen: Android, iOS, Web. Toolchain: Flutter 3.44 (stable), Dart 3.12, Lints via `flutter_lints` (`analysis_options.yaml`).
Stack: `go_router` (Navigation), `flutter_riverpod` 3 ohne Codegen (State), `shared_preferences` (Key-Value-Speicher), `supabase_flutter` (Backend: Auth, DB, Storage), `flutter_localizations` + `intl` mit `gen-l10n` (Sprachen: de, en).
Backend ist eine selbst gehostete Supabase-Instanz (Docker, separates Projekt). Dieses Repo enthält nur den Client.

## Befehle

```bash
flutter pub get                 # Abhängigkeiten holen
flutter gen-l10n                # Übersetzungen generieren (nach Änderung an lib/l10n/*.arb)
flutter run                     # App starten, ohne Backend
flutter run --dart-define=SUPABASE_URL=http://10.0.2.2:8000 --dart-define=SUPABASE_KEY=<key>   # mit Backend
flutter analyze                 # Lint + statische Analyse
flutter test                    # alle Tests
flutter test test/app/router_test.dart      # eine Testdatei
flutter test --plain-name "startet auf Home"         # einen Test nach Name
dart format .                   # Formatieren
flutter build apk|ios|web       # Release-Build
```

CI (`.github/workflows/ci.yml`) läuft bei Push auf `main` und bei PRs: `dart format --set-exit-if-changed`, `flutter analyze --fatal-infos`, `flutter test`. Vor dem Push müssen alle drei lokal grün sein.

## Struktur

Feature-first. Jedes Feature hat seinen eigenen Ordner unter `lib/features/<name>/` mit Unterordnern nach Schicht (`presentation/`, später `data/`, `domain/`).

- `lib/main.dart` – nur `runApp(App())`.
- `lib/app/app.dart` – `MaterialApp.router`, Theme, Router-Anbindung.
- `lib/app/router/routes.dart` – Enum `AppRoute` mit Pfad + Name aller Routen. Einzige Quelle für Pfade.
- `lib/app/router/app_router.dart` – `routerProvider` (GoRouter als Riverpod-Provider). `redirect` über die reine Funktion `authRedirect()`: mit Backend und ohne Login geht alles nach `/login`, eingeloggt auf `/login` geht nach `/`. Ohne Backend (`Env.hasSupabase == false`) nie umleiten. Login-Status kommt als `ValueNotifier` in `refreshListenable`, damit der Router nicht neu gebaut wird. `initialLocationProvider` für Tests. `errorBuilder` zeigt `NotFoundScreen`.
- `lib/l10n/app_de.arb` (Vorlage), `app_en.arb` – alle UI-Texte. Generiert nach `lib/l10n/generated/` (gitignored, entsteht bei `flutter pub get`/`gen-l10n`). Config in `l10n.yaml`.
- `lib/core/l10n/l10n.dart` – Extension `context.l10n` und Re-Export von `AppLocalizations`.
- `lib/features/settings/application/locale_provider.dart` – `localeProvider` (`Locale?`, null = Systemsprache), persistiert.
- `lib/core/theme/` – `AppTheme.light`/`.dark` aus einer Seed-Farbe (`AppTheme.seedColor`), optional `AppTheme.fontFamily`, Abstände `AppSpacing`, Radien `AppRadius`, Kontrollhöhe `AppTheme.controlHeight`. Barrel-Import: `core/theme/theme.dart`. Neue App: nur `seedColor` ändern. Das Theme stellt alle gängigen Material-Widgets ein (Buttons, Inputs, Card, Dialog, BottomSheet, SnackBar, Chips, ListTile, NavigationBar/Rail, TabBar, Drawer, Progress, Badge, Menüs, Seitenübergänge). Screens nutzen die normalen Flutter-Widgets ohne eigenes Styling. Keine Wrapper-Widgets wie `AppButton`; eigene Widgets nur, wenn Material nichts dafür hat. Soll ein Widget anders aussehen, wird das Theme geändert, nicht der Screen. `home_screen.dart` ist eine Demo-Seite, die die Widgets zeigt.
- `lib/core/` – sonst feature-übergreifende Widgets und Utils.
- `lib/core/config/env.dart` – `Env.supabaseUrl`/`Env.supabaseKey` aus `--dart-define`. Fehlen sie, startet die App ohne Backend (`Env.hasSupabase == false`, `Supabase.initialize` wird übersprungen).
- `lib/core/network/` – `supabaseProvider` (der `SupabaseClient`), `AppException` (sealed: Network/Authentication/NotFound/Permission/Server/Unknown), `mapException`, `guard()`. Barrel: `core/network/network.dart`.
- `lib/features/auth/application/auth_provider.dart` – `authStateProvider`, `currentUserProvider`, `isLoggedInProvider`, `AuthRepository` (signIn/signUp/signOut).
- `lib/features/auth/application/login_controller.dart` – `loginControllerProvider` (`AsyncValue<void>`, autoDispose): loading/error für das Formular über `AsyncValue.guard`.
- `lib/features/auth/presentation/login_screen.dart` – E-Mail/Passwort-Form, zeigt `AppException.message` als SnackBar. Nach Erfolg leitet der Router von selbst weiter.
- `lib/core/storage/preferences_provider.dart` – `preferencesProvider` liefert `SharedPreferencesWithCache`. Wird in `main.dart` per `overrideWithValue` gesetzt, in Tests über `test/test_app.dart`.
- `lib/features/<name>/presentation/` – Screens und Widgets des Features.
- `lib/features/<name>/application/` – Riverpod-Provider/Notifier des Features (Beispiel: `themeModeProvider`).
- `test/` – spiegelt `lib/`. Widget-Tests starten die App über `buildTestApp(initialLocation: ...)` aus `test/test_app.dart` (In-Memory-Prefs, ProviderScope, Systemsprache de). Kein Supabase in Tests: Screens und Provider, die `supabaseProvider` lesen, werden dort nicht ausgelöst.

Neue Seite: 1) Wert in `AppRoute` ergänzen, 2) `GoRoute` in `app_router.dart`, 3) Screen unter `features/`. Navigieren immer mit `context.goNamed(AppRoute.x.name)`, nie mit hartkodierten Strings.

State: Provider als `NotifierProvider` mit `Notifier<T>` (Riverpod 3), kein Codegen. Screens mit State sind `ConsumerWidget`. Lesen mit `ref.watch`, Aktionen über `ref.read(x.notifier).methode()`. Persistenz im Notifier selbst über `preferencesProvider`.

Texte: Kein sichtbarer String hartkodiert. Neuer Text: Key in `app_de.arb` UND `app_en.arb` eintragen, `flutter gen-l10n`, dann `context.l10n.key`. Platzhalter über `@key.placeholders`. Neue Sprache: `app_xx.arb` anlegen, Segment in `settings_screen.dart` ergänzen. Widget-Tests laufen mit Systemsprache `de` (siehe `test/test_app.dart`).

Async-Aktionen aus der UI (Login, Speichern, Laden): Notifier mit `AsyncValue<T>` als State und `AsyncValue.guard` wie in `login_controller.dart`. Screen: `ref.watch` für loading, `ref.listen` für Fehler-SnackBar.

Backend-Zugriff: Pro Feature ein Repository unter `features/<name>/data/`, das den Client über `ref.watch(supabaseProvider)` bekommt und jeden Aufruf in `guard(() => ...)` wickelt. Screens fangen nur `AppException` und zeigen `e.message`. Nie `Supabase.instance` direkt in Screens. Eigene `AuthenticationException` heißt so, weil Supabase `AuthException` schon belegt; bei Import-Kollision `hide AuthException` auf dem Supabase-Import.

Layout: Abstände nur über `AppSpacing`, Radien über `AppRadius`, Farben nur über `Theme.of(context).colorScheme`. Keine losen Zahlen oder `Colors.x` in Screens.

## Hinweise für Änderungen am Template

- Das Template soll generisch bleiben. Keine app-spezifische Logik, keine echten API-Keys, keine Firebase-Configs einchecken.
- `publish_to: 'none'` in `pubspec.yaml` bleibt.
