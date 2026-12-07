# lib/features

Ein Ordner pro Feature. Ein Feature ist ein fachlicher Bereich (auth, settings, todos), nicht eine Seite.

Schichten in jedem Feature, nur anlegen, was gebraucht wird:

- `presentation/` – Screens und Widgets. Nur Anzeige und Nutzer-Eingabe. Kein Backend, keine Persistenz.
- `application/` – Riverpod-Provider und Notifier. Hier lebt der State und die Verbindung zu `data/`.
- `data/` – nur mit Backend: Repository plus Modell mit `fromJson`/`toJson` für die Tabelle. Jeder Aufruf in `guard()`.
- `domain/` – Modelle und reine Dart-Logik ohne Flutter und ohne Riverpod. Ein Modell ohne Backend (nur lokal gespeichert) gehört hierher, nicht nach `data/`.

Regeln:

- Features importieren sich nicht gegenseitig. Gemeinsames kommt nach `core/`. Ausnahme: Provider aus `household/application` (`currentHouseholdProvider` lesen alle); das Gate nutzt den Portal-Opener aus `settings/`.
- Ein Screen liest State mit `ref.watch` und löst Aktionen mit `ref.read(x.notifier)` aus. Mehr nicht.
- Vorlagen: `auth/` für Formular + Async-Aktion, `settings/` für persistierten State.

Neues Feature: Skill `new-feature`. Backend-Anbindung: Skill `supabase-repository`.
