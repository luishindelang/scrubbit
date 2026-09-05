# test

Spiegelt `lib/`. Jede Datei unter `lib/features` oder `lib/core` mit Logik hat hier ein Gegenstück.

- `test_app.dart` – `buildTestApp(initialLocation:)`. Startpunkt für jeden Widget-Test: In-Memory-Prefs, `ProviderScope`, Sprache `de`. Nicht kopieren, immer nutzen.
- Widget-Tests suchen deutsche Texte (`find.text('Einstellungen')`).
- Kein Supabase in Tests. Provider oder Screens, die `supabaseProvider` lesen, werden im Test nicht ausgelöst. Repositories werden über `overrideWithValue` durch Fakes ersetzt.
- Reine Funktionen (z. B. `authRedirect`, `mapException`) mit `test()`, Screens mit `testWidgets()`.
- Testnamen auf Deutsch, sagen, was gilt: `'leere Eingaben zeigen Validierungsfehler'`.
- Tests nie mit `skip` stummschalten und nie löschen, um grün zu werden.
