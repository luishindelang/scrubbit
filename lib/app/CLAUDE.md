# lib/app

App-Rahmen: `MaterialApp.router`, Theme-Anbindung, Router. Kein Feature-Code.

- `app.dart` – anfassen nur für globale Dinge: Theme, Locale-Delegates, Builder um die ganze App.
- `router/routes.dart` – Enum `AppRoute`. Einzige Quelle für Pfade und Namen. Neue Seite beginnt hier.
- `router/app_router.dart` – `routerProvider`, `GoRoute`-Liste, `authRedirect()`. Redirect-Logik bleibt eine reine Funktion, damit sie ohne Widgets testbar ist.

Neue Seite: Skill `new-screen`. Nur diese zwei Router-Dateien ändern, sonst nichts hier.

Falle NavBar-Shell: Jede Unterseite außerhalb der Tabs, auch verschachtelt, braucht `parentNavigatorKey: rootKey`, sonst landet sie unsichtbar unter der Shell.
