# lib/features

Ein Ordner pro Feature. Ein Feature ist ein fachlicher Bereich (auth, settings, todos), nicht eine Seite.

Schichten in jedem Feature, nur anlegen, was gebraucht wird:

- `presentation/` – Screens und Widgets. Nur Anzeige und Nutzer-Eingabe. Kein Backend, keine Persistenz.
- `application/` – Riverpod-Provider und Notifier. Hier lebt der State und die Verbindung zu `data/`.
- `data/` – Repository und Modell für Backend/Datenbank. Jeder Aufruf in `guard()`.
- `domain/` – reine Dart-Logik ohne Flutter und ohne Riverpod. Nur wenn es echte Fachregeln gibt.

Regeln:

- Features importieren sich nicht gegenseitig. Gemeinsames kommt nach `core/`.
- Ein Screen liest State mit `ref.watch` und löst Aktionen mit `ref.read(x.notifier)` aus. Mehr nicht.
- Vorlagen: `auth/` für Formular + Async-Aktion, `settings/` für persistierten State.
- `home/` ist eine Demo-Seite fürs Theme. In einer echten App ersetzen.

Neues Feature: Skill `new-feature`. Backend-Anbindung: Skill `supabase-repository`.
