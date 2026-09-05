# test

Spiegelt `lib/`. Jede Datei unter `lib/features` oder `lib/core` mit Logik hat hier ein Gegenstück.

Vier Arten, von billig nach teuer. Harte Funktionalität immer mit den ersten zwei:

- `unit` – reine Dart-Funktionen und Klassen mit `test()`. Beispiel: `authRedirect`, `mapException`.
- `provider` – Notifier/Provider über `ProviderContainer` mit `overrides`; Prefs über `buildTestPrefs()` aus `test_app.dart`. Repositories durch Fakes ersetzen (eigene Klasse im Test, kein Mock-Paket).
- `widget` – Screens über `buildTestApp(initialLocation:)` aus `test_app.dart`: In-Memory-Prefs, `ProviderScope`, Sprache `de`. Prüft Verhalten bei Eingabe und Klick, nicht Aussehen.
- `integration` – echte Abläufe über mehrere Screens unter `integration_test/`. Nur bei Bedarf, läuft nicht in CI.

Regeln:

- Kein Supabase, kein Netzwerk in Tests. Provider oder Screens, die `supabaseProvider` lesen, werden nicht ausgelöst.
- Widget-Tests suchen deutsche Texte (`find.text('Einstellungen')`).
- Testnamen auf Deutsch, sagen was gilt: `'leere Eingaben zeigen Validierungsfehler'`.
- Tests werden vor dem Code geschrieben (Agent `test-writer`) und während des Bauens nicht angefasst (Sperre `.claude/.tests-locked`). Nie mit `skip` stummschalten, nie löschen, um grün zu werden.
