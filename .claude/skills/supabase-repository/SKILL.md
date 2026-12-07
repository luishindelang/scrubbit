---
name: supabase-repository
description: Baut die Backend-Anbindung für ein Feature (Modell, Repository mit guard(), Provider) gegen eine Supabase-Tabelle. Nutzen, wenn Daten aus der Datenbank gelesen, geschrieben oder gestreamt werden sollen.
---

# Supabase-Repository anlegen

Argumente: Feature-Name und Tabellenname, z. B. `todos` / `todos`.

## Schritte

1. **Modell** `lib/features/<name>/data/<name>_model.dart`:
   - Unveränderliche Klasse mit `final`-Feldern, `fromJson`/`toJson` von Hand (kein Codegen).
   - Spaltennamen der Tabelle (snake_case) nur in `fromJson`/`toJson`, nirgends sonst.

2. **Repository** `lib/features/<name>/data/<name>_repository.dart`:
   ```dart
   class TodoRepository {
     TodoRepository(this._client);
     final SupabaseClient _client;

     Future<List<Todo>> list() => guard(() async {
       final rows = await _client.from('todos').select().order('created_at');
       return rows.map(Todo.fromJson).toList();
     });
   }

   final todoRepositoryProvider = Provider<TodoRepository>(
     (ref) => TodoRepository(ref.watch(supabaseProvider)),
   );
   ```
   - Jeder Aufruf in `guard(() => ...)`. Dadurch kommen nur `AppException`s raus.
   - Import über `package:flutter_template/core/network/network.dart`.
   - Nie `Supabase.instance`. Client kommt aus `supabaseProvider`.
   - Nutzer-ID über `_client.auth.currentUser?.id`, nie aus der UI übergeben.

3. **Provider für die UI** in `application/`:
   - Lesen: `FutureProvider` oder `StreamProvider` (bei `.stream(primaryKey: ['id'])`).
   - Schreiben: `Notifier` mit `AsyncValue<void>` und `AsyncValue.guard`, danach `ref.invalidate(listProvider)`.

4. **Screen**: `ref.watch(x).when(data:, loading:, error:)`. Bei `error` nur `AppException.message` zeigen. Andere Fehler: allgemeinen Text aus l10n.

5. **Tests**: Repository nicht gegen echtes Supabase testen. Notifier mit gefaketem Repository über `overrideWithValue` testen. Screens im Test nicht mit `supabaseProvider` in Berührung bringen.

6. **Datenbankseite**: Tabelle, RLS und Policies liegen im Supabase-Projekt (`../supabase`, siehe dortige CLAUDE.md), nicht hier. Dem Nutzer sagen, welches SQL dort gebraucht wird, wenn es die Tabelle noch nicht gibt. RLS ist Pflicht.
